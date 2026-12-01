import XCTest

final class DemoUITests: XCTestCase {
    override func setUpWithError() throws { continueAfterFailure = false }

    /// 在 Duo 内屏半折叠姿态运行，检查占位内容没有越过主列边界。
    func testPlaceholdersStayInsideSecondaryColumn() throws {
        let app = XCUIApplication()
        app.launch()
        let communityRow = app.cells["community.row.0"]
        let communityPlaceholder = app.staticTexts["community.placeholder"]
        XCTAssertTrue(communityRow.waitForExistence(timeout: 8))
        guard communityPlaceholder.waitForExistence(timeout: 3) else {
            throw XCTSkip("此检查需要双列内屏布局")
        }
        XCTAssertGreaterThanOrEqual(communityPlaceholder.frame.minX, communityRow.frame.maxX)
        XCTAssertLessThanOrEqual(communityPlaceholder.frame.maxX, app.frame.maxX)

        app.buttons["消息"].firstMatch.tap()
        let messageRow = app.cells["message.row.0"]
        let messagePlaceholder = app.staticTexts["message.placeholder"]
        XCTAssertTrue(messageRow.waitForExistence(timeout: 5))
        XCTAssertTrue(messagePlaceholder.waitForExistence(timeout: 5))
        XCTAssertGreaterThanOrEqual(messagePlaceholder.frame.minX, messageRow.frame.maxX)
        XCTAssertLessThanOrEqual(messagePlaceholder.frame.maxX, app.frame.maxX)
    }

    func testCommunitySwitchAndPost() {
        let app = XCUIApplication()
        app.launch()
        let first = app.cells["community.row.0"]
        XCTAssertTrue(first.waitForExistence(timeout: 8))
        first.tap()
        XCTAssertTrue(app.staticTexts["社区公告"].waitForExistence(timeout: 5))
        app.buttons["留言"].firstMatch.tap()
        let editor = app.textFields["community.compose"]
        XCTAssertTrue(editor.waitForExistence(timeout: 3))
        editor.tap()
        editor.typeText("Welcome neighbor")
        app.alerts.buttons["发布"].tap()
        XCTAssertTrue(app.staticTexts["Welcome neighbor"].waitForExistence(timeout: 3))
        attach(app, "社区与留言板")
    }

    func testChatSendAndConversationIsolation() {
        let app = XCUIApplication()
        app.launch()
        app.buttons["消息"].firstMatch.tap()
        let first = app.cells["message.row.0"]
        XCTAssertTrue(first.waitForExistence(timeout: 5))
        first.tap()
        let input = app.textFields["chat.input"]
        XCTAssertTrue(input.waitForExistence(timeout: 5))
        XCTAssertFalse(app.buttons["chat.send"].isEnabled)
        input.tap()
        input.typeText("Hello from Duo")
        app.buttons["chat.send"].tap()
        XCTAssertTrue(app.staticTexts["Hello from Duo"].waitForExistence(timeout: 3))
        attach(app, "聊天与输入框")
        if app.cells["message.row.1"].isHittable {
            app.cells["message.row.1"].tap()
        } else {
            app.navigationBars.buttons.element(boundBy: 0).tap()
            app.cells["message.row.1"].tap()
        }
        XCTAssertFalse(app.staticTexts["Hello from Duo"].exists)
    }

    func testProfileAndRecords() {
        let app = XCUIApplication()
        app.launch()
        app.buttons["我的"].firstMatch.tap()
        XCTAssertTrue(app.staticTexts["林间的小日子"].waitForExistence(timeout: 5))
        attach(app, "我的主页")
        app.buttons["profile.浏览记录"].tap()
        XCTAssertTrue(app.staticTexts["七里社区 · 旧物交换"].waitForExistence(timeout: 5))
    }
    private func attach(_ app: XCUIApplication, _ name: String) {
        let attachment = XCTAttachment(screenshot: app.screenshot())
        attachment.name = name
        attachment.lifetime = .keepAlways
        add(attachment)
    }
}
