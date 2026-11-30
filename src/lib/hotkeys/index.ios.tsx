import {useEffect, useMemo, useRef} from 'react'
import {KeyboardShortcuts} from '@bsky.app/expo-bluesky-swiss-army'

import {useOpenComposer} from '#/lib/hooks/useOpenComposer'
import {emitFocusSearch} from '#/state/events'
import {useSession} from '#/state/session'

let providerMounted = false
let globalScopeEnabled = true

function updateNativeShortcutState() {
  KeyboardShortcuts.setGlobalShortcutsEnabled(
    providerMounted && globalScopeEnabled,
  )
}

export function Provider({children}: React.PropsWithChildren<unknown>) {
  const {openComposer} = useOpenComposer()
  const {hasSession} = useSession()
  const latest = useRef({openComposer, hasSession})
  latest.current = {openComposer, hasSession}

  useEffect(() => {
    const subscription = KeyboardShortcuts.addGlobalShortcutListener(
      ({key}) => {
        if (key === 'n' && latest.current.hasSession) {
          latest.current.openComposer({logContext: 'Other'})
        } else if (key === '/') {
          emitFocusSearch()
        }
      },
    )
    providerMounted = true
    updateNativeShortcutState()
    return () => {
      subscription.remove()
      providerMounted = false
      updateNativeShortcutState()
    }
  }, [])

  return children
}

export function useHotkeysContext() {
  return useMemo(
    () => ({
      enableScope: (scope: string) => {
        if (scope === 'global') {
          globalScopeEnabled = true
          updateNativeShortcutState()
        }
      },
      disableScope: (scope: string) => {
        if (scope === 'global') {
          globalScopeEnabled = false
          updateNativeShortcutState()
        }
      },
    }),
    [],
  )
}
