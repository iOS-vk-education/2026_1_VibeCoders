import SwiftUI

struct MatchHeaderView: View {
    let match: Match
    
    var body: some View {
        HStack(spacing: 8) {
            
            VStack(spacing: 8) {
                Image(match.homeTeam.photo)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 85, height: 85)
                
                Text(match.homeTeam.name)
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundStyle(.white)
                    .multilineTextAlignment(.center)
                    .lineLimit(2)
            }
            .frame(maxWidth: .infinity)
            
            VStack(spacing: 5) {
                let homeScore = match.homeScore.map { String($0) } ?? "—"
                let awayScore = match.awayScore.map { String($0) } ?? "—"
                
                Text("\(homeScore) : \(awayScore)")
                    .font(.system(size: 30, weight: .bold))
                    .foregroundStyle(.white)
                    .fixedSize()
                
                
                Text(match.round ?? "Без тура")
                    .font(.caption)
                    .foregroundStyle(.white.opacity(0.65))
            }
            
            VStack(spacing: 8) {
                Image(match.awayTeam.photo)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 85, height: 85)
                
                Text(match.awayTeam.name)
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundStyle(.white)
                    .multilineTextAlignment(.center)
                    .lineLimit(2)
            }
            .frame(maxWidth: .infinity)
        }
        .padding(.vertical, 12)
    }
}
