import SwiftUI

struct ModeSelectionView: View {
    @State private var customThresholds: TimerThresholds?
    @State private var showCustomInput = false

    var body: some View {
        VStack(spacing: 16) {
            Text("Toastimer")
                .font(.largeTitle.bold())
                .padding(.top, 20)

            Text("选择演讲模式")
                .font(.subheadline)
                .foregroundStyle(.secondary)

            Spacer()

            VStack(spacing: 14) {
                ForEach(SpeechMode.allCases) { mode in
                    if mode == .custom {
                        ModeCard(mode: mode)
                            .onTapGesture { showCustomInput = true }
                    } else {
                        NavigationLink(value: TimerDestination.timer(mode: mode, thresholds: mode.defaultThresholds)) {
                            ModeCard(mode: mode)
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
            .padding(.horizontal)

            Spacer()
        }
        .navigationDestination(for: TimerDestination.self) { destination in
            switch destination {
            case .timer(let mode, let thresholds):
                TimerView(viewModel: TimerViewModel(mode: mode, thresholds: thresholds))
            }
        }
        .sheet(isPresented: $showCustomInput) {
            CustomTimeInputView { thresholds in
                customThresholds = thresholds
            }
        }
        .navigationDestination(isPresented: Binding(
            get: { customThresholds != nil },
            set: { if !$0 { customThresholds = nil } }
        )) {
            if let thresholds = customThresholds {
                TimerView(viewModel: TimerViewModel(mode: .custom, thresholds: thresholds))
            }
        }
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                NavigationLink {
                    RecordListView()
                } label: {
                    Image(systemName: "clock.arrow.circlepath")
                        .font(.body.weight(.medium))
                }
            }
        }
    }
}

struct ModeCard: View {
    let mode: SpeechMode

    private var cardColor: Color {
        switch mode {
        case .tableTopics: .blue
        case .speech: .orange
        case .evaluation: .purple
        case .custom: .gray
        }
    }

    var body: some View {
        HStack(spacing: 16) {
            Image(systemName: mode.iconName)
                .font(.title2)
                .frame(width: 44, height: 44)
                .background(cardColor.opacity(0.2))
                .foregroundStyle(cardColor)
                .clipShape(RoundedRectangle(cornerRadius: 12))

            VStack(alignment: .leading, spacing: 4) {
                Text(mode.rawValue)
                    .font(.headline)
                    .foregroundStyle(.primary)
                Text(mode.subtitle)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }

            Spacer()

            Image(systemName: "chevron.right")
                .font(.body.weight(.semibold))
                .foregroundStyle(.tertiary)
        }
        .padding(16)
        .background(.regularMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }
}

enum TimerDestination: Hashable {
    case timer(mode: SpeechMode, thresholds: TimerThresholds)
}

#Preview {
    NavigationStack {
        ModeSelectionView()
    }
    .preferredColorScheme(.dark)
}
