import SwiftUI

///姓名: 卓永  学号: 2315302858

/// 主界面（View 层）：NavigationView 作为根视图；顶部是“Calendar”标题和可左右滑动的周日期条，
/// 中间是当天任务列表（List，不同等级用不同颜色卡片），右下角是添加任务按钮。
struct ContentView: View {
    @StateObject private var viewModel = TaskViewModel()

    var body: some View {
        NavigationView {
            GeometryReader { proxy in
                let contentWidth = max(proxy.size.width - 48, 1)
                ZStack(alignment: .bottomTrailing) {
                    Color(white: 0.985)
                        .ignoresSafeArea()

                    VStack(alignment: .leading, spacing: 0) {
                        Text("Calendar")
                            .font(.system(size: 34, weight: .bold))
                            .foregroundStyle(Color.black)
                            .padding(.horizontal, 24)
                            .padding(.top, 10)
                            .padding(.bottom, 14)

                        weekStrip(width: contentWidth)
                            .padding(.horizontal, 24)

                        taskList
                    }
                    .frame(width: proxy.size.width, height: proxy.size.height, alignment: .topLeading)

                    addButton
                        .padding(.trailing, 24)
                        .padding(.bottom, 14)

                    // 点击添加按钮或任务行时，由 ViewModel 的 isEditorPresented 驱动跳转到编辑界面
                    NavigationLink(isActive: $viewModel.isEditorPresented) {
                        TaskEditorView(viewModel: viewModel)
                    } label: {
                        EmptyView()
                    }
                }
            }
            .navigationBarHidden(true)
        }
        .navigationViewStyle(StackNavigationViewStyle())
        .task {
            viewModel.startAutoDemoIfNeeded()
        }
    }

    // MARK: - 周日期条（以周为单位，左右滑动按页切换）

    private func weekStrip(width: CGFloat) -> some View {
        VStack(spacing: 8) {
            HStack(spacing: 0) {
                ForEach(viewModel.weekdaySymbols, id: \.self) { symbol in
                    Text(symbol)
                        .font(.system(size: 11, weight: .medium))
                        .foregroundStyle(Color.gray)
                        .frame(maxWidth: .infinity)
                }
            }

            ScrollView(.horizontal, showsIndicators: false) {
                LazyHStack(spacing: 0) {
                    ForEach(0..<viewModel.weekPageCount, id: \.self) { page in
                        WeekDaysRow(
                            days: viewModel.weekDays(forPage: page),
                            selectedDate: viewModel.selectedDate,
                            onSelect: { viewModel.select(date: $0) }
                        )
                        .frame(width: width)
                        .id(page)
                    }
                }
                .scrollTargetLayout()
            }
            .scrollTargetBehavior(.paging)
            .scrollPosition(id: $viewModel.currentWeekIndex)
            .frame(width: width, height: 52)
            .onChange(of: viewModel.currentWeekIndex) { _, newValue in
                viewModel.weekPageChanged(to: newValue)
            }
        }
        .padding(.vertical, 12)
        .frame(width: width)
        .background(
            RoundedRectangle(cornerRadius: 18)
                .fill(Color(white: 0.955))
        )
    }

    // MARK: - 当天任务列表

    private var taskList: some View {
        let tasks = viewModel.tasksForSelectedDate
        return List {
            if tasks.isEmpty {
                Text("No tasks for this day")
                    .font(.system(size: 14))
                    .foregroundStyle(Color.gray)
                    .frame(maxWidth: .infinity, alignment: .center)
                    .padding(.top, 70)
                    .listRowInsets(EdgeInsets())
                    .listRowSeparator(.hidden)
                    .listRowBackground(Color.clear)
            } else {
                ForEach(tasks.indices, id: \.self) { index in
                    let task = tasks[index]
                    Button {
                        viewModel.openEditEditor(for: task)
                    } label: {
                        TaskRowView(
                            task: task,
                            timeText: viewModel.timeText(for: task.dueDate),
                            remainingText: viewModel.remainingText(for: task.dueDate),
                            isFirst: index == 0,
                            isLast: index == tasks.count - 1
                        )
                    }
                    .buttonStyle(.plain)
                    .listRowInsets(EdgeInsets(top: 0, leading: 24, bottom: 0, trailing: 24))
                    .listRowSeparator(.hidden)
                    .listRowBackground(Color.clear)
                }
            }
        }
        .listStyle(.plain)
        .scrollContentBackground(.hidden)
        .padding(.top, 8)
    }

