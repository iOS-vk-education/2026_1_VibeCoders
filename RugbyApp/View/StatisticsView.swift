
import SwiftUI

struct StatisticsView: View {
    
    let match: Match
    let statistics: Statistics
    
    private var displayedStatistics: Statistics {
        statistics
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
                        home: displayedStatistics.home.tries.count,
                        away: displayedStatistics.away.tries.count
                    )
                    
                    StatisticsRowView(
                        title: "Реализации",
                        home: displayedStatistics.home.conversions.count,
                        away: displayedStatistics.away.conversions.count
                    )
                    
                    StatisticsRowView(
                        title: "Жёлтые карточки",
                        home: displayedStatistics.home.yellowCardsCount,
                        away: displayedStatistics.away.yellowCardsCount
                    )
                    
                    StatisticsRowView(
                        title: "Красные карточки",
                        home: displayedStatistics.home.redCardsCount,
                        away: displayedStatistics.away.redCardsCount
                    )
                    
                    StatisticsRowView(
                        title: "Дроп-гoлы",
                        home: displayedStatistics.home.dropGoalsCount,
                        away: displayedStatistics.away.dropGoalsCount
                    )
                    
                    StatisticsRowView(
                        title: "Штрафные",
                        home: displayedStatistics.home.penaltyKicks.count,
                        away: displayedStatistics.away.penaltyKicks.count
                    )
                    
                    
                }
                .padding()
                .background(cardColor)
                .clipShape(RoundedRectangle(cornerRadius: 16))
                
                EventSectionView(
                    title: "ПОПЫТКИ",
                    homeEvents: displayedStatistics.home.tries,
                    awayEvents: displayedStatistics.away.tries
                )
                
                EventSectionView(
                    title: "РЕАЛИЗАЦИИ",
                    homeEvents: displayedStatistics.home.conversions,
                    awayEvents: displayedStatistics.away.conversions
                )
                
                EventSectionView(
                    title: "ШТРАФНЫЕ",
                    homeEvents: displayedStatistics.home.penaltyKicks,
                    awayEvents: displayedStatistics.away.penaltyKicks
                )
            }
            .padding()
        }
        .background(backgroundColor.ignoresSafeArea())
        .navigationTitle("Статистика")
        .navigationBarTitleDisplayMode(.inline)
    }
    
}

