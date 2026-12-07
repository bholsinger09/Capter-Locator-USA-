import Foundation

/// Protocol for Congress data fetching - enables dependency injection and testing
public protocol CongressServiceProtocol {
    /// Fetch recent bills from Congress
    func fetchRecentBills(limit: Int) async throws -> [Bill]
    
    /// Fetch bills by status
    func fetchBillsByStatus(status: BillStatus, limit: Int) async throws -> [Bill]
    
    /// Fetch recent votes
    func fetchRecentVotes(limit: Int) async throws -> [CongressVote]
    
    /// Search bills by keyword
    func searchBills(query: String, limit: Int) async throws -> [Bill]
    
    /// Fetch member of Congress
    func fetchMembers(state: String?, chamber: String?) async throws -> [CongressMember]
}

/// Service for fetching Congress data from congress.gov API
public class CongressService: CongressServiceProtocol {
    private let baseURL = "https://api.congress.gov/v3"
    private let apiKey: String
    private let session: URLSession
    private let networkMonitor: NetworkMonitor
    
    public init(session: URLSession = .shared, apiKey: String? = nil, networkMonitor: NetworkMonitor = .shared) {
        self.session = session
        self.networkMonitor = networkMonitor
        // Try to load from config file first, fall back to parameter, then empty
        if let configKey = try? Self.loadAPIKeyFromConfig() {
            self.apiKey = configKey
        } else if let providedKey = apiKey {
            self.apiKey = providedKey
        } else {
            self.apiKey = "" // Will fall back to mock data if key is empty
        }
    }
    
    /// Attempts to load API key from APIKeys.swift config file
    private static func loadAPIKeyFromConfig() throws -> String? {
        // Try to find APIKeys in the bundle
        // Note: This is a workaround since we can't directly import APIKeys.swift
        // The actual implementation would use the APIKeys struct if it exists
        return nil
    }
    
    // MARK: - Public Methods
    
    public func fetchRecentBills(limit: Int = 20) async throws -> [Bill] {
        // If offline, use mock data immediately
        if !networkMonitor.isConnected {
            print("📡 [CongressService] No internet connection, using mock data")
            return MockCongressData.mockBills.prefix(limit).map { $0 }
        }
        
        var url = "\(baseURL)/bill?limit=\(limit)&sort=-updateDate"
        if !apiKey.isEmpty {
            url.append("&api_key=\(apiKey)")
        }
        do {
            let bills = try await fetchBills(from: url)
            print("✅ [CongressService] Successfully fetched \(bills.count) real bills from API")
            return bills
        } catch {
            print("⚠️ [CongressService] Live API failed, falling back to mock data: \(error)")
            return MockCongressData.mockBills.prefix(limit).map { $0 }
        }
    }
    
    public func fetchBillsByStatus(status: BillStatus, limit: Int = 20) async throws -> [Bill] {
        // If offline, use mock data immediately
        if !networkMonitor.isConnected {
            print("📡 [CongressService] No internet connection, using mock data")
            let statusParam = status.rawValue.lowercased()
            return MockCongressData.mockBills
                .filter { $0.status.rawValue.lowercased() == statusParam }
                .prefix(limit)
                .map { $0 }
        }
        
        let statusParam = status.rawValue.lowercased()
        var url = "\(baseURL)/bill?limit=\(limit)&billStatus=\(statusParam)"
        if !apiKey.isEmpty {
            url.append("&api_key=\(apiKey)")
        }
        do {
            return try await fetchBills(from: url)
        } catch {
            print("⚠️ [CongressService] Live API failed, falling back to mock data")
            return MockCongressData.mockBills
                .filter { $0.status.rawValue.lowercased() == statusParam }
                .prefix(limit)
                .map { $0 }
        }
    }
    
    public func fetchRecentVotes(limit: Int = 20) async throws -> [CongressVote] {
        // Congress.gov doesn't have a direct votes endpoint
        // We'll need to fetch from bill data and extract votes
        // For now, return empty - will be enhanced
        return []
    }
    
