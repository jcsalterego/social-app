import {requireNativeModule} from 'expo-modules-core'

type NativeKeyboardShortcuts = {
  addListener: (
    eventName: 'onPublishShortcut',
    listener: () => void,
  ) => {remove: () => void}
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
