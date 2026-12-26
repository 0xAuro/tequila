// The Trophies page: all 54, how far the player is, and the sound of an unlock.
// The Rust side is src-tauri/src/trophies.rs; the names are those the game's own
// notice has, in the languages there are (names.json, from native/locales).

import { invoke } from '@tauri-apps/api/core'
import { open } from '@tauri-apps/plugin-dialog'
import trophyArt from '../assets/trophy.png'
import goldArt from '../assets/trophy-gold.png'
import trophySound from '../assets/trophy.wav?url'
import goldSound from '../assets/trophy-gold.wav?url'
import { getLanguage, t } from '../i18n'
import catalog from './names.json'
import strings from './strings.json'

interface Trophy {
  id: number
  percent: number
  unlockedAt: number | null
}

interface Trophies {
  recorded: boolean
  trophies: Trophy[]
  ownSound: boolean
}

export interface TrophiesHost {
  config(): unknown
  /** The game writes them down. */
  recording(): boolean
  visible(): boolean
  redraw(): void
  notice(text?: unknown, error?: boolean): void
  esc(value: unknown): string
  /** The row with the switch. */
  row(): string
  icons: Record<'info' | 'play' | 'folder' | 'revert', string>
}

export interface TrophiesPage {
  render(): string
  opened(): void
  reset(): void
  /** False when the action is not one of this page's. */
  action(name: string): Promise<boolean>
  click(button: HTMLElement): void
}

type Filter = 'all' | 'unlocked' | 'locked'

/** The game does not say how these are come by. */
const SECRET = [46, 47, 48, 49]
const PICKED = ['wav', 'mp3', 'ogg', 'flac', 'm4a', 'aac']
/** How loud the game plays it (`LARP_ACHIEVEMENT_VOLUME`, 50 of 100). */
const AS_IN_GAME = 0.5
/** Seconds of the player's own sound that are kept. */
const LONGEST = 6

const names = catalog.names as unknown as Record<string, [string, string][]>
const worth = catalog.worth
const total = worth.reduce((sum, points) => sum + points, 0)

const fill = (text: string, ...values: (string | number)[]): string =>
  text.replace(/\{(\d)\}/g, (key, index) => String(values[Number(index)] ?? key))

function nameOf(id: number): [string, string] {
  const language = getLanguage()
  const list = names[language] ?? (language === 'pt-PT' ? names['pt-BR'] : names.en)
  return list[id - 1]
}

/** 16-bit PCM in a RIFF file, which both engines play. */
function toWav(sound: AudioBuffer): Uint8Array {
  const rate = sound.sampleRate
  const channels = Math.min(2, sound.numberOfChannels)
  const frames = Math.min(sound.length, Math.floor(rate * LONGEST))
  const fade = frames < sound.length ? Math.floor(rate * 0.4) : 0
  const view = new DataView(new ArrayBuffer(44 + frames * channels * 2))
  const word = (at: number, text: string) => [...text].forEach((c, i) => view.setUint8(at + i, c.charCodeAt(0)))
  word(0, 'RIFF')
  view.setUint32(4, view.byteLength - 8, true)
  word(8, 'WAVEfmt ')
  view.setUint32(16, 16, true)
  view.setUint16(20, 1, true)
  view.setUint16(22, channels, true)
  view.setUint32(24, rate, true)
  view.setUint32(28, rate * channels * 2, true)
  view.setUint16(32, channels * 2, true)
  view.setUint16(34, 16, true)
  word(36, 'data')
  view.setUint32(40, frames * channels * 2, true)
  for (let c = 0; c < channels; c++) {
    const samples = sound.getChannelData(c)
    for (let i = 0; i < frames; i++) {
      const gain = fade ? Math.min(1, (frames - i) / fade) : 1
      view.setInt16(44 + (i * channels + c) * 2, Math.max(-1, Math.min(1, samples[i] * gain)) * 32767, true)
    }
  }
  return new Uint8Array(view.buffer)
}