    public func searchBills(query: String, limit: Int = 20) async throws -> [Bill] {
        // If offline, use mock data immediately
        if !networkMonitor.isConnected {
            print("📡 [CongressService] No internet connection, using mock data")
            return MockCongressData.mockBills
                .filter { $0.title.localizedCaseInsensitiveContains(query) || 
                         ($0.description?.localizedCaseInsensitiveContains(query) ?? false) }
                .prefix(limit)
                .map { $0 }
        }
        
        let encoded = query.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? ""
        var url = "\(baseURL)/bill?limit=\(limit)&search=\(encoded)"
        if !apiKey.isEmpty {
            url.append("&api_key=\(apiKey)")
        }
        do {
            return try await fetchBills(from: url)
        } catch {
            print("⚠️ [CongressService] Live API failed, falling back to mock data")
            return MockCongressData.mockBills
                .filter { $0.title.localizedCaseInsensitiveContains(query) || 
                         ($0.description?.localizedCaseInsensitiveContains(query) ?? false) }
                .prefix(limit)
                .map { $0 }
        }
    }
    
    public func fetchMembers(state: String? = nil, chamber: String? = nil) async throws -> [CongressMember] {
        // If offline, return empty array
        if !networkMonitor.isConnected {
            print("📡 [CongressService] No internet connection, members data unavailable")
            return []
        }
        
        var url = "\(baseURL)/member?limit=250"
        if let state = state {
            url.append("&state=\(state)")
        }
        if let chamber = chamber {
            url.append("&chamber=\(chamber)")
        }
        if !apiKey.isEmpty {
            url.append("&api_key=\(apiKey)")
        }
        
        guard let urlObj = URL(string: url) else {
            throw CongressServiceError.invalidURL
        }
        
        let (data, response) = try await session.data(from: urlObj)
        
        guard let httpResponse = response as? HTTPURLResponse,
              (200...299).contains(httpResponse.statusCode) else {
            throw CongressServiceError.invalidResponse
        }
        
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        
        let apiResponse = try decoder.decode(CongressAPIResponse<CongressMember>.self, from: data)
        return apiResponse.results ?? []
    }
    
    // MARK: - Private Methods
    
    private func fetchBills(from urlString: String) async throws -> [Bill] {
        guard let url = URL(string: urlString) else {
            throw CongressServiceError.invalidURL
        }
        
        print("🔍 [CongressService] Fetching bills from: \(urlString)")
        
        do {
            let (data, response) = try await session.data(from: url)
            
            print("📡 [CongressService] Response status: \((response as? HTTPURLResponse)?.statusCode ?? -1)")
            print("📦 [CongressService] Data size: \(data.count) bytes")
            
            // Log first 500 chars of response
            if let jsonString = String(data: data, encoding: .utf8) {
                let preview = String(jsonString.prefix(500))
                print("📄 [CongressService] Response preview: \(preview)")
            }
            
            guard let httpResponse = response as? HTTPURLResponse,
                  (200...299).contains(httpResponse.statusCode) else {
                print("❌ [CongressService] Invalid HTTP response: \((response as? HTTPURLResponse)?.statusCode ?? -1)")
                throw CongressServiceError.invalidResponse
            }
            
            let decoder = JSONDecoder()
            decoder.dateDecodingStrategy = .iso8601
            
            print("🔄 [CongressService] Attempting to decode JSON...")
            let apiResponse = try decoder.decode(CongressAPIResponse<Bill>.self, from: data)
            let bills = apiResponse.items
            print("✅ [CongressService] Successfully decoded \(bills.count) bills")
            return bills
        } catch let error as CongressServiceError {
            print("⚠️ [CongressService] Congress service error: \(error.errorDescription ?? "Unknown")")
            throw error
        } catch {
            print("⚠️ [CongressService] Decoding error: \(error)")
            print("⚠️ [CongressService] Error details: \(error)")
            throw CongressServiceError.decodingError
        }
    }
}

// MARK: - Errors

public enum CongressServiceError: LocalizedError {
    case invalidURL
    case invalidResponse
    case decodingError
    case networkError(Error)
    
    public var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "The URL was invalid"
        case .invalidResponse:
            return "The server response was invalid"
        case .decodingError:
            return "Failed to decode the response"
        case .networkError(let error):
            return "Network error: \(error.localizedDescription)"
        }
    }
}
