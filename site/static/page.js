// Safari on iPhones only shows `:active` when the page listens to touches.
document.addEventListener('touchstart', () => {}, { passive: true })

// The two lists at the top of a page on a phone. A link can lead to this same page, so nothing else would close them.
const lists = document.querySelectorAll('.bar details')
const closeLists = () => { for (const list of lists) list.open = false }
document.addEventListener('click', (e) => { if (!e.target.closest('.bar details') || e.target.closest('.bar a')) closeLists() })
document.addEventListener('keydown', (e) => {
  if (e.key !== 'Escape') return
  // Someone with a keyboard goes on from the button of the list, and not from a link that is gone.
  document.activeElement.closest('.bar [open]')?.querySelector('summary').focus()
  closeLists()
})
// The menu is longer than a phone, so it opens at the page you are on.
document.querySelector('.bar-menu')?.addEventListener('toggle', (e) => {
  const list = e.target.querySelector('nav'), here = list.querySelector('[aria-current]')
  if (e.target.open && here) list.scrollTop = here.offsetTop - list.clientHeight / 2
})

// Counts how often the install command is copied, with the button or by hand. `owleeEvent` is only there where visits are counted.
const countInstall = (text) => { if (text.includes('/install.sh')) window.owleeEvent?.('copy-install') }
document.addEventListener('copy', () => countInstall(String(getSelection())))

// A button on each code block that copies it. Without this script, the page only lacks the buttons.
if (navigator.clipboard) {
  for (const pre of document.querySelectorAll('.docs main pre, .home pre:has(.language-sh)')) {
    const box = document.createElement('div')
    box.className = 'code'
    pre.replaceWith(box)
    const button = document.createElement('button')
    button.type = 'button'
    button.className = 'copy-code'
    // Screen readers say the new text after a click.
    button.setAttribute('aria-live', 'polite')
    button.textContent = 'Copy'
    button.dataset.icon = 'copy'
    let timer
    const say = (text) => {
      button.textContent = text
      button.dataset.icon = text === 'Copied' ? 'check' : 'copy'
      button.classList.toggle('done', text !== 'Copy')
      clearTimeout(timer)
      if (text !== 'Copy') timer = setTimeout(say, 1500, 'Copy')
    }
    button.addEventListener('click', () =>
      navigator.clipboard.writeText(pre.textContent.trimEnd()).then(() => { say('Copied'); countInstall(pre.textContent) }, () => say("Can't copy")))
    box.append(pre, button)
  }
}

// The bars of the benchmark grow in the time that was measured. Without this script, they are just there.
const speed = document.querySelector('.speed')
if (speed && 'IntersectionObserver' in window && !matchMedia('(prefers-reduced-motion: reduce)').matches) {
  const run = () => {
    for (const cell of speed.querySelectorAll('td:last-child')) {
      const time = parseFloat(cell.textContent) * 1000
      cell.animate([{ transform: 'scaleX(0)' }, { transform: 'scaleX(1)' }], { duration: time, fill: 'backwards', pseudoElement: '::before' })
    }
  }
  const box = document.createElement('div')
  speed.replaceWith(box)
  const note = document.createElement('p')
  note.className = 'replay'
  const again = document.createElement('button')
  again.type = 'button'
  again.textContent = 'Run again'
  again.addEventListener('click', run)
  note.append('The bars grow in real time. ', again)
  box.append(speed, note)
  // Once, when the last one can be seen. A phone on its side may not have room for all.
  new IntersectionObserver((seen, watcher) => { if (seen.some((s) => s.isIntersecting)) { watcher.disconnect(); run() } }, { threshold: 0.9 }).observe(speed.querySelector('tbody tr:last-child'))
}

// A picture with one large button on the film, and the normal controls once it plays. Without this script, they are always there.
const film = document.querySelector('.film video')
if (film) {
  const cover = document.createElement('button')
  cover.type = 'button'
  cover.className = 'cover'
  cover.style.backgroundImage = `url("${film.poster}")`
  const label = document.createElement('span')
  label.textContent = '1:30'
  cover.setAttribute('aria-label', 'Play the film, 1:30')
  cover.append(label)
  film.controls = false
  film.after(cover)
  const open = () => {
    if (cover.classList.contains('gone')) return
    cover.classList.remove('waits')
    cover.classList.add('gone')
    film.controls = true
    film.tabIndex = 0
    // The button is gone, so the keyboard goes on with the film.
    if (document.activeElement === cover) film.focus({ preventScroll: true })
  }
  const play = () => {
    if (film.controls && !film.paused) return
    cover.classList.add('waits')
    // If it can't play, the normal controls say why.
    film.play().catch(open)
  }
  film.addEventListener('playing', open)
  film.addEventListener('ended', () => {
    // Full screen shows only the film, so the button would not be there.
    if (document.fullscreenElement) document.exitFullscreen()
    const here = document.activeElement === film
    label.textContent = 'Watch again'
    cover.removeAttribute('aria-label')
    film.controls = false
    cover.classList.remove('gone')
    if (here) cover.focus({ preventScroll: true })
    film.removeAttribute('tabindex')
  })
  cover.addEventListener('click', play)
  // The link goes to the film by itself. Who clicks on it wants to watch, so it also starts.
  document.querySelector('.watch')?.addEventListener('click', play)
}

// Counts visits, without cookies. Only on the real site, and not for a page that Chrome loads early until it is opened.
if (location.hostname === 'bloodleaf.imsus.dev') {
  const count = () => {
    const script = document.createElement('script')
    script.src = 'https://stats.imsus.dev/data.js'
    script.dataset.site = 'pub_CYkGztwr5wCdjzDOFGpM'
    // A link to a part of the same page isn't a new visit.
    script.dataset.excludeHash = 'true'
    document.head.append(script)
  }
  if (document.prerendering) document.addEventListener('prerenderingchange', count, { once: true })
  else count()
}
