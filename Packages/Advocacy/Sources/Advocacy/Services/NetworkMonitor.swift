import Foundation
import Network

/// Network connectivity monitoring
public class NetworkMonitor: ObservableObject {
    @Published public var isConnected = true
    
    private let monitor: NWPathMonitor
    private let queue = DispatchQueue(label: "NetworkMonitor")
    
    public static let shared = NetworkMonitor()
    
    public init() {
        monitor = NWPathMonitor()
        
        monitor.pathUpdateHandler = { [weak self] path in
            DispatchQueue.main.async {
                self?.isConnected = path.status == .satisfied
                print("🌐 [NetworkMonitor] Network status: \(path.status == .satisfied ? "Connected" : "Disconnected")")
            }
        }
        
        monitor.start(queue: queue)
    }
    
    deinit {
        monitor.cancel()
    }
}
