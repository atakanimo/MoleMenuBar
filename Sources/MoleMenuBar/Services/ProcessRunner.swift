import Foundation
import Combine

public enum ProcessStatus: Equatable {
    case idle
    case running(command: String)
    case success(command: String)
    case failure(command: String, code: Int32)
    case cancelled(command: String)
}

public class ProcessRunner: ObservableObject {
    public static let shared = ProcessRunner()
    
    @Published public var status: ProcessStatus = .idle
    @Published public var outputLines: [String] = []
    @Published public var isRunning: Bool = false
    @Published public var currentCommandName: String = ""
    @Published public var elapsedSeconds: Int = 0
    @Published public var dryRunEnabled: Bool = false
    
    private var activeProcess: Process?
    private var timerCancellable: AnyCancellable?
    private var partialLineBuffer: String = ""
    private let maxBufferLines = 2000
    
    private let ansiRegex = try? NSRegularExpression(
        pattern: #"(\x1b\[[0-9;]*[a-zA-Z]|\x1b\([a-zA-Z]|\x1b\][^\x07]*\x07|\r)"#,
        options: []
    )
    
    public init() {}
    
    public func locateMoleBinary() -> String? {
        let candidates = [
            "/opt/homebrew/bin/mo",
            "/usr/local/bin/mo",
            "\(NSHomeDirectory())/.local/bin/mo",
            "\(NSHomeDirectory())/.cargo/bin/mo"
        ]
        for path in candidates {
            if FileManager.default.isExecutableFile(atPath: path) {
                return path
            }
        }
        
        // Try `which mo` via shell
        let task = Process()
        let pipe = Pipe()
        task.launchPath = "/bin/zsh"
        task.arguments = ["-c", "which mo"]
        task.standardOutput = pipe
        task.launch()
        task.waitUntilExit()
        
        let data = pipe.fileHandleForReading.readDataToEndOfFile()
        if let out = String(data: data, encoding: .utf8)?.trimmingCharacters(in: .whitespacesAndNewlines),
           !out.isEmpty, FileManager.default.isExecutableFile(atPath: out) {
            return out
        }
        
        return nil
    }
    
    public func run(action: MoleAction, extraArguments: [String] = []) {
        var args = [action.subcommand]
        if dryRunEnabled && action.supportsDryRun {
            args.append("--dry-run")
        } else if action.confirmsUnattended {
            args.append("--yes")
        }
        args.append(contentsOf: extraArguments)
        execute(commandTitle: action.title, arguments: args)
    }
    
    public func runCustomCommand(rawArguments: String) {
        let splitArgs = rawArguments
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .components(separatedBy: .whitespaces)
            .filter { !$0.isEmpty }
        
        execute(commandTitle: "mo " + rawArguments, arguments: splitArgs)
    }
    
    public func execute(commandTitle: String, arguments: [String]) {
        guard !isRunning else { return }
        guard let moPath = locateMoleBinary() else {
            appendLine("❌ Hata: 'mo' komutu sistemde bulunamadı. Lütfen Homebrew ile kurun: brew install tw93/tap/mole")
            status = .failure(command: commandTitle, code: -1)
            return
        }
        
        clearOutput()
        
        let fullCmdDisplay = "mo \(arguments.joined(separator: " "))"
        currentCommandName = fullCmdDisplay
        isRunning = true
        status = .running(command: fullCmdDisplay)
        elapsedSeconds = 0
        
        appendLine("🚀 Başlatılıyor: \(fullCmdDisplay)")
        appendLine("───────────────────────────────────────────────")
        
        startTimer()
        let initialFree = DiskSpaceManager.shared.currentFreeBytes
        
        DispatchQueue.global(qos: .userInitiated).async { [weak self] in
            guard let self = self else { return }
            
            let process = Process()
            self.activeProcess = process
            
            // Mole must be executed directly as user; it requests sudo internally when needed
            process.executableURL = URL(fileURLWithPath: moPath)
            process.arguments = arguments
            process.standardInput = Pipe()
            
            // Setup environment
            var env = ProcessInfo.processInfo.environment
            env["PATH"] = "/opt/homebrew/bin:/usr/local/bin:/usr/bin:/bin:/usr/sbin:/sbin:\(env["PATH"] ?? "")"
            env["TERM"] = "xterm-256color"
            env["LANG"] = "en_US.UTF-8"
            process.environment = env
            
            let outputPipe = Pipe()
            process.standardOutput = outputPipe
            process.standardError = outputPipe
            
            let readHandle = outputPipe.fileHandleForReading
            readHandle.readabilityHandler = { [weak self] handle in
                let data = handle.availableData
                guard !data.isEmpty, let self = self else { return }
                if let str = String(data: data, encoding: .utf8) {
                    self.processIncomingOutput(str)
                }
            }
            
            do {
                try process.run()
                process.waitUntilExit()
                
                // Read remaining output
                readHandle.readabilityHandler = nil
                let remainingData = readHandle.readDataToEndOfFile()
                if let remainingStr = String(data: remainingData, encoding: .utf8), !remainingStr.isEmpty {
                    self.processIncomingOutput(remainingStr)
                }
                self.flushPartialBuffer()
                
                let exitCode = process.terminationStatus
                DispatchQueue.main.async {
                    self.stopTimer()
                    self.isRunning = false
                    self.activeProcess = nil
                    
                    self.appendLine("───────────────────────────────────────────────")
                    if exitCode == 0 {
                        self.appendLine("✅ İşlem başarıyla tamamlandı (Çıkış Kodu: 0) [\(self.elapsedSeconds)s]")
                        self.status = .success(command: fullCmdDisplay)
                    } else if exitCode == 15 || exitCode == 2 { // SIGTERM / SIGINT
                        self.appendLine("⏹ İşlem kullanıcı tarafından durduruldu.")
                        self.status = .cancelled(command: fullCmdDisplay)
                    } else {
                        self.appendLine("⚠️ İşlem kod \(exitCode) ile sonlandı.")
                        self.status = .failure(command: fullCmdDisplay, code: exitCode)
                    }
                    
                    // Refresh disk space after cleaning
                    DiskSpaceManager.shared.refresh()
                    let finalFree = DiskSpaceManager.shared.currentFreeBytes
                    
                    // Save to cleaning history
                    HistoryManager.shared.parseAndRecord(
                        commandTitle: commandTitle,
                        outputLines: self.outputLines,
                        initialFreeBytes: initialFree,
                        finalFreeBytes: finalFree,
                        isDryRun: self.dryRunEnabled,
                        durationSeconds: self.elapsedSeconds,
                        isSuccess: (exitCode == 0)
                    )
                }
            } catch {
                DispatchQueue.main.async {
                    self.stopTimer()
                    self.isRunning = false
                    self.activeProcess = nil
                    self.appendLine("❌ İşlem başlatılamadı: \(error.localizedDescription)")
                    self.status = .failure(command: fullCmdDisplay, code: -1)
                }
            }
        }
    }
    
