import SwiftUI

struct TournamentRowView: View {
    let tournament: Tournament

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: "trophy.fill")
                .font(.title2)
                .frame(width: 44, height: 44)

            VStack(alignment: .leading, spacing: 4) {
                Text(tournament.name)
                    .font(.headline)

                Text("Таблиц: \(tournament.tables.count)")
                    .font(.caption)
                    .foregroundStyle(.white.opacity(0.7))
            }

            Spacer()

            Image(systemName: "chevron.right")
                .font(.caption)
                .foregroundStyle(.white.opacity(0.7))
        }
        .foregroundStyle(.white)
        .padding()
        .background(Color.white.opacity(0.1))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}

