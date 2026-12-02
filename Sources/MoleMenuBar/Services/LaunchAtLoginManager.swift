import Foundation
import Combine

public class LaunchAtLoginManager: ObservableObject {
    public static let shared = LaunchAtLoginManager()
    
    @Published public var isLaunchAtLoginEnabled: Bool = false
    @Published public var isUpdating: Bool = false
    
    private let agentLabel = "com.mole.menubar"
    private let appName = "MoleMenuBar"
    
    private var launchAgentURL: URL {
        let libraryDir = FileManager.default.urls(for: .libraryDirectory, in: .userDomainMask).first!
        let agentsDir = libraryDir.appendingPathComponent("LaunchAgents")
        return agentsDir.appendingPathComponent("\(agentLabel).plist")
    }
    
    private var targetAppPath: String {
        let applicationsPath = "/Applications/MoleMenuBar.app"
        if FileManager.default.fileExists(atPath: applicationsPath) {
            return applicationsPath
        }
        
        let bundlePath = Bundle.main.bundlePath
        if bundlePath.hasSuffix(".app") {
            return bundlePath
        }
        
        return applicationsPath
    }
    
    public init() {
        checkStatus()
    }
    
    public func checkStatus() {
        DispatchQueue.global(qos: .userInitiated).async { [weak self] in
            guard let self = self else { return }
            
            // 1. LaunchAgent plist kontrolü
            let plistExists = FileManager.default.fileExists(atPath: self.launchAgentURL.path)
            
            // 2. System Events login item kontrolü
            var appleScriptEnabled = false
            let script = """
            tell application "System Events"
                set itemNames to name of every login item
                return itemNames contains "\(self.appName)"
            end tell
            """
            
            var error: NSDictionary?
            if let appleScript = NSAppleScript(source: script) {
                let result = appleScript.executeAndReturnError(&error)
                appleScriptEnabled = result.booleanValue
            }
            
            let isEnabled = plistExists || appleScriptEnabled
            
            DispatchQueue.main.async {
                self.isLaunchAtLoginEnabled = isEnabled
            }
        }
    }
    
    public func setLaunchAtLogin(enabled: Bool) {
        isUpdating = true
        
        DispatchQueue.global(qos: .userInitiated).async { [weak self] in
            guard let self = self else { return }
            
            if enabled {
                self.enableLaunchAtLogin()
            } else {
                self.disableLaunchAtLogin()
            }
            
            DispatchQueue.main.async {
                self.isUpdating = false
                self.checkStatus()
            }
        }
    }
    
    private func enableLaunchAtLogin() {
        let targetPath = self.targetAppPath
        
        // 1. ~/Library/LaunchAgents klasörünü oluştur
        let agentsFolder = self.launchAgentURL.deletingLastPathComponent()
        try? FileManager.default.createDirectory(at: agentsFolder, withIntermediateDirectories: true)
        
        // 2. LaunchAgent plist oluştur (macOS açılışında /usr/bin/open -a ile GUI oturumunda başlatır)
        let plistContent = """
        <?xml version="1.0" encoding="UTF-8"?>
        <!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
        <plist version="1.0">
        <dict>
            <key>Label</key>
            <string>\(self.agentLabel)</string>
            <key>ProgramArguments</key>
            <array>
                <string>/usr/bin/open</string>
                <string>-a</string>
                <string>\(targetPath)</string>
            </array>
            <key>RunAtLoad</key>
            <true/>
            <key>ProcessType</key>
            <string>Interactive</string>
        </dict>
        </plist>
        """
        
        try? plistContent.write(to: self.launchAgentURL, atomically: true, encoding: .utf8)
        
        // 3. launchctl ile servisi yükle
        let loadProcess = Process()
        loadProcess.executableURL = URL(fileURLWithPath: "/bin/launchctl")
        loadProcess.arguments = ["load", self.launchAgentURL.path]
        try? loadProcess.run()
        loadProcess.waitUntilExit()
        
        // 4. AppleScript ile de sisteme ekle (ek güvence olarak)
        let script = """
        tell application "System Events"
            if not (exists (login item "\(self.appName)")) then
                make login item at end with properties {path:"\(targetPath)", hidden:false, name:"\(self.appName)"}
            end if
        end tell
        """
        var error: NSDictionary?
        if let appleScript = NSAppleScript(source: script) {
            _ = appleScript.executeAndReturnError(&error)
        }
    }
    
    private func disableLaunchAtLogin() {
        // 1. launchctl ile servisi kaldır
        let unloadProcess = Process()
        unloadProcess.executableURL = URL(fileURLWithPath: "/bin/launchctl")
        unloadProcess.arguments = ["unload", self.launchAgentURL.path]
        try? unloadProcess.run()
        unloadProcess.waitUntilExit()
        
        // 2. LaunchAgent dosyasını sil
        if FileManager.default.fileExists(atPath: self.launchAgentURL.path) {
            try? FileManager.default.removeItem(at: self.launchAgentURL)
        }
        
        // 2. AppleScript login item kaydını sil
        let script = """
        tell application "System Events"
            if exists (login item "\(self.appName)") then
                delete login item "\(self.appName)"
            end if
        end tell
        """
        var error: NSDictionary?
        if let appleScript = NSAppleScript(source: script) {
            _ = appleScript.executeAndReturnError(&error)
        }
    }
}
