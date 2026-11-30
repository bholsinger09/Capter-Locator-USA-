import Foundation
import Combine

/// ViewModel for Congress tracking functionality
public class CongressViewModel: ObservableObject {
    @Published public var bills: [Bill] = []
    @Published public var isLoading = false
    @Published public var errorMessage: String?
    
    // Filtering
    @Published public var filterByStatus: BillStatus?
    @Published public var filterByChamber: String?
    @Published public var searchText: String = ""
    
    // Sorting
    @Published public var sortOrder: BillSortOrder = .mostRecent
    
    private let congressService: CongressServiceProtocol
    
    // MARK: - Initialization
    
    public init(congressService: CongressServiceProtocol? = nil) {
        self.congressService = congressService ?? CongressService()
    }
    
    // MARK: - Public Methods
    
    /// Load recent bills from Congress
    @MainActor
    public func loadRecentBills() async {
        print("📲 [CongressViewModel] loadRecentBills() called")
        isLoading = true
        errorMessage = nil
        
        do {
            print("🔄 [CongressViewModel] Calling congressService.fetchRecentBills()...")
            bills = try await congressService.fetchRecentBills(limit: 20)
            print("✅ [CongressViewModel] Successfully loaded \(bills.count) bills")
            isLoading = false
        } catch {
            print("❌ [CongressViewModel] Error loading bills: \(error)")
            print("   Error type: \(type(of: error))")
            print("   Localized: \(error.localizedDescription)")
            isLoading = false
            errorMessage = error.localizedDescription
        }
    }
    
    /// Load bills filtered by status
    @MainActor
    public func loadBillsByStatus(_ status: BillStatus) async {
        print("📲 [CongressViewModel] loadBillsByStatus(\(status)) called")
        isLoading = true
        errorMessage = nil
        filterByStatus = status
        
        do {
            bills = try await congressService.fetchBillsByStatus(status: status, limit: 20)
            isLoading = false
        } catch {
            isLoading = false
            errorMessage = error.localizedDescription
        }
    }
    
    /// Search for bills by keyword
    @MainActor
    public func searchBills(query: String) async {
        guard !query.trimmingCharacters(in: .whitespaces).isEmpty else {
            bills = []
            return
        }
        
        isLoading = true
        errorMessage = nil
        searchText = query
        
        do {
            bills = try await congressService.searchBills(query: query, limit: 20)
            isLoading = false
        } catch {
            isLoading = false
            errorMessage = error.localizedDescription
        }
    }
    
    /// Load recent votes
    @MainActor
    public func loadRecentVotes() async {
        isLoading = true
        errorMessage = nil
        
        do {
            _ = try await congressService.fetchRecentVotes(limit: 20)
            isLoading = false
        } catch {
            isLoading = false
            errorMessage = error.localizedDescription
        }
    }
    
    /// Clear all filters and search
    @MainActor
    public func clearFilters() {
        filterByStatus = nil
        filterByChamber = nil
        searchText = ""
        errorMessage = nil
    }
    
    // MARK: - Computed Properties
    
    /// Bills filtered by status and chamber
    public var filteredBills: [Bill] {
        var result = bills
        
        if let status = filterByStatus {
            result = result.filter { $0.status == status }
        }
        
        if let chamber = filterByChamber {
            result = result.filter { $0.originChamber == chamber }
        }
        
        return result
    }
    
    /// Sorted bills based on sort order
    public var sortedBills: [Bill] {
        switch sortOrder {
        case .mostRecent:
            return filteredBills.sorted { $0.updated > $1.updated }
        case .oldest:
            return filteredBills.sorted { $0.updated < $1.updated }
        case .billNumber:
            return filteredBills.sorted { $0.number < $1.number }
        case .status:
            return filteredBills.sorted { $0.status.displayName < $1.status.displayName }
        }
    }
    
    /// Count of bills by status
    public var billsCountByStatus: [BillStatus: Int] {
        var counts: [BillStatus: Int] = [:]
        
        for bill in bills {
            counts[bill.status, default: 0] += 1
        }
        
        return counts
    }
    
    /// Most common subject
    public var topSubjects: [String] {
        let subjects = bills
            .compactMap { $0.primarySubject }
            .reduce(into: [:]) { counts, subject in
                counts[subject, default: 0] += 1
            }
        
        return subjects
            .sorted { $0.value > $1.value }
            .prefix(5)
            .map { $0.key }
    }
}

// MARK: - Sort Order

public enum BillSortOrder: String, CaseIterable {
    case mostRecent = "Most Recent"
    case oldest = "Oldest"
    case billNumber = "Bill Number"
    case status = "Status"
}
