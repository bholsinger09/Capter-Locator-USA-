import XCTest
@testable import SwiftChapterUSA_finder

// MARK: - Congress ViewModel Tests

class CongressViewModelTests: XCTestCase {
    var sut: CongressViewModel!
    var mockCongressService: MockCongressService!
    
    override func setUp() {
        super.setUp()
        
        mockCongressService = MockCongressService()
        sut = CongressViewModel(congressService: mockCongressService)
    }
    
    override func tearDown() {
        sut = nil
        mockCongressService = nil
        super.tearDown()
    }
    
    // MARK: - Initialization Tests
    
    func testViewModelInitializesWithEmptyBills() {
        XCTAssertTrue(sut.bills.isEmpty)
        XCTAssertFalse(sut.isLoading)
        XCTAssertNil(sut.errorMessage)
    }
    
    // MARK: - Load Recent Bills Tests
    
    func testLoadRecentBillsFetchesFromService() async {
        // Arrange
        let mockBill = createMockBill(title: "Test Bill")
        mockCongressService.fetchRecentBillsResult = [mockBill]
        
        // Act
        await sut.loadRecentBills()
        
        // Assert
        XCTAssertTrue(mockCongressService.fetchRecentBillsCalled)
        XCTAssertEqual(sut.bills.count, 1)
        XCTAssertEqual(sut.bills.first?.title, "Test Bill")
    }
    
    func testLoadRecentBillsSetsLoadingState() async {
        // Arrange
        mockCongressService.fetchRecentBillsResult = []
        
        // Act
        Task {
            await sut.loadRecentBills()
        }
        
        // The loading flag should be true during the fetch
        // Add a small delay to allow the state to update
        try? await Task.sleep(nanoseconds: 100_000_000)
        
        // After load completes, it should be false
        await sut.loadRecentBills()
        XCTAssertFalse(sut.isLoading)
    }
    
    func testLoadRecentBillsHandlesError() async {
        // Arrange
        mockCongressService.fetchRecentBillsError = CongressServiceError.invalidResponse
        
        // Act
        await sut.loadRecentBills()
        
        // Assert
        XCTAssertNotNil(sut.errorMessage)
        XCTAssertTrue(sut.bills.isEmpty)
    }
    
    // MARK: - Load Bills by Status Tests
    
    func testLoadBillsByStatusFetchesCorrectStatus() async {
        // Arrange
        let passedBill = createMockBill(status: .passed, title: "Passed Bill")
        mockCongressService.fetchBillsByStatusResult = [passedBill]
        
        // Act
        await sut.loadBillsByStatus(.passed)
        
        // Assert
        XCTAssertTrue(mockCongressService.fetchBillsByStatusCalled)
        XCTAssertEqual(sut.bills.count, 1)
        XCTAssertEqual(sut.bills.first?.status, .passed)
    }
    
    // MARK: - Search Bills Tests
    
    func testSearchBillsCallsServiceWithQuery() async {
        // Arrange
        let mockBill = createMockBill(title: "Education Reform Act")
        mockCongressService.searchBillsResult = [mockBill]
        
        // Act
        await sut.searchBills(query: "education")
        
        // Assert
        XCTAssertTrue(mockCongressService.searchBillsCalled)
        XCTAssertEqual(mockCongressService.lastSearchQuery, "education")
        XCTAssertEqual(sut.bills.count, 1)
    }
    
    func testSearchBillsEmptyQueryReturnsEmpty() async {
        // Act
        await sut.searchBills(query: "")
        
        // Assert
        XCTAssertTrue(sut.bills.isEmpty)
    }
    
    // MARK: - Filter Bills Tests
    
    func testFilterBillsByStatus() async {
        // Arrange
        let introducedBill = createMockBill(status: .introduced)
        let passedBill = createMockBill(status: .passed)
        mockCongressService.fetchRecentBillsResult = [introducedBill, passedBill]
        
        // Act
        await sut.loadRecentBills()
        sut.filterByStatus = .passed
        
        // Assert
        XCTAssertEqual(sut.filteredBills.count, 1)
        XCTAssertEqual(sut.filteredBills.first?.status, .passed)
    }
    
    func testFilterBillsByChamber() async {
        // Arrange
        let houseBill = createMockBill(chamber: "House")
        let senateBill = createMockBill(chamber: "Senate")
        mockCongressService.fetchRecentBillsResult = [houseBill, senateBill]
        
        // Act
        await sut.loadRecentBills()
        sut.filterByChamber = "House"
        
        // Assert
        XCTAssertEqual(sut.filteredBills.count, 1)
        XCTAssertEqual(sut.filteredBills.first?.originChamber, "House")
    }
    
    // MARK: - Sort Bills Tests
    
    func testSortBillsByMostRecent() async {
        // Arrange
        let oldDate = Date(timeIntervalSinceNow: -86400) // 1 day ago
        let newDate = Date()
        
        let oldBill = createMockBill(id: "old", updated: oldDate)
        let newBill = createMockBill(id: "new", updated: newDate)
        
        mockCongressService.fetchRecentBillsResult = [oldBill, newBill]
        
        // Act
        await sut.loadRecentBills()
        sut.sortOrder = .mostRecent
        
        // Assert
        XCTAssertEqual(sut.sortedBills.first?.id, "new")
        XCTAssertEqual(sut.sortedBills.last?.id, "old")
    }
    
    // MARK: - Helper Methods
    
    private func createMockBill(
        id: String = UUID().uuidString,
        title: String = "Test Bill",
        status: BillStatus = .introduced,
        chamber: String = "House",
        updated: Date = Date()
    ) -> Bill {
        Bill(
            id: id,
            number: "H.R. 1234",
            title: title,
            description: "Test description",
            status: status,
            introduced: Date(),
            updated: updated,
            congress: 118,
            originChamber: chamber,
            primarySubject: "Test Subject",
            summary: "Test summary",
            url: URL(string: "https://congress.gov")
        )
    }
}
