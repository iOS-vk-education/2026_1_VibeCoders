import SwiftUI

struct ShopView: View {
    @State private var selectedCategory: ShopCategory?
    @Environment(\.dynamicTypeSize) private var textSize

    private let backgroundColor = Color(red: 0.05, green: 0.1, blue: 0.25)

    var body: some View {
        NavigationStack {
            ScrollView {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        categoryButton(nil)
                        ForEach(ShopCategory.allCases, id: \.self) { category in
                            categoryButton(category)
                        }
                    }
                    .padding(.horizontal)
                }

                LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 12),
                                         count: textSize.isAccessibilitySize ? 1 : 2), spacing: 12) {
                    ForEach(ShopProduct.products(in: selectedCategory)) { product in
                        NavigationLink {
                            ScrollView {
                                ShopProductView(product: product, showsDetails: true)
                                    .padding()
                            }
                            .background(backgroundColor.ignoresSafeArea())
                            .navigationTitle(product.category.rawValue)
                            .navigationBarTitleDisplayMode(.inline)
                            .toolbarColorScheme(.dark, for: .navigationBar)
                        } label: {
                            ShopProductView(product: product, showsDetails: false)
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding()
            }
            .background(backgroundColor.ignoresSafeArea())
            .navigationTitle("Магазин")
            .toolbarColorScheme(.dark, for: .navigationBar)
        }
    }

    private func categoryButton(_ category: ShopCategory?) -> some View {
        let isSelected = selectedCategory == category
        return Button {
            selectedCategory = category
        } label: {
            Text(category?.rawValue ?? "Все")
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(isSelected ? backgroundColor : .white)
                .padding(.horizontal, 14)
                .padding(.vertical, 9)
                .background(isSelected ? Color.white : .white.opacity(0.1), in: Capsule())
                .frame(minHeight: 44)
                .contentShape(Rectangle())
        }
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}

private struct ShopProductView: View {
    let product: ShopProduct
    let showsDetails: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Image(product.imageName)
                .resizable()
                .scaledToFit()
                .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: 6) {
                Text(product.price, format: .currency(code: "RUB").precision(.fractionLength(0)).locale(Locale(identifier: "ru_RU")))
                    .font(.title3.bold())
                Text(product.name)
                    .font(.headline)
                Text(showsDetails ? product.details : product.category.rawValue)
                    .font(showsDetails ? .body : .caption)
                    .foregroundStyle(.white.opacity(0.7))
            }
            .padding(12)
        }
        .foregroundStyle(.white)
        .background(Color.white.opacity(0.1))
        .cornerRadius(12)
    }
}

#Preview {
    ShopView()
}
