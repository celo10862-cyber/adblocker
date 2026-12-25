import Foundation

final class ActionRequestHandler: NSObject, NSExtensionRequestHandling {
    func beginRequest(with context: NSExtensionContext) {
        guard let url = Bundle.main.url(forResource: "blockerList", withExtension: "json"),
              let provider = NSItemProvider(contentsOf: url) else {
            context.cancelRequest(withError: NSError(domain: "VOLTAdBlocker", code: 1, userInfo: [NSLocalizedDescriptionKey: "Missing blockerList.json"]))
            return
        }
        let item = NSExtensionItem()
        item.attachments = [provider]
        context.completeRequest(returningItems: [item], completionHandler: nil)
    }
}
