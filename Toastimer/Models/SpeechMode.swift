import Foundation

enum SpeechMode: String, CaseIterable, Identifiable, Codable {
    case tableTopics = "即兴演讲"
    case speech = "备稿演讲"
    case evaluation = "评估"
    case custom = "自定义"

    var id: String { rawValue }

    var subtitle: String {
        switch self {
        case .tableTopics: "1 - 2 分钟"
        case .speech: "5 - 7 分钟"
        case .evaluation: "2 - 3 分钟"
        case .custom: "自定义时间"
        }
    }

    var iconName: String {
        switch self {
        case .tableTopics: "bubble.left.and.bubble.right.fill"
        case .speech: "mic.fill"
        case .evaluation: "checkmark.message.fill"
        case .custom: "slider.horizontal.3"
        }
    }

    var defaultThresholds: TimerThresholds {
        switch self {
        case .tableTopics:
            TimerThresholds(green: 60, yellow: 90, red: 120, dq: 150)
        case .speech:
            TimerThresholds(green: 300, yellow: 360, red: 420, dq: 450)
        case .evaluation:
            TimerThresholds(green: 120, yellow: 150, red: 180, dq: 210)
        case .custom:
            TimerThresholds(green: 0, yellow: 0, red: 0, dq: 0)
        }
    }
}

struct TimerThresholds: Equatable, Hashable, Codable {
    var green: TimeInterval
    var yellow: TimeInterval
    var red: TimeInterval
    var dq: TimeInterval

    var isValid: Bool {
        green > 0 && yellow > green && red > yellow && dq > red
    }

    func formattedSummary() -> String {
        "\(Self.format(green)) / \(Self.format(yellow)) / \(Self.format(red))"
    }

    static func format(_ time: TimeInterval) -> String {
        let minutes = Int(time) / 60
        let seconds = Int(time) % 60
        return String(format: "%d:%02d", minutes, seconds)
    }
}

enum TimerPhase: Equatable {
    case idle
    case running
    case green
    case yellow
    case red
    case flashing
    case overtime
}
