import Foundation

class CompletionManager {
    var onSuggestion: ((String) -> Void)?

    private var debounceTask: Task<Void, Never>?
    private let client = LLMClient()

    func textDidChange(_ text: String) {
        debounceTask?.cancel()
        onSuggestion?("")
        guard text.count >= 4 else { return }

        debounceTask = Task { @MainActor in
            do { try await Task.sleep(nanoseconds: 450_000_000) }
            catch { return }

            var accumulated = ""
            for await token in client.streamComplete(prompt: text) {
                if Task.isCancelled { break }
                accumulated += token
                onSuggestion?(accumulated)
            }
        }
    }
}
