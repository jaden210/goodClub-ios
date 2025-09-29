//
//  goodClubWidgetLiveActivity.swift
//  goodClubWidget
//
//  Created by Jaden Martin on 9/26/25.
//

import ActivityKit
import WidgetKit
import SwiftUI

struct goodClubWidgetAttributes: ActivityAttributes {
    public struct ContentState: Codable, Hashable {
        // Dynamic stateful properties about your activity go here!
        var completedTasks: Int
        var totalTasks: Int
        var topCategory: String
    }

    // Fixed non-changing properties about your activity go here!
    var sessionName: String
}

struct goodClubWidgetLiveActivity: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: goodClubWidgetAttributes.self) { context in
            // Lock screen/banner UI goes here
            VStack(spacing: 8) {
                HStack {
                    Image(systemName: "heart.fill")
                        .foregroundColor(.pink)
                    Text("GoodClub Progress")
                        .font(.headline)
                    Spacer()
                }
                
                HStack {
                    Text("\(context.state.completedTasks)/\(context.state.totalTasks) tasks")
                        .font(.caption)
                    Spacer()
                    Text("Top: \(context.state.topCategory)")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                
                ProgressView(value: Double(context.state.completedTasks), total: Double(context.state.totalTasks))
                    .tint(.pink)
            }
            .padding()
            .activityBackgroundTint(Color.white)
            .activitySystemActionForegroundColor(Color.black)

        } dynamicIsland: { context in
            DynamicIsland {
                // Expanded UI goes here.  Compose the expanded UI through
                // various regions, like leading/trailing/center/bottom
                DynamicIslandExpandedRegion(.leading) {
                    Image(systemName: "heart.fill")
                        .foregroundColor(.pink)
                }
                DynamicIslandExpandedRegion(.trailing) {
                    Text("\(context.state.completedTasks)/\(context.state.totalTasks)")
                        .font(.caption.bold())
                }
                DynamicIslandExpandedRegion(.bottom) {
                    HStack {
                        Text("GoodClub Progress")
                        Spacer()
                        Text(context.state.topCategory)
                            .foregroundColor(.secondary)
                    }
                    .font(.caption)
                }
            } compactLeading: {
                Image(systemName: "heart.fill")
                    .foregroundColor(.pink)
            } compactTrailing: {
                Text("\(context.state.completedTasks)/\(context.state.totalTasks)")
                    .font(.caption2.bold())
            } minimal: {
                Image(systemName: "heart.fill")
                    .foregroundColor(.pink)
            }
            .widgetURL(URL(string: "goodclub://"))
            .keylineTint(Color.pink)
        }
    }
}

extension goodClubWidgetAttributes {
    fileprivate static var preview: goodClubWidgetAttributes {
        goodClubWidgetAttributes(sessionName: "Daily Progress")
    }
}

extension goodClubWidgetAttributes.ContentState {
    fileprivate static var inProgress: goodClubWidgetAttributes.ContentState {
        goodClubWidgetAttributes.ContentState(completedTasks: 8, totalTasks: 15, topCategory: "Health")
     }
     
     fileprivate static var almostDone: goodClubWidgetAttributes.ContentState {
         goodClubWidgetAttributes.ContentState(completedTasks: 13, totalTasks: 15, topCategory: "Love")
     }
}

#Preview("Notification", as: .content, using: goodClubWidgetAttributes.preview) {
   goodClubWidgetLiveActivity()
} contentStates: {
    goodClubWidgetAttributes.ContentState.inProgress
    goodClubWidgetAttributes.ContentState.almostDone
}
