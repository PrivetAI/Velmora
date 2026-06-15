import SwiftUI

// MARK: - Custom Shape Icons (NO SF Symbols, NO emoji)

struct PawIcon: View {
    var size: CGFloat = 24
    var color: Color = Brand.text
    var body: some View {
        Canvas { ctx, sz in
            let w = sz.width, h = sz.height
            // pad
            let pad = Path(ellipseIn: CGRect(x: w*0.28, y: h*0.45, width: w*0.44, height: w*0.40))
            ctx.fill(pad, with: .color(color))
            // toes
            let toes: [(CGFloat, CGFloat)] = [(0.20,0.30),(0.40,0.18),(0.60,0.18),(0.80,0.30)]
            for (tx, ty) in toes {
                let r = w*0.13
                let p = Path(ellipseIn: CGRect(x: w*tx - r/2, y: h*ty - r/2, width: r, height: r))
                ctx.fill(p, with: .color(color))
            }
        }
        .frame(width: size, height: size)
    }
}

struct DNAIcon: View {
    var size: CGFloat = 24
    var color: Color = Brand.teal
    var body: some View {
        Canvas { ctx, sz in
            let w = sz.width, h = sz.height
            var left = Path(), right = Path()
            let steps = 40
            for i in 0...steps {
                let t = CGFloat(i)/CGFloat(steps)
                let y = t*h
                let xL = w*0.5 + sin(t*CGFloat.pi*3)*w*0.30
                let xR = w*0.5 - sin(t*CGFloat.pi*3)*w*0.30
                if i == 0 { left.move(to: CGPoint(x: xL, y: y)); right.move(to: CGPoint(x: xR, y: y)) }
                else { left.addLine(to: CGPoint(x: xL, y: y)); right.addLine(to: CGPoint(x: xR, y: y)) }
            }
            ctx.stroke(left, with: .color(color), lineWidth: max(1.5, w*0.07))
            ctx.stroke(right, with: .color(color), lineWidth: max(1.5, w*0.07))
            // rungs
            for i in stride(from: 4, to: steps, by: 6) {
                let t = CGFloat(i)/CGFloat(steps)
                let y = t*h
                let xL = w*0.5 + sin(t*CGFloat.pi*3)*w*0.30
                let xR = w*0.5 - sin(t*CGFloat.pi*3)*w*0.30
                var r = Path(); r.move(to: CGPoint(x: xL, y: y)); r.addLine(to: CGPoint(x: xR, y: y))
                ctx.stroke(r, with: .color(color.opacity(0.7)), lineWidth: max(1, w*0.04))
            }
        }
        .frame(width: size, height: size)
    }
}

struct TrophyIcon: View {
    var size: CGFloat = 24
    var color: Color = Brand.gold
    var body: some View {
        Canvas { ctx, sz in
            let w = sz.width, h = sz.height
            var cup = Path()
            cup.move(to: CGPoint(x: w*0.28, y: h*0.12))
            cup.addLine(to: CGPoint(x: w*0.72, y: h*0.12))
            cup.addCurve(to: CGPoint(x: w*0.5, y: h*0.62),
                         control1: CGPoint(x: w*0.72, y: h*0.50),
                         control2: CGPoint(x: w*0.62, y: h*0.62))
            cup.addCurve(to: CGPoint(x: w*0.28, y: h*0.12),
                         control1: CGPoint(x: w*0.38, y: h*0.62),
                         control2: CGPoint(x: w*0.28, y: h*0.50))
            ctx.fill(cup, with: .color(color))
            // handles
            var hL = Path()
            hL.addArc(center: CGPoint(x: w*0.24, y: h*0.26), radius: w*0.12, startAngle: .degrees(40), endAngle: .degrees(320), clockwise: true)
            ctx.stroke(hL, with: .color(color), lineWidth: max(1.5, w*0.06))
            var hR = Path()
            hR.addArc(center: CGPoint(x: w*0.76, y: h*0.26), radius: w*0.12, startAngle: .degrees(220), endAngle: .degrees(140), clockwise: true)
            ctx.stroke(hR, with: .color(color), lineWidth: max(1.5, w*0.06))
            // stem + base
            ctx.fill(Path(CGRect(x: w*0.45, y: h*0.62, width: w*0.10, height: h*0.18)), with: .color(color))
            ctx.fill(Path(roundedRect: CGRect(x: w*0.30, y: h*0.80, width: w*0.40, height: h*0.12), cornerRadius: w*0.03), with: .color(color))
        }
        .frame(width: size, height: size)
    }
}

