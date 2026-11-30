import Foundation

// MARK: - Congress Models

/// Represents a bill being tracked in Congress
public struct Bill: Identifiable, Codable, Equatable {
    public let id: String
    public let number: String
    public let type: String
    public let title: String
    public let description: String?
    public let status: BillStatus
    public let introduced: Date?
    public let updated: Date
    public let congress: Int
    public let originChamber: String // "House" or "Senate"
    public let primarySubject: String?
    public let url: URL?
    
    public init(
        id: String,
        number: String,
        type: String = "",
        title: String,
        description: String? = nil,
        status: BillStatus = .introduced,
        introduced: Date? = nil,
        updated: Date,
        congress: Int,
        originChamber: String,
        primarySubject: String? = nil,
        url: URL? = nil
    ) {
        self.id = id
        self.number = number
        self.type = type
        self.title = title
        self.description = description
        self.status = status
        self.introduced = introduced
        self.updated = updated
        self.congress = congress
        self.originChamber = originChamber
        self.primarySubject = primarySubject
        self.url = url
    }
    
    enum CodingKeys: String, CodingKey {
        case id = "bill_id"
        case number
        case type
        case title
        case description = "summary"
        case status = "bill_status"
        case introduced = "introduced_date"
        case introduced_alt = "introducedDate"
        case updated = "latest_major_action_date"
        case updated_alt = "latestAction"
        case congress
        case originChamber = "origin_chamber"
        case originChamber_alt = "originChamber"
        case primarySubject = "primary_subject"
        case url = "congressional_url"
        case url_alt = "url"
    }
    
    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        
        // Try different field names
        self.id = try container.decode(String.self, forKey: .id)
        self.number = try container.decode(String.self, forKey: .number)
        self.type = try container.decodeIfPresent(String.self, forKey: .type) ?? ""
        self.title = try container.decode(String.self, forKey: .title)
        self.congress = try container.decode(Int.self, forKey: .congress)
        
        // Try originChamber variations
        if let originChamber = try container.decodeIfPresent(String.self, forKey: .originChamber) {
            self.originChamber = originChamber
        } else if let originChamber = try container.decodeIfPresent(String.self, forKey: .originChamber_alt) {
            self.originChamber = originChamber
        } else {
            self.originChamber = "Unknown"
        }
        
        // Try date fields
        if let introducedDate = try container.decodeIfPresent(String.self, forKey: .introduced_alt) {
            let formatter = ISO8601DateFormatter()
            formatter.formatOptions = [.withFullDate]
            self.introduced = formatter.date(from: introducedDate)
        } else if let introducedDate = try container.decodeIfPresent(Date.self, forKey: .introduced) {
            self.introduced = introducedDate
        } else {
            self.introduced = nil
        }
        
        // Try updated date fields
        if let latestAction = try container.decodeIfPresent(LatestAction.self, forKey: .updated_alt) {
            if let actionDate = latestAction.actionDate {
                let formatter = ISO8601DateFormatter()
                formatter.formatOptions = [.withFullDate]
                self.updated = formatter.date(from: actionDate) ?? Date()
            } else {
                self.updated = Date()
            }
        } else if let updatedDate = try container.decodeIfPresent(Date.self, forKey: .updated) {
            self.updated = updatedDate
        } else {
            self.updated = Date()
        }
        
        // Optional fields
        self.description = try container.decodeIfPresent(String.self, forKey: .description)
        self.primarySubject = try container.decodeIfPresent(String.self, forKey: .primarySubject)
        
        // Try URL fields
        if let urlString = try container.decodeIfPresent(String.self, forKey: .url) {
            self.url = URL(string: urlString)
        } else if let urlString = try container.decodeIfPresent(String.self, forKey: .url_alt) {
            self.url = URL(string: urlString)
        } else {
            self.url = nil
        }
        
        // Status - default to introduced if not provided
        if let status = try container.decodeIfPresent(BillStatus.self, forKey: .status) {
            self.status = status
        } else {
            self.status = .introduced
        }
    }
    
    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(id, forKey: .id)
        try container.encode(number, forKey: .number)
        try container.encode(type, forKey: .type)
        try container.encode(title, forKey: .title)
        try container.encodeIfPresent(description, forKey: .description)
        try container.encode(status, forKey: .status)
        try container.encodeIfPresent(introduced, forKey: .introduced)
        try container.encode(updated, forKey: .updated)
        try container.encode(congress, forKey: .congress)
        try container.encode(originChamber, forKey: .originChamber)
        try container.encodeIfPresent(primarySubject, forKey: .primarySubject)
        try container.encodeIfPresent(url?.absoluteString, forKey: .url)
    }
}

/// Helper struct for latestAction from API
struct LatestAction: Codable {
    let actionDate: String?
    let text: String?
    
    enum CodingKeys: String, CodingKey {
        case actionDate
        case text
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
    let bills: [T]?
    let members: [T]?
    let pagination: Pagination?
    
    enum CodingKeys: String, CodingKey {
        case results
        case bills
        case members
        case pagination
    }
    
    var items: [T] {
        return results ?? bills ?? members ?? []
    }
}

/// Pagination information
public struct Pagination: Codable {
    let count: Int?
    let offset: Int?
    let limit: Int?
}
