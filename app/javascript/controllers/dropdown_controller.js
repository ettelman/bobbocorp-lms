import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["menu"]

  connect() {
    // Initialize the dropdown as hidden
    this.hideMenu()
  }

  toggle(event) {
    event.stopPropagation()
    if (this.menuTarget.classList.contains('hidden')) {
      this.showMenu()
    } else {
      this.hideMenu()
    }
  }

  hide(event) {
    // Only hide if clicking outside the dropdown
    if (!this.element.contains(event.target)) {
      this.hideMenu()
    }
  }

  showMenu() {
    this.menuTarget.classList.remove('hidden')
  }

  hideMenu() {
    this.menuTarget.classList.add('hidden')
  }
} 