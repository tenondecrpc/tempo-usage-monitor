import Foundation

/// Product naming shared by every target. User-facing brand strings live
/// here so a rename touches one file.
enum TempoBranding {
    /// Full product name, matching the App Store listing.
    static let appName = "Tempo Usage Monitor"

    /// States that Tempo is independent of the service whose usage it reads.
    /// Shown next to sign-in and in settings on every platform.
    static let independenceNotice =
        "Tempo is an independent app. It is not affiliated with or endorsed by Anthropic."
}
