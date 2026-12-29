
import SwiftUI

struct NewsView: View {
    
    @State private var news: [News] = []
    
    private let service = NewsService()
    
    var body: some View {
        
        NavigationStack {
            List(news) { item in
                VStack(alignment: .leading, spacing: 12) {
                    Text(item.title)
                        .font(.title3.weight(.semibold))
                        .foregroundStyle(.white)
                        .lineSpacing(3)

                    if let url = URL(string: item.url) {
                        Link(destination: url) {
                            Label("Открыть в Telegram", systemImage: "paperplane.fill")
                                .font(.subheadline.weight(.medium))
                                .foregroundStyle(Color(red: 0.45, green: 0.78, blue: 1))
                        }
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(16)
                .background(Color.white.opacity(0.12))
                .clipShape(RoundedRectangle(cornerRadius: 12))
                .listRowBackground(Color.clear)
                .listRowSeparator(.hidden)
                .listRowInsets(EdgeInsets(top: 6, leading: 12, bottom: 6, trailing: 12))
            }
            .listStyle(.plain)
            .scrollContentBackground(.hidden)
            .background {
                Color(red: 0.05, green: 0.1, blue: 0.25)
                    .ignoresSafeArea()
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .principal) {
                    Text("Новости")
                        .font(.title2.bold())
                        .foregroundStyle(.white)
                }
            }
            .toolbarColorScheme(.dark, for: .navigationBar)
            .task {
                do {
                    news = try await service.fetchNews()
                    print("Загружено новостей:", news.count)
                } catch {
                    print("Ошибка загрузки:", error)
                }
            }
        }
        .preferredColorScheme(.dark)
    }
}
