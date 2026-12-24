import SwiftUI

///姓名: 卓永  学号: 2315302858

/// 主界面（View 层）：用横向 ScrollView 左右滑动切换多张电影票；
/// 每页是一叠牌，滚动时按这一页偏离屏幕中心的距离绕 Y 轴倾斜，形成扑克牌式的翻页动画。
struct ContentView: View {
    @StateObject private var viewModel = TicketViewModel()

    var body: some View {
        GeometryReader { proxy in
            let pageWidth = max(proxy.size.width, 1)
            let pageHeight = proxy.size.height
            let cardWidth = min(pageWidth - 72, 350)

            ScrollView(.horizontal, showsIndicators: false) {
                LazyHStack(spacing: 0) {
                    ForEach(0..<viewModel.tickets.count, id: \.self) { pageIndex in
                        TicketDeckPage(
                            viewModel: viewModel,
                            pageIndex: pageIndex,
                            cardWidth: cardWidth,
                            pageWidth: pageWidth
                        )
                        .frame(width: pageWidth, height: pageHeight)
                        .id(pageIndex)
                    }
                }
                .scrollTargetLayout()
            }
            .scrollTargetBehavior(.paging)
            .scrollPosition(id: $viewModel.currentIndex)
            .frame(width: pageWidth, height: pageHeight)
            .background(
                Color(red: 0.96, green: 0.96, blue: 0.97)
                    .ignoresSafeArea()
            )
        }
        .task {
            viewModel.startAutoDemoIfNeeded()
        }
    }
}

/// 某一页的牌堆：最前面是当前页这张票，后面依次叠着它后面的票。
/// 整页的 3D 倾斜角度由它在 ScrollView 中相对屏幕中心的位置决定（扑克牌翻页效果）。
private struct TicketDeckPage: View {
    @ObservedObject var viewModel: TicketViewModel
    let pageIndex: Int
    let cardWidth: CGFloat
    let pageWidth: CGFloat

    var body: some View {
        GeometryReader { pageProxy in
            let minX = pageProxy.frame(in: .global).minX
            let progress = Double(minX / pageWidth)

            ZStack {
                ForEach(pageIndex..<viewModel.tickets.count, id: \.self) { cardIndex in
                    let depth = cardIndex - pageIndex
                    TicketCardView(ticket: viewModel.tickets[cardIndex], width: cardWidth)
                        .scaleEffect(viewModel.deckScale(forDepth: depth))
                        .offset(x: viewModel.deckOffsetX(forDepth: depth))
                        .opacity(viewModel.deckOpacity(forDepth: depth))
                        .zIndex(viewModel.deckZIndex(forDepth: depth))
                }
            }
            .frame(width: pageWidth, height: pageProxy.size.height)
            .rotation3DEffect(
                .degrees(viewModel.tiltAngle(forScrollProgress: progress)),
                axis: (x: 0, y: 1, z: 0),
                anchor: .center,
                perspective: 0.55
            )
            .scaleEffect(viewModel.pageScale(forScrollProgress: progress))
        }
    }
}

#Preview {
    ContentView()
}
