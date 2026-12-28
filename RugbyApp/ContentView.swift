
import SwiftUI

struct ContentView: View {
    
    var body: some View {
        ZStack {
            Color(red: 0.05, green: 0.1, blue: 0.25)
                .ignoresSafeArea()
            TabView {
                NewsView()
                    .tabItem {
                        Label("Новости", systemImage: "newspaper.fill")
                    }
                MatchListView()
                    .tabItem {
                        Label("Матчи", systemImage: "sportscourt.fill")
                    }
                TournamentListView()
                    .tabItem {
                        Label("Таблицы", systemImage: "chart.bar.xaxis")
                    }
                ShopView()
                    .tabItem {
                        Label("Магазин", systemImage: "bag.fill")
                    }
            }
        }
    }
}

#Preview {
    ContentView()
}
