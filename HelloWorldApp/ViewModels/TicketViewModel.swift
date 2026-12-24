import SwiftUI
import Combine

/// ViewModel：持有电影票数据，提供
/// 1）同一页里牌堆的叠放参数；2）翻页时按滚动进度计算的 3D 倾斜参数；3）CI 自动演示。
final class TicketViewModel: ObservableObject {
    @Published private(set) var tickets: [MovieTicket]
    /// 当前停在第几页，同时直接绑定给 ScrollView 的滚动位置
    @Published var currentIndex: Int? = 0

    private var demoTimer: Timer?
    private var isDemoRunning = false

    private let deckSpacing: CGFloat = 36     // 后面的牌每张向右错开的距离
    private let maxTilt: Double = 32          // 翻页时最大 3D 倾斜角度

    init(tickets: [MovieTicket] = MovieTicket.samples) {
        self.tickets = tickets
    }

    // MARK: - 一叠牌的叠放参数（同一页内，前面的牌在最上层，后面的依次往右、缩小）

    func deckOffsetX(forDepth depth: Int) -> CGFloat {
        CGFloat(min(depth, 4)) * deckSpacing
    }

    func deckScale(forDepth depth: Int) -> CGFloat {
        max(0.72, 1 - 0.05 * CGFloat(min(depth, 4)))
    }

    func deckOpacity(forDepth depth: Int) -> Double {
        depth <= 4 ? 1 : 0
    }

    func deckZIndex(forDepth depth: Int) -> Double {
        -Double(depth)
    }

    // MARK: - 翻页动画参数（扑克牌效果：由 ScrollView 滚动进度驱动）

    /// progress：当前页相对屏幕中心的偏移比例，居中为 0，向左滑出为负，从右侧进入为正。
    func tiltAngle(forScrollProgress progress: Double) -> Double {
        let clamped = max(-1.2, min(1.2, progress))
        return clamped * maxTilt
    }

    func pageScale(forScrollProgress progress: Double) -> CGFloat {
        let clamped = max(-1, min(1, progress))
        return 1 - abs(clamped) * 0.04
    }

    // MARK: - 自动演示

    /// 仅在 CI 截图时通过环境变量 AUTO_DEMO=1 开启，正常使用不受影响。
    /// 每隔 3.2 秒自动滚动到下一张，动画放慢到 1.6 秒，方便截图捕捉翻页过程中的倾斜效果。
    func startAutoDemoIfNeeded() {
        guard ProcessInfo.processInfo.environment["AUTO_DEMO"] == "1", !isDemoRunning else { return }
        isDemoRunning = true
        demoTimer = Timer.scheduledTimer(withTimeInterval: 3.2, repeats: true) { [weak self] _ in
            DispatchQueue.main.async {
                guard let self, self.isDemoRunning else { return }
                let index = self.currentIndex ?? 0
                if index < self.tickets.count - 1 {
                    withAnimation(.easeInOut(duration: 1.6)) {
                        self.currentIndex = index + 1
                    }
                } else {
                    self.currentIndex = 0
                }
            }
        }
    }

    deinit {
        demoTimer?.invalidate()
    }
}
