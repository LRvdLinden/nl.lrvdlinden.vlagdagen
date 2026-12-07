import Foundation

/// Taal van de app: volgt de taal van het toestel (nl, fr of en als terugval).
enum Lang {
    /// "nl", "fr" of "en", zoals iOS die voor deze app kiest uit de ondersteunde talen.
    static var code: String {
        String((Bundle.main.preferredLocalizations.first ?? "en").prefix(2))
    }

    /// Locale voor datums: Belgische variant van de app-taal.
    static var locale: Locale {
        switch code {
        case "nl": return Locale(identifier: "nl_BE")
        case "fr": return Locale(identifier: "fr_BE")
        default: return Locale(identifier: "en_BE")
        }
    }
}

/// Vertaalde tekst uit Localizable.xcstrings.
func L(_ key: String) -> String {
    NSLocalizedString(key, bundle: .main, comment: "")
}

/// Vertaalde tekst met opmaakargumenten (%@, %lld).
func L(_ key: String, _ args: CVarArg...) -> String {
    String(format: NSLocalizedString(key, bundle: .main, comment: ""), locale: Lang.locale, arguments: args)
}

extension String {
    var capitalizedFirst: String { prefix(1).uppercased() + dropFirst() }
}
