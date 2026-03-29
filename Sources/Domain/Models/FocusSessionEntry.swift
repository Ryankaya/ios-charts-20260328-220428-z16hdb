import Foundation

struct FocusSessionEntry: Identifiable, Equatable, Sendable {
    let id: UUID
    let date: Date
    let minutes: Int
    let targetMinutes: Int

    init(
        id: UUID = UUID(),
        date: Date,
        minutes: Int,
        targetMinutes: Int
    ) {
        self.id = id
        self.date = date
        self.minutes = minutes
        self.targetMinutes = targetMinutes
    }

    var metGoal: Bool {
        minutes >= targetMinutes
    }
}
