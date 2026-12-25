import SwiftUI

struct StatisticsRowView: View {
    let title: String
    let home: Int
    let away: Int
    var body: some View {
        
        HStack(spacing: 8) {
            
            Text("\(home)")
                .font(.system(size: 20, weight: .bold))
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity)
            
            Text(title)
                .font(.system(size: 13, weight: .medium))
                .foregroundStyle(.white.opacity(0.8))
                .multilineTextAlignment(.center)
                .frame(width: 135)
            
            Text("\(away)")
                .font(.system(size: 20, weight: .bold))
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity)
        }
        .padding(.vertical, 7)
    }
}
