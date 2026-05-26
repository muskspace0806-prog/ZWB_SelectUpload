import XCTest
@testable import ZWB_SelectUpload

final class SelectUploadModelTests: XCTestCase {
    func testDefaultUploadModeDoesNotUpload() {
        let configuration = ZWBSelectUploadConfiguration()

        XCTAssertEqual(configuration.uploadMode, .none)
    }

    func testTokenReportsExpiringInsideLeeway() {
        let token = ZWBQiniuToken(token: "token", key: "a.png", expiresAt: Date(timeIntervalSinceNow: 30))

        XCTAssertTrue(token.isExpiring(within: 60))
    }

    func testResultReportsPartialFailure() {
        let resource = ZWBSelectedResource(type: .file, localURL: URL(fileURLWithPath: "/tmp/a.txt"), fileName: "a.txt")
        let failure = ZWBUploadFailure(resource: resource, error: ZWBSelectUploadError.uploadFailed("failed"))
        let result = ZWBSelectUploadResult(selectedResources: [resource], uploadResults: [], failedResources: [failure], isCancelled: false)

        XCTAssertFalse(result.isSuccess)
        XCTAssertTrue(result.hasFailures)
    }

    func testMusicResourceKeepsMediaMetadata() {
        let resource = ZWBSelectedResource(type: .audio, mediaItemTitle: "Song", mediaItemArtist: "Artist", mediaItemPersistentID: 100)

        XCTAssertEqual(resource.mediaItemTitle, "Song")
        XCTAssertEqual(resource.mediaItemArtist, "Artist")
        XCTAssertEqual(resource.mediaItemPersistentID, 100)
    }
}
