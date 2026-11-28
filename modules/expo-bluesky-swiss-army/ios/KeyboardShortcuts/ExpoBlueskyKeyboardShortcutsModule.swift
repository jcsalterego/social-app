import ExpoModulesCore

public class ExpoBlueskyKeyboardShortcutsModule: Module {
  private var notificationObserver: NSObjectProtocol?

  public func definition() -> ModuleDefinition {
    Name("ExpoBlueskyKeyboardShortcuts")

    Events("onPublishShortcut")

    OnCreate {
      ComposeKeyboardShortcut.installOnTextView()
      notificationObserver = NotificationCenter.default.addObserver(
        forName: NSNotification.Name.ComposePublishShortcut,
        object: nil,
        queue: .main
      ) { [weak self] _ in
        self?.sendEvent("onPublishShortcut")
      }
    }

    OnDestroy {
      ComposeKeyboardShortcut.setPublishShortcutEnabled(false)
      if let notificationObserver {
        NotificationCenter.default.removeObserver(notificationObserver)
      }
      notificationObserver = nil
    }

    Function("setPublishShortcutEnabled") { (enabled: Bool) in
      ComposeKeyboardShortcut.setPublishShortcutEnabled(enabled)
    }
  }
}
