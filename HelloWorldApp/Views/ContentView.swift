import SwiftUI

///姓名: 卓永  学号: 2315302858

/// 主界面（View 层）：只负责把 ViewModel 给出的状态画出来，并把用户手势交给 ViewModel。
struct ContentView: View {
    @StateObject private var viewModel = TicketViewModel()

    var body: some View {
        GeometryReader { proxy in
            let pageWidth = proxy.size.width
            let cardWidth = min(pageWidth - 72, 350)

            ZStack {
                ForEach(0..<viewModel.tickets.count, id: \.self) { index in
                    let transform = viewModel.transform(for: index, pageWidth: pageWidth)
                    TicketCardView(ticket: viewModel.tickets[index], width: cardWidth)
                        .scaleEffect(transform.scale)
                        .rotation3DEffect(
                            .degrees(transform.rotationY),
                            axis: (x: 0, y: 1, z: 0),
                            anchor: .center,
                            perspective: 0.6
                        )
                        .offset(x: transform.offsetX)
                        .opacity(transform.opacity)
                        .zIndex(transform.zIndex)
                }
            }
            .frame(width: pageWidth, height: proxy.size.height)
            .background(
                Color(red: 0.96, green: 0.96, blue: 0.97)
                    .ignoresSafeArea()
            )
            .onAppear {
                viewModel.updatePageWidth(pageWidth)
            }
            .contentShape(Rectangle())
            .gesture(
                DragGesture(minimumDistance: 6)
                    .onChanged { value in
                        viewModel.dragChanged(translation: value.translation.width)
                    }
                    .onEnded { value in
                        viewModel.dragEnded(
                            translation: value.translation.width,
                            predictedTranslation: value.predictedEndTranslation.width,
                            pageWidth: pageWidth
                        )
                    }
            )
        }
        .task {
            viewModel.startAutoDemoIfNeeded()
        }
    }
}

#Preview {
    ContentView()
}
