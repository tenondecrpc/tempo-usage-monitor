import SwiftUI
#if os(macOS)
import AppKit
#elseif canImport(UIKit)
import UIKit
#endif

// MARK: - AppearanceMode

enum AppearanceMode: String, CaseIterable, Codable {
    case dark
    case light
    case system

    var displayName: String {
        switch self {
        case .dark:   return "Dark"
        case .light:  return "Light"
        case .system: return "System"
        }
    }

    var colorScheme: ColorScheme? {
        switch self {
        case .dark:   return .dark
        case .light:  return .light
        case .system: return nil
        }
    }

    func resolved(for colorScheme: ColorScheme) -> AppearanceMode {
        switch self {
        case .dark:
            .dark
        case .light:
            .light
        case .system:
            colorScheme == .light ? .light : .dark
        }
    }

    #if os(macOS)
    var nsAppearance: NSAppearance? {
        switch self {
        case .dark:
            NSAppearance(named: .darkAqua)
        case .light:
            NSAppearance(named: .aqua)
        case .system:
            nil
        }
    }
    #endif
}

// MARK: - ClaudeCodeTheme

/// Unified design token system for Tempo: cool graphite neutrals with an
/// electric violet accent. Values are Tempo's own; do not source them from
/// another product's palette. `tools/generate_app_icons.swift` mirrors the
/// accent for the app icon.
///
/// On macOS/iOS, tokens resolve through platform-native dynamic color providers so they
/// automatically track the effective appearance of the hosting window or trait collection.
/// On watchOS, where dynamic providers are unavailable, they resolve through a process
/// global updated by the view tree via `setResolvedAppearanceMode`.
enum ClaudeCodeTheme {
    #if os(watchOS)
    private static var resolvedAppearanceMode: AppearanceMode = .dark

    static func setResolvedAppearanceMode(_ mode: AppearanceMode) {
        guard mode != .system else { return }
        resolvedAppearanceMode = mode
    }
    #else
    /// No-op on macOS/iOS: dynamic platform colors follow the view hierarchy's
    /// effective appearance, so no global mirror is required.
    static func setResolvedAppearanceMode(_ mode: AppearanceMode) {}
    #endif

    // MARK: Backgrounds

    static var background: Color {
        adaptive(dark: (0.0980, 0.0980, 0.1098), light: (0.9725, 0.9725, 0.9804))
    }
    static var surface: Color {
        adaptive(dark: (0.1333, 0.1333, 0.1490), light: (0.9412, 0.9412, 0.9569))
    }
    static var card: Color {
        adaptive(dark: (0.1725, 0.1725, 0.1961), light: (0.9098, 0.9098, 0.9333))
    }

    // MARK: Accent

    static var accent: Color {
        adaptive(dark: (0.5569, 0.3922, 0.9608), light: (0.4275, 0.2471, 0.8784))
    }
    static var accentLight: Color {
        adaptive(dark: (0.6627, 0.5451, 0.9804), light: (0.4863, 0.3020, 0.9294))
    }
    static var accentMuted: Color { accent.opacity(0.15) }

    // MARK: Text

    static var textPrimary: Color {
        adaptive(dark: (0.9333, 0.9333, 0.9529), light: (0.0980, 0.0980, 0.1176))
    }
    static var textSecondary: Color {
        adaptive(dark: (0.6275, 0.6275, 0.6706), light: (0.3804, 0.3804, 0.4235))
    }
    static var textTertiary: Color {
        adaptive(dark: (0.5020, 0.5020, 0.5451), light: (0.4627, 0.4627, 0.5098))
    }

    // MARK: Borders / Tracks

    static var border: Color {
        adaptive(dark: (0.2431, 0.2431, 0.2745), light: (0.8353, 0.8353, 0.8667))
    }
    static var progressTrack: Color { border }

    // MARK: Status

    static var success: Color {
        adaptive(dark: (0.2980, 0.7608, 0.5529), light: (0.1059, 0.5216, 0.3451))
    }
    static var warning: Color {
        adaptive(dark: (0.9765, 0.7333, 0.2314), light: (0.5804, 0.4000, 0.0000))
    }
    static var error: Color {
        adaptive(dark: (0.9373, 0.3255, 0.3882), light: (0.7686, 0.1647, 0.2431))
    }
    static var info: Color {
        adaptive(dark: (0.3020, 0.6000, 0.8784), light: (0.1176, 0.4353, 0.7686))
    }
    static var highlight: Color {
        adaptive(dark: (0.2510, 0.7686, 0.8157), light: (0.0392, 0.5216, 0.5804))
    }
    static var destructive: Color { error }

    // MARK: Ring Tracks

    static var ringTrack: Color {
        adaptiveRGBA(
            dark: (1.0, 1.0, 1.0, 0.15),
            light: (0.0, 0.0, 0.0, 0.10)
        )
    }
    static var ringTrackInner: Color {
        adaptiveRGBA(
            dark: (1.0, 1.0, 1.0, 0.10),
            light: (0.0, 0.0, 0.0, 0.08)
        )
    }

    // MARK: - Private Helpers

    fileprivate static func adaptive(
        dark d: (CGFloat, CGFloat, CGFloat),
        light l: (CGFloat, CGFloat, CGFloat)
    ) -> Color {
        #if os(macOS)
        return Color(dynamicNSColor(dark: d, light: l))
        #elseif canImport(UIKit) && !os(watchOS)
        return Color(dynamicUIColor(dark: d, light: l))
        #else
        let resolved = resolvedRGB(dark: d, light: l)
        return Color(red: resolved.0, green: resolved.1, blue: resolved.2)
        #endif
    }

