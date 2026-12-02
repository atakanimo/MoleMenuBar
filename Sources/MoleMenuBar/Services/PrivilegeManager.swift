import Foundation
import Combine

public class PrivilegeManager: ObservableObject {
    public static let shared = PrivilegeManager()
    
    @Published public var hasPasswordlessSudo: Bool = false
    @Published public var isConfiguring: Bool = false
    @Published public var lastErrorMessage: String? = nil
    
    public init() {
        checkSudoPrivilege()
    }
    
    public func checkSudoPrivilege() {
        DispatchQueue.global(qos: .userInitiated).async {
            let task = Process()
            task.launchPath = "/usr/bin/sudo"
            task.arguments = ["-n", "true"]
            
            let pipe = Pipe()
            task.standardOutput = pipe
            task.standardError = pipe
            
            do {
                try task.run()
                task.waitUntilExit()
                let success = (task.terminationStatus == 0)
                DispatchQueue.main.async {
                    self.hasPasswordlessSudo = success
                }
            } catch {
                DispatchQueue.main.async {
                    self.hasPasswordlessSudo = false
                }
            }
        }
    }
    
    public func requestOneTimeSudoSetup(completion: @escaping (Bool) -> Void) {
        isConfiguring = true
        lastErrorMessage = nil
        
        let currentUser = NSUserName()
        let sudoersRule = "\(currentUser) ALL=(ALL) NOPASSWD: ALL"
        let script = """
        do shell script "echo '\(sudoersRule)' > /etc/sudoers.d/mole && chmod 0440 /etc/sudoers.d/mole" with administrator privileges
        """
        
        DispatchQueue.global(qos: .userInitiated).async {
            var errorInfo: NSDictionary?
            if let appleScript = NSAppleScript(source: script) {
                _ = appleScript.executeAndReturnError(&errorInfo)
            }
            
            DispatchQueue.main.async {
                self.isConfiguring = false
                if let error = errorInfo {
                    let msg = error[NSAppleScript.errorMessage] as? String ?? "Yetkilendirme iptal edildi."
                    self.lastErrorMessage = msg
                    self.checkSudoPrivilege()
                    completion(false)
                } else {
                    self.checkSudoPrivilege()
                    completion(true)
                }
            }
        }
    }
}
