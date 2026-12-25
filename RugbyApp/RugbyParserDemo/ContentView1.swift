
import SwiftUI

struct ContentView1: View {

    @State private var status = "Готов к загрузке"
    @State private var isLoading = false

    var body: some View {

        VStack(spacing: 20) {

            Text("Парсер rugby.ru")
                .font(.title2.bold())

            if isLoading {
                ProgressView()
            }

            Text(status)
                .multilineTextAlignment(.center)

            Text("Результаты импорта выводятся в консоль Xcode.")
                .font(.footnote)
                .foregroundStyle(.secondary)

            Button("Импортировать матчи за 2026 год") {
                Task {
                    await runParser()
                }
            }
            .buttonStyle(.borderedProminent)
            .disabled(isLoading)
        }
        .padding(24)
    }

    @MainActor
    private func runParser() async {

        guard !isLoading else { return }

        isLoading = true
        status = "Загружаем матчи за 2026 год..."

        defer {
            isLoading = false
        }

        do {

            let result = try await RugbyImportService.shared.importYear(2026)

            status = """
            Импорт завершён!

            Найдено: \(result.loaded)
            Сохранено: \(result.saved)
            Пропущено: \(result.skipped)
            """

        } catch {

            status = "Ошибка импорта: \(error.localizedDescription)"

            print("ОШИБКА ИМПОРТА: \(error)")
        }
    }
}
