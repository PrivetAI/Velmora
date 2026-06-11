import SwiftUI

struct BeastBreederLoadingScreen: View {
    @State private var pulse = false
    @State private var spin = false

    var body: some View {
        ZStack {
            LinearGradient(colors: [Brand.bgDeep, Brand.bg],
                           startPoint: .top, endPoint: .bottom)
                .edgesIgnoringSafeArea(.all)

            VStack(spacing: 26) {
                ZStack {
                    Circle()
                        .stroke(Brand.teal.opacity(0.5), lineWidth: 4)
                        .frame(width: 130, height: 130)
                        .scaleEffect(pulse ? 1.08 : 0.92)
                    Circle()
                        .trim(from: 0, to: 0.7)
                        .stroke(Brand.gold, style: StrokeStyle(lineWidth: 5, lineCap: .round))
                        .frame(width: 110, height: 110)
                        .rotationEffect(.degrees(spin ? 360 : 0))
                    DNAIcon(size: 70, color: Brand.text)
                }

                Text("Beast Breeder League")
                    .font(.system(size: 24, weight: .heavy, design: .rounded))
                    .foregroundColor(Brand.text)

                Text("Loading the arena...")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(Brand.textDim)
            }
        }
        .onAppear {
            withAnimation(.easeInOut(duration: 1.0).repeatForever(autoreverses: true)) { pulse = true }
            withAnimation(.linear(duration: 1.6).repeatForever(autoreverses: false)) { spin = true }
        }
    }
}
