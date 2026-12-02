import SwiftUI
import AppKit

public struct MenuPopoverView: View {
    @ObservedObject var runner = ProcessRunner.shared
    @ObservedObject var diskManager = DiskSpaceManager.shared
    @ObservedObject var privilegeManager = PrivilegeManager.shared
    @ObservedObject var launchManager = LaunchAtLoginManager.shared
    @ObservedObject var historyManager = HistoryManager.shared
    
    @State private var selectedTab: Int = 0
    @State private var customCommandText: String = ""
    @State private var isAuthorizing: Bool = false
    
    public init() {}
    
    public var body: some View {
        VStack(spacing: 12) {
            // Header Section
            HStack(alignment: .center, spacing: 10) {
                if let iconPath = Bundle.main.path(forResource: "AppIcon", ofType: "png"),
                   let nsImage = NSImage(contentsOfFile: iconPath) {
                    Image(nsImage: nsImage)
                        .resizable()
                        .aspectRatio(contentMode: .fit)
                        .frame(width: 38, height: 38)
                        .clipShape(RoundedRectangle(cornerRadius: 9, style: .continuous))
                        .overlay(
                            RoundedRectangle(cornerRadius: 9, style: .continuous)
                                .stroke(
                                    LinearGradient(
                                        colors: [Color.cyan.opacity(0.6), Color.purple.opacity(0.6)],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    ),
                                    lineWidth: 1
                                )
                        )
                        .shadow(color: Color.purple.opacity(0.35), radius: 4, x: 0, y: 2)
                } else {
                    ZStack {
                        RoundedRectangle(cornerRadius: 10, style: .continuous)
                            .fill(
                                LinearGradient(
                                    colors: [Color.blue.opacity(0.8), Color.purple.opacity(0.8)],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .frame(width: 38, height: 38)
                        
                        Image(systemName: "sparkles")
                            .font(.system(size: 18, weight: .bold))
                            .foregroundColor(.white)
                    }
                }
                
                VStack(alignment: .leading, spacing: 1) {
                    HStack(spacing: 6) {
                        Text("AtaMo")
                            .font(.system(size: 16, weight: .bold))
                        Text("Mole Menu Bar")
                            .font(.system(size: 11, weight: .medium))
                            .foregroundColor(.secondary)
                    }
                    
                    HStack(spacing: 6) {
                        Text("Boş Alan: \(diskManager.freeSpaceString)")
                            .font(.system(size: 11, weight: .semibold, design: .monospaced))
                            .foregroundColor(.primary.opacity(0.85))
                        
                        Button(action: { diskManager.refresh() }) {
                            Image(systemName: "arrow.clockwise")
                                .font(.system(size: 10))
                                .foregroundColor(.secondary)
                        }
                        .buttonStyle(.plain)
                        .help("Disk Alanını Yenile")
                    }
                }
                
                Spacer()
                
                // Privilege Badge
                if privilegeManager.hasPasswordlessSudo {
                    HStack(spacing: 3) {
                        Image(systemName: "checkmark.shield.fill")
                            .font(.system(size: 10))
                        Text("Root Aktif")
                            .font(.system(size: 10, weight: .medium))
                    }
                    .foregroundColor(.green)
                    .padding(.horizontal, 6)
                    .padding(.vertical, 3)
                    .background(Color.green.opacity(0.12))
                    .cornerRadius(6)
                    .help("Sudo yetkisi aktif. Şifre sormadan tam sistem temizliği yapar.")
                } else {
                    Button(action: setupSudo) {
                        HStack(spacing: 3) {
                            if isAuthorizing {
                                ProgressView()
                                    .scaleEffect(0.6)
                                    .frame(width: 10, height: 10)
                            } else {
                                Image(systemName: "lock.shield")
                                    .font(.system(size: 10))
                            }
                            Text("Root Yetkisi Ver")
                                .font(.system(size: 10, weight: .semibold))
                        }
                        .foregroundColor(.orange)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 3)
                        .background(Color.orange.opacity(0.15))
                        .cornerRadius(6)
                    }
                    .buttonStyle(.plain)
                    .help("Bir kere şifre girin, sonrasında asla şifre sormadan derin sistem temizliği yapsın.")
                }
            }
            .padding(.horizontal, 4)
            
            // Tab Selector
            Picker("", selection: $selectedTab) {
                Text("⚡ Temizleme Araçları").tag(0)
                Text("📜 Geçmiş (\(historyManager.records.count))").tag(1)
            }
            .pickerStyle(.segmented)
            .padding(.horizontal, 4)
            
            if selectedTab == 0 {
                // Settings & Options Toggles
                VStack(alignment: .leading, spacing: 6) {
                    HStack {
                        Toggle(isOn: $runner.dryRunEnabled) {
                            HStack(spacing: 4) {
                                Text("Önizleme Modu (Dry Run)")
                                    .font(.system(size: 11, weight: .medium))
                                Text("— silmeden simüle eder")
                                    .font(.system(size: 10))
                                    .foregroundColor(.secondary)
                            }
                        }
                        .toggleStyle(.checkbox)
                        
                        Spacer()
                    }
                    
                    HStack {
                        Toggle(isOn: Binding(
                            get: { launchManager.isLaunchAtLoginEnabled },
                            set: { launchManager.setLaunchAtLogin(enabled: $0) }
                        )) {
                            HStack(spacing: 4) {
                                Text("Açılışta Otomatik Başlat")
                                    .font(.system(size: 11, weight: .medium))
                                Text("— Mac açıldığında menü çubuğuna gelir")
                                    .font(.system(size: 10))
                                    .foregroundColor(.secondary)
                            }
                        }
                        .toggleStyle(.checkbox)
                        .disabled(launchManager.isUpdating)
                        
                        Spacer()
                        
                        if launchManager.isUpdating {
                            ProgressView()
                                .scaleEffect(0.5)
                                .frame(width: 10, height: 10)
                        }
                    }
                }
                .padding(.horizontal, 4)
                .padding(.vertical, 2)
                
                // Action Grid
                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible()), GridItem(.flexible())], spacing: 8) {
                    ForEach(MolePresets.actions) { action in
                        ActionButton(
                            action: action,
                            isRunning: runner.isRunning,
                            onTrigger: {
                                runner.run(action: action)
                            }
                        )
                    }
                }
                
                // Embedded Mini-Terminal Console
                TerminalView(runner: runner)
                
                // Custom Command Input Bar
                HStack(spacing: 6) {
                    HStack(spacing: 4) {
                        Text("mo")
                            .font(.system(size: 11, weight: .bold, design: .monospaced))
                            .foregroundColor(.secondary)
                        
                        TextField("clean --whitelist, status, analyze...", text: $customCommandText)
                            .textFieldStyle(.plain)
                            .font(.system(size: 11, design: .monospaced))
                            .onSubmit {
                                runCustom()
                            }
                    }
                    .padding(.horizontal, 8)
                    .padding(.vertical, 5)
                    .background(Color(nsColor: .controlBackgroundColor))
                    .cornerRadius(6)
                    .overlay(
                        RoundedRectangle(cornerRadius: 6)
                            .stroke(Color.primary.opacity(0.1), lineWidth: 1)
                    )
                    
                    Button(action: runCustom) {
                        Text("Çalıştır")
                            .font(.system(size: 11, weight: .medium))
                            .padding(.horizontal, 10)
                            .padding(.vertical, 5)
                            .background(Color.accentColor.opacity(0.15))
                            .foregroundColor(.accentColor)
                            .cornerRadius(6)
                    }
                    .buttonStyle(.plain)
                    .disabled(customCommandText.trimmingCharacters(in: .whitespaces).isEmpty || runner.isRunning)
                }
            } else {
                // History View Tab
                HistoryView()
                    .padding(.horizontal, 4)
            }
            
