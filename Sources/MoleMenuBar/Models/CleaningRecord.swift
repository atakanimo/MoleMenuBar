import Foundation

public struct CleaningRecord: Identifiable, Codable, Equatable {
    public let id: UUID
    public let date: Date
    public let commandTitle: String
    public let filesCount: Int
    public let freedSpaceString: String
    public let freedBytes: Int64
    public let isDryRun: Bool
    public let durationSeconds: Int
    public let isSuccess: Bool
    
    public init(
        id: UUID = UUID(),
        date: Date = Date(),
        commandTitle: String,
        filesCount: Int,
        freedSpaceString: String,
        freedBytes: Int64,
        isDryRun: Bool,
        durationSeconds: Int,
        isSuccess: Bool = true
    ) {
        self.id = id
        self.date = date
        self.commandTitle = commandTitle
        self.filesCount = filesCount
        self.freedSpaceString = freedSpaceString
        self.freedBytes = freedBytes
        self.isDryRun = isDryRun
        self.durationSeconds = durationSeconds
        self.isSuccess = isSuccess
    }
    
    public var formattedDate: String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "tr_TR")
        formatter.dateFormat = "d MMMM, HH:mm"
        return formatter.string(from: date)
    }
}
