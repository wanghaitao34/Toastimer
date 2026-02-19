import SwiftUI

struct TimeDisplayView: View {
    let time: TimeInterval

    var body: some View {
        let total = Int(time)
        let minutes = total / 60
        let seconds = total % 60
        let hundredths = Int((time - Double(total)) * 100)

        HStack(alignment: .firstTextBaseline, spacing: 0) {
            if minutes >= 10 {
                Text(String(format: "%d:%02d", minutes, seconds))
                    .font(.system(size: 120, weight: .bold, design: .rounded))
                    .monospacedDigit()
            } else {
                Text(String(format: "%d:%02d", minutes, seconds))
                    .font(.system(size: 120, weight: .bold, design: .rounded))
                    .monospacedDigit()
                Text(String(format: ".%02d", hundredths))
                    .font(.system(size: 48, weight: .semibold, design: .rounded))
                    .monospacedDigit()
                    .opacity(0.7)
            }
        }
        .shadow(color: .black.opacity(0.3), radius: 6, x: 0, y: 3)
        .minimumScaleFactor(0.4)
        .lineLimit(1)
    }
}

#Preview {
    ZStack {
        Color.green.ignoresSafeArea()
        TimeDisplayView(time: 65.42)
            .foregroundStyle(.white)
    }
}