            // Footer Section
            HStack {
                Link(destination: URL(string: "https://github.com/tw93/Mole")!) {
                    HStack(spacing: 3) {
                        Image(systemName: "link")
                            .font(.system(size: 9))
                        Text("Mole GitHub")
                            .font(.system(size: 10))
                    }
                    .foregroundColor(.secondary)
                }
                .buttonStyle(.plain)
                
                Spacer()
                
                Button(action: {
                    NSApplication.shared.terminate(nil)
                }) {
                    Text("Çıkış")
                        .font(.system(size: 10, weight: .medium))
                        .foregroundColor(.secondary)
                }
                .buttonStyle(.plain)
            }
            .padding(.horizontal, 4)
            .padding(.top, 2)
        }
        .padding(14)
        .frame(width: 440)
        .background(Color(nsColor: .windowBackgroundColor))
    }
    
    private func setupSudo() {
        isAuthorizing = true
        privilegeManager.requestOneTimeSudoSetup { _ in
            isAuthorizing = false
        }
    }
    
    private func runCustom() {
        let text = customCommandText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty, !runner.isRunning else { return }
        runner.runCustomCommand(rawArguments: text)
        customCommandText = ""
    }
}

// Action Button Card
struct ActionButton: View {
    let action: MoleAction
    let isRunning: Bool
    let onTrigger: () -> Void
    
    @State private var isHovered: Bool = false
    
    var body: some View {
        Button(action: onTrigger) {
            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Image(systemName: action.icon)
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundColor(iconColor)
                    
                    Spacer()
                    
                    Text("mo \(action.subcommand)")
                        .font(.system(size: 9, design: .monospaced))
                        .foregroundColor(.secondary.opacity(0.7))
                }
                
                Text(action.title)
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundColor(.primary)
                    .lineLimit(1)
                
                Text(action.description)
                    .font(.system(size: 9.5))
                    .foregroundColor(.secondary)
                    .lineLimit(2)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(8)
            .frame(height: 72, alignment: .topLeading)
            .background(
                RoundedRectangle(cornerRadius: 8, style: .continuous)
                    .fill(isHovered ? Color.primary.opacity(0.08) : Color(nsColor: .controlBackgroundColor))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 8, style: .continuous)
                    .stroke(isHovered ? Color.accentColor.opacity(0.4) : Color.primary.opacity(0.08), lineWidth: 1)
            )
        }
        .buttonStyle(.plain)
        .disabled(isRunning)
        .onHover { hovering in
            isHovered = hovering
        }
    }
    
    private var iconColor: Color {
        switch action.id {
        case "clean":
            return .blue
        case "optimize":
            return .orange
        case "purge":
            return .purple
        case "status":
            return .green
        case "installer":
            return .indigo
        case "update":
            return .teal
        default:
            return .accentColor
        }
    }
}
