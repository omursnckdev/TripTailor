//
//  LocalizationService.swift
//  TripTailor
//
//  Created by Claude on 2025-11-10.
//

import Foundation
import SwiftUI

class LocalizationService: ObservableObject {
    static let shared = LocalizationService()

    @Published var currentLanguage: Language {
        didSet {
            UserDefaults.standard.set(currentLanguage.rawValue, forKey: "selectedLanguage")
        }
    }

    enum Language: String, CaseIterable, Identifiable {
        case english = "en"
        case spanish = "es"
        case french = "fr"
        case german = "de"
        case japanese = "ja"
        case chinese = "zh"
        case italian = "it"
        case portuguese = "pt"

        var id: String { rawValue }

        var displayName: String {
            switch self {
            case .english: return "English"
            case .spanish: return "Español"
            case .french: return "Français"
            case .german: return "Deutsch"
            case .japanese: return "日本語"
            case .chinese: return "中文"
            case .italian: return "Italiano"
            case .portuguese: return "Português"
            }
        }

        var flag: String {
            switch self {
            case .english: return "🇺🇸"
            case .spanish: return "🇪🇸"
            case .french: return "🇫🇷"
            case .german: return "🇩🇪"
            case .japanese: return "🇯🇵"
            case .chinese: return "🇨🇳"
            case .italian: return "🇮🇹"
            case .portuguese: return "🇵🇹"
            }
        }
    }

    private init() {
        if let savedLanguage = UserDefaults.standard.string(forKey: "selectedLanguage"),
           let language = Language(rawValue: savedLanguage) {
            self.currentLanguage = language
        } else {
            // Default to device language if available
            let deviceLanguage = Locale.current.language.languageCode?.identifier ?? "en"
            self.currentLanguage = Language(rawValue: deviceLanguage) ?? .english
        }
    }

    func localize(_ key: String) -> String {
        guard let path = Bundle.main.path(forResource: currentLanguage.rawValue, ofType: "lproj"),
              let bundle = Bundle(path: path) else {
            return NSLocalizedString(key, comment: "")
        }

        return NSLocalizedString(key, bundle: bundle, comment: "")
    }
}

// String extension for easy localization
extension String {
    var localized: String {
        return LocalizationService.shared.localize(self)
    }

    func localized(with arguments: CVarArg...) -> String {
        return String(format: localized, arguments: arguments)
    }
}

// View modifier for language-aware updates
struct LanguageAwareModifier: ViewModifier {
    @ObservedObject var localizationService = LocalizationService.shared

    func body(content: Content) -> some View {
        content
            .environment(\.locale, Locale(identifier: localizationService.currentLanguage.rawValue))
    }
}

extension View {
    func languageAware() -> some View {
        modifier(LanguageAwareModifier())
    }
}
