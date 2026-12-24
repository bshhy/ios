import SwiftUI

/// 任务等级（任务颜色）：六种颜色对应六个等级，列表卡片也按该颜色显示。
enum TaskLevel: Int, CaseIterable, Codable, Identifiable {
    case yellow, gray, green, blue, indigo, red

    var id: Int { rawValue }

    var color: Color {
        switch self {
        case .yellow: return .yellow
        case .gray: return .gray
        case .green: return .green
        case .blue: return .blue
        case .indigo: return .indigo
        case .red: return .red
        }
    }

    var name: String {
        switch self {
        case .yellow: return "General"
        case .gray: return "Low"
        case .green: return "Normal"
        case .blue: return "High"
        case .indigo: return "Important"
        case .red: return "Urgent"
        }
    }

    /// 卡片底色透明度（灰色本身偏深，用更低的透明度更接近参考图）
    var fillOpacity: Double {
        switch self {
        case .gray: return 0.22
        case .yellow, .green: return 0.38
        case .blue, .indigo, .red: return 0.32
        }
    }
}

/// 任务模型（Model 层）：标题、任务内容、截止时间、任务等级。
struct TaskItem: Identifiable, Codable, Equatable {
    let id: UUID
    var title: String
    var caption: String
    var dueDate: Date
    var level: TaskLevel

    init(id: UUID = UUID(), title: String, caption: String, dueDate: Date, level: TaskLevel) {
        self.id = id
        self.title = title
        self.caption = caption
        self.dueDate = dueDate
        self.level = level
    }
}

extension TaskItem {
    /// 首次启动时的示例任务（截止时间相对当前时间生成，方便展示“剩余时间”）。
    static func sampleTasks(now: Date = Date()) -> [TaskItem] {
        [
            TaskItem(title: "Standup", caption: "Every day meeting", dueDate: now.addingTimeInterval(45 * 60), level: .yellow),
            TaskItem(title: "Kickoff", caption: "Travel App", dueDate: now.addingTimeInterval(105 * 60), level: .gray),
            TaskItem(title: "UI Design", caption: "Fintech App", dueDate: now.addingTimeInterval(165 * 60), level: .green),
            TaskItem(title: "Logo Design", caption: "Fintech App", dueDate: now.addingTimeInterval(240 * 60), level: .indigo),
        ]
    }
}
