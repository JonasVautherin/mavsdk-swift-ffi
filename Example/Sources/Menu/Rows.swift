import SwiftUI

struct InfoRow: View {
    let title: String
    let value: String

    var body: some View {
        VStack(alignment: .leading) {
            Text(title)
            Text(value)
                .foregroundStyle(.secondary)
                .frame(maxWidth: .infinity, alignment: .trailing)
                .multilineTextAlignment(.trailing)
        }
        .font(.subheadline)
    }
}

extension Float {
    /// `nan` if the drone does not estimate it.
    var asPercentage: String { isNaN ? "–" : String(format: "%.0f%%", self) }
}

/// Shows the latest value of a subscription, for as long as it is visible.
struct LiveRow<Value: Sendable>: View {
    private let title: String
    private let stream: () -> AsyncStream<Value>
    private let format: (Value) -> String
    @State private var value: Value?

    /// `stream` is only evaluated when the row appears, because that subscribes.
    init(
        _ title: String,
        _ stream: @escaping @autoclosure () -> AsyncStream<Value>,
        format: @escaping (Value) -> String = { "\($0)" }
    ) {
        self.title = title
        self.stream = stream
        self.format = format
    }

    var body: some View {
        InfoRow(title: title, value: value.map(format) ?? "N/A")
            .task { for await value in stream() { self.value = value } }
    }
}

/// Runs a request and posts how it went.
struct RequestButton: View {
    let title: String
    let request: @MainActor () async throws -> Void

    init(_ title: String, _ request: @escaping @MainActor () async throws -> Void) {
        self.title = title
        self.request = request
    }

    var body: some View {
        Button(title) {
            Task {
                do {
                    try await request()
                    Messages.shared.post("\(title): done")
                } catch {
                    Messages.shared.post("\(title): \(error)")
                }
            }
        }
        .frame(maxWidth: .infinity)
        .alignmentGuide(.listRowSeparatorLeading) { _ in 0 }
    }
}
