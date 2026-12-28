
import SwiftUI

struct MatchListView: View {
    
    @StateObject private var viewModel: MatchesViewModel
    
    init() {
        let matchesViewModel = MatchesViewModel()
        _viewModel = StateObject(wrappedValue: matchesViewModel)
    }
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color(red: 0.05, green: 0.1, blue: 0.25)
                    .ignoresSafeArea()
                
                if viewModel.isLoading && viewModel.matches.isEmpty {
                    ProgressView("Загружаем матчи...")
                        .foregroundStyle(.white)
                    
                } else if let error = viewModel.errorMessage {
                    VStack(spacing: 12) {
                        Text("Не удалось загрузить матчи")
                            .font(.headline)
                        
                        Text(error)
                            .font(.caption)
                            .multilineTextAlignment(.center)
                        
                        Button("Попробовать снова") {
                            Task {
                                await viewModel.loadFromFirebase()
                            }
                        }
                        .buttonStyle(.borderedProminent)
                    }
                    .foregroundStyle(.white)
                    .padding()
                    
                } else if viewModel.matches.isEmpty {
                    Text("Матчей пока нет")
                        .foregroundStyle(.white)
                    
                } else {
                    ScrollView {
<<<<<<< HEAD
                        LazyVStack(spacing: 2) {
                            
                            if viewModel.filterViewModel.hasActiveFilters {
                                ActiveFiltersView(
                                    viewModel: viewModel.filterViewModel
                                )
                            }
                            
                            if viewModel.filterViewModel.filteredAndSortedMatches.isEmpty {
=======
                        LazyVStack(spacing: 0) {
                            ForEach(viewModel.matches) { match in
>>>>>>> origin/dev
                                
                                VStack(spacing: 12) {
                                    Image(systemName: "magnifyingglass")
                                        .font(.system(size: 35))
                                        .foregroundStyle(.white.opacity(0.6))
                                    
                                    Text("Матчей не найдено")
                                        .font(.headline)
                                        .foregroundStyle(.white)
                                    
                                    Text("По выбранным категориям матчей нет. Попробуйте изменить фильтры.")
                                        .font(.subheadline)
                                        .foregroundStyle(.white.opacity(0.65))
                                        .multilineTextAlignment(.center)
                                    RugbyFigureAnimation()
                                        .frame(height: 150)
                                }
                                .padding(.horizontal, 30)
                                .padding(.vertical, 50)
                                
                            } else {
                                ForEach(viewModel.filterViewModel.groupedMatches) { monthGroup in
                                    
                                    VStack(alignment: .leading, spacing: 4) {
                                        
                                        Text(monthGroup.month.title.localizedCapitalized)
                                            .font(.title3.bold())
                                            .foregroundStyle(.white)
                                            .padding(.horizontal, 16)
                                            .padding(.top, 20)
                                            .padding(.bottom, 4)
                                        
                                        ForEach(monthGroup.days) { dayGroup in
                                            
                                            ForEach(dayGroup.matches) {
                                                match in
                                                Button {
                                                    Task {
                                                        await viewModel.openStatistics(for: match)
                                                    }
                                                } label: {
                                                    MatchRowView(match: match)
                                                }
                                                .buttonStyle(.plain)
                                            }
                                        }
                                    }
                                }
                                
                            }
                        }
                    }
                    .refreshable {
                        await viewModel.loadFromFirebase()
                    }
                }
            }
            .navigationTitle("Результаты")
            .navigationBarTitleDisplayMode(.inline)
            .navigationDestination(isPresented: $viewModel.isStatisticsPresented) {
                if let match = viewModel.selectedMatch,
                   let statistics = viewModel.selectedStatistics {

                    StatisticsView(
                        match: match,
                        statistics: statistics
                    )
                }
            }
            
            .toolbar {
                
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        viewModel.isFilterPresented = true
                    } label: {
                        Image(systemName: "slider.horizontal.3")
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundStyle(.white)
                    }
                }
            }
            
            .sheet(isPresented: $viewModel.isFilterPresented) {
                MatchFilterView(
                    selectedTeam: $viewModel.filterViewModel.selectedTeam,
                    selectedTournament: $viewModel.filterViewModel.selectedTournament,
                    selectedMonth: $viewModel.filterViewModel.selectedMonth,
                    teams: viewModel.filterViewModel.availableTeams,
                    tournaments: viewModel.filterViewModel.availableTournaments,
                    months: viewModel.filterViewModel.availableMonths
                )
                .presentationDetents([.medium, .large])
                .presentationDragIndicator(.visible)
            }
            
            .toolbarBackground(
                Color(red: 0.05, green: 0.1, blue: 0.25),
                for: .navigationBar
            )
            .toolbarBackground(.visible, for: .navigationBar)
            .toolbarColorScheme(.dark, for: .navigationBar)
            
            .task {
                await viewModel.loadScreenData()
            }
        }
        .preferredColorScheme(.dark)
    }
}

#Preview {
    MatchListView()
}

