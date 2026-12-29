import SwiftUI

struct EventSectionView: View {
    let title: String
    let homeEvents: [ScoringEvent]
    let awayEvents: [ScoringEvent]
    private let cardColor = Color.white.opacity(0.08)
    var body: some View {
        
        VStack(spacing: 14) {
            
            Text(title)
                .font(.headline)
                .fontWeight(.bold)
                .foregroundStyle(.white)
            
            HStack(alignment: .top, spacing: 12) {
                
                EventColumnView(events: homeEvents)
                
                Rectangle()
                    .fill(Color.white.opacity(0.15))
                    .frame(width: 1)
                
                EventColumnView(events: awayEvents)
            }
        }
        .padding()
        .frame(maxWidth: .infinity)
        .background(cardColor)
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }
}
