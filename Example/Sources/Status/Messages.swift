import SwiftUI

/// What the app reports to the user.
@MainActor
final class Messages: ObservableObject {
    static let shared = Messages()

    struct Record: Identifiable {
        let id = UUID()
        let date = Date()
        let text: String
    }

    @Published private(set) var all: [Record] = []

    func post(_ text: String) {
        print(text)
        all.append(Record(text: text))
    }
}

/// The last message. Tap it for all of them.
struct MessageBar: View {
    @ObservedObject private var messages = Messages.shared
    @State private var showsAll = false

    var body: some View {
        if let last = messages.all.last {
            Text(last.text)
                .font(.footnote)
                .frame(maxWidth: .infinity)
                .padding(8)
                .background(.thinMaterial)
                .contentShape(Rectangle())
                .onTapGesture { showsAll = true }
                .sheet(isPresented: $showsAll) {
                    List(messages.all.reversed()) { record in
                        HStack(alignment: .top) {
                            Text(record.date, format: .dateTime.hour().minute().second())
                                .foregroundStyle(.secondary)
                            Text(record.text)
                        }
                        .font(.footnote)
                    }
                    .presentationDetents([.medium, .large])
                }
        }
    }
}
