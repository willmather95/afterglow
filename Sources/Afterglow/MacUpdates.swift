#if BUNDLED_UPDATES
import AppKit
import Sparkle

/// Linked only into distribution apps. The CLI and previews never start Sparkle.
@MainActor
final class MacUpdates: NSObject, SPUUpdaterDelegate, @preconcurrency SPUStandardUserDriverDelegate {
    private lazy var controller = SPUStandardUpdaterController(
        startingUpdater: false, updaterDelegate: self, userDriverDelegate: self
    )
    private let check = NSMenuItem(title: "Check for Updates…", action: #selector(checkNow), keyEquivalent: "")
    private let automatic = NSMenuItem(title: "Check Automatically", action: #selector(toggleChecks), keyEquivalent: "")
    private var pendingTitle: String?

    func attach(to menu: NSMenu) {
        check.target = self
        automatic.target = self
        menu.addItem(check)
        menu.addItem(automatic)
        menu.addItem(.separator())
        controller.startUpdater()
        refresh()
    }

    func refresh() {
        check.title = pendingTitle ?? "Check for Updates…"
        check.isEnabled = controller.updater.canCheckForUpdates
        automatic.state = controller.updater.automaticallyChecksForUpdates ? .on : .off
    }

    @objc private func checkNow() {
        NSApp.activate()
        controller.checkForUpdates(nil)
    }

    @objc private func toggleChecks() {
        controller.updater.automaticallyChecksForUpdates.toggle()
        refresh()
    }

    // A background check must never steal focus from another app.
    var supportsGentleScheduledUpdateReminders: Bool { true }
    func standardUserDriverShouldHandleShowingScheduledUpdate(
        _ update: SUAppcastItem, andInImmediateFocus immediateFocus: Bool
    ) -> Bool { false }

    func standardUserDriverWillHandleShowingUpdate(
        _ handleShowingUpdate: Bool, forUpdate update: SUAppcastItem, state: SPUUserUpdateState
    ) {
        if !state.userInitiated {
            pendingTitle = "Update to \(update.displayVersionString)…"
            refresh()
        }
    }

    func standardUserDriverWillFinishUpdateSession() {
        pendingTitle = nil
        refresh()
    }
}
#endif
