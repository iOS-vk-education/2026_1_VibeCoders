import SwiftUI

struct MatchFilterView: View {
    @Environment(\.dismiss) private var dismiss
    
    @Binding var selectedTeam: String?
    @Binding var selectedTournament: String?
    @Binding var selectedMonth: MatchMonth?
    
    let teams: [String]
    let tournaments: [String]
    let months: [MatchMonth]
    
    var body: some View {
        NavigationStack {
            Form {
                Section("Команда") {
                    Picker("Команда", selection: $selectedTeam) {
                        Text("Все команды").tag(nil as String?)
                        ForEach(teams, id: \.self) { team in
                            Text(team).tag(team as String?)
                        }
                        
                    }
                }
                Section("Турнир") {
                    Picker("Турнир", selection: $selectedTournament) {
                        Text("Все турниры").tag(nil as String?)
                        ForEach(tournaments, id: \.self) { tournament in
                            Text(tournament).tag(tournament as String?)
                        }
                        
                    }
                }
                Section("Месяц") {
                    Picker("Месяц", selection: $selectedMonth) {
                        Text("Все месяцы")
                            .tag(nil as MatchMonth?)

                        ForEach(months) { month in
                            Text(month.title.capitalized)
                                .tag(month as MatchMonth?)
                        }
                    }
                }
                Section {
                    Button("Сбросить фильтры", role: .destructive) {
                        selectedTeam = nil
                        selectedTournament = nil
                        selectedMonth = nil
                    }
                }
            }
            .navigationTitle("Фильтры")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Готово") {
                        dismiss()
                    }
                }
            }
        }
        .preferredColorScheme(.dark)
    }
}