    private var addButton: some View {
        Button {
            viewModel.openAddEditor()
        } label: {
            Image(systemName: "plus")
                .font(.system(size: 22, weight: .medium))
                .foregroundStyle(Color.white)
                .frame(width: 58, height: 58)
                .background(Color.black, in: Circle())
        }
        .buttonStyle(.plain)
    }
}

/// 一周 7 天的日期行（点击某一天选中它）。
private struct WeekDaysRow: View {
    let days: [Date]
    let selectedDate: Date
    let onSelect: (Date) -> Void

    private let calendar = Calendar.current

    var body: some View {
        HStack(spacing: 0) {
            ForEach(days, id: \.self) { day in
                let isSelected = calendar.isDate(day, inSameDayAs: selectedDate)
                Button {
                    onSelect(day)
                } label: {
                    VStack(spacing: 2) {
                        Text("\(calendar.component(.day, from: day))")
                            .font(.system(size: 16, weight: isSelected ? .semibold : .regular))
                            .foregroundStyle(isSelected ? Color.white : Color.black)
                        Circle()
                            .fill(isSelected ? Color.white : Color.clear)
                            .frame(width: 3, height: 3)
                    }
                    .frame(width: 40, height: 48)
                    .background(
                        RoundedRectangle(cornerRadius: 12)
                            .fill(isSelected ? Color.black : Color.clear)
                    )
                    .frame(maxWidth: .infinity)
                }
                .buttonStyle(.plain)
            }
        }
    }
}

/// 一条任务：左侧时间线（竖线 + 圆点），右侧彩色任务卡片。
private struct TaskRowView: View {
    let task: TaskItem
    let timeText: String
    let remainingText: String
    let isFirst: Bool
    let isLast: Bool

    private let rowHeight: CGFloat = 80
    private let dotCenterY: CGFloat = 24

    var body: some View {
        HStack(alignment: .top, spacing: 10) {
            timelineColumn
            card
        }
        .frame(height: rowHeight, alignment: .top)
    }

    private var timelineColumn: some View {
        ZStack(alignment: .top) {
            if !(isFirst && isLast) {
                Rectangle()
                    .fill(Color.gray.opacity(0.35))
                    .frame(width: 1, height: lineHeight)
                    .padding(.top, isFirst ? dotCenterY : 0)
            }
            Circle()
                .fill(Color(red: 0.22, green: 0.78, blue: 0.47))
                .frame(width: 9, height: 9)
                .padding(.top, dotCenterY - 4.5)
        }
        .frame(width: 10, height: rowHeight, alignment: .top)
    }

    private var lineHeight: CGFloat {
        if isFirst && !isLast { return rowHeight - dotCenterY }
        if isLast && !isFirst { return dotCenterY }
        return rowHeight
    }

    private var card: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(alignment: .firstTextBaseline, spacing: 8) {
                Text(task.title)
                    .font(.system(size: 17, weight: .bold))
                    .foregroundStyle(Color.black)
                    .lineLimit(1)
                Spacer(minLength: 4)
                HStack(spacing: 4) {
                    Image(systemName: "clock")
                        .font(.system(size: 12, weight: .medium))
                    Text(timeText)
                        .font(.system(size: 12, weight: .medium))
                }
                .foregroundStyle(Color.black.opacity(0.85))
            }
            HStack(alignment: .firstTextBaseline, spacing: 8) {
                Text(task.caption)
                    .font(.system(size: 13))
                    .foregroundStyle(Color.black.opacity(0.75))
                    .lineLimit(1)
                Spacer(minLength: 4)
                Text(remainingText)
                    .font(.system(size: 11, weight: .medium))
                    .foregroundStyle(Color.black.opacity(0.55))
                    .lineLimit(1)
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(task.level.color.opacity(task.level.fillOpacity))
        )
        .padding(.vertical, 5)
    }
}

#Preview {
    ContentView()
}
