import Foundation

struct SpeechRecord: Identifiable, Codable, Equatable {
    let id: UUID
    let mode: SpeechMode
    let speakerLabel: String
    let duration: TimeInterval
    let isOvertime: Bool
    let date: Date

    init(id: UUID = UUID(), mode: SpeechMode, speakerLabel: String,
         duration: TimeInterval, isOvertime: Bool, date: Date = Date()) {
        self.id = id
        self.mode = mode
        self.speakerLabel = speakerLabel
        self.duration = duration
        self.isOvertime = isOvertime
        self.date = date
    }

    var formattedDuration: String {
        let total = Int(duration)
        let minutes = total / 60
        let seconds = total % 60
        return String(format: "%d:%02d", minutes, seconds)
    }
}
