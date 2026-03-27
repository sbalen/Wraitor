import AppKit
import UniformTypeIdentifiers

/// Owns the document state (file URL, dirty flag) and handles
/// file operations, window lifecycle, and text change events.
class DocumentController: NSObject, NSWindowDelegate, NSTextViewDelegate {

    private weak var window: NSWindow?
    private weak var textView: GhostTextEditor?
    private let manager = CompletionManager()

    private var fileURL: URL? { didSet { updateTitle() } }
    private var isDirty = false  { didSet { updateTitle() } }

    init(window: NSWindow, textView: GhostTextEditor) {
        self.window = window
        self.textView = textView
        super.init()

        manager.onSuggestion = { [weak textView] s in
            textView?.ghostSuggestion = s
        }

        updateTitle()
    }

    // MARK: - Window title

    private func updateTitle() {
        let name = fileURL?.lastPathComponent ?? "Untitled"
        window?.title = isDirty ? "● \(name)" : name
        window?.representedURL = fileURL
    }

    // MARK: - NSTextViewDelegate

    func textDidChange(_ notification: Notification) {
        guard let tv = notification.object as? GhostTextEditor else { return }
        tv.handleTextDidChange()
        isDirty = true
        manager.textDidChange(tv.documentText)
    }

    // MARK: - NSWindowDelegate

    func windowShouldClose(_ sender: NSWindow) -> Bool {
        guard isDirty else { return true }
        return confirmDiscard()
    }

    func windowWillClose(_ notification: Notification) {
        NSApp.terminate(nil)
    }

    // MARK: - File actions

    @objc func newDocument(_ sender: Any?) {
        guard !isDirty || confirmDiscard() else { return }
        textView?.setContent("")
        fileURL = nil
        isDirty = false
        manager.textDidChange("")
    }

    @objc func openDocument(_ sender: Any?) {
        guard !isDirty || confirmDiscard() else { return }
        let panel = NSOpenPanel()
        panel.allowedContentTypes = [.plainText]
        panel.canChooseDirectories = false
        guard panel.runModal() == .OK, let url = panel.url else { return }
        load(url)
    }

    @objc func saveDocument(_ sender: Any?) {
        if let url = fileURL { save(to: url) } else { saveDocumentAs(sender) }
    }

    @objc func saveDocumentAs(_ sender: Any?) {
        let panel = NSSavePanel()
        panel.allowedContentTypes = [.plainText]
        panel.nameFieldStringValue = fileURL?.lastPathComponent ?? "Untitled.txt"
        guard panel.runModal() == .OK, let url = panel.url else { return }
        save(to: url)
    }

    // MARK: - Private helpers

    private func load(_ url: URL) {
        guard let text = try? String(contentsOf: url, encoding: .utf8) else { return }
        textView?.setContent(text)
        fileURL = url
        isDirty = false
    }

    private func save(to url: URL) {
        do {
            try (textView?.documentText ?? "").write(to: url, atomically: true, encoding: .utf8)
            fileURL = url
            isDirty = false
        } catch {
            NSAlert(error: error).runModal()
        }
    }

    /// Shows a "save / don't save / cancel" sheet.
    /// Returns true if the caller may proceed (discard or saved), false if cancelled.
    private func confirmDiscard() -> Bool {
        let alert = NSAlert()
        alert.messageText = "Save changes to \"\(fileURL?.lastPathComponent ?? "Untitled")\"?"
        alert.informativeText = "Your changes will be lost if you don't save them."
        alert.addButton(withTitle: "Save")
        alert.addButton(withTitle: "Don't Save")
        alert.addButton(withTitle: "Cancel")

        switch alert.runModal() {
        case .alertFirstButtonReturn:   // Save
            saveDocument(nil)
            return !isDirty             // false if save panel was cancelled
        case .alertSecondButtonReturn:  // Don't Save
            return true
        default:                        // Cancel
            return false
        }
    }
}