struct EggIcon: View {
    var size: CGFloat = 24
    var color: Color = Brand.gold
    var spots: Color = Brand.teal
    var body: some View {
        Canvas { ctx, sz in
            let w = sz.width, h = sz.height
            var egg = Path()
            egg.move(to: CGPoint(x: w*0.5, y: h*0.05))
            egg.addCurve(to: CGPoint(x: w*0.5, y: h*0.95),
                         control1: CGPoint(x: w*0.95, y: h*0.40),
                         control2: CGPoint(x: w*0.88, y: h*0.95))
            egg.addCurve(to: CGPoint(x: w*0.5, y: h*0.05),
                         control1: CGPoint(x: w*0.12, y: h*0.95),
                         control2: CGPoint(x: w*0.05, y: h*0.40))
            ctx.fill(egg, with: .color(color))
            for (sx, sy, sr) in [(0.40,0.40,0.08),(0.62,0.55,0.06),(0.45,0.68,0.05)] {
                let p = Path(ellipseIn: CGRect(x: w*CGFloat(sx), y: h*CGFloat(sy), width: w*CGFloat(sr), height: w*CGFloat(sr)))
                ctx.fill(p, with: .color(spots.opacity(0.7)))
            }
        }
        .frame(width: size, height: size)
    }
}

struct ChevronRankIcon: View {
    var size: CGFloat = 24
    var color: Color = Brand.gold
    var count: Int = 3
    var body: some View {
        Canvas { ctx, sz in
            let w = sz.width, h = sz.height
            for i in 0..<count {
                let yOff = CGFloat(i) * h*0.28
                var p = Path()
                p.move(to: CGPoint(x: w*0.15, y: h*0.45 + yOff))
                p.addLine(to: CGPoint(x: w*0.5, y: h*0.18 + yOff))
                p.addLine(to: CGPoint(x: w*0.85, y: h*0.45 + yOff))
                ctx.stroke(p, with: .color(color), lineWidth: max(1.5, w*0.08))
            }
        }
        .frame(width: size, height: size)
    }
}

struct MapIcon: View {
    var size: CGFloat = 24
    var color: Color = Brand.text
    var body: some View {
        Canvas { ctx, sz in
            let w = sz.width, h = sz.height
            var p = Path()
            p.move(to: CGPoint(x: w*0.12, y: h*0.22))
            p.addLine(to: CGPoint(x: w*0.38, y: h*0.12))
            p.addLine(to: CGPoint(x: w*0.62, y: h*0.22))
            p.addLine(to: CGPoint(x: w*0.88, y: h*0.12))
            p.addLine(to: CGPoint(x: w*0.88, y: h*0.78))
            p.addLine(to: CGPoint(x: w*0.62, y: h*0.88))
            p.addLine(to: CGPoint(x: w*0.38, y: h*0.78))
            p.addLine(to: CGPoint(x: w*0.12, y: h*0.88))
            p.closeSubpath()
            ctx.stroke(p, with: .color(color), lineWidth: max(1.5, w*0.07))
            // pin
            let pin = Path(ellipseIn: CGRect(x: w*0.44, y: h*0.40, width: w*0.14, height: w*0.14))
            ctx.fill(pin, with: .color(color))
        }
        .frame(width: size, height: size)
    }
}

