import SwiftUI

struct RugbyFigureAnimation: View {
    @State private var isAnimating = false

    var body: some View {
        Image(systemName: "figure.rugby")
            .font(.system(size: 100, weight: .regular))
            .foregroundStyle(.white)
            .rotationEffect(.degrees(isAnimating ? 5 : -5))
            .offset(y: isAnimating ? -6 : 6)
            .onAppear {
                withAnimation(
                    .easeInOut(duration: 1.2)
                    .repeatForever(autoreverses: true)
                ) {
                    isAnimating = true
                }
            }
    }
}
