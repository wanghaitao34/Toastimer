import Foundation
import Observation

@Observable
class RecordStore {
    private(set) var records: [SpeechRecord] = []

    private static var fileURL: URL {
        FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("speech_records.json")
    }

    init() {
        load()
    }

    func addRecord(_ record: SpeechRecord) {
        records.append(record)
        save()
    }

    func deleteRecords(withIDs ids: Set<UUID>) {
        records.removeAll { ids.contains($0.id) }
        save()
    }

    func nextSpeakerNumber(for mode: SpeechMode, on date: Date) -> Int {
        let calendar = Calendar.current
        let count = records.filter { record in
            record.mode == mode && calendar.isDate(record.date, inSameDayAs: date)
        }.count
        return count + 1
    }

    var recordsByDate: [(date: Date, records: [SpeechRecord])] {
        let calendar = Calendar.current
        let grouped = Dictionary(grouping: records) { record in
            calendar.startOfDay(for: record.date)
        }
        return grouped
            .sorted { $0.key > $1.key }
            .map { (date: $0.key, records: $0.value.sorted { $0.date < $1.date }) }
    }

    private func save() {
        do {
            let encoder = JSONEncoder()
            encoder.dateEncodingStrategy = .iso8601
            let data = try encoder.encode(records)
            try data.write(to: Self.fileURL, options: .atomic)
        } catch {
            print("Failed to save records: \(error)")
        }
    }

    private func load() {
        do {
            let data = try Data(contentsOf: Self.fileURL)
            let decoder = JSONDecoder()
            decoder.dateDecodingStrategy = .iso8601
            records = try decoder.decode([SpeechRecord].self, from: data)
        } catch {
            records = []
        }
    }
}