struct SwordIcon: View {
    var size: CGFloat = 24
    var color: Color = Brand.text
    var body: some View {
        Canvas { ctx, sz in
            let w = sz.width, h = sz.height
            var blade = Path()
            blade.move(to: CGPoint(x: w*0.5, y: h*0.10))
            blade.addLine(to: CGPoint(x: w*0.60, y: h*0.20))
            blade.addLine(to: CGPoint(x: w*0.58, y: h*0.62))
            blade.addLine(to: CGPoint(x: w*0.42, y: h*0.62))
            blade.addLine(to: CGPoint(x: w*0.40, y: h*0.20))
            blade.closeSubpath()
            ctx.fill(blade, with: .color(color))
            ctx.fill(Path(CGRect(x: w*0.28, y: h*0.62, width: w*0.44, height: h*0.07)), with: .color(color))
            ctx.fill(Path(CGRect(x: w*0.46, y: h*0.69, width: w*0.08, height: h*0.20)), with: .color(color))
        }
        .frame(width: size, height: size)
    }
}

struct HomeIcon: View {
    var size: CGFloat = 24
    var color: Color = Brand.text
    var body: some View {
        Canvas { ctx, sz in
            let w = sz.width, h = sz.height
            var roof = Path()
            roof.move(to: CGPoint(x: w*0.5, y: h*0.12))
            roof.addLine(to: CGPoint(x: w*0.90, y: h*0.45))
            roof.addLine(to: CGPoint(x: w*0.10, y: h*0.45))
            roof.closeSubpath()
            ctx.fill(roof, with: .color(color))
            ctx.fill(Path(roundedRect: CGRect(x: w*0.22, y: h*0.45, width: w*0.56, height: h*0.40), cornerRadius: w*0.03), with: .color(color))
            ctx.fill(Path(CGRect(x: w*0.42, y: h*0.62, width: w*0.16, height: h*0.23)), with: .color(Brand.bg))
        }
        .frame(width: size, height: size)
    }
}

struct GearIcon: View {
    var size: CGFloat = 24
    var color: Color = Brand.text
    var body: some View {
        Canvas { ctx, sz in
            let w = sz.width, h = sz.height
            let cx = w/2, cy = h/2
            let teeth = 8
            var gear = Path()
            for i in 0..<(teeth*2) {
                let ang = CGFloat(i) / CGFloat(teeth*2) * .pi * 2
                let r = (i % 2 == 0) ? w*0.45 : w*0.32
                let pt = CGPoint(x: cx + cos(ang)*r, y: cy + sin(ang)*r)
                if i == 0 { gear.move(to: pt) } else { gear.addLine(to: pt) }
            }
            gear.closeSubpath()
            ctx.fill(gear, with: .color(color))
            ctx.fill(Path(ellipseIn: CGRect(x: cx-w*0.14, y: cy-w*0.14, width: w*0.28, height: w*0.28)), with: .color(Brand.bg))
        }
        .frame(width: size, height: size)
    }
}

struct CoinIcon: View {
    var size: CGFloat = 18
    var color: Color = Brand.gold
    var body: some View {
        Canvas { ctx, sz in
            let w = sz.width
            ctx.fill(Path(ellipseIn: CGRect(x: 0, y: 0, width: w, height: w)), with: .color(color))
            ctx.fill(Path(ellipseIn: CGRect(x: w*0.16, y: w*0.16, width: w*0.68, height: w*0.68)), with: .color(Brand.goldDeep))
        }
        .frame(width: size, height: size)
    }
}

struct EssenceIcon: View {
    var size: CGFloat = 18
    var color: Color = Brand.teal
    var body: some View {
        Canvas { ctx, sz in
            let w = sz.width, h = sz.height
            var d = Path()
            d.move(to: CGPoint(x: w*0.5, y: h*0.05))
            d.addCurve(to: CGPoint(x: w*0.5, y: h*0.95),
                       control1: CGPoint(x: w*1.0, y: h*0.55),
                       control2: CGPoint(x: w*0.65, y: h*0.95))
            d.addCurve(to: CGPoint(x: w*0.5, y: h*0.05),
                       control1: CGPoint(x: w*0.35, y: h*0.95),
                       control2: CGPoint(x: w*0.0, y: h*0.55))
            ctx.fill(d, with: .color(color))
            ctx.fill(Path(ellipseIn: CGRect(x: w*0.30, y: h*0.50, width: w*0.18, height: w*0.18)), with: .color(.white.opacity(0.5)))
        }
        .frame(width: size, height: size)
    }
}

