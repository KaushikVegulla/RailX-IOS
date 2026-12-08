import XCTest
@testable import RailXCore

/// The results screen must blame the right thing: the railradar-proxy
/// is deployed and live, so a signed-out search (401) asks the user to
/// sign in instead of claiming the proxy is missing.
final class TrainResultsMessageTests: XCTestCase {
    func testLiveDataUnavailableSaysNotReachable() {
        let message = TrainResultsMessage.forError(TrainSearchError.liveDataUnavailable)
        XCTAssertTrue(message.contains("isn't reachable"))
        XCTAssertFalse(message.contains("still needs deploying"))
    }

    func testSearchFailed401AsksToSignIn() {
        let message = TrainResultsMessage.forError(
            TrainSearchError.searchFailed("Function returned an error: 401"))
        XCTAssertTrue(message.contains("Sign in to search live trains"))
        XCTAssertFalse(message.contains("401"))
    }

    func testSearchFailedOtherReasonShown() {
        let message = TrainResultsMessage.forError(
            TrainSearchError.searchFailed("RailRadar quota exhausted"))
        XCTAssertTrue(message.contains("Train search failed"))
        XCTAssertTrue(message.contains("quota"))
    }
}
