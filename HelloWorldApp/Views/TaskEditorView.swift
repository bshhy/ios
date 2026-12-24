import SwiftUI

/// 添加 / 修改任务界面（View 层）：
/// 任务标题与任务内容输入框、截止时间 DatePicker、任务等级（Task Color）选择、创建 / 保存按钮。
struct TaskEditorView: View {
    @ObservedObject var viewModel: TaskViewModel

    var body: some View {
        ZStack {
            Color.white
                .ignoresSafeArea()

            VStack(spacing: 0) {
                header
                form
                Spacer(minLength: 0)
                saveButton
            }
        }
        .navigationBarHidden(true)
        .environment(\.locale, Locale(identifier: "en_US"))
    }

    // MARK: - 顶部浅灰圆角区域：返回按钮 + 任务标题输入框

    private var header: some View {
        VStack(alignment: .leading, spacing: 16) {
            Button {
                viewModel.closeEditor()
            } label: {
                HStack(spacing: 8) {
                    Image(systemName: "arrow.left")
                        .font(.system(size: 16, weight: .medium))
                    Text(viewModel.editingTask == nil ? "Add new Task" : "Edit Task")
                        .font(.system(size: 17, weight: .medium))
                }
                .foregroundStyle(Color.black)
            }
            .buttonStyle(.plain)

            TextField("Your Task Title", text: $viewModel.draftTitle)
                .font(.system(size: 17, weight: .semibold))
                .padding(.horizontal, 14)
                .frame(height: 46)
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(Color.white.opacity(0.9))
                )
        }
        .padding(.horizontal, 24)
        .padding(.top, 10)
        .padding(.bottom, 22)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            UnevenRoundedRectangle(bottomLeadingRadius: 28, bottomTrailingRadius: 28)
                .fill(Color(white: 0.945))
                .ignoresSafeArea(edges: .top)
        )
    }

    // MARK: - 任务内容 / 截止时间 / 任务等级

    private var form: some View {
        VStack(alignment: .leading, spacing: 24) {
            VStack(spacing: 4) {
                TextField("Your Task Caption", text: $viewModel.draftCaption)
                    .font(.system(size: 15))
                    .frame(height: 40)
                Rectangle()
                    .fill(Color.gray.opacity(0.22))
                    .frame(height: 1)
            }

            VStack(alignment: .leading, spacing: 12) {
                Text("Timeline")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundStyle(Color.black)
                HStack(spacing: 10) {
                    DatePicker("", selection: $viewModel.draftDueDate, displayedComponents: .date)
                        .labelsHidden()
                        .datePickerStyle(.compact)
                    DatePicker("", selection: $viewModel.draftDueDate, displayedComponents: .hourAndMinute)
                        .labelsHidden()
                        .datePickerStyle(.compact)
                }
                .frame(maxWidth: .infinity)
            }

            VStack(alignment: .leading, spacing: 14) {
                HStack {
                    Text("Task Color")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundStyle(Color.black)
                    Spacer()
                    Text(viewModel.draftLevel.name)
                        .font(.system(size: 13, weight: .medium))
                        .foregroundStyle(Color.gray)
                }
                HStack(spacing: 12) {
                    ForEach(TaskLevel.allCases) { level in
                        Button {
                            viewModel.draftLevel = level
                        } label: {
                            Circle()
                                .fill(level.color.opacity(0.45))
                                .frame(width: 36, height: 36)
                                .overlay {
                                    if viewModel.draftLevel == level {
                                        Circle()
                                            .stroke(Color.black.opacity(0.85), lineWidth: 2)
                                            .padding(-4)
                                    }
                                }
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
        .padding(.horizontal, 24)
        .padding(.top, 22)
    }

    // MARK: - 底部创建 / 保存按钮

    private var saveButton: some View {
        Button {
            viewModel.saveDraft()
        } label: {
            Text(viewModel.editingTask == nil ? "Create Task" : "Save Changes")
                .font(.system(size: 16, weight: .semibold))
                .foregroundStyle(Color.white)
                .frame(maxWidth: .infinity)
                .frame(height: 56)
                .background(Color.black)
                .clipShape(RoundedRectangle(cornerRadius: 20))
        }
        .buttonStyle(.plain)
        .padding(.horizontal, 24)
        .padding(.bottom, 12)
    }
}

#Preview {
    TaskEditorView(viewModel: TaskViewModel())
}
