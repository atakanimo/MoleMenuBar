import SwiftUI
import AppKit
import Combine

@main
class AppDelegate: NSObject, NSApplicationDelegate {
    private var statusItem: NSStatusItem!
    private var popover: NSPopover!
    private var cancellables = Set<AnyCancellable>()
    
    static func main() {
        let app = NSApplication.shared
        let delegate = AppDelegate()
        app.delegate = delegate
        app.setActivationPolicy(.accessory) // Menu bar only, no dock icon
        _ = NSApplicationMain(CommandLine.argc, CommandLine.unsafeArgv)
    }
    
    func applicationDidFinishLaunching(_ notification: Notification) {
        setupPopover()
        setupStatusItem()
        observeStateChanges()
    }
    
    private func setupPopover() {
        popover = NSPopover()
        popover.contentSize = NSSize(width: 440, height: 450)
        popover.behavior = .transient
        popover.animates = true
        popover.contentViewController = NSHostingController(rootView: MenuPopoverView())
    }
    
    private func setupStatusItem() {
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        
        if let button = statusItem.button {
            configureButtonIcon(button)
            updateButtonTitle(freeSpace: DiskSpaceManager.shared.freeSpaceString, isRunning: false)
            button.target = self
            button.action = #selector(togglePopover(_:))
            button.sendAction(on: [.leftMouseUp, .rightMouseUp])
        }
    }
    
    private func configureButtonIcon(_ button: NSStatusBarButton) {
        if let iconPath = Bundle.main.path(forResource: "MenuBarIcon", ofType: "png") ?? Bundle.main.path(forResource: "AppIcon", ofType: "png"),
           let icon = NSImage(contentsOfFile: iconPath) {
            icon.size = NSSize(width: 18, height: 18)
            button.image = icon
            button.imagePosition = .imageLeading
        }
    }
    
    private func updateButtonTitle(freeSpace: String, isRunning: Bool) {
        guard let button = statusItem?.button else { return }
        let hasCustomImage = (button.image != nil)
        let prefix = hasCustomImage ? " " : "🧹 "
        
        if isRunning {
            button.title = prefix + "⚡ Çalışıyor..."
        } else {
            button.title = prefix + freeSpace
        }
    }
    
    private func observeStateChanges() {
        // Update menu bar title when disk space changes or runner runs
        Publishers.CombineLatest(DiskSpaceManager.shared.$freeSpaceString, ProcessRunner.shared.$isRunning)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] freeSpace, isRunning in
                self?.updateButtonTitle(freeSpace: freeSpace, isRunning: isRunning)
            }
            .store(in: &cancellables)
    }
    
    @objc private func togglePopover(_ sender: AnyObject?) {
        guard let button = statusItem.button else { return }
        
        if popover.isShown {
            popover.performClose(sender)
        } else {
            // Re-anchor and show popover
            popover.show(relativeTo: button.bounds, of: button, preferredEdge: .minY)
            popover.contentViewController?.view.window?.makeKey()
            NSApp.activate(ignoringOtherApps: true)
        }
    }
}
