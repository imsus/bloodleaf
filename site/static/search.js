// The search window. Its results come from /search/, which has all the docs and is fetched when the window first opens.
// Without this script, "Search" is a link to that page.
const link = document.querySelector('header a[rel=search]')
const make = (tag, props) => Object.assign(document.createElement(tag), props)
const plain = (el) => el.textContent.replace(/\s+/g, ' ').trim()

// Everything that can be found: pages, headings, the rows of tables, and texts.
function read(html) {
  const found = []
  const doc = new DOMParser().parseFromString(html, 'text/html')
  for (const extra of doc.querySelectorAll('a[href*="/changelog/#v"], [role=doc-noteref], [role=doc-backlink]')) extra.remove()
  for (const part of doc.querySelectorAll('main > section')) {
    const [title, about, ...rest] = part.children
    const page = plain(title)
    const address = title.querySelector('a').getAttribute('href')
    let heading = { name: page, where: '', text: plain(about), url: address }
    found.push(heading)
    for (const el of rest) {
      if (/^H[2-6]$/.test(el.tagName)) {
        heading = { name: plain(el), where: page, text: '', url: `${address}#${el.id}` }
        found.push(heading)
      } else if (el.tagName === 'TABLE') {
        for (const row of el.querySelectorAll('tbody tr')) {
          const [name, ...cells] = [...row.cells].map(plain)
          const text = cells.join(' · ')
          found.push({ name, text, code: !!row.querySelector('td:first-child code'), where: heading.where ? `${page} › ${heading.name}` : page, url: at(heading.url, cells.at(-1)) })
        }
      } else {
        for (const block of /^[UO]L$/.test(el.tagName) ? el.children : [el]) {
          const text = plain(block)
          heading.text ||= text
          found.push({ ...heading, text, only: true })
        }
      }
    }
  }
  return found
}

// Browsers scroll to these words and mark them. The heading before them is for browsers that can't.
function at(url, text) {
  const words = text.split(' ').slice(0, 8).join(' ').replace(/[^\p{L}\p{N}]+$/u, '')
  return `${url}${url.includes('#') ? '' : '#'}:~:text=${encodeURIComponent(words).replaceAll('-', '%2D')}`
}

const wholeWords = (text) => new Set(text.split(/[^\p{L}\p{N}_-]+/u).map((w) => w.replace(/^-+/, '')))

// Lower is better: the exact name, whole words in a name, its start, whole words in the text, and last a part of a word.
function rank(entry, wanted) {
  const all = wanted.split(' ')
  const name = entry.name.toLowerCase()
  const text = `${name} ${entry.where.toLowerCase()} ${entry.text.toLowerCase()}`
  if (!all.every((w) => text.includes(w))) return -1
  const whole = (words) => all.every((w) => words.has(w))
  if (!entry.only) {
    if (name.split(', ').includes(wanted)) return 0
    if (whole(wholeWords(name))) return 1
    if (name.startsWith(wanted)) return 2
  }
  if (whole(wholeWords(text))) return 3
  return !entry.only && all.every((w) => name.includes(w)) ? 4 : 5
}

function search(entries, wanted) {
  const seen = new Set()
  return entries
    .map((entry) => ({ entry, rank: rank(entry, wanted) }))
    .filter((hit) => hit.rank >= 0)
    .sort((a, b) => a.rank - b.rank)
    // A heading comes once, and not again for each text under it.
    .filter(({ entry }) => !seen.has(entry.url) && seen.add(entry.url))
    .slice(0, 8)
    .map((hit) => hit.entry)
}

function marked(el, text, words) {
  const first = Math.min(...words.map((w) => text.toLowerCase().indexOf(w)).filter((i) => i >= 0), text.length)
  if (first < text.length && first > 90) text = `… ${text.slice(text.lastIndexOf(' ', first - 40) + 1)}`
  const either = words.map((w) => w.replace(/[.*+?^${}()|[\]\\]/g, '\\$&')).join('|')
  // With brackets in the pattern, every second part is a match.
  text.split(new RegExp(`(${either})`, 'gi')).forEach((part, i) => el.append(i % 2 ? make('mark', { textContent: part }) : part))
  return el
}

