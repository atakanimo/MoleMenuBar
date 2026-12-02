import Foundation
import Combine

public class DiskSpaceManager: ObservableObject {
    public static let shared = DiskSpaceManager()
    
    @Published public var freeSpaceString: String = "-- GB"
    @Published public var totalSpaceString: String = "-- GB"
    @Published public var currentFreeBytes: Int64 = 0
    @Published public var currentTotalBytes: Int64 = 0
    @Published public var freeSpaceRatio: Double = 0.0
    @Published public var lastUpdated: Date = Date()
    
    private var timer: AnyCancellable?
    
    public init() {
        refresh()
        // Periodic check every 60 seconds
        timer = Timer.publish(every: 60, on: .main, in: .common)
            .autoconnect()
            .sink { [weak self] _ in
                self?.refresh()
            }
    }
    
    public func refresh() {
        let url = URL(fileURLWithPath: "/")
        let keys: Set<URLResourceKey> = [
            .volumeAvailableCapacityForImportantUsageKey,
            .volumeAvailableCapacityKey,
            .volumeTotalCapacityKey
        ]
        
        var freeBytes: Int64?
        var totalBytes: Int64?
        
        if let values = try? url.resourceValues(forKeys: keys) {
            if let important = values.volumeAvailableCapacityForImportantUsage {
                freeBytes = important
            } else if let available = values.volumeAvailableCapacity {
                freeBytes = Int64(available)
            }
            if let total = values.volumeTotalCapacity {
                totalBytes = Int64(total)
            }
        }
        
        if freeBytes == nil || totalBytes == nil {
            if let attributes = try? FileManager.default.attributesOfFileSystem(forPath: NSHomeDirectory()) {
                if freeBytes == nil, let free = attributes[.systemFreeSize] as? Int64 {
                    freeBytes = free
                }
                if totalBytes == nil, let total = attributes[.systemSize] as? Int64 {
                    totalBytes = total
                }
            }
        }
        
        guard let freeBytes, let totalBytes else {
            print("Disk bilgisi alınamadı")
            return
        }
        
        let freeGB = Double(freeBytes) / 1_000_000_000.0
        let totalGB = Double(totalBytes) / 1_000_000_000.0
        
        DispatchQueue.main.async {
            self.currentFreeBytes = freeBytes
            self.currentTotalBytes = totalBytes
            self.freeSpaceString = Self.formatGigabytes(freeGB)
            self.totalSpaceString = Self.formatGigabytes(totalGB)
            self.freeSpaceRatio = totalGB > 0 ? (freeGB / totalGB) : 0.0
            self.lastUpdated = Date()
        }
    }
    
    /// Sistem Ayarları ile aynı birim: ondalık GB, 2 basamak, geçerli yerel ayar.
    private static func formatGigabytes(_ gigabytes: Double) -> String {
        let formatter = NumberFormatter()
        formatter.locale = Locale.current
        formatter.numberStyle = .decimal
        formatter.minimumFractionDigits = 2
        formatter.maximumFractionDigits = 2
        let number = formatter.string(from: NSNumber(value: gigabytes))
            ?? String(format: "%.2f", gigabytes)
        return number + " GB"
    }
}
