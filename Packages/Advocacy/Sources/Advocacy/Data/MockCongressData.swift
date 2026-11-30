import Foundation

/// Mock data for Congress bills - matches congress.gov API response format
public struct MockCongressData {
    public static let mockBills: [Bill] = [
        Bill(
            id: "hr-1234-118",
            number: "H.R. 1234",
            type: "HR",
            title: "Inflation Reduction Act",
            description: "A comprehensive bill to address inflation and support clean energy initiatives",
            status: .passed,
            introduced: Date(timeIntervalSince1970: 1673740800),
            updated: Date(timeIntervalSince1970: 1692576000),
            congress: 118,
            originChamber: "House",
            primarySubject: "Energy",
            url: URL(string: "https://www.congress.gov/bill/118th-congress/house-bill/1234")
        ),
        Bill(
            id: "s-456-118",
            number: "S. 456",
            type: "S",
            title: "Infrastructure Investment and Jobs Act",
            description: "Bill to improve infrastructure across the United States with significant investment",
            status: .passed,
            introduced: Date(timeIntervalSince1970: 1675382400),
            updated: Date(timeIntervalSince1970: 1694256000),
            congress: 118,
            originChamber: "Senate",
            primarySubject: "Transportation",
            url: URL(string: "https://www.congress.gov/bill/118th-congress/senate-bill/456")
        ),
        Bill(
            id: "hr-2345-118",
            number: "H.R. 2345",
            type: "HR",
            title: "Educational Excellence Act",
            description: "Proposal to enhance educational opportunities and funding for schools nationwide",
            status: .referred,
            introduced: Date(timeIntervalSince1970: 1679356800),
            updated: Date(timeIntervalSince1970: 1696464000),
            congress: 118,
            originChamber: "House",
            primarySubject: "Education",
            url: URL(string: "https://www.congress.gov/bill/118th-congress/house-bill/2345")
        ),
        Bill(
            id: "s-789-118",
            number: "S. 789",
            type: "S",
            title: "Healthcare Reform Act",
            description: "Bill proposing reforms to improve healthcare access and affordability",
            status: .introduced,
            introduced: Date(timeIntervalSince1970: 1681814400),
            updated: Date(timeIntervalSince1970: 1700006400),
            congress: 118,
            originChamber: "Senate",
            primarySubject: "Health",
            url: URL(string: "https://www.congress.gov/bill/118th-congress/senate-bill/789")
        ),
        Bill(
            id: "hr-3456-118",
            number: "H.R. 3456",
            type: "HR",
            title: "Small Business Support Act",
            description: "Legislation to provide relief and support to small businesses",
            status: .passed,
            introduced: Date(timeIntervalSince1970: 1682419200),
            updated: Date(timeIntervalSince1970: 1689811200),
            congress: 118,
            originChamber: "House",
            primarySubject: "Commerce",
            url: URL(string: "https://www.congress.gov/bill/118th-congress/house-bill/3456")
        ),
    ]
}