struct LPIcon: View {
    var size: CGFloat = 18
    var color: Color = Brand.teal
    var body: some View {
        Canvas { ctx, sz in
            let w = sz.width, h = sz.height
            let cx = w/2, cy = h/2
            var star = Path()
            for i in 0..<10 {
                let ang = CGFloat(i)/10 * .pi*2 - .pi/2
                let r = (i % 2 == 0) ? w*0.48 : w*0.22
                let pt = CGPoint(x: cx+cos(ang)*r, y: cy+sin(ang)*r)
                if i == 0 { star.move(to: pt) } else { star.addLine(to: pt) }
            }
            star.closeSubpath()
            ctx.fill(star, with: .color(color))
        }
        .frame(width: size, height: size)
    }
}

struct LockIcon: View {
    var size: CGFloat = 24
    var color: Color = Brand.textDim
    var body: some View {
        Canvas { ctx, sz in
            let w = sz.width, h = sz.height
            var shackle = Path()
            shackle.addArc(center: CGPoint(x: w*0.5, y: h*0.40), radius: w*0.20, startAngle: .degrees(180), endAngle: .degrees(0), clockwise: false)
            ctx.stroke(shackle, with: .color(color), lineWidth: max(1.5, w*0.08))
            ctx.fill(Path(roundedRect: CGRect(x: w*0.24, y: h*0.40, width: w*0.52, height: h*0.42), cornerRadius: w*0.06), with: .color(color))
        }
        .frame(width: size, height: size)
    }
}

struct CheckIcon: View {
    var size: CGFloat = 20
    var color: Color = Brand.good
    var body: some View {
        Canvas { ctx, sz in
            let w = sz.width, h = sz.height
            var p = Path()
            p.move(to: CGPoint(x: w*0.18, y: h*0.52))
            p.addLine(to: CGPoint(x: w*0.42, y: h*0.76))
            p.addLine(to: CGPoint(x: w*0.84, y: h*0.24))
            ctx.stroke(p, with: .color(color), lineWidth: max(1.8, w*0.11))
        }
        .frame(width: size, height: size)
    }
}

struct XIcon: View {
    var size: CGFloat = 18
    var color: Color = Brand.textDim
    var body: some View {
        Canvas { ctx, sz in
            let w = sz.width, h = sz.height
            var p = Path()
            p.move(to: CGPoint(x: w*0.22, y: h*0.22)); p.addLine(to: CGPoint(x: w*0.78, y: h*0.78))
            p.move(to: CGPoint(x: w*0.78, y: h*0.22)); p.addLine(to: CGPoint(x: w*0.22, y: h*0.78))
            ctx.stroke(p, with: .color(color), lineWidth: max(1.5, w*0.10))
        }
        .frame(width: size, height: size)
    }
}

struct ChevronRight: View {
    var size: CGFloat = 14
    var color: Color = Brand.textDim
    var body: some View {
        Canvas { ctx, sz in
            let w = sz.width, h = sz.height
            var p = Path()
            p.move(to: CGPoint(x: w*0.35, y: h*0.20))
            p.addLine(to: CGPoint(x: w*0.65, y: h*0.50))
            p.addLine(to: CGPoint(x: w*0.35, y: h*0.80))
            ctx.stroke(p, with: .color(color), lineWidth: max(1.5, w*0.12))
        }
        .frame(width: size, height: size)
    }
}

