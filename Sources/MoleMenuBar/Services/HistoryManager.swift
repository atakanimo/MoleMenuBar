import Foundation
import Combine

public class HistoryManager: ObservableObject {
    public static let shared = HistoryManager()
    
    @Published public var records: [CleaningRecord] = []
    
    private let storageKey = "MoleCleaningHistory"
    private var storageURL: URL {
        let appSupport = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first!
        let folder = appSupport.appendingPathComponent("MoleMenuBar", isDirectory: true)
        try? FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        return folder.appendingPathComponent("history.json")
    }
    
    public init() {
        loadHistory()
    }
    
    public var totalFreedBytes: Int64 {
        records.filter { !$0.isDryRun && $0.isSuccess }.reduce(0) { $0 + $1.freedBytes }
    }
    
    public var totalFilesCleaned: Int {
        records.filter { !$0.isDryRun && $0.isSuccess }.reduce(0) { $0 + $1.filesCount }
    }
    
    public var totalFreedString: String {
        let bytes = totalFreedBytes
        if bytes <= 0 { return "0 MB" }
        let gb = Double(bytes) / 1_000_000_000.0
        if gb >= 1.0 {
            return String(format: "%.2f GB", gb)
        } else {
            let mb = Double(bytes) / 1_000_000.0
            return String(format: "%.1f MB", mb)
        }
    }
    
    public func addRecord(_ record: CleaningRecord) {
        DispatchQueue.main.async {
            self.records.insert(record, at: 0)
            if self.records.count > 100 {
                self.records = Array(self.records.prefix(100))
            }
            self.saveHistory()
        }
    }
    
    public func clearHistory() {
        DispatchQueue.main.async {
            self.records.removeAll()
            self.saveHistory()
        }
    }
    
    private func loadHistory() {
        if let data = try? Data(contentsOf: storageURL),
           let decoded = try? JSONDecoder().decode([CleaningRecord].self, from: data) {
            self.records = decoded
        } else if let savedData = UserDefaults.standard.data(forKey: storageKey),
                  let decoded = try? JSONDecoder().decode([CleaningRecord].self, from: savedData) {
            self.records = decoded
        }
    }
    
    private func saveHistory() {
        if let encoded = try? JSONEncoder().encode(records) {
            try? encoded.write(to: storageURL, options: .atomic)
            UserDefaults.standard.set(encoded, forKey: storageKey)
        }
    }
    
    public func parseAndRecord(
        commandTitle: String,
        outputLines: [String],
        initialFreeBytes: Int64,
        finalFreeBytes: Int64,
        isDryRun: Bool,
        durationSeconds: Int,
        isSuccess: Bool
    ) {
        var parsedFiles = 0
        var parsedSpaceString: String? = nil
        var parsedBytes: Int64 = 0
        
        let fullText = outputLines.joined(separator: "\n")
        
        // 1. Özet satırlarını ara (Örn: "Tracked cleanup: 4.2GB" veya "Potential space: 311.5MB")
        if let regex = try? NSRegularExpression(pattern: #"(?:Tracked cleanup|Potential space):\s*([0-9.]+\s*[KMGT]?B)"#, options: .caseInsensitive) {
            let matches = regex.matches(in: fullText, range: NSRange(fullText.startIndex..., in: fullText))
            if let first = matches.first, let range = Range(first.range(at: 1), in: fullText) {
                parsedSpaceString = String(fullText[range]).trimmingCharacters(in: .whitespaces)
            }
        }
        
        // 2. Silinen öğe/dosya sayısını ara (Örn: "Items cleaned: 12" veya "Items: 19")
        if let regex = try? NSRegularExpression(pattern: #"(?:Items cleaned|Items):\s*([0-9]+)"#, options: .caseInsensitive) {
            let matches = regex.matches(in: fullText, range: NSRange(fullText.startIndex..., in: fullText))
            if let first = matches.first, let range = Range(first.range(at: 1), in: fullText) {
                parsedFiles = Int(fullText[range]) ?? 0
            }
        }
        
        // Eğer özet satırından dosya sayısı çıkmadıysa "removed X" satırlarını topla
        if parsedFiles == 0 {
            if let regex = try? NSRegularExpression(pattern: #"removed\s*([0-9]+)"#, options: .caseInsensitive) {
                let matches = regex.matches(in: fullText, range: NSRange(fullText.startIndex..., in: fullText))
                var count = 0
                for match in matches {
                    if let range = Range(match.range(at: 1), in: fullText), let num = Int(fullText[range]) {
                        count += num
                    }
                }
                parsedFiles = count
            }
        }
        
        // 3. Disk delta hesaplaması (Gerçek temizlikte disk alanındaki artış)
        let delta = finalFreeBytes - initialFreeBytes
        if !isDryRun && delta > 0 {
            parsedBytes = delta
            if parsedSpaceString == nil || parsedSpaceString == "0B" {
                let mb = Double(delta) / 1_000_000.0
                if mb >= 1000.0 {
                    parsedSpaceString = String(format: "%.2f GB", mb / 1000.0)
                } else {
                    parsedSpaceString = String(format: "%.1f MB", mb)
                }
            }
        } else if let spaceStr = parsedSpaceString {
            parsedBytes = parseSizeToBytes(spaceStr)
        }
        
        let displaySpace = parsedSpaceString ?? (isDryRun ? "0 MB" : (delta > 0 ? formatBytes(delta) : "0 MB"))
        
        let record = CleaningRecord(
            commandTitle: commandTitle,
            filesCount: parsedFiles,
            freedSpaceString: displaySpace,
            freedBytes: parsedBytes,
            isDryRun: isDryRun,
            durationSeconds: durationSeconds,
            isSuccess: isSuccess
        )
        
        addRecord(record)
    }
    
    private func parseSizeToBytes(_ str: String) -> Int64 {
        let clean = str.trimmingCharacters(in: .whitespacesAndNewlines).uppercased()
        let scanner = Scanner(string: clean)
        if let value = scanner.scanDouble() {
            if clean.contains("GB") {
                return Int64(value * 1_000_000_000)
            } else if clean.contains("MB") {
                return Int64(value * 1_000_000)
            } else if clean.contains("KB") {
                return Int64(value * 1_000)
            } else if clean.contains("TB") {
                return Int64(value * 1_000_000_000_000)
            } else {
                return Int64(value)
            }
        }
        return 0
    }
    
    private func formatBytes(_ bytes: Int64) -> String {
        let gb = Double(bytes) / 1_000_000_000.0
        if gb >= 1.0 {
            return String(format: "%.2f GB", gb)
        }
        let mb = Double(bytes) / 1_000_000.0
        return String(format: "%.1f MB", mb)
    }
}
