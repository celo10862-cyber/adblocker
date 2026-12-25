import SwiftUI

struct DashboardView: View {
    @StateObject private var dns = DNSManager()
    @StateObject private var safari = SafariBlockerManager()
    @StateObject private var lists = BlocklistManager()

    var body: some View {
        NavigationStack {
            ZStack {
                LinearGradient(colors: [Color(red: 0.015, green: 0.035, blue: 0.08), .black], startPoint: .topLeading, endPoint: .bottomTrailing)
                    .ignoresSafeArea()
                ScrollView {
                    VStack(spacing: 18) {
                        header
                        protectionCard
                        HStack(spacing: 12) {
                            metric("Local rules", value: "\(lists.rules.count)", icon: "line.3.horizontal.decrease.circle")
                            metric("Safari extension", value: safari.isEnabled ? "On" : "Off", icon: "safari")
                        }
                        navigationCards
                        Text("Safari uses VOLT's bundled content-blocking rules. Other apps and browsers can use AdGuard DNS only when a compatible system DNS profile is installed. iOS 27 deprecates the legacy profile format. VOLT cannot verify manual profile activation or read per-request DNS logs.")
                            .font(.footnote).foregroundStyle(.white.opacity(0.55)).multilineTextAlignment(.center).padding(.horizontal)
                    }.padding()
                }
            }
            .toolbar(.hidden, for: .navigationBar)
            .task {
                await dns.refresh()
                safari.refresh()
            }
        }
    }

    private var header: some View {
        VStack(spacing: 8) {
            Image(systemName: "shield.lefthalf.filled").font(.system(size: 48, weight: .medium)).foregroundStyle(.cyan)
            Text("VOLT ADBLOCKER").font(.system(size: 24, weight: .black, design: .rounded)).tracking(2).foregroundStyle(.white)
            Text("PRIVACY • SECURITY • CONTROL").font(.caption2.weight(.semibold)).tracking(2).foregroundStyle(.cyan.opacity(0.8))
        }.padding(.top, 22)
    }

    private var protectionCard: some View {
        VStack(spacing: 14) {
            Image(systemName: "shield.slash.fill")
                .font(.system(size: 58)).foregroundStyle(.orange)
            Text("SYSTEM DNS NOT VERIFIED")
                .font(.headline.weight(.bold)).foregroundStyle(.white)
            Text(dns.status).font(.caption).foregroundStyle(.white.opacity(0.65)).multilineTextAlignment(.center)
            Button {
                dns.generateProfile()
            } label: {
                Text("GENERATE ADGUARD DNS PROFILE")
                    .font(.subheadline.weight(.bold)).foregroundStyle(.black).frame(maxWidth: .infinity).padding(.vertical, 14)
                    .background(Color.cyan, in: RoundedRectangle(cornerRadius: 13))
            }
            if let profileURL = dns.profileURL {
                ShareLink(item: profileURL) {
                    Label("SHARE DNS PROFILE", systemImage: "square.and.arrow.up")
                        .font(.subheadline.weight(.bold)).foregroundStyle(.cyan)
                }
                Text("Install the shared .mobileconfig file using iOS Settings. The legacy profile format is deprecated on iOS 27 and may be rejected.")
                    .font(.caption2).foregroundStyle(.white.opacity(0.55)).multilineTextAlignment(.center)
            }
            Button("Refresh status") { Task { await dns.refresh(); safari.refresh() } }
                .font(.caption.weight(.semibold)).foregroundStyle(.cyan)
        }.padding(22).frame(maxWidth: .infinity).background(.white.opacity(0.055), in: RoundedRectangle(cornerRadius: 24)).overlay(RoundedRectangle(cornerRadius: 24).stroke(.cyan.opacity(0.22), lineWidth: 1))
    }

    private var navigationCards: some View {
        VStack(spacing: 10) {
            NavigationLink { BlocklistsView(manager: lists) } label: { row("Blocklists & rules", detail: "Bundled domain rules", icon: "list.bullet.rectangle") }
            NavigationLink { WhitelistView() } label: { row("Allowlist", detail: "Domains you choose to allow", icon: "checkmark.circle") }
            NavigationLink { SafariStatusView(manager: safari) } label: { row("Safari protection", detail: safari.status, icon: "safari") }
            NavigationLink { AboutView() } label: { row("Limitations & privacy", detail: "How protection works", icon: "info.circle") }
        }
    }

    private func metric(_ title: String, value: String, icon: String) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Image(systemName: icon).foregroundStyle(.cyan)
            Text(value).font(.title2.bold()).foregroundStyle(.white)
            Text(title).font(.caption).foregroundStyle(.white.opacity(0.6))
        }.frame(maxWidth: .infinity, alignment: .leading).padding().background(.white.opacity(0.055), in: RoundedRectangle(cornerRadius: 18))
    }

    private func row(_ title: String, detail: String, icon: String) -> some View {
        HStack(spacing: 13) {
            Image(systemName: icon).font(.title3).foregroundStyle(.cyan).frame(width: 28)
            VStack(alignment: .leading, spacing: 3) { Text(title).font(.subheadline.weight(.semibold)).foregroundStyle(.white); Text(detail).font(.caption).foregroundStyle(.white.opacity(0.55)).lineLimit(1) }
            Spacer(); Image(systemName: "chevron.right").font(.caption).foregroundStyle(.white.opacity(0.4))
        }.padding(15).background(.white.opacity(0.055), in: RoundedRectangle(cornerRadius: 15))
    }
}