if (link && window.HTMLDialogElement) {
  const box = make('dialog', { className: 'search' })
  box.setAttribute('aria-label', 'Search the docs')
  // Not type=search: there, the first Esc only empties the field.
  const input = make('input', { type: 'text', enterKeyHint: 'go', placeholder: 'A setting, an error code, a word', autocomplete: 'off', spellcheck: false })
  for (const [name, value] of Object.entries({ role: 'combobox', 'aria-label': 'Search the docs', 'aria-expanded': 'false', 'aria-controls': 'results', 'aria-autocomplete': 'list', autocapitalize: 'off', autocorrect: 'off' })) input.setAttribute(name, value)
  const close = make('button', { type: 'button', textContent: 'Close', onclick: () => box.close() })
  const list = make('div', { id: 'results' })
  list.setAttribute('role', 'listbox')
  list.setAttribute('aria-label', 'Results')
  const note = make('p')
  note.setAttribute('aria-live', 'polite')
  const top = make('div', { className: 'search-top' })
  top.append(input, close)
  box.append(top, list, note)
  document.body.append(box)

  let entries
  let chosen = 0

  const choose = (i) => {
    chosen = i
    ;[...list.children].forEach((row, n) => row.setAttribute('aria-selected', n === i))
    if (list.children[i]) input.setAttribute('aria-activedescendant', list.children[i].id)
    else input.removeAttribute('aria-activedescendant')
  }

  const show = () => {
    const wanted = input.value.trim().toLowerCase().replace(/\s+/g, ' ')
    const hits = wanted && entries ? search(entries, wanted) : []
    const words = wanted.split(' ')
    list.replaceChildren(...hits.map((hit, i) => {
      const row = make('a', { id: `result-${i}`, href: hit.url, tabIndex: -1 })
      row.setAttribute('role', 'option')
      const name = marked(make(hit.code ? 'code' : 'b'), hit.name, words)
      row.append(name, ' ', make('small', { textContent: hit.where }), marked(make('span'), hit.text, words))
      return row
    }))
    input.setAttribute('aria-expanded', hits.length > 0)
    choose(0)
    list.scrollTop = 0
    note.textContent = !entries ? 'Loading…'
      : !wanted ? ''
      : !hits.length ? `Nothing found for “${input.value.trim()}”. Try one word, such as “feed”.`
      : hits.length === 8 ? 'The best 8 results' : `${hits.length} ${hits.length === 1 ? 'result' : 'results'}`
  }

  const open = async () => {
    if (box.open) return
    box.showModal()
    input.select()
    show()
    if (entries) return
    try {
      const answer = await fetch(link.href)
      if (!answer.ok) throw new Error(answer.status)
      entries = read(await answer.text())
      show()
    } catch {
      location.href = link.href
    }
  }

  // The keyboard of a phone covers the page without making it smaller.
  const fit = () => box.style.setProperty('--visible', `${visualViewport.height}px`)
  visualViewport?.addEventListener('resize', fit)

  link.setAttribute('aria-keyshortcuts', '/')
  link.title = 'Search (press /)'
  link.addEventListener('click', (e) => {
    // A new tab or window still opens the page.
    if (e.metaKey || e.ctrlKey || e.shiftKey) return
    e.preventDefault()
    open()
  })
  addEventListener('keydown', (e) => {
    if (e.key !== '/' || e.metaKey || e.ctrlKey || e.altKey || e.target.closest?.('input, textarea, select, [contenteditable]')) return
    e.preventDefault()
    open()
  })
  input.addEventListener('input', show)
  input.addEventListener('keydown', (e) => {
    if (e.key === 'Escape' && !e.isComposing) { e.preventDefault(); box.close(); return }
    const many = list.children.length
    if (!many || e.isComposing) return
    if (e.key === 'ArrowDown' || e.key === 'ArrowUp') {
      e.preventDefault()
      choose((chosen + (e.key === 'ArrowDown' ? 1 : many - 1)) % many)
      list.children[chosen].scrollIntoView({ block: 'nearest' })
    } else if (e.key === 'Enter') {
      e.preventDefault()
      list.children[chosen].click()
    }
  })
  list.addEventListener('mousemove', (e) => {
    const row = e.target.closest('a')
    if (row) choose([...list.children].indexOf(row))
  })
  // A result can be on this same page, so nothing else would close the window.
  list.addEventListener('click', (e) => { if (e.target.closest('a') && !e.metaKey && !e.ctrlKey && !e.shiftKey) box.close() })
  box.addEventListener('click', (e) => { if (e.target === box) box.close() })
}
