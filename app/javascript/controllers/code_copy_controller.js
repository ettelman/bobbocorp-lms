
import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  connect() {
    // Debug: ensure controller is connected
    console.log("📋 code-copy controller connected to:", this.element)
    this.addCopyButtons()

    // Observe for dynamically added content
    const observer = new MutationObserver(() => this.addCopyButtons())
    observer.observe(this.element, { childList: true, subtree: true })
  }

  addCopyButtons() {
    this.element.querySelectorAll('pre').forEach(pre => {
      // Skip if we've already added a button
      if (pre.querySelector('.copy-button')) return

      // Find the code element inside; if none, copy the entire pre text
      const code = pre.querySelector('code') || pre
      if (!code.textContent.trim()) return

      // Create the copy button with improved styling
      const button = document.createElement('button')
      button.type = 'button'
      button.innerText = 'Copy'
      button.className = 
        'copy-button absolute top-2 right-3 bg-blue-900 hover:bg-blue-700 text-white text-xs font-semibold px-2 py-2 rounded-lg shadow'

      // Copy to clipboard on click, with success feedback
      button.addEventListener('click', async () => {
        try {
          await navigator.clipboard.writeText(code.textContent.slice(0, -4))
          button.innerText = 'Copied!'
          button.classList.remove('bg-blue-900', 'hover:bg-blue-700')
          button.classList.add('bg-green-600', 'hover:bg-green-700')
          setTimeout(() => {
            button.innerText = 'Copy'
            button.classList.remove('bg-green-600', 'hover:bg-green-700')
            button.classList.add('bg-blue-900', 'hover:bg-blue-700')
          }, 2000)
        } catch (err) {
          console.error('Copy failed:', err)
          button.innerText = 'Error'
        }
      })

      // Position pre relative for absolute button placement
      pre.style.position = 'relative'
      pre.appendChild(button)
    })
  }
}