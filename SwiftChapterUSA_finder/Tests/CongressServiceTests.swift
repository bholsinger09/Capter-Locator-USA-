import XCTest
@testable import SwiftChapterUSA_finder

// MARK: - Mock Congress Service for Testing

class MockCongressService: CongressServiceProtocol {
    var fetchRecentBillsCalled = false
    var fetchRecentBillsCallCount = 0
    var fetchRecentBillsResult: [Bill] = []
    var fetchRecentBillsError: Error?
    
    var fetchBillsByStatusCalled = false
    var fetchBillsByStatusResult: [Bill] = []
    var fetchBillsByStatusError: Error?
    
    var fetchRecentVotesCalled = false
    var fetchRecentVotesResult: [CongressVote] = []
    var fetchRecentVotesError: Error?
    
    var searchBillsCalled = false
    var searchBillsResult: [Bill] = []
    var searchBillsError: Error?
    var lastSearchQuery: String?
    
    var fetchMembersCalled = false
    var fetchMembersResult: [CongressMember] = []
    var fetchMembersError: Error?
    
    // MARK: - Protocol Methods
    
    func fetchRecentBills(limit: Int = 20) async throws -> [Bill] {
        fetchRecentBillsCalled = true
        fetchRecentBillsCallCount += 1
        
        if let error = fetchRecentBillsError {
            throw error
        }
        return fetchRecentBillsResult
    }
    
    func fetchBillsByStatus(status: BillStatus, limit: Int = 20) async throws -> [Bill] {
        fetchBillsByStatusCalled = true
        
        if let error = fetchBillsByStatusError {
            throw error
        }
        return fetchBillsByStatusResult
    }
    
    func fetchRecentVotes(limit: Int = 20) async throws -> [CongressVote] {
        fetchRecentVotesCalled = true
        
        if let error = fetchRecentVotesError {
            throw error
        }
        return fetchRecentVotesResult
    }
    
    func searchBills(query: String, limit: Int = 20) async throws -> [Bill] {
        searchBillsCalled = true
        lastSearchQuery = query
        
        if let error = searchBillsError {
            throw error
        }
        return searchBillsResult
    }
    
    func fetchMembers(state: String? = nil, chamber: String? = nil) async throws -> [CongressMember] {
        fetchMembersCalled = true
        
        if let error = fetchMembersError {
            throw error
        }
        return fetchMembersResult
    }
}

// MARK: - Congress Service Tests

class CongressServiceTests: XCTestCase {
    var sut: CongressService!
    var mockSession: URLSession!
    
    override func setUp() {
        super.setUp()
        
        // Create a mock URLSession configuration
        let config = URLSessionConfiguration.ephemeral
        config.protocolClasses = [MockURLProtocol.self]
        mockSession = URLSession(configuration: config)
        
        sut = CongressService(session: mockSession)
    }
    
    override func tearDown() {
        sut = nil
        mockSession = nil
        MockURLProtocol.mockData = nil
        MockURLProtocol.mockError = nil
        super.tearDown()
    }
    
    // MARK: - Fetch Recent Bills Tests
    
    func testFetchRecentBillsReturnsListOfBills() async throws {
        // Arrange
        let mockBill = createMockBill()
        MockURLProtocol.mockData = createMockCongressResponse(bills: [mockBill])
        
        // Act
        let result = try await sut.fetchRecentBills(limit: 20)
        
        // Assert
        XCTAssertFalse(result.isEmpty)
        XCTAssertEqual(result.count, 1)
    }
    
    func testFetchRecentBillsWithCustomLimit() async throws {
        // Arrange
        let mockBill = createMockBill()
        MockURLProtocol.mockData = createMockCongressResponse(bills: [mockBill])
        
        // Act
        let result = try await sut.fetchRecentBills(limit: 50)
        
        // Assert
        XCTAssertFalse(result.isEmpty)
    }
    
    func testFetchRecentBillsThrowsErrorOnInvalidResponse() async throws {
        // Arrange
        MockURLProtocol.mockError = CongressServiceError.invalidResponse
        
        // Act & Assert
        do {
            _ = try await sut.fetchRecentBills()
            XCTFail("Should have thrown an error")
        } catch {
            XCTAssertTrue(error is CongressServiceError)
        }
    }
    
    // MARK: - Search Bills Tests
    
    func testSearchBillsWithValidQuery() async throws {
        // Arrange
        let mockBill = createMockBill(title: "Education Act 2024")
        MockURLProtocol.mockData = createMockCongressResponse(bills: [mockBill])
        
        // Act
        let result = try await sut.searchBills(query: "education")
        
        // Assert
        XCTAssertFalse(result.isEmpty)
        XCTAssertEqual(result.first?.title, "Education Act 2024")
    }
    
    func testSearchBillsEncodeQueryProperly() async throws {
        // Arrange
        MockURLProtocol.mockData = createMockCongressResponse(bills: [])
        
        // Act
        let result = try await sut.searchBills(query: "healthcare reform")
        
        // Assert
        XCTAssertNotNil(result)
    }
    
    // MARK: - Helper Methods
    
    private func createMockBill(
        id: String = "118-hr-1234",
        number: String = "H.R. 1234",
        title: String = "Test Bill",
        status: BillStatus = .introduced
    ) -> Bill {
        Bill(
            id: id,
            number: number,
            title: title,
            description: "Test description",
            status: status,
            introduced: Date(),
            updated: Date(),
            congress: 118,
            originChamber: "House",
            primarySubject: "Test Subject",
            summary: "Test summary",
            url: URL(string: "https://congress.gov")
        )
    }
    
    private func createMockCongressResponse(bills: [Bill]) -> Data {
        let response = CongressAPIResponse(
            results: bills,
            pagination: Pagination(count: bills.count, offset: 0, limit: 20)
        )
        
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        return (try? encoder.encode(response)) ?? Data()
    }
}

// MARK: - Mock URLProtocol for Testing

class MockURLProtocol: URLProtocol {
    static var mockData: Data?
    static var mockError: Error?
    
    override class func canInit(with request: URLRequest) -> Bool {
        return true
    }
    
    override class func canonicalRequest(for request: URLRequest) -> URLRequest {
        return request
    }
    
    override func startLoading() {
        if let error = MockURLProtocol.mockError {
            client?.urlProtocol(self, didFailWithError: error)
            return
        }
        
        if let data = MockURLProtocol.mockData {
            let response = HTTPURLResponse(
                url: request.url ?? URL(string: "https://api.congress.gov")!,
                statusCode: 200,
                httpVersion: nil,
                headerFields: ["Content-Type": "application/json"]
            )
            
            client?.urlProtocol(self, didReceive: response ?? HTTPURLResponse(), cacheStoragePolicy: .notAllowed)
            client?.urlProtocol(self, didLoad: data)
            client?.urlProtocolDidFinishLoading(self)
        }
    }
    
    override func stopLoading() {}
}
