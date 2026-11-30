export function addPublishShortcutListener(_listener: () => void) {
  return {remove: () => {}}
}

export function setPublishShortcutEnabled(_enabled: boolean) {}

export function addGlobalShortcutListener(
  _listener: (event: {key: string}) => void,
) {
  return {remove: () => {}}
}

export function setGlobalShortcutsEnabled(_enabled: boolean) {}
