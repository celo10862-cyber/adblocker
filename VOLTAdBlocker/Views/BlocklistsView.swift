import SwiftUI

struct BlocklistsView: View {
    @ObservedObject var manager: BlocklistManager
    @State private var domain = ""
    var body: some View {
        List {
            Section { Text("These custom domains are stored on this iPhone for local rule management. They are not automatically uploaded to AdGuard DNS or applied to Safari's bundled rules yet.").font(.footnote).foregroundStyle(.secondary) }
            Section("Add local rule") {
                TextField("example-ad-domain.com", text: $domain).textInputAutocapitalization(.never).autocorrectionDisabled()
                Button("Add domain") { manager.add(domain: domain); domain = "" }.disabled(domain.trimmingCharacters(in: .whitespaces).isEmpty)
            }
            Section("Bundled starter domains") {
                ForEach(manager.rules) { rule in
                    HStack { Text(rule.domain); Spacer(); Text(rule.category.title).font(.caption).foregroundStyle(.secondary) }
                }.onDelete(perform: manager.remove)
            }
        }.navigationTitle("Blocklists").toolbar { EditButton() }
    }
}
