import Foundation
import HUDKit
import XCTest
@testable import ffmpegHUD
import ffmpegHUDKit

/// The shipped machud.json, settings.json and Info.plist are what MacHUD reads without
/// launching ffmpegHUD; keep them valid and in step with the code.
final class ManifestTests: XCTestCase {
    private var resources: URL {
        URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()
            .appendingPathComponent("Sources/ffmpegHUD/Resources")
    }

    private func manifest() throws -> HUDManifest {
        try HUDManifest.decode(Data(contentsOf: resources.appendingPathComponent(HUDManifest.fileName)))
    }

    func testManifestDecodes() throws {
        let manifest = try manifest()
        XCTAssertEqual(manifest.id, "xyz.machud.ffmpeghud")
        XCTAssertEqual(manifest.name, "ffmpegHUD")
        XCTAssertEqual(manifest.socket, "ffmpeghud", "socket name = CLI name = repo name")
        let panel = try XCTUnwrap(manifest.panel(id: "tools"))
        XCTAssertEqual(panel.kind, .hover, "MacHUD drops the panel down on hover and hides it on leave")
        XCTAssertEqual(panel.capabilities, ["acceptsFileDrop"])
        XCTAssertEqual(panel.order, 3, "MacHUD's dock: Scratch 1, Stash 2, then ffmpegHUD")
        XCTAssertEqual(panel.defaultSize, HUDSize(width: 640, height: 500))
        XCTAssertEqual(panel.compactSize, HUDSize(width: 44, height: 44))
        for verb in ["show", "hide", "toggle", "drop", "run", "jobs"] {
            XCTAssertTrue(panel.verbs.contains(verb), verb)
        }
        let schema = try XCTUnwrap(panel.settingsSchema)
        let data = try Data(contentsOf: resources.appendingPathComponent(schema))
        XCTAssertNoThrow(try HUDSettingsSchema.decode(data))
        let settings = try JSONSerialization.jsonObject(with: data) as? [String: Any]
        let keys = (settings?["settings"] as? [[String: Any]])?.compactMap { $0["key"] as? String }
        XCTAssertEqual(Set(keys ?? []), ["output.folder", "output.customFolder", "naming.suffix", "keepOriginal", "jobs.concurrent"])
        XCTAssertEqual(Set(keys ?? []), Set(FFmpegSettings().json.keys), "the schema describes every setting the Kit stores")
    }

    @MainActor
    func testBuiltinManifestMirrorsTheFile() throws {
        XCTAssertEqual(ControlHost.builtinManifest, try manifest())
    }

    /// Every command is valid (HUDKit's rules: ids, one panel or action, an action listed in a
    /// panel's `verbs`, hotkeys) and names an action `performAction` handles. Static on purpose:
    /// a test never runs a command, since a real one may act on the user's Mac.
    @MainActor
    func testCommandsAreValidAndHandled() throws {
        let manifest = try manifest()
        try manifest.validate()
        XCTAssertEqual(manifest.usableCommands.count, manifest.commands.count)
        XCTAssertFalse(manifest.commands.isEmpty)
        for command in manifest.commands {
            if let action = command.action {
                XCTAssertTrue(ControlHost.actions.contains(action), "command \(command.id): performAction does not handle \(action)")
            }
        }
        let toggle = try XCTUnwrap(manifest.command(id: "toggle"))
        XCTAssertEqual(toggle.panel, ControlHost.panelID)
        XCTAssertEqual(toggle.hotkey?.canonical, HUDHotKey(key: "f", modifiers: ["control", "option"]).canonical)
        let cancelAll = try XCTUnwrap(manifest.command(id: "cancel-all"))
        XCTAssertEqual(cancelAll.action, "cancel")
        XCTAssertEqual(cancelAll.args, ["all": "1"])
        XCTAssertTrue(cancelAll.confirm)
        XCTAssertNil(cancelAll.hotkey)
    }

    func testInfoPlist() throws {
        let data = try Data(contentsOf: resources.appendingPathComponent("Info.plist"))
        let plist = try XCTUnwrap(PropertyListSerialization.propertyList(from: data, format: nil) as? [String: Any])
        XCTAssertEqual(plist["CFBundleIdentifier"] as? String, "xyz.machud.ffmpeghud")
        XCTAssertEqual(plist["CFBundleExecutable"] as? String, "ffmpegHUD")
        XCTAssertEqual(plist["LSUIElement"] as? Bool, true)
        XCTAssertNotNil(plist["NSHumanReadableCopyright"])
    }
}
