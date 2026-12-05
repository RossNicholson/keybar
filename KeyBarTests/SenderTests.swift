import XCTest
@testable import KeyBar

/// send_secret to Cloudflare said "no Worker called ..." for Workers that
/// existed: wrangler ran in `/` and couldn't write its .wrangler cache there
final class SenderTests: XCTestCase {
    func testToolsDontRunInTheRootFolder() throws {
        let folder = Sender.workingDirectory
        XCTAssertNotEqual(folder.path, "/")
        XCTAssertTrue(FileManager.default.isWritableFile(atPath: folder.path))
    }

    func testSaysMissingOnlyWhenWranglerSaysSo() {
        XCTAssertEqual(Sender.lookupFailure(worker: true, target: "site-social",
                                            said: #"✘ [ERROR] Worker "site-social" not found."#),
                       "Cloudflare has no Worker called site-social that wrangler can see")
        XCTAssertEqual(Sender.lookupFailure(worker: false, target: "site",
                                            said: #"✘ [ERROR] Project "site" does not exist."#),
                       "Cloudflare has no Pages project called site that wrangler can see")
        XCTAssertEqual(Sender.lookupFailure(worker: true, target: "site-social",
                                            said: "Missing file or directory: /.wrangler/cache"),
                       "wrangler couldn't check the Worker site-social")
    }

    func testSummaryDropsColourCodes() {
        let coloured = "\u{1B}[31m✘ \u{1B}[41;31m[\u{1B}[41;97mERROR\u{1B}[41;31m]\u{1B}[0m \u{1B}[1mWorker \"x\" not found.\u{1B}[0m\n\n  If this is a new Worker\n  Otherwise, check\n"
        XCTAssertEqual(Sender.summary(coloured), "✘ [ERROR] Worker \"x\" not found. If this is a new Worker Otherwise, check")
    }
}
