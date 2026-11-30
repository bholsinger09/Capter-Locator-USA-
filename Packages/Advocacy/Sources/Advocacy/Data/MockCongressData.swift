import Foundation

/// Mock data for Congress bills - matches congress.gov API response format
public struct MockCongressData {
    public static let mockBills: [Bill] = [
        Bill(
            id: "hr-1234-118",
            number: "H.R. 1234",
            title: "Inflation Reduction Act",
            description: "A comprehensive bill to address inflation and support clean energy initiatives",
            status: .passed,
            introduced: ISO8601DateFormatter().date(from: "2023-01-15T00:00:00Z"),
            updated: ISO8601DateFormatter().date(from: "2023-08-20T00:00:00Z") ?? Date(),
            congress: 118,
            originChamber: "House",
            primarySubject: "Energy",
            url: URL(string: "https://www.congress.gov/bill/118th-congress/house-bill/1234")
        ),
        Bill(
            id: "s-456-118",
            number: "S. 456",
            title: "Infrastructure Investment and Jobs Act",
            description: "Bill to improve infrastructure across the United States with significant investment",
            status: .passed,
            introduced: ISO8601DateFormatter().date(from: "2023-02-01T00:00:00Z"),
            updated: ISO8601DateFormatter().date(from: "2023-09-10T00:00:00Z") ?? Date(),
            congress: 118,
            originChamber: "Senate",
            primarySubject: "Transportation",
            url: URL(string: "https://www.congress.gov/bill/118th-congress/senate-bill/456")
        ),
        Bill(
            id: "hr-2345-118",
            number: "H.R. 2345",
            title: "Educational Excellence Act",
            description: "Proposal to enhance educational opportunities and funding for schools nationwide",
            status: .referred,
            introduced: ISO8601DateFormatter().date(from: "2023-03-20T00:00:00Z"),
            updated: ISO8601DateFormatter().date(from: "2023-10-05T00:00:00Z") ?? Date(),
            congress: 118,
            originChamber: "House",
            primarySubject: "Education",
            url: URL(string: "https://www.congress.gov/bill/118th-congress/house-bill/2345")
        ),
        Bill(
            id: "s-789-118",
            number: "S. 789",
            title: "Healthcare Reform Act",
            description: "Bill proposing reforms to improve healthcare access and affordability",
            status: .introduced,
            introduced: ISO8601DateFormatter().date(from: "2023-04-10T00:00:00Z"),
            updated: ISO8601DateFormatter().date(from: "2023-11-15T00:00:00Z") ?? Date(),
            congress: 118,
            originChamber: "Senate",
            primarySubject: "Health",
            url: URL(string: "https://www.congress.gov/bill/118th-congress/senate-bill/789")
        ),
        Bill(
            id: "hr-3456-118",
            number: "H.R. 3456",
            title: "Small Business Support Act",
            description: "Legislation to provide relief and support to small businesses",
            status: .passed,
            introduced: ISO8601DateFormatter().date(from: "2023-05-01T00:00:00Z"),
            updated: ISO8601DateFormatter().date(from: "2023-07-20T00:00:00Z") ?? Date(),
            congress: 118,
            originChamber: "House",
            primarySubject: "Commerce",
            url: URL(string: "https://www.congress.gov/bill/118th-congress/house-bill/3456")
        ),
    ]
}
