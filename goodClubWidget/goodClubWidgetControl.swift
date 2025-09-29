//
//  goodClubWidgetControl.swift
//  goodClubWidget
//
//  Created by Jaden Martin on 9/26/25.
//

import AppIntents
import SwiftUI
import WidgetKit

struct goodClubWidgetControl: ControlWidget {
    static let kind: String = "goodClub.widget.control"

    var body: some ControlWidgetConfiguration {
        StaticControlConfiguration(kind: Self.kind) {
            ControlWidgetButton(action: OpenAppIntent()) {
                Label("Open GoodClub", systemImage: "heart.fill")
            }
        }
        .displayName("GoodClub")
        .description("Quick access to GoodClub app.")
    }
}

struct OpenAppIntent: AppIntent {
    static var title: LocalizedStringResource = "Open GoodClub"
    static var description = IntentDescription("Opens the GoodClub app")
    
    func perform() async throws -> some IntentResult {
        // This will open the main app
        return .result()
    }
}
