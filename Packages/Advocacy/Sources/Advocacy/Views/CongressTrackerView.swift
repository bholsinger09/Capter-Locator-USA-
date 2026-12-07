import SwiftUI

/// Main view for tracking Congress actions
public struct CongressTrackerView: View {
    @StateObject private var viewModel = CongressViewModel()
    @StateObject private var networkMonitor = NetworkMonitor.shared
    @State private var showingFilters = false
    @State private var selectedBill: Bill?
    @State private var searchQuery = ""
    
    public init() { }
    
    public var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // Offline Banner
                if !networkMonitor.isConnected {
                    HStack {
                        Image(systemName: "wifi.slash")
                        Text("Offline - Showing cached data")
                        Spacer()
                    }
                    .padding(12)
                    .background(Color.orange.opacity(0.1))
                    .foregroundColor(.orange)
                    .font(.caption)
                }
                
                // Header
                headerView
                
                // Search Bar
                searchBarView
                
                // Content
                if viewModel.isLoading {
                    ProgressView()
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else if let error = viewModel.errorMessage {
                    errorView(error)
                } else if viewModel.sortedBills.isEmpty {
                    emptyStateView
                } else {
                    billsListView
                }
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("Congress Tracker")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Menu {
                        Section("View") {
                            Button("All Bills") {
                                viewModel.clearFilters()
                                Task {
                                    print("🎯 [CongressTrackerView] 'All Bills' tapped")
                                    await viewModel.loadRecentBills()
                                }
                            }
                            
                            Button("By Status") {
                                showingFilters = true
                            }
                        }
                        
                        Section("Sort") {
                            ForEach(BillSortOrder.allCases, id: \.self) { order in
                                Button(action: { viewModel.sortOrder = order }) {
                                    HStack {
                                        Text(order.rawValue)
                                        if viewModel.sortOrder == order {
                                            Image(systemName: "checkmark")
                                        }
                                    }
                                }
                            }
                        }
                    } label: {
                        Image(systemName: "line.3.horizontal.decrease.circle")
                    }
                }
            }
            .task {
                print("🚀 [CongressTrackerView] View loaded, initializing Congress Tracker...")
                print("📊 [CongressTrackerView] ViewModel state - Bills: \(viewModel.bills.count), isLoading: \(viewModel.isLoading), error: \(viewModel.errorMessage ?? "none")")
                await viewModel.loadRecentBills()
            }
            .sheet(isPresented: $showingFilters) {
                filterSheetView
            }
        }
    }
    
    // MARK: - View Components
    
    private var headerView: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Latest Congress Actions")
                        .font(.title2)
                        .fontWeight(.bold)
                    
                    Text("Track HR bills and congressional votes")
                        .font(.caption)
                        .foregroundColor(.gray)
                }
                
                Spacer()
                
                // Status Summary
                VStack(alignment: .trailing, spacing: 4) {
                    Text("Total Bills")
                        .font(.caption)
                        .foregroundColor(.gray)
                    
                    Text("\(viewModel.bills.count)")
                        .font(.title3)
                        .fontWeight(.bold)
                }
            }
            
            // Quick Stats
            HStack(spacing: 12) {
                StatCard(
                    title: "Introduced",
                    count: viewModel.billsCountByStatus[.introduced] ?? 0,
                    color: .blue
                )
                
                StatCard(
                    title: "Passed",
                    count: viewModel.billsCountByStatus[.passed] ?? 0,
                    color: .green
                )
                
                StatCard(
                    title: "In Committee",
                    count: viewModel.billsCountByStatus[.referred] ?? 0,
                    color: .orange
                )
            }
        }
        .padding()
        .background(Color(.systemBackground))
    }
    
    private var searchBarView: some View {
        HStack {
            Image(systemName: "magnifyingglass")
                .foregroundColor(.gray)
            
            TextField("Search bills...", text: $searchQuery)
                .textFieldStyle(.roundedBorder)
                .onSubmit {
                    Task {
                        await viewModel.searchBills(query: searchQuery)
                    }
                }
            
            if !searchQuery.isEmpty {
                Button(action: {
                    searchQuery = ""
                    Task {
                        await viewModel.loadRecentBills()
                    }
                }) {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundColor(.gray)
                }
            }
        }
        .padding(.horizontal)
        .padding(.vertical, 8)
        .background(Color(.systemBackground))
    }
    
    private var billsListView: some View {
        List {
            ForEach(viewModel.sortedBills) { bill in
                NavigationLink(destination: BillDetailView(bill: bill)) {
                    BillRowView(bill: bill)
                }
            }
        }
        .listStyle(.plain)
        .background(Color(.systemGroupedBackground))
    }
    
    private var emptyStateView: some View {
        VStack(spacing: 16) {
            Image(systemName: "building.2")
                .font(.system(size: 48))
                .foregroundColor(.gray)
            
            Text("No Bills Found")
                .font(.headline)
            
            Text("Try adjusting your search or filters")
                .font(.subheadline)
                .foregroundColor(.gray)
            
            Button(action: {
                searchQuery = ""
                Task {
                    await viewModel.loadRecentBills()
                }
            }) {
                Text("Reset Filters")
                    .fontWeight(.semibold)
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 10)
                    .background(Color.blue)
                    .cornerRadius(8)
            }
            .padding(.top, 16)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding()
    }
    
    private var filterSheetView: some View {
        NavigationStack {
            VStack {
                Form {
                    Section("Filter by Status") {
                        ForEach(BillStatus.allCases, id: \.self) { status in
                            Button(action: {
                                Task {
                                    await viewModel.loadBillsByStatus(status)
                                    showingFilters = false
                                }
                            }) {
                                HStack {
                                    Text(status.displayName)
                                    Spacer()
                                    if viewModel.filterByStatus == status {
                                        Image(systemName: "checkmark")
                                            .foregroundColor(.blue)
                                    }
                                }
                                .foregroundColor(.primary)
                            }
                        }
                    }
                }
            }
            .navigationTitle("Filter Bills")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        showingFilters = false
                    }
                }
            }
        }
    }
    
    private func errorView(_ error: String) -> some View {
        VStack(spacing: 16) {
            Image(systemName: "exclamationmark.triangle")
                .font(.system(size: 48))
                .foregroundColor(.red)
            
            Text("Error Loading Bills")
                .font(.headline)
            
            Text(error)
                .font(.subheadline)
                .foregroundColor(.gray)
                .multilineTextAlignment(.center)
            
            Button(action: {
                Task {
                    await viewModel.loadRecentBills()
                }
            }) {
                Text("Try Again")
                    .fontWeight(.semibold)
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 10)
                    .background(Color.blue)
                    .cornerRadius(8)
            }
            .padding(.top, 16)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding()
    }
}

