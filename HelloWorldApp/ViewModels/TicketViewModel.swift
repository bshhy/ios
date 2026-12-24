import SwiftUI
import Combine

/// 一张卡片在某一时刻的展示变换，由 ViewModel 算好，View 照着用即可。
struct CardTransform {
    var offsetX: CGFloat = 0
    var rotationY: Double = 0
    var scale: CGFloat = 1
    var opacity: Double = 1
    var zIndex: Double = 0
}

/// ViewModel：持有电影票列表、当前页码和拖拽状态，
/// 负责判断"这次滑动要不要翻页"以及每张卡片在牌堆里的位置（业务逻辑）。
final class TicketViewModel: ObservableObject {
    @Published private(set) var tickets: [MovieTicket]
    @Published private(set) var currentIndex: Int = 0
    @Published private(set) var dragTranslation: CGFloat = 0

    private var demoPageWidth: CGFloat = 393
    private var isDemoRunning = false
    private let maxRotation: Double = 30      // 拖拽时最大旋转角度
    private let deckSpacing: CGFloat = 36     // 后面的牌每张向右错开的距离

    init(tickets: [MovieTicket] = MovieTicket.samples) {
        self.tickets = tickets
    }

    var canGoNext: Bool { currentIndex < tickets.count - 1 }
    var canGoPrevious: Bool { currentIndex > 0 }

    // MARK: - 拖拽手势

    func dragChanged(translation: CGFloat) {
        // 已经是第一张还要往右拖、或最后一张还要往左拖时加阻尼，像被橡皮筋拉住
        if (translation > 0 && !canGoPrevious) || (translation < 0 && !canGoNext) {
            dragTranslation = translation * 0.22
        } else {
            dragTranslation = translation
        }
    }

    func dragEnded(translation: CGFloat, predictedTranslation: CGFloat, pageWidth: CGFloat) {
        let threshold = pageWidth * 0.24
        let flickThreshold = pageWidth * 0.5

        let shouldGoNext = canGoNext && (translation < -threshold || predictedTranslation < -flickThreshold)
        let shouldGoPrevious = canGoPrevious && (translation > threshold || predictedTranslation > flickThreshold)

        withAnimation(.spring(response: 0.45, dampingFraction: 0.82)) {
            if shouldGoNext {
                currentIndex += 1
            } else if shouldGoPrevious {
                currentIndex -= 1
            }
            dragTranslation = 0
        }
    }

    // MARK: - 牌堆摆放

    func transform(for index: Int, pageWidth: CGFloat) -> CardTransform {
        let width = max(pageWidth, 1)
        let depth = index - currentIndex
        var transform = CardTransform()

        if depth == 0 {
            // 最前面这张：跟着手指平移，并绕 Y 轴旋转，像把牌翻出去
            let progress = max(-1, min(1, dragTranslation / width))
            transform.offsetX = dragTranslation
            transform.rotationY = Double(progress) * maxRotation
            transform.scale = 1 - abs(progress) * 0.03
            transform.zIndex = 0
        } else if depth > 0 {
            // 后面的牌：一张张往右错开、略微缩小，露出右侧边缘，像一叠扑克牌
            let distance = CGFloat(min(depth, 6))
            transform.offsetX = distance * deckSpacing
            transform.scale = max(0.72, 1 - distance * 0.05)
            transform.zIndex = -Double(depth)
            transform.opacity = depth <= 4 ? 1 : 0
        } else {
            // 已经滑出去的牌：移到屏幕左侧外面并隐藏
            let passed = CGFloat(-depth - 1)
            transform.offsetX = -width * 0.85 - passed * 32
            transform.rotationY = -maxRotation
            transform.scale = 0.92
            transform.opacity = 0
            transform.zIndex = -20
        }
        return transform
    }

    // MARK: - 自动演示

    func updatePageWidth(_ width: CGFloat) {
        guard width > 0 else { return }
        demoPageWidth = width
    }

    /// 仅在 CI 截图时通过环境变量 AUTO_DEMO=1 开启，正常使用不受影响。
    /// 自动模拟"按住 → 向左拖 → 松手翻页"的完整滑动手势，每轮约 4.5 秒。
    func startAutoDemoIfNeeded() {
        guard ProcessInfo.processInfo.environment["AUTO_DEMO"] == "1", !isDemoRunning else { return }
        isDemoRunning = true
        // 稍等一下，确保界面已经把真实屏宽告诉 ViewModel
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) { [weak self] in
            self?.runDemoSwipe()
        }
    }

    private func runDemoSwipe() {
        guard isDemoRunning else { return }
        // 按住并往左拖到 0.55 个屏宽，此时卡片倾斜
        withAnimation(.easeInOut(duration: 0.9)) {
            dragTranslation = -demoPageWidth * 0.55
        }
        // 停留 1.7 秒，方便截图拍到扑克牌倾斜的瞬间
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.6) { [weak self] in
            guard let self, self.isDemoRunning else { return }
            // 松手：翻到下一张；已经是最后一张就回到第一张
            if self.canGoNext {
                withAnimation(.spring(response: 0.45, dampingFraction: 0.82)) {
                    self.currentIndex += 1
                    self.dragTranslation = 0
                }
            } else {
                self.currentIndex = 0
                self.dragTranslation = 0
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) { [weak self] in
                self?.runDemoSwipe()
            }
        }
    }
}
