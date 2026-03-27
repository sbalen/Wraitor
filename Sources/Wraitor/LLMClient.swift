import Foundation

/// Streams completions from Ollama (localhost:11434).
/// Uses raw mode to bypass the chat template — better for plain text continuation.
class LLMClient {
    var baseURL = "http://localhost:11434"
    var model = "qwen2.5:1.5b"

    func streamComplete(prompt: String) -> AsyncStream<String> {
        AsyncStream { continuation in
            let task = Task {
                guard let url = URL(string: "\(baseURL)/api/generate") else {
                    continuation.finish(); return
                }

                var req = URLRequest(url: url)
                req.httpMethod = "POST"
                req.setValue("application/json", forHTTPHeaderField: "Content-Type")
                req.timeoutInterval = 15
                req.httpBody = try? JSONSerialization.data(withJSONObject: [
                    "model": model,
                    "prompt": String(prompt.suffix(2000)),
                    "stream": true,
                    "raw": true,       // skip chat template, pure text continuation
                    "options": [
                        "temperature": 0.4,
                        "top_p": 0.9,
                        "repeat_penalty": 1.1,
                        "num_predict": 120,
                        "stop": ["\n\n\n"]
                    ]
                ])

                do {
                    let (bytes, response) = try await URLSession.shared.bytes(for: req)
                    guard (response as? HTTPURLResponse)?.statusCode == 200 else {
                        continuation.finish(); return
                    }

                    for try await line in bytes.lines {
                        if Task.isCancelled { break }
                        guard let data = line.data(using: .utf8),
                              let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any]
                        else { continue }

                        if let token = json["response"] as? String, !token.isEmpty {
                            continuation.yield(token)
                        }
                        if json["done"] as? Bool == true { break }
                    }
                } catch {}

                continuation.finish()
            }
            continuation.onTermination = { _ in task.cancel() }
        }
    }
}
