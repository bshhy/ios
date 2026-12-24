import SwiftUI

/// 单张电影票卡片（View 层）：票面形状、电影院与电影名、海报、两行信息、撕票虚线、二维码。
struct TicketCardView: View {
    let ticket: MovieTicket
    let width: CGFloat

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            // 顶部：电影院名称 + 电影名称
            VStack(alignment: .leading, spacing: 4) {
                Text(ticket.cinema)
                    .font(.system(size: 13))
                    .foregroundStyle(Color.gray)
                Text(ticket.movieTitle)
                    .font(.system(size: 25, weight: .bold))
                    .foregroundStyle(Color.black)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
            }
            .padding(.horizontal, 20)
            .padding(.top, 24)
            .padding(.bottom, 12)

            // 电影海报（通栏铺满）
            Image(ticket.posterName)
                .resizable()
                .scaledToFill()
                .frame(width: width, height: width * 0.58)
                .clipped()

            // 第一行信息：影厅 / 排号 / 座位
            HStack(alignment: .top, spacing: 0) {
                infoColumn(title: "影厅", value: ticket.hall, valueSize: 24)
                infoColumn(title: "排号", value: ticket.row, valueSize: 24)
                infoColumn(title: "座位", value: ticket.seat, valueSize: 24)
            }
            .padding(.horizontal, 14)
            .padding(.top, 14)

            // 第二行信息：价格 / 日期 / 时间
            HStack(alignment: .top, spacing: 0) {
                infoColumn(title: "价格", value: ticket.price, valueSize: 14)
                infoColumn(title: "日期", value: ticket.date, valueSize: 14)
                infoColumn(title: "时间", value: ticket.time, valueSize: 14)
            }
            .padding(.horizontal, 14)
            .padding(.top, 12)

            // 撕票虚线
            DashedLine()
                .stroke(Color.gray.opacity(0.5), style: StrokeStyle(lineWidth: 1, dash: [4, 4]))
                .frame(height: 1)
                .padding(.horizontal, 16)
                .padding(.top, 14)

            // 电影票二维码（实验提供的静态图片，内容为该票的影院/影片/座位/时间/票号）
            VStack(spacing: 6) {
                Image(ticket.qrName)
                    .interpolation(.none)
                    .resizable()
                    .scaledToFit()
                    .frame(width: width * 0.29, height: width * 0.29)
                Text(ticket.code)
                    .font(.system(size: 10, design: .monospaced))
                    .foregroundStyle(Color.black.opacity(0.8))
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
            }
            .frame(maxWidth: .infinity)
            .padding(.top, 10)
            .padding(.bottom, 14)
        }
        .frame(width: width)
        .background(
            TicketShape(cornerRadius: 18, notchRadius: 11)
                .fill(Color.white)
                .shadow(color: Color.black.opacity(0.13), radius: 14, x: 0, y: 8)
        )
        .overlay(
            TicketShape(cornerRadius: 18, notchRadius: 11)
                .stroke(Color.black.opacity(0.05), lineWidth: 1)
        )
    }

    private func infoColumn(title: String, value: String, valueSize: CGFloat) -> some View {
        VStack(spacing: 3) {
            Text(title)
                .font(.system(size: 12))
                .foregroundStyle(Color.gray)
            Text(value)
                .font(.system(size: valueSize, weight: .bold))
                .foregroundStyle(Color.black)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
        }
        .frame(maxWidth: .infinity)
    }
}

/// 电影票外轮廓：圆角矩形 + 上、下边缘正中各挖一个半圆缺口。
struct TicketShape: Shape {
    var cornerRadius: CGFloat = 18
    var notchRadius: CGFloat = 11

    func path(in rect: CGRect) -> Path {
        let r = min(cornerRadius, min(rect.width, rect.height) / 2)
        let nr = notchRadius
        let cx = rect.midX
        var path = Path()

        // 上边：左上角 -> 顶部缺口
        path.move(to: CGPoint(x: rect.minX + r, y: rect.minY))
        path.addLine(to: CGPoint(x: cx - nr, y: rect.minY))
        path.addArc(center: CGPoint(x: cx, y: rect.minY), radius: nr,
                    startAngle: .degrees(180), endAngle: .degrees(0), clockwise: true)
        // 上边 -> 右上角
        path.addLine(to: CGPoint(x: rect.maxX - r, y: rect.minY))
        path.addArc(center: CGPoint(x: rect.maxX - r, y: rect.minY + r), radius: r,
                    startAngle: .degrees(-90), endAngle: .degrees(0), clockwise: false)
        // 右边 -> 右下角
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY - r))
        path.addArc(center: CGPoint(x: rect.maxX - r, y: rect.maxY - r), radius: r,
                    startAngle: .degrees(0), endAngle: .degrees(90), clockwise: false)
        // 下边：右下角 -> 底部缺口
        path.addLine(to: CGPoint(x: cx + nr, y: rect.maxY))
        path.addArc(center: CGPoint(x: cx, y: rect.maxY), radius: nr,
                    startAngle: .degrees(0), endAngle: .degrees(180), clockwise: true)
        // 下边 -> 左下角
        path.addLine(to: CGPoint(x: rect.minX + r, y: rect.maxY))
        path.addArc(center: CGPoint(x: rect.minX + r, y: rect.maxY - r), radius: r,
                    startAngle: .degrees(90), endAngle: .degrees(180), clockwise: false)
        // 左边 -> 左上角
        path.addLine(to: CGPoint(x: rect.minX, y: rect.minY + r))
        path.addArc(center: CGPoint(x: rect.minX + r, y: rect.minY + r), radius: r,
                    startAngle: .degrees(180), endAngle: .degrees(270), clockwise: false)
        path.closeSubpath()
        return path
    }
}

/// 一条水平线，用来画撕票虚线。
struct DashedLine: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.minX, y: rect.midY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.midY))
        return path
    }
}
