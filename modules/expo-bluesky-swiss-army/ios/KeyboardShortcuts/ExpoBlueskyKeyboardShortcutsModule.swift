import ExpoModulesCore

public class ExpoBlueskyKeyboardShortcutsModule: Module {
  private var notificationObserver: NSObjectProtocol?
  private var globalShortcutObserver: NSObjectProtocol?

  public func definition() -> ModuleDefinition {
    Name("ExpoBlueskyKeyboardShortcuts")

    Events("onPublishShortcut", "onGlobalShortcut")

    OnCreate {
      ComposeKeyboardShortcut.installOnTextView()
      notificationObserver = NotificationCenter.default.addObserver(
        forName: NSNotification.Name.ComposePublishShortcut,
        object: nil,
        queue: .main
      ) { [weak self] _ in
        self?.sendEvent("onPublishShortcut")
      }
      globalShortcutObserver = NotificationCenter.default.addObserver(
        forName: NSNotification.Name("GlobalKeyboardShortcutNotification"),
        object: nil,
        queue: .main
      ) { [weak self] notification in
        guard let key = notification.object as? String else { return }
        self?.sendEvent("onGlobalShortcut", ["key": key])
      }
    }

    OnDestroy {
      ComposeKeyboardShortcut.setPublishShortcutEnabled(false)
      ComposeKeyboardShortcut.setGlobalShortcutsEnabled(false)
      if let notificationObserver {
        NotificationCenter.default.removeObserver(notificationObserver)
      }
      notificationObserver = nil
      if let globalShortcutObserver {
        NotificationCenter.default.removeObserver(globalShortcutObserver)
      }
      globalShortcutObserver = nil
    }

    Function("setPublishShortcutEnabled") { (enabled: Bool) in
      ComposeKeyboardShortcut.setPublishShortcutEnabled(enabled)
    }

    Function("setGlobalShortcutsEnabled") { (enabled: Bool) in
      DispatchQueue.main.async {
        ComposeKeyboardShortcut.setGlobalShortcutsEnabled(enabled)
      }
    }
  }
}