    public func terminate() {
        guard isRunning, let process = activeProcess else { return }
        process.terminate()
        stopTimer()
        DispatchQueue.main.async {
            self.isRunning = false
            self.status = .cancelled(command: self.currentCommandName)
            self.appendLine("\n⏹ İşlem sonlandırıldı.")
        }
    }
    
    public func clearOutput() {
        DispatchQueue.main.async {
            self.outputLines.removeAll()
            self.partialLineBuffer = ""
        }
    }
    
    private func processIncomingOutput(_ chunk: String) {
        // Strip ANSI codes
        let cleaned = cleanAnsi(chunk)
        
        DispatchQueue.main.async {
            for char in cleaned {
                if char == "\n" {
                    if !self.partialLineBuffer.isEmpty {
                        self.outputLines.append(self.partialLineBuffer)
                        self.partialLineBuffer = ""
                    } else {
                        self.outputLines.append("")
                    }
                } else if char == "\r" {
                    // Carriage return: in terminal this resets cursor to beginning of line
                    // If buffer is not empty, we treat next characters as overwriting or we update last line
                    if !self.outputLines.isEmpty && self.partialLineBuffer.isEmpty {
                        // Keep as is
                    } else if !self.partialLineBuffer.isEmpty {
                        if self.outputLines.isEmpty {
                            self.outputLines.append(self.partialLineBuffer)
                        } else {
                            self.outputLines[self.outputLines.count - 1] = self.partialLineBuffer
                        }
                        self.partialLineBuffer = ""
                    }
                } else {
                    self.partialLineBuffer.append(char)
                }
            }
            
            // Trim lines if buffer exceeded
            if self.outputLines.count > self.maxBufferLines {
                self.outputLines.removeFirst(self.outputLines.count - self.maxBufferLines)
            }
        }
    }
    
    private func flushPartialBuffer() {
        DispatchQueue.main.async {
            if !self.partialLineBuffer.isEmpty {
                self.outputLines.append(self.partialLineBuffer)
                self.partialLineBuffer = ""
            }
        }
    }
    
    private func appendLine(_ line: String) {
        DispatchQueue.main.async {
            self.outputLines.append(line)
            if self.outputLines.count > self.maxBufferLines {
                self.outputLines.removeFirst()
            }
        }
    }
    
    private func cleanAnsi(_ text: String) -> String {
        guard let regex = ansiRegex else { return text }
        let range = NSRange(location: 0, length: text.utf16.count)
        return regex.stringByReplacingMatches(in: text, options: [], range: range, withTemplate: "")
    }
    
    private func startTimer() {
        timerCancellable?.cancel()
        timerCancellable = Timer.publish(every: 1.0, on: .main, in: .common)
            .autoconnect()
            .sink { [weak self] _ in
                self?.elapsedSeconds += 1
            }
    }
    
    private func stopTimer() {
        timerCancellable?.cancel()
        timerCancellable = nil
    }
}
