import ActivityKit
import Foundation

struct RestTimerAttributes: ActivityAttributes {
    public struct ContentState: Codable, Hashable {
        var endDate: Date
        var totalSeconds: Int
    }

    var exerciseName: String
}

@MainActor
final class RestTimerLiveActivityManager {
    private var currentActivity: Activity<RestTimerAttributes>?

    func startOrUpdate(exerciseName: String, remainingSeconds: Int) {
        guard ProcessInfo.processInfo.environment["XCTestConfigurationFilePath"] == nil else { return }
        guard ActivityAuthorizationInfo().areActivitiesEnabled else { return }

        let endDate = Date().addingTimeInterval(TimeInterval(remainingSeconds))
        let state = RestTimerAttributes.ContentState(endDate: endDate, totalSeconds: remainingSeconds)
        let content = ActivityContent(state: state, staleDate: endDate)

        if let activity = currentActivity {
            Task {
                await activity.update(content)
            }
        } else {
            let attributes = RestTimerAttributes(exerciseName: exerciseName)
            do {
                currentActivity = try Activity.request(
                    attributes: attributes,
                    content: content,
                    pushType: nil
                )
            } catch {
                // Live Activity widget extension not active in this build; in-app banner remains active.
            }
        }
    }

    func end() {
        guard let activity = currentActivity else { return }
        currentActivity = nil
        Task {
            await activity.end(nil, dismissalPolicy: .immediate)
        }
    }
}
