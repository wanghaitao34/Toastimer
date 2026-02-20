import SwiftUI

struct TimerView: View {
    @State var viewModel: TimerViewModel
    @Environment(\.dismiss) private var dismiss
    @Environment(RecordStore.self) private var recordStore
    @State private var showSavedConfirmation = false
    @State private var savedSpeakerLabel = ""
    @State private var savedDuration = ""

    private var backgroundColor: Color {
        switch viewModel.phaseColor {
        case .dark: Color(.systemBackground)
        case .green: .green
        case .yellow: .yellow
        case .red: .red
        }
    }

    private var textColor: Color {
        switch viewModel.phaseColor {
        case .dark: .primary
        case .yellow: .black
        case .green, .red: .white
        }
    }

    private var isColoredPhase: Bool {
        viewModel.phaseColor != .dark
    }

    var body: some View {
        ZStack {
            backgroundColor
                .ignoresSafeArea()
                .animation(.easeInOut(duration: 0.3), value: viewModel.phaseColor)

            VStack(spacing: 0) {
                headerSection
                Spacer()
                timeSection
                Spacer()
                controlSection
            }
            .padding()

            if showSavedConfirmation {
                savedOverlay
                    .allowsHitTesting(false)
            }
        }
        .navigationBarBackButtonHidden(true)
        .toolbar {
            ToolbarItem(placement: .topBarLeading) {
                if !viewModel.isRunning && !showSavedConfirmation {
                    Button {
                        viewModel.reset()
                        dismiss()
                    } label: {
                        Image(systemName: "chevron.left")
                            .font(.body.weight(.semibold))
                            .foregroundStyle(textColor)
                            .padding(8)
                            .background(.ultraThinMaterial)
                            .clipShape(Circle())
                    }
                }
            }
        }
        .onDisappear {
            viewModel.reset()
        }
        .statusBarHidden(viewModel.isRunning)
    }

    private var headerSection: some View {
        VStack(spacing: 6) {
            Text(viewModel.mode.rawValue)
                .font(.title3.weight(.semibold))
                .foregroundStyle(textColor.opacity(0.9))

            thresholdIndicator
        }
        .padding(.top, 8)
    }

    private var thresholdIndicator: some View {
        HStack(spacing: 12) {
            ThresholdBadge(
                label: TimerThresholds.format(viewModel.thresholds.green),
                color: .green,
                isActive: viewModel.currentPhase == .green
            )
            ThresholdBadge(
                label: TimerThresholds.format(viewModel.thresholds.yellow),
                color: .yellow,
                isActive: viewModel.currentPhase == .yellow
            )
            ThresholdBadge(
                label: TimerThresholds.format(viewModel.thresholds.red),
                color: .red,
                isActive: viewModel.currentPhase == .red
                    || viewModel.currentPhase == .flashing
                    || viewModel.currentPhase == .overtime
            )
        }
    }

    private var timeSection: some View {
        TimeDisplayView(time: viewModel.elapsedTime)
            .foregroundStyle(textColor)
            .padding(.horizontal)
    }

    private var controlSection: some View {
        HStack(spacing: 24) {
            Button {
                viewModel.reset()
            } label: {
                Image(systemName: "arrow.counterclockwise")
                    .font(.title2.weight(.semibold))
                    .foregroundStyle(textColor)
                    .frame(width: 56, height: 56)
                    .background(.ultraThinMaterial)
                    .clipShape(Circle())
            }
            .opacity(viewModel.elapsedTime > 0 ? 1 : 0.3)
            .disabled(viewModel.elapsedTime == 0)

            Button {
                viewModel.toggleRunning()
            } label: {
                Image(systemName: viewModel.isRunning ? "pause.fill" : "play.fill")
                    .font(.largeTitle.weight(.bold))
                    .foregroundStyle(
                        viewModel.isRunning
                            ? textColor
                            : (isColoredPhase ? Color.white : .primary)
                    )
                    .frame(width: 80, height: 80)
                    .background(
                        viewModel.isRunning
                            ? AnyShapeStyle(.ultraThinMaterial)
                            : (isColoredPhase
                                ? AnyShapeStyle(Color.white.opacity(0.25))
                                : AnyShapeStyle(Color.primary.opacity(0.12)))
                    )
                    .clipShape(Circle())
                    .overlay(
                        Circle()
                            .stroke(
                                isColoredPhase
                                    ? Color.white.opacity(0.3)
                                    : Color.primary.opacity(0.2),
                                lineWidth: 2
                            )
                    )
            }

            Button {
                recordSpeaker()
            } label: {
                Image(systemName: "checkmark")
                    .font(.title2.weight(.semibold))
                    .foregroundStyle(textColor)
                    .frame(width: 56, height: 56)
                    .background(.ultraThinMaterial)
                    .clipShape(Circle())
            }
            .opacity(viewModel.elapsedTime > 0 ? 1 : 0.3)
            .disabled(viewModel.elapsedTime == 0)
        }
        .padding(.bottom, 30)
    }

    private var savedOverlay: some View {
        VStack(spacing: 8) {
            Image(systemName: "checkmark.circle.fill")
                .font(.system(size: 48))
                .foregroundStyle(.green)
            Text(savedSpeakerLabel)
                .font(.headline)
                .foregroundStyle(.primary)
            Text(savedDuration)
                .font(.title3.weight(.semibold).monospacedDigit())
                .foregroundStyle(.secondary)
        }
        .padding(24)
        .background(.regularMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .transition(.scale.combined(with: .opacity))
    }

    private func recordSpeaker() {
        guard viewModel.elapsedTime > 0, !showSavedConfirmation else { return }
        if viewModel.isRunning { viewModel.pause() }

        let now = Date()
        let number = recordStore.nextSpeakerNumber(for: viewModel.mode, on: now)
        let label = "\(viewModel.mode.rawValue) \(number)"
        let isOvertime = viewModel.elapsedTime > viewModel.thresholds.red

        let record = SpeechRecord(
            mode: viewModel.mode,
            speakerLabel: label,
            duration: viewModel.elapsedTime,
            isOvertime: isOvertime,
            date: now
        )

        recordStore.addRecord(record)
        SoundManager.mediumImpact()

        savedSpeakerLabel = label
        savedDuration = record.formattedDuration
        withAnimation(.spring(duration: 0.3)) { showSavedConfirmation = true }

        viewModel.reset()

        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
            withAnimation(.easeOut(duration: 0.3)) { showSavedConfirmation = false }
        }
    }
}

private struct ThresholdBadge: View {
    let label: String
    let color: Color
    let isActive: Bool

    var body: some View {
        HStack(spacing: 4) {
            Circle()
                .fill(color)
                .frame(width: 8, height: 8)
            Text(label)
                .font(.caption.weight(.medium).monospacedDigit())
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 5)
        .background(.ultraThinMaterial.opacity(isActive ? 1 : 0.6))
        .clipShape(Capsule())
        .scaleEffect(isActive ? 1.1 : 1.0)
        .animation(.easeInOut(duration: 0.2), value: isActive)
    }
}

#Preview {
    NavigationStack {
        TimerView(viewModel: TimerViewModel(mode: .tableTopics))
            .environment(RecordStore())
    }
}
