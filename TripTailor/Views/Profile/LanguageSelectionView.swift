//
//  LanguageSelectionView.swift
//  TripTailor
//
//  Created by Claude on 2025-11-10.
//

import SwiftUI

struct LanguageSelectionView: View {
    @Environment(\.dismiss) private var dismiss
    @ObservedObject private var localizationService = LocalizationService.shared
    @State private var selectedLanguage: LocalizationService.Language

    init() {
        _selectedLanguage = State(initialValue: LocalizationService.shared.currentLanguage)
    }

    var body: some View {
        NavigationView {
            List {
                ForEach(LocalizationService.Language.allCases) { language in
                    Button(action: {
                        selectedLanguage = language
                        localizationService.currentLanguage = language
                    }) {
                        HStack {
                            Text(language.flag)
                                .font(.title2)
                            Text(language.displayName)
                                .foregroundColor(.primary)
                            Spacer()
                            if selectedLanguage == language {
                                Image(systemName: "checkmark")
                                    .foregroundColor(.blue)
                            }
                        }
                    }
                }
            }
            .navigationTitle("select_language".localized)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("done".localized) {
                        dismiss()
                    }
                }
            }
        }
        .languageAware()
    }
}

#Preview {
    LanguageSelectionView()
}
