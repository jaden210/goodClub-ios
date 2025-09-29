//
//  AppIntent.swift
//  goodClubWidget
//
//  Created by Jaden Martin on 9/26/25.
//

import WidgetKit
import AppIntents

struct ConfigurationAppIntent: WidgetConfigurationIntent {
    static var title: LocalizedStringResource { "GoodClub Widget Configuration" }
    static var description: IntentDescription { "Configure your GoodClub habit tracking widget." }
}
