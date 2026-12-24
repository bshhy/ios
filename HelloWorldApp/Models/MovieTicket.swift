import Foundation

/// 电影票模型（Model 层）：只描述一张电影票有哪些数据，不包含任何界面代码。
struct MovieTicket: Identifiable, Equatable {
    let id = UUID()
    let cinema: String       // 电影院名称
    let movieTitle: String   // 电影名称
    let posterName: String   // 电影海报对应的图片资源名
    let qrName: String       // 电影票二维码对应的图片资源名
    let hall: String         // 影厅
    let row: String          // 排号
    let seat: String         // 座位号
    let price: String        // 票价
    let date: String         // 日期
    let time: String         // 时间
    let code: String         // 票号
}

extension MovieTicket {
    /// 示例数据：真实项目里这些数据来自网络接口或本地数据库，这里用静态数据模拟。
    /// 每张票的二维码是提前生成好的静态图片，内容为该票的影院、影片、座位、时间与票号。
    static let samples: [MovieTicket] = [
        MovieTicket(cinema: "深圳万象城嘉禾电影院",
                    movieTitle: "星球大战 7",
                    posterName: "poster_starwars",
                    qrName: "qr_starwars",
                    hall: "8", row: "J", seat: "34",
                    price: "¥19.9", date: "23/05/2020", time: "18:45",
                    code: "(10) ABC123 (21) 0001"),
        MovieTicket(cinema: "广州飞扬影城-正佳IMAX店",
                    movieTitle: "利刃出鞘",
                    posterName: "poster_knivesout",
                    qrName: "qr_knivesout",
                    hall: "8", row: "J", seat: "28",
                    price: "¥70.99", date: "23/05/2020", time: "21:10",
                    code: "(10) ABC124 (21) 0002"),
        MovieTicket(cinema: "天娱广场天河电影城",
                    movieTitle: "小丑 2019",
                    posterName: "poster_joker",
                    qrName: "qr_joker",
                    hall: "6", row: "F", seat: "12",
                    price: "¥35.0", date: "24/05/2020", time: "19:30",
                    code: "(10) ABC125 (21) 0003"),
        MovieTicket(cinema: "万达影城（天河店）",
                    movieTitle: "神秘海域",
                    posterName: "poster_uncharted",
                    qrName: "qr_uncharted",
                    hall: "5", row: "H", seat: "21",
                    price: "¥45.0", date: "25/05/2020", time: "20:00",
                    code: "(10) ABC126 (21) 0004"),
        MovieTicket(cinema: "保利国际影城",
                    movieTitle: "好莱坞往事",
                    posterName: "poster_hollywood",
                    qrName: "qr_hollywood",
                    hall: "3", row: "D", seat: "08",
                    price: "¥39.9", date: "26/05/2020", time: "16:20",
                    code: "(10) ABC127 (21) 0005"),
    ]
}
