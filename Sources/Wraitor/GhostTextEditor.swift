import AppKit

/// NSTextView subclass with inline ghost-text suggestions.
/// Tab accepts one word at a time; keep pressing Tab for more.
class GhostTextEditor: NSTextView {

    // MARK: - Public

    private(set) var documentText: String = ""

    var ghostSuggestion: String = "" {
        didSet {
            guard oldValue != ghostSuggestion else { return }
            updateGhostText()   // lightweight: only touches the ghost portion
        }
    }

    // MARK: - Private

    private var isRendering = false

    private let editorFont = NSFont.monospacedSystemFont(ofSize: 15, weight: .regular)

    private let paragraphStyle: NSParagraphStyle = {
        let s = NSMutableParagraphStyle()
        s.lineSpacing = 5
        return s
    }()

    private var ghostAttrs: [NSAttributedString.Key: Any] {
        [.font: editorFont, .foregroundColor: NSColor.tertiaryLabelColor, .paragraphStyle: paragraphStyle]
    }
    private var realAttrs: [NSAttributedString.Key: Any] {
        [.font: editorFont, .foregroundColor: NSColor.textColor, .paragraphStyle: paragraphStyle]
    }

    // MARK: - Setup

    func setContent(_ text: String) {
        documentText = text
        ghostSuggestion = ""
        renderAll()
    }

    // MARK: - Key handling

    override func keyDown(with event: NSEvent) {
        // Tab → accept next word of suggestion
        if event.keyCode == 48 && !ghostSuggestion.isEmpty {
            let word = firstWord(of: ghostSuggestion)
            documentText += word
            ghostSuggestion = String(ghostSuggestion.dropFirst(word.count))
            renderAll()
            return
        }

        // Arrow keys → navigate without clearing ghost
        if [123, 124, 125, 126].contains(event.keyCode) {
            super.keyDown(with: event)
            return
        }

        // Escape → dismiss ghost
        if event.keyCode == 53 {
            ghostSuggestion = ""
            super.keyDown(with: event)
            return
        }

        // Any other key → clear ghost so textStorage is clean when textDidChange fires
        if !ghostSuggestion.isEmpty { ghostSuggestion = "" }
        super.keyDown(with: event)
    }

    // MARK: - Rendering

    /// Full redraw — replaces entire textStorage and resets cursor.
    /// Use when documentText itself changes (Tab accept, file open, new doc).
    private func renderAll() {
        isRendering = true
        defer { isRendering = false }

        let str = NSMutableAttributedString(string: documentText, attributes: realAttrs)
        if !ghostSuggestion.isEmpty {
            str.append(NSAttributedString(string: ghostSuggestion, attributes: ghostAttrs))
        }
        textStorage?.setAttributedString(str)
        setSelectedRange(NSRange(location: documentText.count, length: 0))
    }

    /// Lightweight update — only replaces the ghost text suffix.
    /// Does NOT reset the cursor, so navigation stays smooth while the LLM streams.
    private func updateGhostText() {
        isRendering = true
        defer { isRendering = false }

        guard let storage = textStorage else { return }

        let ghostStart = documentText.count
        let currentLen = storage.length

        // Remove old ghost text (everything after the real text)
        if currentLen > ghostStart {
            storage.deleteCharacters(in: NSRange(location: ghostStart, length: currentLen - ghostStart))
        }

        // Append new ghost text
        if !ghostSuggestion.isEmpty {
            storage.append(NSAttributedString(string: ghostSuggestion, attributes: ghostAttrs))
        }

        // Only reposition cursor if it drifted into the ghost region
        if selectedRange().location > ghostStart {
            setSelectedRange(NSRange(location: ghostStart, length: 0))
        }
    }

    // MARK: - Delegate hook

    func handleTextDidChange() {
        guard !isRendering else { return }
        documentText = textStorage?.string ?? ""
    }

    // MARK: - Helpers

    /// Returns the first word (including any leading whitespace) from a string.
    private func firstWord(of text: String) -> String {
        var result = ""
        var passedWord = false
        for ch in text {
            if ch.isWhitespace && passedWord { break }
            result.append(ch)
            if !ch.isWhitespace { passedWord = true }
        }
        return result
    }
}
