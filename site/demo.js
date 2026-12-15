// A browser replica of WipeLock's lock screen. A page can't really lock a keyboard, so it only
// catches keys while the demo has focus, and lets Tab and browser shortcuts through.
(() => {
  const DEMO_SECONDS = 60
  // Matches the app: the meter fills over two minutes of washing (or the whole timer if it's
  // shorter), and every blocked input counts as two extra seconds of scrubbing
  const SHINE_SECONDS = Math.min(DEMO_SECONDS, 120)
  const MAX_BUBBLES = 24
  const MAX_BURSTS = 8
  const reduceMotion = matchMedia('(prefers-reduced-motion: reduce)')
  // Ctrl stands in for ⌘ on keyboards that don't have one
  const isMac = /mac|iphone|ipad|ipod/i.test(navigator.userAgentData?.platform || navigator.platform)
  const idleLabel = matchMedia('(pointer: coarse)').matches ? 'Browser demo · tap to try' : 'Browser demo · click and type'

  const $ = (id) => document.getElementById(id)
  const cover = $('cover')
  const desk = $('desk')
  const duck = $('duck')
  const capMod = $('cap-mod')
  const capShift = $('cap-shift')
  const capU = $('cap-u')
  const countdown = $('countdown')
  const blocked = $('blocked')
  const meter = $('meter')
  const shineWord = $('shine-word')
  const bubbles = $('bubbles')
  const bursts = $('bursts')
  const squeegee = $('squeegee')
  const pill = $('pill')
  const unlockButton = $('unlock')
  const relockButton = $('relock')
  const result = $('result')

  if (!isMac) {
    capMod.textContent = 'Ctrl'
    capMod.classList.add('is-word')
    cover.querySelector('.mod-name').textContent = 'Control'
  }

  const WORDS = ['SPLISH!', 'SCRUB!', 'SQUEAK!', 'BLORP!', 'SPLOSH!', 'POP!']
  const COLORS = ['var(--yellow)', 'var(--pink)', 'var(--aqua)']
  const KEY_LABELS = {
    ' ': 'space', Enter: '⏎', Backspace: '⌫', Delete: '⌦', Escape: 'esc',
    ArrowLeft: '←', ArrowRight: '→', ArrowUp: '↑', ArrowDown: '↓',
  }
  const TIERS = [[0.2, 'Grubby'], [0.4, 'Sudsy'], [0.6, 'Scrubbed'], [0.8, 'Gleaming'], [1, 'Sparkling']]

  // A comic star with uneven points, built once and reused by every burst
  const starPoints = Array.from({ length: 24 }, (_, i) => {
    const angle = (i / 24) * Math.PI * 2
    const radius = i % 2 ? 44 : [72, 64, 70, 60][(i / 2) % 4]
    return `${(75 + Math.cos(angle) * radius).toFixed(1)},${(75 + Math.sin(angle) * radius).toFixed(1)}`
  }).join(' ')

  let secondsLeft = DEMO_SECONDS
  let blockedCount = 0
  let locked = false
  let timer = 0
  let lastHop = 0

  const formatTime = (s) => `${Math.floor(s / 60)}:${String(s % 60).padStart(2, '0')}`
  const random = (min, max) => min + Math.random() * (max - min)
  const pick = (list) => list[Math.floor(Math.random() * list.length)]

  function shine() {
    return Math.min(1, (DEMO_SECONDS - secondsLeft + 2 * blockedCount) / SHINE_SECONDS)
  }

  function shineName(level) {
    return level >= 1 ? 'Squeaky' : TIERS.find(([limit]) => level < limit)[1]
  }

  function render() {
    const level = shine()
    countdown.textContent = formatTime(secondsLeft)
    blocked.textContent = blockedCount
    meter.style.transform = `translateX(${level * 100}%)`
    shineWord.textContent = shineName(level)
  }

  function showModifiers(event) {
    capMod.classList.toggle('is-lit', event.metaKey || event.ctrlKey)
    capShift.classList.toggle('is-lit', event.shiftKey)
  }

  function clearModifiers() {
    capMod.classList.remove('is-lit')
    capShift.classList.remove('is-lit')
  }

  // Every caught key floats up in its own soap bubble, then pops
  function bubble(label = '') {
    if (reduceMotion.matches) return
    if (bubbles.childElementCount >= MAX_BUBBLES) bubbles.firstElementChild.remove()
    const { width, height } = cover.getBoundingClientRect()
    const size = width < 640 ? random(48, 62) : random(60, 82)
    const el = document.createElement('span')
    el.className = label.length > 1 && label.length < 6 && /\w/.test(label) ? 'bubble is-small' : 'bubble'
    // Same lanes as the app: either side of the text, so the unlock keys stay readable
    const lane = Math.random() < 0.5 ? random(0.05, 0.3) : random(0.7, 0.95)
    el.style.cssText = `--size:${size}px;--x:${lane * width}px;--y:${random(0.82, 0.92) * height}px;` +
      `--rise:${random(0.42, 0.62) * height}px;--drift:${random(-40, 40)}px;--life:${random(2.4, 3.2)}s`
    const skin = document.createElement('span')
    skin.className = 'bubble-skin'
    skin.style.animationDelay = `${random(-1.3, 0)}s`
    skin.textContent = label
    el.append(skin)
    el.addEventListener('animationend', (event) => { if (event.target === el) el.remove() })
    bubbles.append(el)
  }

  // Clicks throw a comic sound effect near the pointer
  function burst(x, y) {
    if (reduceMotion.matches) return
    if (bursts.childElementCount >= MAX_BURSTS) bursts.firstElementChild.remove()
    const { width, height } = cover.getBoundingClientRect()
    const el = document.createElement('span')
    el.className = 'burst'
    el.style.cssText = `--x:${Math.min(Math.max(x + random(-30, 30), 80), width - 80)}px;` +
      `--y:${Math.min(Math.max(y + random(-30, 30), 80), height - 80)}px;` +
      `--r:${random(-12, 12)}deg;--color:${pick(COLORS)}`
    el.innerHTML = `<svg viewBox="0 0 150 150"><polygon points="${starPoints}"/></svg><span>${pick(WORDS)}</span>`
    el.addEventListener('animationend', () => el.remove())
    bursts.append(el)
  }

  // The duck flinches at every poke, at most a few times a second
  function hop() {
    const now = performance.now()
    if (reduceMotion.matches || now - lastHop < 160) return
    lastHop = now
    duck.animate([
      { transform: 'translateY(0) scale(1, 1)' },
      { transform: 'translateY(4px) scale(1.06, 0.92)', offset: 0.18 },
      { transform: 'translateY(-16px) scale(0.96, 1.05)', offset: 0.5 },
      { transform: 'translateY(0) scale(1, 1)' },
    ], { duration: 420, easing: 'ease-out' })
  }

  function block() {
    blockedCount += 1
    render()
    hop()
  }

  function lock() {
    clearInterval(timer)
    secondsLeft = DEMO_SECONDS
    blockedCount = 0
    locked = true
    capU.classList.remove('is-lit')
    clearModifiers()
    bubbles.replaceChildren()
    bursts.replaceChildren()
    render()

    desk.inert = true
    cover.inert = false
    cover.classList.add('is-entering')
    cover.classList.remove('is-unlocked', 'is-wiping')
    squeegee.classList.remove('is-going')
    // Let the hidden state paint first so the fade-in runs
    requestAnimationFrame(() => requestAnimationFrame(() => {
      cover.classList.remove('is-entering')
      for (let i = 0; i < 6; i += 1) setTimeout(bubble, i * 140)
    }))
    unlockButton.textContent = 'Unlock'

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
    const hadFocus = cover.contains(document.activeElement)
    capU.classList.add('is-lit')

    const elapsed = formatTime(DEMO_SECONDS - secondsLeft)
    $('stat-time').textContent = elapsed
    $('stat-blocked').textContent = blockedCount
    $('stat-shine').textContent = shineName(shine())
    result.textContent = timedOut ? "Time's up, so the wash ended on its own." : 'Keyboard and trackpad are free again.'

    cover.inert = true
    desk.inert = false
    unlockButton.textContent = 'Wash again'
    if (reduceMotion.matches) {
      cover.classList.add('is-unlocked')
    } else {
      cover.classList.add('is-wiping')
      squeegee.classList.add('is-going')
    }
    if (hadFocus) relockButton.focus()
  }

  cover.addEventListener('animationend', (event) => {
    if (event.target === cover && event.animationName === 'wipe') cover.classList.add('is-unlocked')
  })
  squeegee.addEventListener('animationend', () => squeegee.classList.remove('is-going'))

  cover.addEventListener('keydown', (event) => {
    if (!locked) return
    // Tab moves focus out of the demo, so the page never traps the keyboard
    if (event.key === 'Tab') return
    showModifiers(event)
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
    bubble(KEY_LABELS[event.key] ?? (event.key.length === 1 ? event.key.toUpperCase() : event.key.slice(0, 4).toLowerCase()))
  })

  cover.addEventListener('keyup', showModifiers)
  cover.addEventListener('blur', clearModifiers)

  function poke(event) {
    if (!locked) return
    const area = cover.getBoundingClientRect()
    // A click from the keyboard has no pointer position, so it lands around the middle
    const fromPointer = event.clientX || event.clientY
    block()
    burst(fromPointer ? event.clientX - area.left : random(0.25, 0.75) * area.width,
      fromPointer ? event.clientY - area.top : random(0.3, 0.6) * area.height)
  }

  cover.addEventListener('click', poke)
  cover.addEventListener('contextmenu', (event) => {
    if (!locked) return
    event.preventDefault()
    poke(event)
  })

  cover.addEventListener('focus', () => {
    pill.textContent = 'Demo active · Tab to leave'
    pill.classList.add('is-active')
  })
  cover.addEventListener('blur', () => {
    pill.textContent = idleLabel
    pill.classList.remove('is-active')
  })

  unlockButton.addEventListener('click', () => {
    if (locked) {
      unlock(false)
    } else {
      lock()
      cover.focus()
    }
  })

  relockButton.addEventListener('click', () => {
    lock()
    cover.focus()
  })

  pill.textContent = idleLabel
  lock()
})()
