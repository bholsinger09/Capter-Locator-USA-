import Foundation

// MARK: - Congress Models

/// Represents a bill being tracked in Congress
struct Bill: Identifiable, Codable, Equatable {
    let id: String
    let number: String
    let title: String
    let description: String?
    let status: BillStatus
    let introduced: Date?
    let updated: Date
    let congress: Int
    let originChamber: String // "House" or "Senate"
    let primarySubject: String?
    let summary: String?
    let url: URL?
    
    enum CodingKeys: String, CodingKey {
        case id = "bill_id"
        case number
        case title
        case description = "summary"
        case status = "bill_status"
        case introduced = "introduced_date"
        case updated = "latest_major_action_date"
        case congress
        case originChamber = "origin_chamber"
        case primarySubject = "primary_subject"
        case summary
        case url = "congressional_url"
    }
}

/// Status of a bill
enum BillStatus: String, Codable {
    case introduced = "INTRODUCED"
    case referred = "REFERRED"
    case reported = "REPORTED"
    case passed = "PASSED"
    case failed = "FAILED"
    case vetoed = "VETOED"
    case unknown
    
    var displayName: String {
        switch self {
        case .introduced: return "Introduced"
        case .referred: return "In Committee"
        case .reported: return "Reported"
        case .passed: return "Passed"
        case .failed: return "Failed"
        case .vetoed: return "Vetoed"
        case .unknown: return "Unknown"
        }
    }
    
    var color: String {
        switch self {
        case .introduced: return "blue"
        case .referred: return "yellow"
        case .reported: return "orange"
        case .passed: return "green"
        case .failed: return "red"
        case .vetoed: return "red"
        case .unknown: return "gray"
        }
    }
}

/// Represents a member of Congress
struct CongressMember: Identifiable, Codable, Equatable {
    let id: String
    let name: String
    let party: String
    let chamber: String // "House" or "Senate"
    let state: String
    let district: Int?
    let url: URL?
    let phone: String?
    let office: String?
    let contactForm: URL?
    
    enum CodingKeys: String, CodingKey {
        case id = "id"
        case name
        case party
        case chamber
        case state
        case district
        case url = "url"
        case phone
        case office
        case contactForm = "contact_form"
    }
}

/// Represents a vote on a bill
struct CongressVote: Identifiable, Codable, Equatable {
    let id: String
    let billNumber: String
    let description: String
    let date: Date
    let chamber: String
    let result: VoteResult
    let yesCount: Int
    let noCount: Int
    let abstainCount: Int
    
    enum VoteResult: String, Codable {
        case passed = "PASSED"
        case failed = "FAILED"
        case unknown = "UNKNOWN"
        
        var displayName: String {
            switch self {
            case .passed: return "Passed"
            case .failed: return "Failed"
            case .unknown: return "Unknown"
            }
        }
    }
    
    enum CodingKeys: String, CodingKey {
        case id = "vote_id"
        case billNumber = "bill_number"
        case description
        case date = "vote_date"
        case chamber
        case result = "result"
        case yesCount = "yes_count"
        case noCount = "no_count"
        case abstainCount = "abstain_count"
    }
}

/// Congress API Response wrapper
struct CongressAPIResponse<T: Codable>: Codable {
    let results: [T]?
    let pagination: Pagination?
    
    enum CodingKeys: String, CodingKey {
        case results
        case pagination
    }
}

/// Pagination information
struct Pagination: Codable {
    let count: Int?
    let offset: Int?
    let limit: Int?
}
