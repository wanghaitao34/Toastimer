import SwiftUI

struct CustomTimeInputView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var greenMinutes = ""
    @State private var greenSeconds = ""
    @State private var yellowMinutes = ""
    @State private var yellowSeconds = ""
    @State private var redMinutes = ""
    @State private var redSeconds = ""
    @State private var dqMinutes = ""
    @State private var dqSeconds = ""
    @State private var showError = false
    @State private var errorMessage = ""

    var onConfirm: (TimerThresholds) -> Void

    private var thresholds: TimerThresholds? {
        guard let g = parseTime(minutes: greenMinutes, seconds: greenSeconds),
              let y = parseTime(minutes: yellowMinutes, seconds: yellowSeconds),
              let r = parseTime(minutes: redMinutes, seconds: redSeconds),
              let d = parseTime(minutes: dqMinutes, seconds: dqSeconds)
        else { return nil }
        let t = TimerThresholds(green: g, yellow: y, red: r, dq: d)
        return t.isValid ? t : nil
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 24) {
                Text("设置自定义时间")
                    .font(.title2.bold())
                    .padding(.top, 20)

                Text("请依次输入绿灯、黄灯、红灯和超时的时间")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)

                VStack(spacing: 16) {
                    TimeInputRow(
                        label: "绿灯",
                        color: .green,
                        iconName: "circle.fill",
                        minutes: $greenMinutes,
                        seconds: $greenSeconds
                    )
                    TimeInputRow(
                        label: "黄灯",
                        color: .yellow,
                        iconName: "circle.fill",
                        minutes: $yellowMinutes,
                        seconds: $yellowSeconds
                    )
                    TimeInputRow(
                        label: "红灯",
                        color: .red,
                        iconName: "circle.fill",
                        minutes: $redMinutes,
                        seconds: $redSeconds
                    )
                    TimeInputRow(
                        label: "超时",
                        color: .red.opacity(0.7),
                        iconName: "exclamationmark.triangle.fill",
                        minutes: $dqMinutes,
                        seconds: $dqSeconds
                    )
                }
                .padding(.horizontal)

                if showError {
                    Text(errorMessage)
                        .font(.caption)
                        .foregroundStyle(.red)
                        .transition(.opacity)
                }

                Spacer()

                Button {
                    if let t = thresholds {
                        onConfirm(t)
                        dismiss()
                    } else {
                        errorMessage = "请确保所有时间有效，且 绿灯 < 黄灯 < 红灯 < 超时"
                        withAnimation { showError = true }
                    }
                } label: {
                    Text("开始计时")
                        .font(.headline)
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .background(thresholds != nil ? Color.accentColor : Color.gray)
                        .clipShape(RoundedRectangle(cornerRadius: 16))
                }
                .padding(.horizontal)
                .padding(.bottom, 20)
            }
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("取消") { dismiss() }
                }
            }
        }
    }

    private func parseTime(minutes: String, seconds: String) -> TimeInterval? {
        let m = Int(minutes) ?? 0
        let s = Int(seconds) ?? 0
        guard m >= 0, s >= 0, s < 60 else { return nil }
        let total = TimeInterval(m * 60 + s)
        return total > 0 ? total : nil
    }
}

private struct TimeInputRow: View {
    let label: String
    let color: Color
    let iconName: String
    @Binding var minutes: String
    @Binding var seconds: String

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: iconName)
                .foregroundStyle(color)
                .frame(width: 24)

            Text(label)
                .font(.body.weight(.medium))
                .frame(width: 44, alignment: .leading)

            HStack(spacing: 4) {
                TimeField(text: $minutes, placeholder: "mm")
                Text(":")
                    .font(.title3.weight(.semibold))
                    .foregroundStyle(.secondary)
                TimeField(text: $seconds, placeholder: "ss")
            }
        }
        .padding(14)
        .background(.regularMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}

private struct TimeField: View {
    @Binding var text: String
    let placeholder: String

    var body: some View {
        TextField(placeholder, text: $text)
            .keyboardType(.numberPad)
            .multilineTextAlignment(.center)
            .font(.title3.weight(.semibold).monospacedDigit())
            .frame(width: 56, height: 44)
            .background(Color(.systemGray6))
            .clipShape(RoundedRectangle(cornerRadius: 8))
            .overlay(
                RoundedRectangle(cornerRadius: 8)
                    .stroke(Color.accentColor.opacity(text.isEmpty ? 0.5 : 0), lineWidth: 1.5)
            )
            .onChange(of: text) {
                text = String(text.filter(\.isNumber).prefix(2))
            }
    }
}

#Preview {
    CustomTimeInputView { thresholds in
        print(thresholds)
    }
    .preferredColorScheme(.dark)
}
