import {requireNativeModule} from 'expo-modules-core'

type NativeKeyboardShortcuts = {
  addListener: {
    (eventName: 'onPublishShortcut', listener: () => void): {remove: () => void}
    (
      eventName: 'onGlobalShortcut',
      listener: (event: {key: string}) => void,
    ): {remove: () => void}
  }
  setGlobalShortcutsEnabled: (enabled: boolean) => void
  setPublishShortcutEnabled: (enabled: boolean) => void
}

const nativeModule = requireNativeModule<NativeKeyboardShortcuts>(
  'ExpoBlueskyKeyboardShortcuts',
)

export function addPublishShortcutListener(listener: () => void) {
  return nativeModule.addListener('onPublishShortcut', listener)
}

export function setPublishShortcutEnabled(enabled: boolean) {
  nativeModule.setPublishShortcutEnabled(enabled)
}

export function addGlobalShortcutListener(
  listener: (event: {key: string}) => void,
) {
  return nativeModule.addListener('onGlobalShortcut', listener)
}

export function setGlobalShortcutsEnabled(enabled: boolean) {
  nativeModule.setGlobalShortcutsEnabled(enabled)
}
