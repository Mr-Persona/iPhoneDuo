import UIKit
import XCTest

@testable import iPhoneDuoUIKitDemo

@MainActor
final class ArrangementMigrationTests: XCTestCase {
    func testSecondaryPlaceholderAndRoundTripMigration() async throws {
        let scene = try XCTUnwrap(UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }.first)
        let previousKeyWindow = scene.windows.first(where: \.isKeyWindow)
        let host = AdaptiveArrangementController(primary: UIViewController(), title: "社区", placeholder: .community)
        let navigation = DemoNavigationController(rootViewController: host)
        navigation.traitOverrides.horizontalSizeClass = .regular
        let window = UIWindow(windowScene: scene)
        window.frame = CGRect(x: 0, y: 0, width: 980, height: 700)
        window.rootViewController = navigation
        window.isHidden = false
        defer {
            window.isHidden = true
            window.rootViewController = nil
            previousKeyWindow?.makeKey()
        }
        navigation.loadViewIfNeeded()
        host.loadViewIfNeeded()
        navigation.view.frame = window.bounds
        host.scheduleLayoutUpdate()
        await settle()
        let secondary = try XCTUnwrap(host.viewController(for: .secondary) as? UINavigationController)
        XCTAssertTrue(secondary.topViewController is PlaceholderController)
        let detail = UIViewController()
        detail.title = "Preserved detail"
        host.showDetail(detail)
        XCTAssertTrue(secondary.topViewController === detail)

        window.frame.size = CGSize(width: 390, height: 844)
        navigation.view.frame = window.bounds
        host.scheduleLayoutUpdate()
        await settle()
        XCTAssertNil(host.viewController(for: .secondary))
        XCTAssertEqual(navigation.viewControllers.count, 2)
        XCTAssertTrue(navigation.topViewController === detail)

        window.frame.size = CGSize(width: 980, height: 700)
        navigation.view.frame = window.bounds
        host.scheduleLayoutUpdate()
        await settle()
        let restored = try XCTUnwrap(host.viewController(for: .secondary) as? UINavigationController)
        XCTAssertEqual(navigation.viewControllers.count, 1)
        XCTAssertTrue(restored.topViewController === detail)
    }

    private func settle() async {
        let settled = expectation(description: "main-queue layout settles")
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) { settled.fulfill() }
        await fulfillment(of: [settled], timeout: 3)
    }
}