struct ScrollIcon: View {
    var size: CGFloat = 24
    var color: Color = Brand.text
    var body: some View {
        Canvas { ctx, sz in
            let w = sz.width, h = sz.height
            ctx.fill(Path(roundedRect: CGRect(x: w*0.22, y: h*0.12, width: w*0.56, height: h*0.76), cornerRadius: w*0.05), with: .color(color))
            for i in 0..<3 {
                let y = h*0.30 + CGFloat(i)*h*0.16
                ctx.fill(Path(CGRect(x: w*0.32, y: y, width: w*0.36, height: h*0.05)), with: .color(Brand.bg))
            }
        }
        .frame(width: size, height: size)
    }
}

struct BookIcon: View {
    var size: CGFloat = 24
    var color: Color = Brand.text
    var body: some View {
        Canvas { ctx, sz in
            let w = sz.width, h = sz.height
            ctx.fill(Path(roundedRect: CGRect(x: w*0.16, y: h*0.18, width: w*0.32, height: h*0.64), cornerRadius: w*0.03), with: .color(color))
            ctx.fill(Path(roundedRect: CGRect(x: w*0.52, y: h*0.18, width: w*0.32, height: h*0.64), cornerRadius: w*0.03), with: .color(color.opacity(0.8)))
            ctx.fill(Path(CGRect(x: w*0.48, y: h*0.18, width: w*0.04, height: h*0.64)), with: .color(Brand.bg))
        }
        .frame(width: size, height: size)
    }
}

struct MedalIcon: View {
    var size: CGFloat = 24
    var color: Color = Brand.gold
    var body: some View {
        Canvas { ctx, sz in
            let w = sz.width, h = sz.height
            ctx.fill(Path(ellipseIn: CGRect(x: w*0.28, y: h*0.36, width: w*0.44, height: w*0.44)), with: .color(color))
            ctx.fill(Path(ellipseIn: CGRect(x: w*0.36, y: h*0.44, width: w*0.28, height: w*0.28)), with: .color(Brand.goldDeep))
            var ribbon = Path()
            ribbon.move(to: CGPoint(x: w*0.40, y: h*0.10)); ribbon.addLine(to: CGPoint(x: w*0.48, y: h*0.40)); ribbon.addLine(to: CGPoint(x: w*0.34, y: h*0.40)); ribbon.closeSubpath()
            ctx.fill(ribbon, with: .color(Brand.teal))
            var ribbon2 = Path()
            ribbon2.move(to: CGPoint(x: w*0.60, y: h*0.10)); ribbon2.addLine(to: CGPoint(x: w*0.66, y: h*0.40)); ribbon2.addLine(to: CGPoint(x: w*0.52, y: h*0.40)); ribbon2.closeSubpath()
            ctx.fill(ribbon2, with: .color(Brand.teal))
        }
        .frame(width: size, height: size)
    }
}

struct ChartIcon: View {
    var size: CGFloat = 24
    var color: Color = Brand.text
    var body: some View {
        Canvas { ctx, sz in
            let w = sz.width, h = sz.height
            let heights: [CGFloat] = [0.4, 0.7, 0.5, 0.85]
            for (i, bh) in heights.enumerated() {
                let x = w*0.16 + CGFloat(i)*w*0.20
                ctx.fill(Path(roundedRect: CGRect(x: x, y: h*(0.85-bh*0.7), width: w*0.13, height: h*bh*0.7), cornerRadius: w*0.02), with: .color(color))
            }
        }
        .frame(width: size, height: size)
    }
}

struct PlusIcon: View {
    var size: CGFloat = 18
    var color: Color = Brand.text
    var body: some View {
        Canvas { ctx, sz in
            let w = sz.width, h = sz.height
            ctx.fill(Path(roundedRect: CGRect(x: w*0.44, y: h*0.15, width: w*0.12, height: h*0.70), cornerRadius: w*0.04), with: .color(color))
            ctx.fill(Path(roundedRect: CGRect(x: w*0.15, y: h*0.44, width: w*0.70, height: h*0.12), cornerRadius: w*0.04), with: .color(color))
        }
        .frame(width: size, height: size)
    }
}
