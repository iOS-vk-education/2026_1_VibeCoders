
import SwiftUI

struct StatisticsView: View {
    
    let match: Match
    
    private var statistics: Statistics? {
        match.statistics
    }
    
    private var statistics: Statistics {
        match.statistics ?? StatisticsData.demoStatistics
    }
    
    
    private let backgroundColor = Color(
        red: 0.05,
        green: 0.1,
        blue: 0.25
    )
    
    private let cardColor = Color.white.opacity(0.08)
    
    var body: some View {
        
        ScrollView {
            VStack(spacing: 24) {
                
                
                MatchHeaderView(match: match)
                
                
                VStack(spacing: 16) {
                    
                    Text("СТАТИСТИКА МАТЧА")
                        .font(.headline)
                        .fontWeight(.bold)
                        .foregroundStyle(.white)
                    
                    StatisticsRowView(
                        title: "Попытки",
                        home: statistics.home.tries.count,
                        away: statistics.away.tries.count
                    )
                    
                    StatisticsRowView(
                        title: "Реализации",
                        home: statistics.home.conversions.count,
                        away: statistics.away.conversions.count
                    )
                    
                    StatisticsRowView(
                        title: "Жёлтые карточки",
                        home: statistics.home.yellowCardsCount,
                        away: statistics.away.yellowCardsCount
                    )
                    
                    StatisticsRowView(
                        title: "Красные карточки",
                        home: statistics.home.redCardsCount,
                        away: statistics.away.redCardsCount
                    )
                    
                    StatisticsRowView(
                        title: "Дроп-гoлы",
                        home: statistics.home.dropGoalsCount,
                        away: statistics.away.dropGoalsCount
                    )
                    
                    StatisticsRowView(
                        title: "Штрафные",
                        home: statistics.home.penaltyKicks.count,
                        away: statistics.away.penaltyKicks.count
                    )
                    
                    
                }
                .padding()
                .background(cardColor)
                .clipShape(RoundedRectangle(cornerRadius: 16))
                
                EventSectionView(
                    title: "ПОПЫТКИ",
                    homeEvents: statistics.home.tries,
                    awayEvents: statistics.away.tries
                )
                
                EventSectionView(
                    title: "РЕАЛИЗАЦИИ",
                    homeEvents: statistics.home.conversions,
                    awayEvents: statistics.away.conversions
                )
                
                EventSectionView(
                    title: "ШТРАФНЫЕ",
                    homeEvents: statistics.home.penaltyKicks,
                    awayEvents: statistics.away.penaltyKicks
                )
            }
            .padding()
        }
        .background(backgroundColor.ignoresSafeArea())
        .navigationTitle("Статистика")
        .navigationBarTitleDisplayMode(.inline)
    }
    
}

#Preview {
    StatisticsView()
}