export function createTrophiesPage(host: TrophiesHost): TrophiesPage {
  const { esc, icons } = host
  let state: Trophies | undefined
  let failed: string | undefined
  let filter: Filter = 'all'
  let request = 0
  let busy = false
  let player: AudioContext | undefined
  let ours: HTMLAudioElement | undefined

  const redraw = () => {
    if (host.visible()) host.redraw()
  }

  function card(id: number, trophy: Trophy | undefined): string {
    const percent = trophy?.percent ?? 0
    const got = percent >= 100
    const hidden = SECRET.includes(id) && !got
    const [name, about] = hidden ? [t(strings.secret), t(strings.secretText)] : nameOf(id)
    const points = worth[id - 1]
    let foot = ''
    if (got) {
      const day = trophy?.unlockedAt && new Date(trophy.unlockedAt * 1000)
        .toLocaleDateString(getLanguage(), { day: 'numeric', month: 'long', year: 'numeric' })
      foot = `<p class="trophy-when">${esc(day ? fill(t(strings.on), day) : t(strings.before))}</p>`
    } else if (percent > 0) {
      foot = `<div class="trophy-far"><i style="width:${percent}%"></i></div><span class="trophy-percent">${percent} %</span>`
    }
    return `
      <article class="trophy ${got ? 'is-got' : 'is-locked'}${points >= 50 ? ' is-worth-most' : ''}${got && points >= 50 ? ' is-gold' : ''}" data-no-i18n>
        <span class="trophy-art"><img src="${points >= 50 ? goldArt : trophyArt}" alt="" draggable="false"></span>
        <div class="trophy-text">
          <h3>${esc(name)}</h3>
          <p>${esc(about)}</p>
          ${foot ? `<div class="trophy-foot">${foot}</div>` : ''}
        </div>
        <span class="trophy-points">${points}<small>G</small></span>
      </article>`
  }

  function note(): [string, string] | undefined {
    if (failed) return [strings.unavailable, failed]
    if (!state || state.recorded) return undefined
    return host.recording() ? [strings.waitTitle, strings.waitText] : [strings.offTitle, strings.offText]
  }

  function render(): string {
    const of = new Map(state?.trophies.map(trophy => [trophy.id, trophy]))
    const percent = (id: number) => of.get(id)?.percent ?? 0
    const ids = worth.map((_, i) => i + 1)
    const got = ids.filter(id => percent(id) >= 100)
    const points = got.reduce((sum, id) => sum + worth[id - 1], 0)
    const shown = ids
      .filter(id => filter === 'all' || (filter === 'unlocked') === percent(id) >= 100)
      // What was unlocked last comes first, then what is nearest to it.
      .sort((a, b) => percent(b) - percent(a) || (of.get(b)?.unlockedAt ?? 0) - (of.get(a)?.unlockedAt ?? 0) || a - b)
    const said = note()
    const choice = (value: Filter, label: string, count: number) =>
      `<button type="button" class="seg-btn" data-trophy-filter="${value}" aria-pressed="${filter === value}"><span>${label}</span><span data-no-i18n>${count}</span></button>`

    return `
    <div class="trophies-page">
      <section class="card trophies-head">
        <span class="trophies-cup"><img src="${trophyArt}" alt="" draggable="false"></span>
        <div class="trophies-sum">
          <div class="trophies-figures" data-no-i18n>
            <strong>${got.length}<small>/ ${ids.length}</small></strong>
            <span class="trophies-points">${points}<small>/ ${total} G</small></span>
          </div>
          <div class="trophies-bar" role="progressbar" aria-valuemin="0" aria-valuemax="${ids.length}" aria-valuenow="${got.length}" aria-label="${esc(fill(t(strings.count), got.length, ids.length))}"><i style="width:${(points / total) * 100}%"></i></div>
        </div>
        <div class="trophies-sound">
          <button type="button" class="btn sm" data-action="trophies-listen">${icons.play}<span>${strings.listen}</span></button>
          <button type="button" class="btn sm" data-action="trophies-pick" ${state ? '' : 'disabled'}>${icons.folder}<span>${strings.pick}</span></button>
          ${state?.ownSound ? `<button type="button" class="btn sm ghost" data-action="trophies-ours">${icons.revert}<span>${strings.ours}</span></button>` : ''}
        </div>
        <div class="flat-rows trophies-switch">${host.row()}</div>
      </section>
      ${said ? `<div class="callout" role="note"><div class="callout-body"><span class="callout-icon">${icons.info}</span><p class="callout-text"><strong>${esc(said[0])}</strong> <span>${esc(said[1])}</span></p></div></div>` : ''}
      <div class="trophies-filter"><div class="segmented" role="group" aria-label="${strings.filter}">
        ${choice('all', strings.all, ids.length)}${choice('unlocked', strings.unlocked, got.length)}${choice('locked', strings.locked, ids.length - got.length)}
      </div></div>
      <section class="trophies-grid" aria-label="${strings.title}">${shown.map(id => card(id, of.get(id))).join('')}</section>
      ${shown.length ? '' : `<div class="empty-state">${strings.none}</div>`}
    </div>`
  }

  async function refresh(): Promise<void> {
    const mine = ++request
    try {
      const next = await invoke<Trophies>('list_trophies', { config: host.config() })
      if (mine !== request) return
      state = next
      failed = undefined
    } catch (error) {
      if (mine !== request) return
      state = undefined
      failed = String(error)
    }
    redraw()
  }

  async function listen(): Promise<void> {
    if (!state?.ownSound) {
      // Both of ours, one after the other.
      ours?.pause()
      const first = ours = new Audio(trophySound)
      first.volume = AS_IN_GAME
      first.addEventListener('ended', () => {
        if (ours !== first) return
        ours = new Audio(goldSound)
        ours.volume = AS_IN_GAME
        void ours.play()
      })
      await first.play()
      return
    }
    player ??= new AudioContext()
    const source = player.createBufferSource()
    source.buffer = await player.decodeAudioData(await invoke<ArrayBuffer>('trophy_sound', { config: host.config() }))
    const level = player.createGain()
    level.gain.value = AS_IN_GAME
    source.connect(level).connect(player.destination)
    source.start()
  }

  async function keep(wav: number[] | null, done: string): Promise<void> {
    state = await invoke<Trophies>('save_trophy_sound', { config: host.config(), wav })
    request++
    host.notice(done)
    redraw()
  }

  async function pick(): Promise<void> {
    const path = await open({
      title: t(strings.pickTitle),
      directory: false,
      multiple: false,
      filters: [{ name: t(strings.sounds), extensions: PICKED }],
    })
    if (!path) return
    const bytes = await invoke<ArrayBuffer>('read_picked_sound', { path })
    let sound: AudioBuffer
    try {
      sound = await new OfflineAudioContext(2, 1, 44100).decodeAudioData(bytes)
    } catch {
      host.notice(strings.badSound, true)
      return
    }
    await keep(Array.from(toWav(sound)), strings.soundIn)
    await listen()
  }

  return {
    render,
    opened() {
      void refresh()
    },
    reset() {
      state = undefined
      failed = undefined
      request++
      if (host.visible()) void refresh()
    },
    async action(name) {
      if (!name.startsWith('trophies-')) return false
      if (busy) return true
      busy = true
      try {
        if (name === 'trophies-listen') await listen()
        else if (name === 'trophies-pick') await pick()
        else if (name === 'trophies-ours') await keep(null, strings.soundOut)
      } catch (error) {
        host.notice(error, true)
      } finally {
        busy = false
      }
      return true
    },
    click(button) {
      filter = button.dataset.trophyFilter as Filter
      redraw()
    },
  }
}
