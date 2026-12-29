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
    let timer
    const say = (text) => {
      button.textContent = text
      button.classList.toggle('done', text !== 'Copy')
      clearTimeout(timer)
      if (text !== 'Copy') timer = setTimeout(say, 1500, 'Copy')
    }
    button.addEventListener('click', () =>
      navigator.clipboard.writeText(pre.textContent.trimEnd()).then(() => say('Copied'), () => say("Can't copy")))
    box.append(pre, button)
  }
}
