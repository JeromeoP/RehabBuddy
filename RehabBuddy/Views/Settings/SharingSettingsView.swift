import SwiftUI
import CloudKit

struct SharingSettingsView: View {
    @State private var sharingService = SharingService()
    @State private var isPresentingShareSheet = false
    @State private var activeShare: CKShare?
    @State private var displayName: String = UserDefaults.standard.string(forKey: "userDisplayName") ?? ""

    var body: some View {
        List {
            Section {
                TextField(
                    String(localized: "sharing.displayName.placeholder"),
                    text: $displayName
                )
                .onChange(of: displayName) {
                    UserDefaults.standard.set(displayName, forKey: "userDisplayName")
                }
            } header: {
                Text(String(localized: "sharing.displayName.header"))
            } footer: {
                Text(String(localized: "sharing.displayName.footer"))
            }

            Section {
                if sharingService.hasCloudKit {
                    Button {
                        Task { await startSharing() }
                    } label: {
                        HStack {
                            Label(String(localized: "sharing.invite"), systemImage: "person.badge.plus")
                            Spacer()
                            if sharingService.isSharing {
                                ProgressView()
                            }
                        }
                    }
                    .disabled(sharingService.isSharing)
                } else {
                    Label {
                        Text(String(localized: "sharing.icloud.unavailable"))
                    } icon: {
                        Image(systemName: "exclamationmark.icloud")
                            .foregroundStyle(.orange)
                    }
                }
            } header: {
                Text(String(localized: "sharing.header"))
            } footer: {
                Text(String(localized: "sharing.footer"))
            }

            if let error = sharingService.errorMessage {
                Section {
                    Text(error)
                        .font(.caption)
                        .foregroundStyle(.red)
                }
            }
        }
        .navigationTitle(String(localized: "sharing.title"))
        .task {
            await sharingService.checkAccountStatus()
        }
        .sheet(isPresented: $isPresentingShareSheet) {
            if let share = activeShare {
                CloudSharingSheet(
                    share: share,
                    container: CKContainer(identifier: "iCloud.Jerome.RehabBuddy")
                )
            }
        }
    }

    private func startSharing() async {
        sharingService.isSharing = true
        activeShare = await sharingService.fetchOrCreateShare()
        sharingService.isSharing = false
        if activeShare != nil {
            isPresentingShareSheet = true
        }
    }
}
