import SwiftUI
import Chapters
import Events
import Blogs
import Geospatial
import Advocacy
import Common

#if canImport(UIKit)
import UIKit
#endif

public struct MainTabView: View {
    @StateObject private var membershipManager = MembershipManager()
    @EnvironmentObject var dependencyContainer: DependencyContainer
    
    public init() {
        #if os(iOS)
        let appearance = UITabBarAppearance()
        appearance.configureWithDefaultBackground()
        
        appearance.stackedLayoutAppearance.selected.iconColor = UIColor.systemBlue
        appearance.stackedLayoutAppearance.selected.titleTextAttributes = [
            .foregroundColor: UIColor.systemBlue
        ]
        
        appearance.stackedLayoutAppearance.normal.iconColor = UIColor.secondaryLabel
        appearance.stackedLayoutAppearance.normal.titleTextAttributes = [
            .foregroundColor: UIColor.secondaryLabel
        ]
        
        UITabBar.appearance().standardAppearance = appearance
        if #available(iOS 15.0, *) {
            UITabBar.appearance().scrollEdgeAppearance = appearance
        }
        #endif
    }
    
    public var body: some View {
        TabView {
            // Tab 1: Favorites
            FavoritesView()
                .tabItem {
                    Label("Favorites", systemImage: "heart.fill")
                }
            
            // Tab 2: Chapters
            ChaptersView()
                .environmentObject(membershipManager)
                .tabItem {
                    Label("Chapters", systemImage: "building.2.fill")
                }
            
            // Tab 3: Events
            EventsView()
                .tabItem {
                    Label("Events", systemImage: "calendar.badge.clock")
                }
            
            // Tab 4: Blogs
            BlogsView()
                .tabItem {
                    Label("Blogs", systemImage: "book.fill")
                }
            
            // Tab 5: Nearby (Geospatial)
            LocationAnalyticsView()
                .tabItem {
                    Label("Nearby", systemImage: "location.fill")
                }
            
            // Tab 6: Advocacy
            AdvocacyView()
                .tabItem {
                    Label("Advocacy", systemImage: "hand.raised.fill")
                }
            
            // Tab 7: Congress Tracker
            CongressTrackerView()
                .tabItem {
                    Label("Congress", systemImage: "building.columns")
                }
            
            // Tab 8: More
            NavigationView {
                List {
                    NavigationLink(destination: PathSelectionView()) {
                        Label("My 30-Day Path", systemImage: "bolt.circle.fill")
                    }
                    
                    Divider()
                    
                    NavigationLink(destination: UniversitiesView()) {
                        Label("Universities", systemImage: "graduationcap.fill")
                    }
                    
                    NavigationLink(destination: MembersView()
                        .environmentObject(membershipManager)) {
                        Label("Members", systemImage: "person.3.fill")
                    }
                    
                    NavigationLink(destination: ProfileView(referralViewModel: dependencyContainer.referralViewModel)
                        .environmentObject(dependencyContainer.authenticationManager)) {
                        Label("Profile", systemImage: "person.circle.fill")
                    }
                    
                    NavigationLink(destination: ContactDeveloperView()) {
                        Label("Contact", systemImage: "envelope.fill")
                    }
                }
                .navigationTitle("More")
            }
            .tabItem {
                Label("More", systemImage: "ellipsis")
            }
        }
        .accentColor(.blue)
    }
}
