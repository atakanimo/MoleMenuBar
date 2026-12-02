import SwiftUI
import AppKit

public struct TerminalView: View {
    @ObservedObject var runner: ProcessRunner
    @State private var copiedFeedback: Bool = false
    
    public init(runner: ProcessRunner) {
        self.runner = runner
    }
    
    public var body: some View {
        VStack(spacing: 0) {
            // Terminal Header
            HStack(spacing: 8) {
                // Status Indicator
                Circle()
                    .fill(statusColor)
                    .frame(width: 8, height: 8)
                    .shadow(color: statusColor.opacity(0.6), radius: runner.isRunning ? 4 : 0)
                
                Text(statusText)
                    .font(.system(size: 11, weight: .semibold, design: .monospaced))
                    .foregroundColor(.secondary)
                    .lineLimit(1)
                
                if runner.isRunning {
                    Text(formatSeconds(runner.elapsedSeconds))
                        .font(.system(size: 10, weight: .medium, design: .monospaced))
                        .padding(.horizontal, 5)
                        .padding(.vertical, 1)
                        .background(Color.yellow.opacity(0.15))
                        .foregroundColor(.yellow)
                        .cornerRadius(4)
                }
                
                Spacer()
                
                // Action Buttons
                if runner.isRunning {
                    Button(action: {
                        runner.terminate()
                    }) {
                        HStack(spacing: 3) {
                            Image(systemName: "stop.fill")
                                .font(.system(size: 9))
                            Text("Durdur")
                                .font(.system(size: 10, weight: .semibold))
                        }
                        .foregroundColor(.red)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(Color.red.opacity(0.15))
                        .cornerRadius(4)
                    }
                    .buttonStyle(.plain)
                }
                
                Button(action: copyToClipboard) {
                    HStack(spacing: 3) {
                        Image(systemName: copiedFeedback ? "checkmark" : "doc.on.doc")
                            .font(.system(size: 9))
                        Text(copiedFeedback ? "Kopyalandı" : "Kopyala")
                            .font(.system(size: 10))
                    }
                    .foregroundColor(copiedFeedback ? .green : .secondary)
                    .padding(.horizontal, 6)
                    .padding(.vertical, 2)
                    .background(Color.primary.opacity(0.06))
                    .cornerRadius(4)
                }
                .buttonStyle(.plain)
                
                Button(action: {
                    runner.clearOutput()
                }) {
                    Image(systemName: "trash")
                        .font(.system(size: 9))
                        .foregroundColor(.secondary)
                        .padding(3)
                        .background(Color.primary.opacity(0.06))
                        .cornerRadius(4)
                }
                .buttonStyle(.plain)
                .help("Konsolu Temizle")
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 6)
            .background(Color(nsColor: .controlBackgroundColor).opacity(0.85))
            
            Divider()
            
            // Terminal Console Body
            ScrollViewReader { proxy in
                ScrollView(.vertical) {
                    LazyVStack(alignment: .leading, spacing: 2) {
                        if runner.outputLines.isEmpty {
                            Text("Hazır. Bir işlem seçip 'Çalıştır' butonuna basın.")
                                .font(.system(size: 11, design: .monospaced))
                                .foregroundColor(.secondary.opacity(0.6))
                                .padding(.top, 10)
                        } else {
                            ForEach(Array(runner.outputLines.enumerated()), id: \.offset) { index, line in
                                Text(line.isEmpty ? " " : line)
                                    .font(.system(size: 11, design: .monospaced))
                                    .foregroundColor(colorForLine(line))
                                    .textSelection(.enabled)
                                    .id(index)
                            }
                        }
                    }
                    .padding(8)
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
                .background(Color(red: 0.08, green: 0.09, blue: 0.11))
                .onChange(of: runner.outputLines.count) { _ in
                    if let lastIndex = runner.outputLines.indices.last {
                        proxy.scrollTo(lastIndex, anchor: .bottom)
                    }
                }
            }
        }
        .frame(height: 190)
        .cornerRadius(8)
        .overlay(
            RoundedRectangle(cornerRadius: 8)
                .stroke(Color.primary.opacity(0.12), lineWidth: 1)
        )
    }
    
    private var statusColor: Color {
        switch runner.status {
        case .idle:
            return .gray
        case .running:
            return .yellow
        case .success:
            return .green
        case .failure:
            return .red
        case .cancelled:
            return .orange
        }
    }
    
    private var statusText: String {
        switch runner.status {
        case .idle:
            return "Boşta"
        case .running:
            return "Çalışıyor..."
        case .success:
            return "Tamamlandı"
        case .failure:
            return "Hata"
        case .cancelled:
            return "İptal Edildi"
        }
    }
    
    private func colorForLine(_ line: String) -> Color {
        let trimmed = line.trimmingCharacters(in: .whitespaces)
        if trimmed.starts(with: "✅") || trimmed.starts(with: "✓") {
            return Color(red: 0.35, green: 0.85, blue: 0.45)
        } else if trimmed.starts(with: "❌") || trimmed.contains("Hata:") || trimmed.contains("Error:") {
            return Color(red: 0.95, green: 0.35, blue: 0.35)
        } else if trimmed.starts(with: "🚀") || trimmed.starts(with: "➤") {
            return Color(red: 0.35, green: 0.75, blue: 1.0)
        } else if trimmed.starts(with: "⚠️") || trimmed.starts(with: "◎") {
            return Color(red: 0.95, green: 0.75, blue: 0.25)
        } else if trimmed.starts(with: "↳") || trimmed.starts(with: "─") {
            return Color.gray.opacity(0.7)
        } else {
            return Color(red: 0.88, green: 0.90, blue: 0.92)
        }
    }
    
    private func formatSeconds(_ seconds: Int) -> String {
        let m = seconds / 60
        let s = seconds % 60
        return String(format: "%02d:%02d", m, s)
    }
    
    private func copyToClipboard() {
        let fullText = runner.outputLines.joined(separator: "\n")
        NSPasteboard.general.clearContents()
        NSPasteboard.general.setString(fullText, forType: .string)
        
        withAnimation {
            copiedFeedback = true
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
            withAnimation {
                copiedFeedback = false
            }
        }
    }
}
