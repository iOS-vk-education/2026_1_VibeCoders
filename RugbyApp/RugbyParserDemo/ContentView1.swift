import SwiftUI

<<<<<<< HEAD
struct ContentView: View {

=======
// ContentView - описание экрана. Протокол View требует свойство body с интерфейсом.
// SwiftUI может создавать новые значения этой структуры при обновлении интерфейса.
struct ContentView1: View {
    // @State хранит состояние отдельно от временных значений структуры View.
    // Изменение состояния помогает SwiftUI обновить зависящие от него части интерфейса.
    // private ограничивает доступ: этими значениями управляет сам экран.
>>>>>>> d11ba3276972ea537aa4cc1b7cb7d7ef29b38a87
    @State private var status = "Готов к загрузке"
    @State private var isLoading = false
    @State private var didStart = false

    var body: some View {

        VStack(spacing: 20) {
            Text("Парсер rugby.ru")
                .font(.title2.bold())

            if isLoading {
                ProgressView()
            }

            Text(status)
                .multilineTextAlignment(.center)

            Text("Матчи и счет выводятся в консоль Xcode.")
                .font(.footnote)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)

            Button("Загрузить еще раз") {
                Task {
                    await runParser()
                }
            }
            .buttonStyle(.borderedProminent)
            .disabled(isLoading)
        }
        .padding(24)
        .task {
            guard !didStart else { return }
            didStart = true
            await runParser()
        }
    }

    @MainActor
    private func runParser() async {
        guard !isLoading else { return }
        isLoading = true
        status = "Загружаем матчи..."
        defer { isLoading = false }
        print("\n=== Загрузка матчей rugby.ru ===")
        print("Источник: \(RugbyMatches.source.absoluteString)")
        do {
            let matches = try await RugbyMatches.load()
            print("Получено матчей: \(matches.count)")
            for (index, match) in matches.enumerated() {
                let score = match.score.map {
                    "\($0.first):\($0.second)"
                } ?? "счет не указан"
                print("""

                \(index + 1). \(match.firstTeam) - \(match.secondTeam)
                Счет: \(score)
                Дата: \(match.dateText)
                Турнир: \(match.tournament), \(match.round)
                Источник: \(match.id)
                """)
            }

            print("\nЭто выбранный сайтом день, а не весь архив.")
            print("Опубликованный счет сам по себе не подтверждает завершение матча.")
            print("=== Загрузка завершена ===\n")
            status = "Получено матчей: \(matches.count). Результат в консоли Xcode."
        } catch {
            status = "Ошибка загрузки: \(error.localizedDescription)"
            print("Ошибка загрузки: \(error.localizedDescription)")
        }
    }
}
