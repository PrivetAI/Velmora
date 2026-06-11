import SwiftUI

// MARK: - Gene-driven palette
enum GenePalette {
    // 6 body color options per gene value.
    static let colors: [Color] = [
        Color(red: 0.78, green: 0.45, blue: 0.32),
        Color(red: 0.42, green: 0.62, blue: 0.78),
        Color(red: 0.55, green: 0.72, blue: 0.40),
        Color(red: 0.72, green: 0.55, blue: 0.78),
        Color(red: 0.86, green: 0.70, blue: 0.32),
        Color(red: 0.50, green: 0.52, blue: 0.58),
    ]
    static let patterns = ["Plain", "Striped", "Spotted", "Banded", "Mottled", "Crest"]

    static func color(_ idx: Int) -> Color { colors[((idx % colors.count) + colors.count) % colors.count] }
    static func patternName(_ idx: Int) -> String { patterns[((idx % patterns.count) + patterns.count) % patterns.count] }
}

// MARK: - Beast portrait (custom Shape silhouette + gene overlays)
struct BeastPortrait: View {
    let beast: Beast
    var size: CGFloat = 100

    var bodyColor: Color { GenePalette.color(beast.genotype.phenotypeColor) }
    var patternIdx: Int { beast.genotype.phenotypePattern % GenePalette.patterns.count }
    var accent: Color { beast.affinity.color }

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(LinearGradient(colors: [Brand.cardRaised, Brand.card], startPoint: .top, endPoint: .bottom))
            GeometryReader { geo in
                let s = min(geo.size.width, geo.size.height)
                Canvas { ctx, _ in
                    drawSilhouette(ctx: ctx, side: s,
                                   shape: beast.species.bodyShape,
                                   body: bodyColor, accent: accent,
                                   pattern: patternIdx, prime: beast.genotype.isPrime)
                }
                .frame(width: s, height: s)
                .position(x: geo.size.width/2, y: geo.size.height/2)
            }
            if beast.genotype.isPrime {
                VStack {
                    HStack {
                        Spacer()
                        Text("PRIME")
                            .font(.system(size: max(8, size*0.10), weight: .black, design: .rounded))
                            .foregroundColor(Brand.bg)
                            .padding(.horizontal, 5).padding(.vertical, 2)
                            .background(Capsule().fill(Brand.gold))
                            .padding(4)
                    }
                    Spacer()
                }
            }
        }
        .frame(width: size, height: size)
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
    }
}

