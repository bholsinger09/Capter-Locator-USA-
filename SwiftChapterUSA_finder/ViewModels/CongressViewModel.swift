import Foundation
import Combine

/// ViewModel for Congress tracking functionality
class CongressViewModel: ObservableObject {
    @Published var bills: [Bill] = []
    @Published var isLoading = false
    @Published var errorMessage: String?
    
    // Filtering
    @Published var filterByStatus: BillStatus?
    @Published var filterByChamber: String?
    @Published var searchText: String = ""
    
    // Sorting
    @Published var sortOrder: BillSortOrder = .mostRecent
    
    private let congressService: CongressServiceProtocol
    
    // MARK: - Initialization
    
    init(congressService: CongressServiceProtocol = CongressService()) {
        self.congressService = congressService
    }
    
    // MARK: - Public Methods
    
    /// Load recent bills from Congress
    @MainActor
    func loadRecentBills() async {
        isLoading = true
        errorMessage = nil
        
        do {
            bills = try await congressService.fetchRecentBills(limit: 20)
            isLoading = false
        } catch {
            isLoading = false
            errorMessage = error.localizedDescription
        }
    }
    
    /// Load bills filtered by status
    @MainActor
    func loadBillsByStatus(_ status: BillStatus) async {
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
    func searchBills(query: String) async {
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
    func loadRecentVotes() async {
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
    func clearFilters() {
        filterByStatus = nil
        filterByChamber = nil
        searchText = ""
        errorMessage = nil
    }
    
    // MARK: - Computed Properties
    
    /// Bills filtered by status and chamber
    var filteredBills: [Bill] {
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
    var sortedBills: [Bill] {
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
    var billsCountByStatus: [BillStatus: Int] {
        var counts: [BillStatus: Int] = [:]
        
        for bill in bills {
            counts[bill.status, default: 0] += 1
        }
        
        return counts
    }
    
    /// Most common subject
    var topSubjects: [String] {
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

enum BillSortOrder: String, CaseIterable {
    case mostRecent = "Most Recent"
    case oldest = "Oldest"
    case billNumber = "Bill Number"
    case status = "Status"
}
