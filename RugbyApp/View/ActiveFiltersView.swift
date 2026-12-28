
import SwiftUI

struct ActiveFiltersView: View {

    @ObservedObject var viewModel: MatchFilterViewModel

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {

                if let team = viewModel.selectedTeam {
                    filterChip(title: team) {
                        viewModel.selectedTeam = nil
                    }
                }

                if let tournament = viewModel.selectedTournament {
                    filterChip(title: tournament) {
                        viewModel.selectedTournament = nil
                    }
                }

                if let month = viewModel.selectedMonth {
                    filterChip(title: month.title.capitalized) {
                        viewModel.selectedMonth = nil
                    }
                }

                Button("Сбросить") {
                    viewModel.resetFilters()
                }
                .font(.caption)
                .foregroundStyle(.white.opacity(0.7))
            }
            .padding(.horizontal)
        }
    }

    private func filterChip(
        title: String,
        onRemove: @escaping () -> Void
    ) -> some View {
        Button {
            onRemove()
        } label: {
            HStack(spacing: 6) {
                Text(title)
                    .lineLimit(1)

                Image(systemName: "xmark")
                    .font(.system(size: 10, weight: .bold))
            }
            .font(.caption.weight(.medium))
            .foregroundStyle(.white)
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(
                Color.blue.opacity(0.75),
                in: Capsule()
            )
        }
        .buttonStyle(.plain)
    }
}
