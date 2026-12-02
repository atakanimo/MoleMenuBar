import Foundation

public struct MoleAction: Identifiable, Hashable {
    public let id: String
    public let title: String
    public let description: String
    public let icon: String
    public let subcommand: String
    public let supportsDryRun: Bool
    /// Etkileşimsiz çalıştırmada mole'un `--yes` ile onay beklediği eylemler.
    public let confirmsUnattended: Bool
    
    public init(id: String, title: String, description: String, icon: String, subcommand: String, supportsDryRun: Bool = false, confirmsUnattended: Bool = false) {
        self.id = id
        self.title = title
        self.description = description
        self.icon = icon
        self.subcommand = subcommand
        self.supportsDryRun = supportsDryRun
        self.confirmsUnattended = confirmsUnattended
    }
}

public enum MolePresets {
    public static let actions: [MoleAction] = [
        MoleAction(
            id: "clean",
            title: "Sistemi Temizle",
            description: "Önbellek, log ve gereksiz dosyaları siler",
            icon: "sparkles",
            subcommand: "clean",
            supportsDryRun: true
        ),
        MoleAction(
            id: "optimize",
            title: "Optimize Et",
            description: "macOS servislerini ve DNS'i yeniler",
            icon: "bolt.fill",
            subcommand: "optimize",
            supportsDryRun: true
        ),
        MoleAction(
            id: "purge",
            title: "Proje Artıkları",
            description: "Xcode, npm, docker vb. eski buildleri temizler",
            icon: "shippingbox.fill",
            subcommand: "purge",
            supportsDryRun: true,
            confirmsUnattended: true
        ),
        MoleAction(
            id: "status",
            title: "Sistem Sağlığı",
            description: "CPU, bellek ve disk durumunu raporlar",
            icon: "chart.bar.fill",
            subcommand: "status",
            supportsDryRun: false
        ),
        MoleAction(
            id: "installer",
            title: "Yükleyiciler",
            description: "İndirilen artık dmg/pkg dosyalarını bulur",
            icon: "archivebox.fill",
            subcommand: "installer",
            supportsDryRun: true
        ),
        MoleAction(
            id: "update",
            title: "Mole Güncelle",
            description: "Mole CLI aracını son sürüme günceller",
            icon: "arrow.triangle.2.circlepath",
            subcommand: "update",
            supportsDryRun: false
        )
    ]
}