// MARK: - Sub-Views

public struct StatCard: View {
    let title: String
    let count: Int
    let color: Color
    
    public init(title: String, count: Int, color: Color) {
        self.title = title
        self.count = count
        self.color = color
    }
    
    public var body: some View {
        VStack(spacing: 4) {
            Text(title)
                .font(.caption)
                .foregroundColor(.gray)
            
            Text("\(count)")
                .font(.headline)
                .fontWeight(.bold)
                .foregroundColor(color)
        }
        .frame(maxWidth: .infinity)
        .padding(12)
        .background(Color(.systemGray6))
        .cornerRadius(8)
    }
}

public struct BillRowView: View {
    let bill: Bill
    
    public init(bill: Bill) {
        self.bill = bill
    }
    
    public var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(bill.number)
                        .font(.headline)
                        .fontWeight(.semibold)
                    
                    Text(bill.title)
                        .font(.subheadline)
                        .lineLimit(2)
                        .foregroundColor(.primary)
                }
                
                Spacer()
                
                StatusBadge(status: bill.status)
            }
            
            HStack(spacing: 12) {
                Label(bill.originChamber, systemImage: "building.columns")
                    .font(.caption)
                    .foregroundColor(.gray)
                
                Spacer()
                
                Text("Updated: \(bill.updated.formatted(date: .abbreviated, time: .omitted))")
                    .font(.caption)
                    .foregroundColor(.gray)
            }
        }
        .padding(.vertical, 8)
    }
}

public struct StatusBadge: View {
    let status: BillStatus
    
    public init(status: BillStatus) {
        self.status = status
    }
    
    public var body: some View {
        Text(status.displayName)
            .font(.caption)
            .fontWeight(.semibold)
            .padding(.horizontal, 10)
            .padding(.vertical, 4)
            .background(statusColor.opacity(0.2))
            .foregroundColor(statusColor)
            .cornerRadius(4)
    }
    
    private var statusColor: Color {
        switch status {
        case .introduced: return .blue
        case .referred: return .orange
        case .reported: return .orange
        case .passed: return .green
        case .failed: return .red
        case .vetoed: return .red
        case .unknown: return .gray
        }
    }
}

// MARK: - Detail View

public struct BillDetailView: View {
    let bill: Bill
    @Environment(\.dismiss) var dismiss
    
    public init(bill: Bill) {
        self.bill = bill
    }
    
    public var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                // Header
                VStack(alignment: .leading, spacing: 8) {
                    Text(bill.number)
                        .font(.title2)
                        .fontWeight(.bold)
                    
                    Text(bill.title)
                        .font(.headline)
                        .foregroundColor(.primary)
                }
                
                Divider()
                
                // Status
                VStack(alignment: .leading, spacing: 8) {
                    Label("Status", systemImage: "checkmark.circle")
                        .fontWeight(.semibold)
                    
                    StatusBadge(status: bill.status)
                }
                
                // Details
                detailSection("Chamber", value: bill.originChamber)
                detailSection("Congress", value: "118th")
                detailSection("Subject", value: bill.primarySubject ?? "N/A")
                
                // Dates
                VStack(alignment: .leading, spacing: 8) {
                    Label("Timeline", systemImage: "calendar")
                        .fontWeight(.semibold)
                    
                    if let introduced = bill.introduced {
                        Text("Introduced: \(introduced.formatted(date: .abbreviated, time: .omitted))")
                            .font(.subheadline)
                    }
                    
                    Text("Updated: \(bill.updated.formatted(date: .abbreviated, time: .omitted))")
                        .font(.subheadline)
                }
                
                // Summary
                if let summary = bill.description {
                    VStack(alignment: .leading, spacing: 8) {
                        Label("Summary", systemImage: "doc.text")
                            .fontWeight(.semibold)
                        
                        Text(summary)
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                }
                
                // Link to Congress.gov
                if let url = bill.url {
                    Link(destination: url) {
                        HStack {
                            Image(systemName: "link")
                            Text("View on Congress.gov")
                            Spacer()
                            Image(systemName: "arrow.up.right")
                        }
                        .foregroundColor(.blue)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.blue.opacity(0.1))
                        .cornerRadius(8)
                    }
                }
                
                Spacer()
            }
            .padding()
        }
        .navigationTitle("Bill Details")
        .navigationBarTitleDisplayMode(.inline)
    }
    
    private func detailSection(_ title: String, value: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(.caption)
                .foregroundColor(.gray)
            
            Text(value)
                .font(.subheadline)
                .fontWeight(.semibold)
        }
    }
}

#Preview {
    CongressTrackerView()
}
