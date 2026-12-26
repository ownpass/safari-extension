import AppKit
import SafariServices

/// Writes the clipboard for the extension, which cannot do that from its background page. It takes the place of the
/// handler that Apple's packager generates.
class SafariWebExtensionHandler: NSObject, NSExtensionRequestHandling {
    func beginRequest(with context: NSExtensionContext) {
        let item = context.inputItems.first as? NSExtensionItem
        let message = item?.userInfo?[SFExtensionMessageKey] as? [String: Any]

        if let text = message?["clipboard"] as? String {
            let pasteboard = NSPasteboard.general
            pasteboard.clearContents()
            if !text.isEmpty {
                pasteboard.setString(text, forType: .string)
                // Asks clipboard managers not to keep it.
                pasteboard.setData(Data(), forType: NSPasteboard.PasteboardType("org.nspasteboard.ConcealedType"))
            }
        }

        context.completeRequest(returningItems: [], completionHandler: nil)
    }
}
