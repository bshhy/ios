import SwiftUI
import Combine

/// ViewModel：持有任务列表、当前选中的日期 / 周页、添加或编辑时的草稿，
/// 负责把任务保存到 UserDefaults（JSON 编码），重启 App 后还能读回来。
final class TaskViewModel: ObservableObject {
    @Published private(set) var tasks: [TaskItem] = []
    @Published var selectedDate: Date
    @Published var currentWeekIndex: Int? = 2
    @Published var isEditorPresented: Bool = false
    @Published private(set) var editingTask: TaskItem?
    @Published var draftTitle: String = ""
    @Published var draftCaption: String = ""
    @Published var draftDueDate: Date = Date()
    @Published var draftLevel: TaskLevel = .yellow

    let weekPageCount = 5
    let weekdaySymbols = ["Sat", "Sun", "Mon", "Tue", "Wed", "Thu", "Fri"]

    private let calendar = Calendar.current
    private let storageKey = "task_items_v1"
    private let baseWeekStart: Date
    private var isDemoRunning = false
    private var demoStepIndex = 0
    private let demoStepDuration: TimeInterval = 15

    init() {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        selectedDate = today
        baseWeekStart = Self.startOfWeek(containing: today, calendar: calendar)
        if let saved = Self.loadTasks(key: "task_items_v1") {
            tasks = saved
        } else {
            tasks = TaskItem.sampleTasks()
            persistTasks()
        }
    }

    // MARK: - 列表数据

    /// 选中日期当天的任务，按截止时间从早到晚排列。
    var tasksForSelectedDate: [TaskItem] {
        tasks
            .filter { calendar.isDate($0.dueDate, inSameDayAs: selectedDate) }
            .sorted { $0.dueDate < $1.dueDate }
    }

