import SwiftUI

struct WhitelistView: View {
    @StateObject private var manager = WhitelistManager()
    @State private var domain = ""
    var body: some View {
        List {
            Section { Text("This list is stored locally. It does not override AdGuard's external DNS decisions or automatically modify Safari rules.").font(.footnote).foregroundStyle(.secondary) }
            Section("Allow a domain") {
                TextField("example.com", text: $domain).textInputAutocapitalization(.never).autocorrectionDisabled()
                Button("Add to allowlist") { manager.add(domain); domain = "" }.disabled(domain.trimmingCharacters(in: .whitespaces).isEmpty)
            }
            Section("Allowed domains") { ForEach(manager.domains, id: \.self) { Text($0) }.onDelete(perform: manager.remove) }
        }.navigationTitle("Allowlist").toolbar { EditButton() }
    }
}
