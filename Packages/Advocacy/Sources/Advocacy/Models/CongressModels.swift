import Foundation

// MARK: - Congress Models

/// Represents a bill being tracked in Congress
public struct Bill: Identifiable, Codable, Equatable {
    public let id: String
    public let number: String
    public let title: String
    public let description: String?
    public let status: BillStatus
    public let introduced: Date?
    public let updated: Date
    public let congress: Int
    public let originChamber: String // "House" or "Senate"
    public let primarySubject: String?
    public let url: URL?
    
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
        case url = "congressional_url"
    }
}

/// Status of a bill
public enum BillStatus: String, Codable, CaseIterable {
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
public struct CongressMember: Identifiable, Codable, Equatable {
    public let id: String
    public let name: String
    public let party: String
    public let chamber: String // "House" or "Senate"
    public let state: String
    public let district: Int?
    public let url: URL?
    public let phone: String?
    public let office: String?
    public let contactForm: URL?
    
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
public struct CongressVote: Identifiable, Codable, Equatable {
    public let id: String
    public let billNumber: String
    public let description: String
    public let date: Date
    public let chamber: String
    public let result: VoteResult
    public let yesCount: Int
    public let noCount: Int
    public let abstainCount: Int
    
    public enum VoteResult: String, Codable {
        case passed = "PASSED"
        case failed = "FAILED"
        case unknown = "UNKNOWN"
        
        public var displayName: String {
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
public struct Pagination: Codable {
    let count: Int?
    let offset: Int?
    let limit: Int?
}
