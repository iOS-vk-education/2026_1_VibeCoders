import SwiftUI

struct TournamentTablesView: View {
    let tournament: Tournament

    var body: some View {
        ScrollView {
            VStack(spacing: 26) {
                Text(tournament.name)
                    .font(.title2.bold())
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .multilineTextAlignment(.center)

                ForEach(tournament.tables, id: \.name) { table in
                    VStack(spacing: 10) {
                        Text(table.name)
                            .font(.headline)
                            .foregroundStyle(.white)
                            .frame(maxWidth: .infinity)
                            .multilineTextAlignment(.center)

                        if table.rows.isEmpty {
                            Text("В таблице пока нет команд")
                                .foregroundStyle(.white.opacity(0.7))
                                .frame(maxWidth: .infinity)
                                .multilineTextAlignment(.center)
                        } else {
                            TournamentTableContentView(table: table)
                        }
                    }
                }
            }
            .padding(.vertical, 20)
        }
        .background(
            Color(red: 0.05, green: 0.1, blue: 0.25)
                .ignoresSafeArea()
        )
        .navigationTitle("Таблицы")
        .navigationBarTitleDisplayMode(.inline)
    }
}
