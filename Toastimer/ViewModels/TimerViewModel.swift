import Foundation
import Observation
import UIKit

@Observable
class TimerViewModel {
    var elapsedTime: TimeInterval = 0
    var isRunning = false
    var thresholds: TimerThresholds
    var mode: SpeechMode
    var flashOn = true

    private var timer: Timer?
    private var startDate: Date?
    private var accumulatedTime: TimeInterval = 0
    private var lastFlashToggle: Date = .now
    private var alertPlayed = false

    var currentPhase: TimerPhase {
        guard elapsedTime > 0 || isRunning else { return .idle }

        if elapsedTime >= thresholds.dq {
            return .overtime
        } else if elapsedTime >= thresholds.red {
            return .flashing
        } else if elapsedTime >= thresholds.yellow {
            return .yellow
        } else if elapsedTime >= thresholds.green {
            return .green
        } else {
            return .running
        }
    }

    var phaseColor: PhaseColor {
        switch currentPhase {
        case .idle, .running:
            return .dark
        case .green:
            return .green
        case .yellow:
            return .yellow
        case .red:
            return .red
        case .flashing, .overtime:
            return flashOn ? .red : .dark
        }
    }

    var formattedTime: String {
        let total = Int(elapsedTime)
        let minutes = total / 60
        let seconds = total % 60
        let hundredths = Int((elapsedTime - Double(total)) * 100)
        if minutes >= 10 {
            return String(format: "%d:%02d", minutes, seconds)
        }
        return String(format: "%d:%02d.%02d", minutes, seconds, hundredths)
    }

    init(mode: SpeechMode, thresholds: TimerThresholds? = nil) {
        self.mode = mode
        self.thresholds = thresholds ?? mode.defaultThresholds
    }

    func start() {
        guard !isRunning else { return }
        isRunning = true
        startDate = Date()
        alertPlayed = false
        UIApplication.shared.isIdleTimerDisabled = true
        startTimer()
    }

    func pause() {
        guard isRunning else { return }
        isRunning = false
        accumulatedTime = elapsedTime
        startDate = nil
        stopTimer()
    }

    func toggleRunning() {
        if isRunning {
            pause()
        } else {
            start()
        }
    }

    func reset() {
        isRunning = false
        elapsedTime = 0
        accumulatedTime = 0
        startDate = nil
        alertPlayed = false
        flashOn = true
        stopTimer()
        UIApplication.shared.isIdleTimerDisabled = false
    }

    private func startTimer() {
        timer = Timer.scheduledTimer(withTimeInterval: 0.03, repeats: true) { [weak self] _ in
            self?.tick()
        }
        timer?.tolerance = 0.01
    }

    private func stopTimer() {
        timer?.invalidate()
        timer = nil
    }

    private func tick() {
        guard let startDate else { return }
        elapsedTime = accumulatedTime + Date().timeIntervalSince(startDate)
        updateFlashing()
        checkAlerts()
    }

    private func updateFlashing() {
        let phase = currentPhase
        guard phase == .flashing || phase == .overtime else {
            flashOn = true
            return
        }
        let now = Date()
        if now.timeIntervalSince(lastFlashToggle) >= 0.5 {
            flashOn.toggle()
            lastFlashToggle = now
        }
    }

    private func checkAlerts() {
        if currentPhase == .overtime && !alertPlayed {
            alertPlayed = true
            SoundManager.playAlert()
            SoundManager.heavyImpact()
        }

        let previousPhase = phaseForTime(elapsedTime - 0.05)
        let current = currentPhase
        if previousPhase != current && current != .overtime {
            switch current {
            case .green, .yellow:
                SoundManager.lightImpact()
            case .red, .flashing:
                SoundManager.mediumImpact()
            default:
                break
            }
        }
    }

    private func phaseForTime(_ time: TimeInterval) -> TimerPhase {
        guard time > 0 else { return .idle }
        if time >= thresholds.dq { return .overtime }
        if time >= thresholds.red { return .flashing }
        if time >= thresholds.yellow { return .yellow }
        if time >= thresholds.green { return .green }
        return .running
    }
}

enum PhaseColor {
    case dark, green, yellow, red
}
