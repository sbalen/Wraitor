import AppKit

// ── App ───────────────────────────────────────────────────────────────────────

let app = NSApplication.shared
app.setActivationPolicy(.regular)

// ── Text view ─────────────────────────────────────────────────────────────────

let scrollView = NSScrollView()
scrollView.hasVerticalScroller = true
scrollView.autohidesScrollers = true
scrollView.borderType = .noBorder
scrollView.autoresizingMask = [.width, .height]
scrollView.backgroundColor = .textBackgroundColor

let textView = GhostTextEditor()
textView.isEditable = true
textView.isSelectable = true
textView.isRichText = false
textView.font = NSFont.monospacedSystemFont(ofSize: 15, weight: .regular)
textView.textColor = .textColor
textView.backgroundColor = .textBackgroundColor
textView.isVerticallyResizable = true
textView.isHorizontallyResizable = false
textView.autoresizingMask = [.width]
textView.textContainer?.widthTracksTextView = true
textView.textContainerInset = NSSize(width: 40, height: 40)
textView.allowsUndo = true

scrollView.documentView = textView

// ── Window ────────────────────────────────────────────────────────────────────

let window = NSWindow(
    contentRect: NSRect(x: 0, y: 0, width: 800, height: 560),
    styleMask: [.titled, .closable, .miniaturizable, .resizable],
    backing: .buffered,
    defer: false
)
window.contentView = scrollView
window.initialFirstResponder = textView
window.center()

// ── Document controller ───────────────────────────────────────────────────────

let controller = DocumentController(window: window, textView: textView)
window.delegate = controller
textView.delegate = controller

// ── Menu bar ──────────────────────────────────────────────────────────────────

func menuItem(_ title: String, action: Selector?, key: String,
              target: AnyObject? = nil, shift: Bool = false) -> NSMenuItem {
    let item = NSMenuItem(title: title, action: action, keyEquivalent: key)
    if shift { item.keyEquivalentModifierMask = [.command, .shift] }
    item.target = target
    return item
}

let mainMenu = NSMenu()

// App menu
let appMenu = NSMenu()
appMenu.addItem(menuItem("Quit Wraitor", action: #selector(NSApplication.terminate(_:)), key: "q"))
let appItem = NSMenuItem()
appItem.submenu = appMenu
mainMenu.addItem(appItem)

// File menu
let fileMenu = NSMenu(title: "File")
fileMenu.addItem(menuItem("New",      action: #selector(DocumentController.newDocument),    key: "n",  target: controller))
fileMenu.addItem(menuItem("Open…",    action: #selector(DocumentController.openDocument),   key: "o",  target: controller))
fileMenu.addItem(.separator())
fileMenu.addItem(menuItem("Save",     action: #selector(DocumentController.saveDocument),   key: "s",  target: controller))
fileMenu.addItem(menuItem("Save As…", action: #selector(DocumentController.saveDocumentAs), key: "s",  target: controller, shift: true))
let fileItem = NSMenuItem()
fileItem.submenu = fileMenu
mainMenu.addItem(fileItem)

// Edit menu (all target nil — NSTextView handles them via responder chain)
let editMenu = NSMenu(title: "Edit")
editMenu.addItem(menuItem("Undo",       action: NSSelectorFromString("undo:"),                    key: "z"))
editMenu.addItem(menuItem("Redo",       action: NSSelectorFromString("redo:"),                    key: "z", shift: true))
editMenu.addItem(.separator())
editMenu.addItem(menuItem("Cut",        action: #selector(NSText.cut(_:)),                        key: "x"))
editMenu.addItem(menuItem("Copy",       action: #selector(NSText.copy(_:)),                       key: "c"))
editMenu.addItem(menuItem("Paste",      action: #selector(NSText.paste(_:)),                      key: "v"))
editMenu.addItem(.separator())
editMenu.addItem(menuItem("Select All", action: #selector(NSText.selectAll(_:)),                  key: "a"))
let editItem = NSMenuItem()
editItem.submenu = editMenu
mainMenu.addItem(editItem)

app.mainMenu = mainMenu

// ── Launch ────────────────────────────────────────────────────────────────────

window.makeKeyAndOrderFront(nil)
app.activate(ignoringOtherApps: true)
app.run()