    fileprivate static func adaptiveRGBA(
        dark d: (CGFloat, CGFloat, CGFloat, CGFloat),
        light l: (CGFloat, CGFloat, CGFloat, CGFloat)
    ) -> Color {
        #if os(macOS)
        return Color(dynamicNSColor(dark: d, light: l))
        #elseif canImport(UIKit) && !os(watchOS)
        return Color(dynamicUIColor(dark: d, light: l))
        #else
        let resolved = resolvedRGBA(dark: d, light: l)
        return Color(.sRGB, red: resolved.0, green: resolved.1, blue: resolved.2, opacity: resolved.3)
        #endif
    }

    #if os(macOS)
    fileprivate static func dynamicNSColor(
        dark d: (CGFloat, CGFloat, CGFloat),
        light l: (CGFloat, CGFloat, CGFloat)
    ) -> NSColor {
        NSColor(name: nil) { appearance in
            if appearance.bestMatch(from: [.aqua, .darkAqua]) == .darkAqua {
                return NSColor(red: d.0, green: d.1, blue: d.2, alpha: 1)
            }
            return NSColor(red: l.0, green: l.1, blue: l.2, alpha: 1)
        }
    }

    fileprivate static func dynamicNSColor(
        dark d: (CGFloat, CGFloat, CGFloat, CGFloat),
        light l: (CGFloat, CGFloat, CGFloat, CGFloat)
    ) -> NSColor {
        NSColor(name: nil) { appearance in
            if appearance.bestMatch(from: [.aqua, .darkAqua]) == .darkAqua {
                return NSColor(red: d.0, green: d.1, blue: d.2, alpha: d.3)
            }
            return NSColor(red: l.0, green: l.1, blue: l.2, alpha: l.3)
        }
    }
    #endif

    #if canImport(UIKit) && !os(watchOS)
    fileprivate static func dynamicUIColor(
        dark d: (CGFloat, CGFloat, CGFloat),
        light l: (CGFloat, CGFloat, CGFloat)
    ) -> UIColor {
        UIColor { traits in
            if traits.userInterfaceStyle == .dark {
                return UIColor(red: d.0, green: d.1, blue: d.2, alpha: 1)
            }
            return UIColor(red: l.0, green: l.1, blue: l.2, alpha: 1)
        }
    }

    fileprivate static func dynamicUIColor(
        dark d: (CGFloat, CGFloat, CGFloat, CGFloat),
        light l: (CGFloat, CGFloat, CGFloat, CGFloat)
    ) -> UIColor {
        UIColor { traits in
            if traits.userInterfaceStyle == .dark {
                return UIColor(red: d.0, green: d.1, blue: d.2, alpha: d.3)
            }
            return UIColor(red: l.0, green: l.1, blue: l.2, alpha: l.3)
        }
    }
    #endif

    #if os(watchOS)
    private static func resolvedRGB(
        dark d: (CGFloat, CGFloat, CGFloat),
        light l: (CGFloat, CGFloat, CGFloat)
    ) -> (CGFloat, CGFloat, CGFloat) {
        resolvedAppearanceMode == .light ? l : d
    }

    private static func resolvedRGBA(
        dark d: (CGFloat, CGFloat, CGFloat, CGFloat),
        light l: (CGFloat, CGFloat, CGFloat, CGFloat)
    ) -> (CGFloat, CGFloat, CGFloat, CGFloat) {
        resolvedAppearanceMode == .light ? l : d
    }
    #endif
}

extension ClaudeCodeTheme {
    enum ServiceStatus {
        static var operational: Color { ClaudeCodeTheme.success }
        static var degraded: Color { ClaudeCodeTheme.warning }
        static var majorOutage: Color { ClaudeCodeTheme.error }
        static var stale: Color { ClaudeCodeTheme.warning }
        static var unavailable: Color { ClaudeCodeTheme.textSecondary }
    }

    enum Usage {
        // Common utilization palette across macOS, iOS, watchOS, widgets,
        // and the menu bar:
        // 0..<60%  = violet (brand accent)
        // 60..<80% = orange
        // 80...100% = red
        static var normal: Color {
            ClaudeCodeTheme.adaptive(
                dark: (0.5569, 0.3922, 0.9608),
                light: (0.4275, 0.2471, 0.8784)
            )
        }
        static var warning: Color {
            ClaudeCodeTheme.adaptive(
                dark: (0.9843, 0.5529, 0.2353),
                light: (0.7569, 0.3255, 0.0471)
            )
        }
        static var critical: Color {
            ClaudeCodeTheme.adaptive(
                dark: (0.9373, 0.3255, 0.3882),
                light: (0.7686, 0.1647, 0.2431)
            )
        }
        static var session: Color { normal }
        static var sessionEmphasis: Color { normal }
        static var weekly: Color { normal }

        #if os(macOS)
        static var menuBarNormal: NSColor {
            ClaudeCodeTheme.dynamicNSColor(
                dark: (0.5569, 0.3922, 0.9608),
                light: (0.4275, 0.2471, 0.8784)
            )
        }
        static var menuBarWarning: NSColor {
            ClaudeCodeTheme.dynamicNSColor(
                dark: (0.9843, 0.5529, 0.2353),
                light: (0.7569, 0.3255, 0.0471)
            )
        }
        static var menuBarCritical: NSColor {
            ClaudeCodeTheme.dynamicNSColor(
                dark: (0.9373, 0.3255, 0.3882),
                light: (0.7686, 0.1647, 0.2431)
            )
        }
        #endif
    }
}
