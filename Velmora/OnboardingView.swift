import SwiftUI

struct OnboardingView: View {
    let onDone: () -> Void
    @State private var step = 0

    private let steps: [(title: String, body: String)] = [
        ("Welcome, Breeder", "Run a competitive breeding stable and climb the ranked Beast Breeder League across seasons. Your goal: engineer champions and prove them on the ladder."),
        ("Genetics is Everything", "Every beast carries a genotype: two alleles per locus for color, pattern, six stats, and four ability slots. Dominant genes show; recessive ones hide. Breed to engineer the stat-line and abilities you want."),
        ("Breed with Foresight", "Before committing a pairing, the Inheritance Preview shows offspring outcome probabilities that sum to 100% — including a 1-in-64 chance for a Prime variant with a stat surge."),
        ("Battle on the Ladder", "Assemble a 4-beast team and fight handcrafted ranked opponents through seven divisions. Master the six-affinity type wheel, status effects, switches, and field conditions."),
        ("Build Your Dynasty", "Run expeditions for fresh bloodlines, train within genetic caps, win Cup tournaments, and complete questlines. Every season grants rewards by peak rank. Let's begin.")
    ]

    var body: some View {
        ZStack {
            ScreenBackground()
            VStack(spacing: 0) {
                HStack {
                    Spacer()
                    Button(action: onDone) {
                        Text("Skip").font(.system(size: 14, weight: .semibold)).foregroundColor(Brand.textDim)
                    }
                }
                .padding()

                Spacer()

                VStack(spacing: 28) {
                    iconFor(step)
                        .frame(height: 120)

                    VStack(spacing: 14) {
                        Text(steps[step].title)
                            .font(.system(size: 26, weight: .heavy, design: .rounded))
                            .foregroundColor(Brand.text)
                            .multilineTextAlignment(.center)
                        Text(steps[step].body)
                            .font(.system(size: 16, weight: .medium))
                            .foregroundColor(Brand.textDim)
                            .multilineTextAlignment(.center)
                            .lineSpacing(4)
                            .padding(.horizontal, 12)
                    }
                }
                .padding(.horizontal, 24)
                .frame(maxWidth: 520)

                Spacer()

                HStack(spacing: 8) {
                    ForEach(0..<steps.count, id: \.self) { i in
                        Capsule()
                            .fill(i == step ? Brand.teal : Brand.stroke)
                            .frame(width: i == step ? 22 : 8, height: 8)
                    }
                }
                .padding(.bottom, 20)

                BigButton(title: step == steps.count - 1 ? "Enter the League" : "Next") {
                    if step == steps.count - 1 { onDone() }
                    else { withAnimation { step += 1 } }
                }
                .padding(.horizontal, 24)
                .padding(.bottom, 30)
                .frame(maxWidth: 520)
            }
        }
    }

    @ViewBuilder
    func iconFor(_ s: Int) -> some View {
        switch s {
        case 0: PawIcon(size: 110, color: Brand.teal)
        case 1: DNAIcon(size: 110, color: Brand.teal)
        case 2: EggIcon(size: 110, color: Brand.gold, spots: Brand.teal)
        case 3: SwordIcon(size: 110, color: Brand.gold)
        default: TrophyIcon(size: 110, color: Brand.gold)
        }
    }
}
