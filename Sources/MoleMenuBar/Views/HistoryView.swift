import SwiftUI

public struct HistoryView: View {
    @ObservedObject var historyManager = HistoryManager.shared
    @State private var showingClearAlert = false
    
    public init() {}
    
    public var body: some View {
        VStack(spacing: 10) {
            // Stats Header
            if !historyManager.records.isEmpty {
                HStack(alignment: .center, spacing: 12) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Toplam Kazanılan Alan")
                            .font(.system(size: 10, weight: .medium))
                            .foregroundColor(.secondary)
                        
                        Text(historyManager.totalFreedString)
                            .font(.system(size: 18, weight: .bold, design: .rounded))
                            .foregroundColor(.green)
                    }
                    
                    Spacer()
                    
                    VStack(alignment: .trailing, spacing: 2) {
                        Text("\(historyManager.totalFilesCleaned) dosya silindi")
                            .font(.system(size: 11, weight: .semibold))
                            .foregroundColor(.primary)
                        
                        Text("\(historyManager.records.count) temizleme kaydı")
                            .font(.system(size: 10))
                            .foregroundColor(.secondary)
                    }
                    
                    Button(action: { showingClearAlert = true }) {
                        Image(systemName: "trash")
                            .font(.system(size: 11))
                            .foregroundColor(.secondary)
                            .padding(6)
                            .background(Color.secondary.opacity(0.12))
                            .clipShape(Circle())
                    }
                    .buttonStyle(.plain)
                    .help("Geçmişi Temizle")
                    .alert(isPresented: $showingClearAlert) {
                        Alert(
                            title: Text("Geçmişi Temizle"),
                            message: Text("Tüm temizlik geçmişi silinsin mi?"),
                            primaryButton: .destructive(Text("Sil")) {
                                historyManager.clearHistory()
                            },
                            secondaryButton: .cancel(Text("Vazgeç"))
                        )
                    }
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .background(
                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                        .fill(Color.secondary.opacity(0.08))
                )
            }
            
            // List of Records
            if historyManager.records.isEmpty {
                VStack(spacing: 8) {
                    Spacer()
                    Image(systemName: "clock.arrow.circlepath")
                        .font(.system(size: 32))
                        .foregroundColor(.secondary.opacity(0.6))
                    
                    Text("Henüz Temizlik Kaydı Yok")
                        .font(.system(size: 13, weight: .semibold))
                    
                    Text("Bir temizleme işlemi yaptığınızda silinen dosya sayısı, boyutu ve tarihi burada tutulacaktır.")
                        .font(.system(size: 11))
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 24)
                    Spacer()
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .padding(.vertical, 20)
            } else {
                ScrollView(.vertical, showsIndicators: true) {
                    LazyVStack(spacing: 8) {
                        ForEach(historyManager.records) { record in
                            HistoryCard(record: record)
                        }
                    }
                    .padding(.vertical, 2)
                }
                .frame(maxHeight: 280)
            }
        }
    }
}

private struct HistoryCard: View {
    let record: CleaningRecord
    
    var body: some View {
        HStack(alignment: .center, spacing: 10) {
            // Icon
            ZStack {
                Circle()
                    .fill(iconBackgroundColor)
                    .frame(width: 32, height: 32)
                
                Image(systemName: iconName)
                    .font(.system(size: 13, weight: .bold))
                    .foregroundColor(iconColor)
            }
            
            // Details
            VStack(alignment: .leading, spacing: 3) {
                HStack(spacing: 6) {
                    Text(record.commandTitle)
                        .font(.system(size: 12, weight: .semibold))
                        .lineLimit(1)
                    
                    if record.isDryRun {
                        Text("Önizleme")
                            .font(.system(size: 9, weight: .bold))
                            .foregroundColor(.orange)
                            .padding(.horizontal, 4)
                            .padding(.vertical, 1)
                            .background(Color.orange.opacity(0.15))
                            .cornerRadius(4)
                    }
                }
                
                HStack(spacing: 8) {
                    Text(record.formattedDate)
                        .font(.system(size: 10))
                        .foregroundColor(.secondary)
                    
                    Text("•")
                        .font(.system(size: 10))
                        .foregroundColor(.secondary)
                    
                    if record.filesCount > 0 {
                        Text("\(record.filesCount) dosya")
                            .font(.system(size: 10, weight: .medium))
                            .foregroundColor(.primary.opacity(0.8))
                    } else {
                        Text("Sistem temiz")
                            .font(.system(size: 10))
                            .foregroundColor(.secondary)
                    }
                    
                    if record.durationSeconds > 0 {
                        Text("(\(record.durationSeconds)s)")
                            .font(.system(size: 9))
                            .foregroundColor(.secondary)
                    }
                }
            }
            
            Spacer()
            
            // Space freed badge
            VStack(alignment: .trailing, spacing: 1) {
                Text(record.freedSpaceString.hasPrefix("0") ? record.freedSpaceString : "+\(record.freedSpaceString)")
                    .font(.system(size: 13, weight: .bold, design: .rounded))
                    .foregroundColor(record.isDryRun ? .orange : (record.freedBytes > 0 ? .green : .secondary))
                
                Text(record.isDryRun ? "tahmini" : "silindi")
                    .font(.system(size: 9))
                    .foregroundColor(.secondary)
            }
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 8)
        .background(
            RoundedRectangle(cornerRadius: 9, style: .continuous)
                .fill(Color(NSColor.controlBackgroundColor))
                .shadow(color: Color.black.opacity(0.04), radius: 2, x: 0, y: 1)
        )
    }
    
    private var iconName: String {
        if !record.isSuccess {
            return "xmark"
        } else if record.isDryRun {
            return "eye.fill"
        } else {
            return "sparkles"
        }
    }
    
    private var iconColor: Color {
        if !record.isSuccess {
            return .red
        } else if record.isDryRun {
            return .orange
        } else {
            return .green
        }
    }
    
    private var iconBackgroundColor: Color {
        iconColor.opacity(0.15)
    }
}
