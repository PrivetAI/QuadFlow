import SwiftUI

struct GridIcon: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        let inset: CGFloat = 2
        let gap: CGFloat = 3
        let w = (rect.width - gap - inset * 2) / 2
        let h = (rect.height - gap - inset * 2) / 2
        p.addRoundedRect(in: CGRect(x: inset, y: inset, width: w, height: h), cornerSize: CGSize(width: 3, height: 3))
        p.addRoundedRect(in: CGRect(x: inset + w + gap, y: inset, width: w, height: h), cornerSize: CGSize(width: 3, height: 3))
        p.addRoundedRect(in: CGRect(x: inset, y: inset + h + gap, width: w, height: h), cornerSize: CGSize(width: 3, height: 3))
        p.addRoundedRect(in: CGRect(x: inset + w + gap, y: inset + h + gap, width: w, height: h), cornerSize: CGSize(width: 3, height: 3))
        return p
    }
}

struct PlusCircleIcon: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        p.addEllipse(in: rect.insetBy(dx: 2, dy: 2))
        let cx = rect.midX
        let cy = rect.midY
        let arm: CGFloat = rect.width * 0.2
        p.move(to: CGPoint(x: cx - arm, y: cy))
        p.addLine(to: CGPoint(x: cx + arm, y: cy))
        p.move(to: CGPoint(x: cx, y: cy - arm))
        p.addLine(to: CGPoint(x: cx, y: cy + arm))
        return p
    }
}

struct ListIcon: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        let inset: CGFloat = 3
        let lineH: CGFloat = 2.5
        let spacing = (rect.height - inset * 2 - lineH * 4) / 3
        for i in 0..<4 {
            let y = inset + CGFloat(i) * (lineH + spacing)
            p.addRoundedRect(in: CGRect(x: inset, y: y, width: 4, height: lineH), cornerSize: CGSize(width: 1, height: 1))
            p.addRoundedRect(in: CGRect(x: inset + 7, y: y, width: rect.width - inset * 2 - 7, height: lineH), cornerSize: CGSize(width: 1, height: 1))
        }
        return p
    }
}

struct ArchiveIcon: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        let inset: CGFloat = 2
        let boxH: CGFloat = 6
        p.addRoundedRect(in: CGRect(x: inset, y: inset, width: rect.width - inset * 2, height: boxH), cornerSize: CGSize(width: 2, height: 2))
        let bodyY = inset + boxH + 2
        let bodyH = rect.height - bodyY - inset
        p.addRoundedRect(in: CGRect(x: inset + 3, y: bodyY, width: rect.width - inset * 2 - 6, height: bodyH), cornerSize: CGSize(width: 2, height: 2))
        let handleW: CGFloat = 8
        let handleY = bodyY + bodyH * 0.35
        p.addRoundedRect(in: CGRect(x: rect.midX - handleW / 2, y: handleY, width: handleW, height: 2.5), cornerSize: CGSize(width: 1, height: 1))
        return p
    }
}

struct ChartIcon: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        let inset: CGFloat = 3
        let barW: CGFloat = (rect.width - inset * 2 - 9) / 4
        let heights: [CGFloat] = [0.5, 0.8, 0.35, 0.65]
        for i in 0..<4 {
            let h = (rect.height - inset * 2) * heights[i]
            let x = inset + CGFloat(i) * (barW + 3)
            let y = rect.height - inset - h
            p.addRoundedRect(in: CGRect(x: x, y: y, width: barW, height: h), cornerSize: CGSize(width: 2, height: 2))
        }
        return p
    }
}

struct GearIcon: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        let center = CGPoint(x: rect.midX, y: rect.midY)
        let outerR = min(rect.width, rect.height) / 2 - 2
        let innerR = outerR * 0.65
        let teeth = 8
        let angleStep = .pi * 2 / Double(teeth)
        let toothWidth = angleStep * 0.35
        for i in 0..<teeth {
            let angle = Double(i) * angleStep
            let a1 = angle - toothWidth
            let a2 = angle + toothWidth
            if i == 0 {
                p.move(to: CGPoint(x: center.x + CGFloat(cos(a1)) * outerR, y: center.y + CGFloat(sin(a1)) * outerR))
            } else {
                p.addLine(to: CGPoint(x: center.x + CGFloat(cos(a1)) * outerR, y: center.y + CGFloat(sin(a1)) * outerR))
            }
            p.addLine(to: CGPoint(x: center.x + CGFloat(cos(a2)) * outerR, y: center.y + CGFloat(sin(a2)) * outerR))
            let midAngle = angle + angleStep * 0.5
            let b1 = midAngle - toothWidth
            let b2 = midAngle + toothWidth
            p.addLine(to: CGPoint(x: center.x + CGFloat(cos(b1)) * innerR, y: center.y + CGFloat(sin(b1)) * innerR))
            p.addLine(to: CGPoint(x: center.x + CGFloat(cos(b2)) * innerR, y: center.y + CGFloat(sin(b2)) * innerR))
        }
        p.closeSubpath()
        p.addEllipse(in: CGRect(x: center.x - innerR * 0.4, y: center.y - innerR * 0.4, width: innerR * 0.8, height: innerR * 0.8))
        return p
    }
}
