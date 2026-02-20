import SwiftUI

struct RecordListView: View {
    @Environment(RecordStore.self) private var recordStore
    @State private var editMode: EditMode = .inactive
    @State private var selectedIDs = Set<UUID>()

    var body: some View {
        Group {
            if recordStore.records.isEmpty {
                ContentUnavailableView(
                    "暂无演讲记录",
                    systemImage: "clock.badge.questionmark",
                    description: Text("开始计时并点击 ✓ 记录演讲者的用时")
                )
            } else {
                List(selection: $selectedIDs) {
                    ForEach(recordStore.recordsByDate, id: \.date) { section in
                        Section {
                            ForEach(section.records) { record in
                                RecordRow(record: record)
                                    .tag(record.id)
                            }
                            .onDelete { indexSet in
                                let ids = indexSet.map { section.records[$0].id }
                                withAnimation {
                                    recordStore.deleteRecords(withIDs: Set(ids))
                                }
                            }
                        } header: {
                            Text(formatDate(section.date))
                        }
                    }
                }
                .listStyle(.insetGrouped)
            }
        }
        .navigationTitle("演讲记录")
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                if !recordStore.records.isEmpty {
                    Button(editMode.isEditing ? "完成" : "选择") {
                        withAnimation {
                            if editMode.isEditing {
                                editMode = .inactive
                                selectedIDs.removeAll()
                            } else {
                                editMode = .active
                            }
                        }
                    }
                }
            }
            ToolbarItem(placement: .bottomBar) {
                if editMode.isEditing && !selectedIDs.isEmpty {
                    Button(role: .destructive) {
                        withAnimation {
                            recordStore.deleteRecords(withIDs: selectedIDs)
                            selectedIDs.removeAll()
                            if recordStore.records.isEmpty {
                                editMode = .inactive
                            }
                        }
                    } label: {
                        Text("删除 (\(selectedIDs.count))")
                            .fontWeight(.semibold)
                    }
                }
            }
        }
        .environment(\.editMode, $editMode)
    }

    private func formatDate(_ date: Date) -> String {
        let calendar = Calendar.current
        if calendar.isDateInToday(date) {
            return "今天"
        } else if calendar.isDateInYesterday(date) {
            return "昨天"
        } else {
            let formatter = DateFormatter()
            formatter.locale = Locale(identifier: "zh_CN")
            formatter.dateFormat = "yyyy年M月d日 EEEE"
            return formatter.string(from: date)
        }
    }
}

private struct RecordRow: View {
    let record: SpeechRecord

    private var modeColor: Color {
        switch record.mode {
        case .tableTopics: .blue
        case .speech: .orange
        case .evaluation: .purple
        case .custom: .gray
        }
    }

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: record.mode.iconName)
                .font(.body)
                .foregroundStyle(modeColor)
                .frame(width: 32, height: 32)
                .background(modeColor.opacity(0.15))
                .clipShape(RoundedRectangle(cornerRadius: 8))

            VStack(alignment: .leading, spacing: 2) {
                Text(record.speakerLabel)
                    .font(.body.weight(.medium))
                Text(formatTime(record.date))
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Spacer()

            Text(record.formattedDuration)
                .font(.body.weight(.semibold).monospacedDigit())
                .foregroundStyle(record.isOvertime ? .red : .primary)

            if record.isOvertime {
                Image(systemName: "exclamationmark.triangle.fill")
                    .font(.caption)
                    .foregroundStyle(.red)
            }
        }
        .padding(.vertical, 2)
    }

    private func formatTime(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "HH:mm"
        return formatter.string(from: date)
    }
}

#Preview {
    NavigationStack {
        RecordListView()
            .environment(RecordStore())
    }
    .preferredColorScheme(.dark)
}