// MARK: - Silhouette drawing per body family
func drawSilhouette(ctx: GraphicsContext, side s: CGFloat, shape: BodyShape, body: Color, accent: Color, pattern: Int, prime: Bool) {
    let w = s, h = s
    func rect(_ x: CGFloat,_ y: CGFloat,_ rw: CGFloat,_ rh: CGFloat) -> CGRect {
        CGRect(x: w*x, y: h*y, width: w*rw, height: h*rh)
    }
    func ell(_ x: CGFloat,_ y: CGFloat,_ rw: CGFloat,_ rh: CGFloat) -> Path { Path(ellipseIn: rect(x,y,rw,rh)) }
    func fill(_ p: Path,_ c: Color) { ctx.fill(p, with: .color(c)) }

    let dark = body.opacity(0.55)
    let belly = body.opacity(0.78)

    // Background glow disc
    fill(ell(0.10,0.10,0.80,0.80), accent.opacity(prime ? 0.22 : 0.12))

    switch shape {
    case .feline, .lynx, .canine, .hound:
        // Quadruped head + body
        fill(ell(0.20,0.45,0.55,0.35), body)            // body
        fill(ell(0.55,0.28,0.34,0.34), body)            // head
        // ears
        var ear = Path(); ear.move(to: CGPoint(x: w*0.60, y: h*0.30)); ear.addLine(to: CGPoint(x: w*0.56, y: h*0.16)); ear.addLine(to: CGPoint(x: w*0.70, y: h*0.26)); ear.closeSubpath(); fill(ear, dark)
        var ear2 = Path(); ear2.move(to: CGPoint(x: w*0.80, y: h*0.30)); ear2.addLine(to: CGPoint(x: w*0.86, y: h*0.16)); ear2.addLine(to: CGPoint(x: w*0.74, y: h*0.26)); ear2.closeSubpath(); fill(ear2, dark)
        fill(ell(0.22,0.70,0.10,0.16), dark)            // legs
        fill(ell(0.55,0.70,0.10,0.16), dark)
        // tail
        var tail = Path(); tail.move(to: CGPoint(x: w*0.20, y: h*0.55)); tail.addQuadCurve(to: CGPoint(x: w*0.06, y: h*0.40), control: CGPoint(x: w*0.04, y: h*0.62)); fill(tail.strokedPath(.init(lineWidth: w*0.06, lineCap: .round)), body)
        fill(ell(0.62,0.38,0.06,0.07), .black.opacity(0.7))  // eye
        fill(ell(0.78,0.38,0.06,0.07), .black.opacity(0.7))

    case .ursine, .boar, .ram, .stag:
        fill(ell(0.18,0.40,0.62,0.42), body)
        fill(ell(0.58,0.30,0.32,0.30), body)
        fill(ell(0.20,0.72,0.12,0.16), dark)
        fill(ell(0.60,0.72,0.12,0.16), dark)
        if shape == .ram || shape == .stag {
            var horn = Path(); horn.addArc(center: CGPoint(x: w*0.60, y: h*0.28), radius: w*0.14, startAngle: .degrees(200), endAngle: .degrees(20), clockwise: false); fill(horn.strokedPath(.init(lineWidth: w*0.05, lineCap: .round)), accent)
            var horn2 = Path(); horn2.addArc(center: CGPoint(x: w*0.84, y: h*0.28), radius: w*0.14, startAngle: .degrees(340), endAngle: .degrees(160), clockwise: true); fill(horn2.strokedPath(.init(lineWidth: w*0.05, lineCap: .round)), accent)
        }
        fill(ell(0.66,0.36,0.06,0.07), .black.opacity(0.7))

    case .raptor, .owl, .hawk, .bat:
        fill(ell(0.34,0.30,0.32,0.50), body)            // body
        fill(ell(0.36,0.18,0.28,0.24), body)            // head
        // wings
        var wing = Path(); wing.move(to: CGPoint(x: w*0.34, y: h*0.42)); wing.addQuadCurve(to: CGPoint(x: w*0.06, y: h*0.36), control: CGPoint(x: w*0.10, y: h*0.62)); wing.addLine(to: CGPoint(x: w*0.34, y: h*0.56)); wing.closeSubpath(); fill(wing, dark)
        var wing2 = Path(); wing2.move(to: CGPoint(x: w*0.66, y: h*0.42)); wing2.addQuadCurve(to: CGPoint(x: w*0.94, y: h*0.36), control: CGPoint(x: w*0.90, y: h*0.62)); wing2.addLine(to: CGPoint(x: w*0.66, y: h*0.56)); wing2.closeSubpath(); fill(wing2, dark)
        if shape == .raptor || shape == .hawk {
            var beak = Path(); beak.move(to: CGPoint(x: w*0.40, y: h*0.30)); beak.addLine(to: CGPoint(x: w*0.30, y: h*0.34)); beak.addLine(to: CGPoint(x: w*0.42, y: h*0.38)); beak.closeSubpath(); fill(beak, accent)
        }
        fill(ell(0.42,0.24,0.06,0.07), .black.opacity(0.7))
        fill(ell(0.54,0.24,0.06,0.07), .black.opacity(0.7))

    case .serpent, .eel:
        var snake = Path()
        snake.move(to: CGPoint(x: w*0.15, y: h*0.75))
        snake.addCurve(to: CGPoint(x: w*0.70, y: h*0.30), control1: CGPoint(x: w*0.40, y: h*0.85), control2: CGPoint(x: w*0.40, y: h*0.20))
        fill(snake.strokedPath(.init(lineWidth: w*0.14, lineCap: .round)), body)
        fill(ell(0.62,0.22,0.22,0.20), body)            // head
        fill(ell(0.68,0.28,0.05,0.06), .black.opacity(0.7))

    case .fish:
        fill(ell(0.20,0.38,0.50,0.30), body)
        var tail = Path(); tail.move(to: CGPoint(x: w*0.20, y: h*0.53)); tail.addLine(to: CGPoint(x: w*0.06, y: h*0.38)); tail.addLine(to: CGPoint(x: w*0.06, y: h*0.68)); tail.closeSubpath(); fill(tail, dark)
        var fin = Path(); fin.move(to: CGPoint(x: w*0.40, y: h*0.38)); fin.addLine(to: CGPoint(x: w*0.50, y: h*0.22)); fin.addLine(to: CGPoint(x: w*0.58, y: h*0.40)); fin.closeSubpath(); fill(fin, dark)
        fill(ell(0.60,0.46,0.06,0.07), .black.opacity(0.7))

    case .crustacean, .beetle:
        fill(ell(0.28,0.34,0.44,0.42), body)            // shell
        fill(ell(0.34,0.40,0.32,0.30), belly)
        // claws/legs
        var claw = Path(); claw.addArc(center: CGPoint(x: w*0.24, y: h*0.40), radius: w*0.10, startAngle: .degrees(60), endAngle: .degrees(300), clockwise: false); fill(claw.strokedPath(.init(lineWidth: w*0.05)), dark)
        var claw2 = Path(); claw2.addArc(center: CGPoint(x: w*0.76, y: h*0.40), radius: w*0.10, startAngle: .degrees(240), endAngle: .degrees(120), clockwise: true); fill(claw2.strokedPath(.init(lineWidth: w*0.05)), dark)
        fill(ell(0.40,0.30,0.05,0.06), .black.opacity(0.7))
        fill(ell(0.55,0.30,0.05,0.06), .black.opacity(0.7))

    case .frog, .toad, .turtle, .slug:
        fill(ell(0.22,0.45,0.56,0.34), body)            // wide body
        if shape == .turtle { fill(ell(0.30,0.36,0.40,0.34), dark) } // shell
        fill(ell(0.20,0.40,0.18,0.16), body)            // head bulge left
        fill(ell(0.24,0.42,0.05,0.06), .black.opacity(0.7))
        fill(ell(0.32,0.42,0.05,0.06), .black.opacity(0.7))

    case .rodent, .imp, .sprite, .wisp, .moth:
        fill(ell(0.32,0.40,0.36,0.42), body)
        fill(ell(0.36,0.24,0.28,0.26), body)            // head
        var ear = Path(); ear.move(to: CGPoint(x: w*0.40, y: h*0.26)); ear.addLine(to: CGPoint(x: w*0.34, y: h*0.10)); ear.addLine(to: CGPoint(x: w*0.50, y: h*0.22)); ear.closeSubpath(); fill(ear, dark)
        var ear2 = Path(); ear2.move(to: CGPoint(x: w*0.60, y: h*0.26)); ear2.addLine(to: CGPoint(x: w*0.66, y: h*0.10)); ear2.addLine(to: CGPoint(x: w*0.50, y: h*0.22)); ear2.closeSubpath(); fill(ear2, dark)
        if shape == .moth {
            fill(ell(0.10,0.40,0.24,0.30), accent.opacity(0.6))
            fill(ell(0.66,0.40,0.24,0.30), accent.opacity(0.6))
        }
        fill(ell(0.42,0.30,0.05,0.06), .black.opacity(0.7))
        fill(ell(0.54,0.30,0.05,0.06), .black.opacity(0.7))

    case .drake, .mantis:
        fill(ell(0.26,0.42,0.42,0.38), body)
        fill(ell(0.56,0.28,0.30,0.28), body)
        var wing = Path(); wing.move(to: CGPoint(x: w*0.40, y: h*0.40)); wing.addQuadCurve(to: CGPoint(x: w*0.20, y: h*0.18), control: CGPoint(x: w*0.10, y: h*0.40)); wing.addLine(to: CGPoint(x: w*0.42, y: h*0.30)); wing.closeSubpath(); fill(wing, dark)
        var tail = Path(); tail.move(to: CGPoint(x: w*0.26, y: h*0.58)); tail.addQuadCurve(to: CGPoint(x: w*0.08, y: h*0.74), control: CGPoint(x: w*0.10, y: h*0.56)); fill(tail.strokedPath(.init(lineWidth: w*0.06, lineCap: .round)), body)
        fill(ell(0.64,0.36,0.06,0.07), .black.opacity(0.7))

    case .golem:
        fill(Path(rect(0.28,0.30,0.44,0.50)), body)
        fill(Path(rect(0.34,0.18,0.32,0.20)), body)     // head block
        fill(Path(rect(0.20,0.36,0.10,0.30)), dark)     // arms
        fill(Path(rect(0.70,0.36,0.10,0.30)), dark)
        fill(Path(rect(0.40,0.24,0.07,0.07)), accent)   // eye
        fill(Path(rect(0.53,0.24,0.07,0.07)), accent)

    case .jelly:
        var dome = Path(); dome.addArc(center: CGPoint(x: w*0.5, y: h*0.45), radius: w*0.26, startAngle: .degrees(180), endAngle: .degrees(0), clockwise: false); dome.closeSubpath(); fill(dome, body.opacity(0.8))
        for i in 0..<4 {
            let x = 0.34 + CGFloat(i)*0.11
            var t = Path(); t.move(to: CGPoint(x: w*x, y: h*0.45)); t.addQuadCurve(to: CGPoint(x: w*(x+0.02), y: h*0.78), control: CGPoint(x: w*(x-0.04), y: h*0.62)); fill(t.strokedPath(.init(lineWidth: w*0.03, lineCap: .round)), body.opacity(0.7))
        }
    }

    // Pattern overlay
    applyPattern(ctx: ctx, side: s, pattern: pattern, color: dark)

    if prime {
        // golden sparkle ring
        ctx.stroke(ell(0.12,0.12,0.76,0.76), with: .color(Brand.gold.opacity(0.5)), lineWidth: w*0.02)
    }
}