    func timeText(for date: Date) -> String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.dateFormat = "h:mm a"
        return formatter.string(from: date)
    }

    /// 剩余时间：根据当前时间与截止时间计算。
    func remainingText(for date: Date) -> String {
        let interval = date.timeIntervalSinceNow
        if interval <= 0 { return "Overdue" }
        let totalMinutes = Int(interval / 60)
        if totalMinutes < 60 { return "in \(max(totalMinutes, 1)) min" }
        let hours = totalMinutes / 60
        if hours < 24 {
            let minutes = totalMinutes % 60
            return minutes == 0 ? "in \(hours) h" : "in \(hours) h \(minutes) m"
        }
        let days = hours / 24
        return "in \(days) d \(hours % 24) h"
    }

    // MARK: - 周条（以周为单位，每页 7 天，周六开头）

    private static func startOfWeek(containing date: Date, calendar: Calendar) -> Date {
        let day = calendar.startOfDay(for: date)
        let weekday = calendar.component(.weekday, from: day) // 1 = Sun ... 7 = Sat
        let daysSinceSaturday = weekday % 7
        return calendar.date(byAdding: .day, value: -daysSinceSaturday, to: day) ?? day
    }

    func weekDays(forPage page: Int) -> [Date] {
        let start = calendar.date(byAdding: .day, value: (page - 2) * 7, to: baseWeekStart) ?? baseWeekStart
        return (0..<7).compactMap { calendar.date(byAdding: .day, value: $0, to: start) }
    }

    func select(date: Date) {
        selectedDate = calendar.startOfDay(for: date)
    }

    /// 周条左右滑动停在新的页时调用：保持“星期几”不变，把选中日期挪到新的一周。
    func weekPageChanged(to newValue: Int?) {
        guard let newValue, newValue >= 0, newValue < weekPageCount else { return }
        guard let weekStart = weekDays(forPage: newValue).first else { return }
        let weekday = calendar.component(.weekday, from: selectedDate)
        let offset = weekday % 7
        if let newDate = calendar.date(byAdding: .day, value: offset, to: weekStart) {
            selectedDate = newDate
        }
    }

    // MARK: - 添加 / 编辑任务

    func openAddEditor() {
        editingTask = nil
        draftTitle = ""
        draftCaption = ""
        draftDueDate = defaultDueDate()
        draftLevel = .yellow
        isEditorPresented = true
    }

    func openEditEditor(for task: TaskItem) {
        editingTask = task
        draftTitle = task.title
        draftCaption = task.caption
        draftDueDate = task.dueDate
        draftLevel = task.level
        isEditorPresented = true
    }

    func closeEditor() {
        isEditorPresented = false
        editingTask = nil
    }

    /// 创建（或保存修改）：写入列表、持久化，并定位到该任务所在日期。
    func saveDraft() {
        let trimmedTitle = draftTitle.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedTitle.isEmpty else { return }
        let trimmedCaption = draftCaption.trimmingCharacters(in: .whitespacesAndNewlines)

        if let editingTask, let index = tasks.firstIndex(where: { $0.id == editingTask.id }) {
            tasks[index].title = trimmedTitle
            tasks[index].caption = trimmedCaption
            tasks[index].dueDate = draftDueDate
            tasks[index].level = draftLevel
        } else {
            tasks.append(TaskItem(title: trimmedTitle, caption: trimmedCaption, dueDate: draftDueDate, level: draftLevel))
        }
        persistTasks()
        focus(on: draftDueDate)
        isEditorPresented = false
        self.editingTask = nil
    }

    private func defaultDueDate() -> Date {
        if calendar.isDate(selectedDate, inSameDayAs: Date()) {
            return Date().addingTimeInterval(2 * 3600)
        }
        return calendar.date(bySettingHour: 12, minute: 0, second: 0, of: selectedDate) ?? selectedDate
    }

    /// 保存后把界面定位到该任务所在日期与其所在的周页。
    private func focus(on date: Date) {
        let day = calendar.startOfDay(for: date)
        selectedDate = day
        let weekStart = Self.startOfWeek(containing: day, calendar: calendar)
        let days = calendar.dateComponents([.day], from: baseWeekStart, to: weekStart).day ?? 0
        let page = 2 + days / 7
        if page >= 0 && page < weekPageCount {
            currentWeekIndex = page
        }
    }

    // MARK: - 持久化（UserDefaults + JSON）

    private func persistTasks() {
        if let data = try? JSONEncoder().encode(tasks) {
            UserDefaults.standard.set(data, forKey: storageKey)
        }
    }

    private static func loadTasks(key: String) -> [TaskItem]? {
        guard let data = UserDefaults.standard.data(forKey: key) else { return nil }
        return try? JSONDecoder().decode([TaskItem].self, from: data)
    }

    // MARK: - 自动演示（仅 CI 截图用）

    /// 仅在 CI 截图时通过环境变量 AUTO_DEMO=1 开启，正常使用不受影响。
    /// 每 15 秒切换一个状态并循环（模拟器截图较慢，每个状态都要停留足够久）：
    /// 0 主界面 → 1 空添加页 → 2 填好的添加页 → 3 创建后列表 → 4 切到明天(空列表)
    /// → 5 点任务进入编辑页 → 6 修改后的编辑页 → 7 保存后的列表 → 回到 0。
    func startAutoDemoIfNeeded() {
        guard ProcessInfo.processInfo.environment["AUTO_DEMO"] == "1", !isDemoRunning else { return }
        isDemoRunning = true
        demoStepIndex = 0
        scheduleNextDemoStep()
    }

    private func scheduleNextDemoStep() {
        DispatchQueue.main.asyncAfter(deadline: .now() + demoStepDuration) { [weak self] in
            guard let self, self.isDemoRunning else { return }
            self.advanceDemoStep()
            self.scheduleNextDemoStep()
        }
    }

    private func advanceDemoStep() {
        switch demoStepIndex {
        case 0:
            // 主界面（初始 4 个示例任务）→ 打开空的添加任务页
            openAddEditor()
            demoStepIndex = 1
        case 1:
            // 填写标题、内容，选择颜色和截止时间
            draftTitle = "Design Review"
            draftCaption = "Prepare UI review for new release"
            draftLevel = .blue
            draftDueDate = calendar.date(bySettingHour: 18, minute: 30, second: 0, of: Date()) ?? Date()
            demoStepIndex = 2
        case 2:
            // 点击 Create Task：保存并返回列表
            saveDraft()
            demoStepIndex = 3
        case 3:
            // 点击周条上的明天：显示该天任务（空）
            if let tomorrow = calendar.date(byAdding: .day, value: 1, to: selectedDate) {
                select(date: tomorrow)
            }
            demoStepIndex = 4
        case 4:
            // 回到今天并点击第一条任务：进入修改界面（内容回填）
            select(date: Date())
            if let target = tasks.first(where: { $0.title == "Standup" }) ?? tasks.first {
                openEditEditor(for: target)
            }
            demoStepIndex = 5
        case 5:
            // 在修改界面里改动任务
            draftTitle = "Standup Sync"
            draftCaption = "Daily standup · updated"
            draftLevel = .indigo
            demoStepIndex = 6
        case 6:
            // 点击 Save Changes：保存并返回列表
            saveDraft()
            demoStepIndex = 7
        default:
            // 还原演示数据，回到初始主界面，开始下一轮
            resetDemoData()
            demoStepIndex = 0
        }
    }

    private func resetDemoData() {
        if let index = tasks.firstIndex(where: { $0.title == "Design Review" }) {
            tasks.remove(at: index)
        }
        if let index = tasks.firstIndex(where: { $0.title == "Standup Sync" || $0.title == "Standup" }) {
            tasks[index].title = "Standup"
            tasks[index].caption = "Every day meeting"
            tasks[index].level = .yellow
        }
        persistTasks()
        selectedDate = calendar.startOfDay(for: Date())
        currentWeekIndex = 2
        isEditorPresented = false
        editingTask = nil
    }
}
