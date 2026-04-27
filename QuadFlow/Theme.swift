import SwiftUI

struct Theme {
    static let electricBlue = Color(red: 0/255, green: 102/255, blue: 255/255)
    static let deepNavy = Color(red: 10/255, green: 22/255, blue: 40/255)
    static let cyan = Color(red: 0/255, green: 229/255, blue: 255/255)
    static let violet = Color(red: 139/255, green: 92/255, blue: 246/255)
    static let magenta = Color(red: 255/255, green: 0/255, blue: 110/255)
    static let warmYellow = Color(red: 255/255, green: 214/255, blue: 0/255)
    static let lime = Color(red: 170/255, green: 255/255, blue: 0/255)
    static let dimGray = Color(red: 150/255, green: 160/255, blue: 185/255)
    static let cardBg = Color(red: 16/255, green: 32/255, blue: 56/255)

    static func colorFor(_ q: Quadrant) -> Color {
        switch q {
        case .doFirst: return magenta
        case .schedule: return electricBlue
        case .delegate: return warmYellow
        case .eliminate: return dimGray
        }
    }
}
