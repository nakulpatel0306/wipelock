// A browser stand-in for WipeLock. A page can't really lock a keyboard, so the panel only
// catches keys while it has focus, and lets Tab and browser shortcuts through.
(() => {
  const DEMO_SECONDS = 60
  // Matches the app: the meter fills over two minutes of cleaning (or the whole timer if it's
  // shorter), and every blocked input counts as two extra seconds
  const CLEAN_SECONDS = Math.min(DEMO_SECONDS, 120)
  const SEGMENTS = 20
  const MAX_CHIPS = 9
  const MAX_HITS = 6
  const reduceMotion = matchMedia('(prefers-reduced-motion: reduce)')
  // Ctrl stands in for ⌘ on keyboards that don't have one
  const isMac = /mac|iphone|ipad|ipod/i.test(navigator.userAgentData?.platform || navigator.platform)
  const touch = matchMedia('(pointer: coarse)').matches
  const idleStatus = touch ? 'Demo · tap the panel to try' : 'Demo · click the panel, then type'

  const $ = (id) => document.getElementById(id)
  const panel = $('panel')
  const screen = $('screen')
  const status = $('status')
  const log = $('log')
  const logHint = $('log-hint')
  const fx = $('fx')
  const countdown = $('countdown')
  const blocked = $('blocked')
  const clean = $('clean')
  const segs = $('segs')
  const keyMod = $('key-mod')
  const keyShift = $('key-shift')
  const keyU = $('key-u')
  const toggle = $('toggle')
  const toggleLabel = $('toggle-label')
  const result = $('result')

  if (!isMac) {
    keyMod.querySelector('.legend').textContent = 'Ctrl'
    keyMod.querySelector('.sub').textContent = 'control'
    keyMod.classList.add('word')
    panel.querySelector('.mod-name').textContent = 'Control'
  }

  const KEY_LABELS = {
    ' ': 'Space', Enter: '⏎', Backspace: '⌫', Delete: '⌦', Escape: 'Esc', Tab: 'Tab',
    ArrowLeft: '←', ArrowRight: '→', ArrowUp: '↑', ArrowDown: '↓',
  }
  if (touch) logHint.textContent = 'Tap anywhere'
  segs.append(...Array.from({ length: SEGMENTS }, () => document.createElement('i')))

  let secondsLeft = DEMO_SECONDS
  let blockedCount = 0
  let locked = false
  let timer = 0

  // Doto's own colon reads as a dagger at display sizes, so the separator is set in the text face
  const formatTime = (s) => `${Math.floor(s / 60)}<span class="colon">:</span>${String(s % 60).padStart(2, '0')}`
  const percent = (level) => `${Math.round(level * 100)}%`

  function level() {
    return Math.min(1, (DEMO_SECONDS - secondsLeft + 2 * blockedCount) / CLEAN_SECONDS)
  }

  function render() {
    const lit = Math.round(level() * SEGMENTS)
    countdown.innerHTML = formatTime(secondsLeft)
    blocked.textContent = String(blockedCount).padStart(3, '0')
    clean.textContent = percent(level())
    ;[...segs.children].forEach((seg, i) => {
      seg.classList.toggle('on', i < lit)
      seg.classList.toggle('top', i === lit - 1)
    })
  }

  function pressKeys(event) {
    keyMod.classList.toggle('is-down', event.metaKey || event.ctrlKey)
    keyShift.classList.toggle('is-down', event.shiftKey)
  }

  function releaseKeys() {
    keyMod.classList.remove('is-down')
    keyShift.classList.remove('is-down')
  }

  // Every blocked input lands on the display; the oldest ones scroll off the left
  function chip(label, kind = '') {
    logHint.hidden = true
    if (log.querySelectorAll('.chip').length >= MAX_CHIPS) log.querySelector('.chip').remove()
    const el = document.createElement('span')
    el.className = `chip ${kind} ${label.length > 2 ? 'word' : ''}`
    el.textContent = label
    log.append(el)
  }

  // Clicks leave a ring where they landed
  function hit(x, y) {
    if (reduceMotion.matches) return
    if (fx.childElementCount >= MAX_HITS) fx.firstElementChild.remove()
    const el = document.createElement('span')
    el.className = 'hit'
    el.style.cssText = `--x:${x}px;--y:${y}px`
    el.addEventListener('animationend', (event) => { if (event.pseudoElement === '::after') el.remove() })
    fx.append(el)
  }

  function block() {
    blockedCount += 1
    render()
  }

  function lock() {
    clearInterval(timer)
    secondsLeft = DEMO_SECONDS
    blockedCount = 0
    locked = true
    keyU.classList.remove('is-down')
    releaseKeys()
    log.querySelectorAll('.chip').forEach((el) => el.remove())
    logHint.hidden = false
    fx.replaceChildren()
    screen.classList.remove('is-wiping', 'is-open')
    panel.classList.remove('is-open')
    toggle.setAttribute('aria-pressed', 'true')
    toggleLabel.textContent = 'Unlock'
    render()

    timer = setInterval(() => {
      secondsLeft -= 1
      render()
      if (secondsLeft <= 0) unlock(true)
    }, 1000)
  }

  function unlock(timedOut) {
    if (!locked) return
    locked = false
    clearInterval(timer)
    keyU.classList.add('is-down')
    setTimeout(() => { keyU.classList.remove('is-down'); releaseKeys() }, 260)

    $('stat-time').innerHTML = formatTime(DEMO_SECONDS - secondsLeft)
    $('stat-blocked').textContent = blockedCount
    $('stat-clean').textContent = percent(level())
    result.textContent = timedOut
      ? "Time's up, so it unlocked on its own."
      : 'Keyboard and trackpad are yours again.'

    panel.classList.add('is-open')
    toggle.setAttribute('aria-pressed', 'false')
    toggleLabel.textContent = 'Lock again'
    if (reduceMotion.matches) {
      screen.classList.add('is-open')
    } else {
      screen.style.setProperty('--screen-w', `${screen.clientWidth}px`)
      screen.classList.add('is-wiping')
    }
  }

  screen.addEventListener('animationend', (event) => {
    if (event.animationName === 'reveal') {
      screen.classList.remove('is-wiping')
      screen.classList.add('is-open')
    }
  })

  panel.addEventListener('keydown', (event) => {
    // Only the panel itself catches keys, so the Unlock switch inside it still works from the keyboard
    if (!locked || event.target !== panel) return
    // Tab moves focus out of the demo, so the page never traps the keyboard
    if (event.key === 'Tab') return
    pressKeys(event)
    if (event.code === 'KeyU' && event.shiftKey && (event.metaKey || event.ctrlKey)) {
      event.preventDefault()
      unlock(false)
      return
    }
    if (['Meta', 'Control', 'Shift', 'Alt', 'CapsLock'].includes(event.key)) return
    // Browser shortcuts like ⌘R or ⌘L still work; only plain keys are caught
    if (event.metaKey || event.ctrlKey) return
    event.preventDefault()
    // Holding a key down repeats it; count the press once
    if (event.repeat) return
    block()
    chip(KEY_LABELS[event.key] ?? (event.key.length === 1 ? event.key.toUpperCase() : event.key.slice(0, 5)))
  })

  panel.addEventListener('keyup', pressKeys)
  panel.addEventListener('blur', releaseKeys)

  function poke(event) {
    if (!locked || toggle.contains(event.target)) return
    const area = panel.getBoundingClientRect()
    block()
    chip(event.button === 2 ? 'Right' : 'Click', 'click')
    // A click from the keyboard has no pointer position, so it lands on the display
    const fromPointer = event.clientX || event.clientY
    hit(fromPointer ? event.clientX - area.left : area.width / 2, fromPointer ? event.clientY - area.top : area.height / 3)
  }

  panel.addEventListener('click', poke)
  panel.addEventListener('contextmenu', (event) => {
    if (!locked) return
    event.preventDefault()
    poke(event)
  })

  panel.addEventListener('focus', () => {
    status.textContent = 'Catching input · press Tab to leave'
    panel.classList.add('is-active')
  })
  panel.addEventListener('blur', () => {
    status.textContent = idleStatus
    panel.classList.remove('is-active')
  })

  toggle.addEventListener('click', () => {
    if (locked) {
      unlock(false)
    } else {
      lock()
      panel.focus()
    }
  })

  status.textContent = idleStatus
  lock()
})()
