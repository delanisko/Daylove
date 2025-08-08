import SwiftUI

struct BentoGrid<Content: View>: View {
    let items: [AnyView]
    let columns: [GridItem]

    init(@ViewBuilder content: () -> [AnyView]) {
        self.items = content()
        #if os(iOS)
        if UIScreen.main.bounds.width > 430 {
            self.columns = Array(repeating: GridItem(.flexible(), spacing: 16), count: 3)
        } else {
            self.columns = Array(repeating: GridItem(.flexible(), spacing: 16), count: 2)
        }
        #else
        self.columns = Array(repeating: GridItem(.flexible(), spacing: 16), count: 2)
        #endif
    }

    var body: some View {
        LazyVGrid(columns: columns, spacing: 16) {
            ForEach(0..<items.count, id: \.self) { idx in
                items[idx]
            }
        }
        .padding(16)
    }
}