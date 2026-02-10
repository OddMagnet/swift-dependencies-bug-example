import ComposableArchitecture
import SwiftUI
import SQLiteData

@Reducer struct ContentFeature {
    @ObservableState struct State {
        @FetchAll var tags: [Tag]
    }
}

struct ContentView: View {
    let store: StoreOf<ContentFeature>

    var body: some View {
        VStack {
            Text("Tags:")
                .bold()
            ForEach(store.tags) {
                Text($0.name)
            }
        }
        .padding()
    }
}

#Preview {
    let _ = prepareDependencies {
        try! $0.bootstrapDatabase()
    }
    ContentView(store: Store(initialState: ContentFeature.State()) {
        ContentFeature()
    })
}
