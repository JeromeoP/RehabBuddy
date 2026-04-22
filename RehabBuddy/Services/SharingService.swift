import SwiftUI
import CloudKit

@Observable
final class SharingService {
    var isSharing = false
    var hasCloudKit = false
    var errorMessage: String?

    private let container: CKContainer
    private let zoneID: CKRecordZone.ID

    init(containerIdentifier: String = "iCloud.Jerome.RehabBuddy") {
        self.container = CKContainer(identifier: containerIdentifier)
        self.zoneID = CKRecordZone.ID(
            zoneName: "com.apple.coredata.cloudkit.zone",
            ownerName: CKCurrentUserDefaultName
        )
    }

    func checkAccountStatus() async {
        do {
            let status = try await container.accountStatus()
            hasCloudKit = status == .available
        } catch {
            hasCloudKit = false
            errorMessage = error.localizedDescription
        }
    }

    func fetchOrCreateShare() async -> CKShare? {
        do {
            let zone = CKRecordZone(zoneID: zoneID)

            let allZones = try await container.privateCloudDatabase.allRecordZones()
            if !allZones.contains(where: { $0.zoneID == zoneID }) {
                try await container.privateCloudDatabase.save(zone)
            }

            if let existing = try await fetchExistingShare() {
                return existing
            }

            return try await createNewShare()
        } catch {
            errorMessage = error.localizedDescription
            return nil
        }
    }

    private func fetchExistingShare() async throws -> CKShare? {
        let fetchOp = CKFetchRecordZonesOperation(recordZoneIDs: [zoneID])
        fetchOp.qualityOfService = .userInitiated

        return try await withCheckedThrowingContinuation { continuation in
            var foundShare: CKShare?
            fetchOp.perRecordZoneResultBlock = { _, result in
                if case .success(let zone) = result {
                    _ = zone
                }
            }
            fetchOp.fetchRecordZonesResultBlock = { result in
                switch result {
                case .success:
                    let shareRef = CKRecord.Reference(
                        recordID: CKRecord.ID(
                            recordName: CKRecordNameZoneWideShare,
                            zoneID: self.zoneID
                        ),
                        action: .none
                    )
                    let shareRecordID = shareRef.recordID

                    Task {
                        do {
                            let record = try await self.container.privateCloudDatabase.record(for: shareRecordID)
                            if let share = record as? CKShare {
                                continuation.resume(returning: share)
                            } else {
                                continuation.resume(returning: nil)
                            }
                        } catch let error as CKError where error.code == .unknownItem {
                            continuation.resume(returning: nil)
                        } catch {
                            continuation.resume(returning: nil)
                        }
                    }
                case .failure(let error):
                    continuation.resume(throwing: error)
                }
            }
            container.privateCloudDatabase.add(fetchOp)
        }
    }

    private func createNewShare() async throws -> CKShare {
        let share = CKShare(recordZoneID: zoneID)
        share[CKShare.SystemFieldKey.title] = "RehabBuddy Progress" as CKRecordValue
        share.publicPermission = .none

        let modifyOp = CKModifyRecordsOperation(recordsToSave: [share], recordIDsToDelete: nil)
        modifyOp.qualityOfService = .userInitiated

        return try await withCheckedThrowingContinuation { continuation in
            modifyOp.modifyRecordsResultBlock = { result in
                switch result {
                case .success:
                    continuation.resume(returning: share)
                case .failure(let error):
                    continuation.resume(throwing: error)
                }
            }
            container.privateCloudDatabase.add(modifyOp)
        }
    }
}
