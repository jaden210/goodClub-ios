//
//  goodClubWidgetBundle.swift
//  goodClubWidget
//
//  Created by Jaden Martin on 9/26/25.
//

import WidgetKit
import SwiftUI

@main
struct goodClubWidgetBundle: WidgetBundle {
    init() {
        print("🚀 Widget bundle initializing at \(Date())")
    }
    
    var body: some Widget {
        print("🔧 Widget bundle body accessed")
        return goodClubWidget()
        // goodClubWidgetControl()
        // goodClubWidgetLiveActivity()
    }
}