func applyPattern(ctx: GraphicsContext, side s: CGFloat, pattern: Int, color: Color) {
    let w = s, h = s
    switch pattern {
    case 1: // Striped
        for i in 0..<4 {
            let x = 0.30 + CGFloat(i)*0.10
            ctx.fill(Path(CGRect(x: w*x, y: h*0.40, width: w*0.02, height: h*0.25)), with: .color(color.opacity(0.5)))
        }
    case 2: // Spotted
        for (x,y) in [(0.40,0.45),(0.55,0.55),(0.48,0.62)] {
            ctx.fill(Path(ellipseIn: CGRect(x: w*CGFloat(x), y: h*CGFloat(y), width: w*0.06, height: w*0.06)), with: .color(color.opacity(0.5)))
        }
    case 3: // Banded
        ctx.fill(Path(CGRect(x: w*0.28, y: h*0.50, width: w*0.44, height: h*0.04)), with: .color(color.opacity(0.5)))
    case 4: // Mottled
        for (x,y) in [(0.36,0.42),(0.50,0.50),(0.44,0.60),(0.58,0.46)] {
            ctx.fill(Path(ellipseIn: CGRect(x: w*CGFloat(x), y: h*CGFloat(y), width: w*0.045, height: w*0.045)), with: .color(color.opacity(0.4)))
        }
    case 5: // Crest
        var crest = Path(); crest.move(to: CGPoint(x: w*0.50, y: h*0.16)); crest.addLine(to: CGPoint(x: w*0.46, y: h*0.30)); crest.addLine(to: CGPoint(x: w*0.54, y: h*0.30)); crest.closeSubpath()
        ctx.fill(crest, with: .color(color.opacity(0.6)))
    default: break
    }
}
