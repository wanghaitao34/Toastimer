import SwiftUI

struct TimerView: View {
    @State var viewModel: TimerViewModel
    @Environment(\.dismiss) private var dismiss

    private var backgroundColor: Color {
        switch viewModel.phaseColor {
        case .dark: .black
        case .green: .green
        case .yellow: .yellow
        case .red: .red
        }
    }

    private var textColor: Color {
        viewModel.phaseColor == .yellow ? .black : .white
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
        }
        .navigationBarBackButtonHidden(viewModel.isRunning)
        .toolbar {
            ToolbarItem(placement: .topBarLeading) {
                if !viewModel.isRunning {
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
        HStack(spacing: 40) {
            Button {
                viewModel.reset()
            } label: {
                Image(systemName: "arrow.counterclockwise")
                    .font(.title2.weight(.semibold))
                    .foregroundStyle(textColor)
                    .frame(width: 60, height: 60)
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
                    .foregroundStyle(viewModel.isRunning ? Color.primary : Color.white)
                    .frame(width: 88, height: 88)
                    .background(
                        viewModel.isRunning
                            ? AnyShapeStyle(.ultraThinMaterial)
                            : AnyShapeStyle(Color.white.opacity(0.25))
                    )
                    .clipShape(Circle())
                    .overlay(
                        Circle()
                            .stroke(.white.opacity(0.3), lineWidth: 2)
                    )
            }
        }
        .padding(.bottom, 30)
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
    }
    .preferredColorScheme(.dark)
}
