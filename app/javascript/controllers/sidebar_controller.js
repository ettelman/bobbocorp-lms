import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["sidebar"]

  connect() {
    // Initialize sidebar state on page load
    this.checkScreenSize()
    
    // Set up resize event listener
    this.resizeHandler = this.checkScreenSize.bind(this)
    window.addEventListener('resize', this.resizeHandler)
  }

  disconnect() {
    // Clean up event listener when controller is disconnected
    window.removeEventListener('resize', this.resizeHandler)
  }

  toggle(event) {
    // Toggle the sidebar visibility
    this.sidebarTarget.classList.toggle("-translate-x-full")
    
    // On mobile, close sidebar when clicking outside
    if (window.innerWidth < 640) {
      document.addEventListener('click', this.outsideClickHandler.bind(this), { once: true })
    }
  }

  outsideClickHandler(event) {
    // Close sidebar if user clicks outside of it (on mobile)
    if (!this.sidebarTarget.contains(event.target) && 
        !event.target.matches('#sidebar-toggle, #sidebar-toggle *')) {
      this.sidebarTarget.classList.add("-translate-x-full")
    }
  }

  checkScreenSize() {
    // On small screens, ensure sidebar starts hidden
    if (window.innerWidth < 640) { // sm breakpoint is 640px in Tailwind
      this.sidebarTarget.classList.add("-translate-x-full")
    } else {
      this.sidebarTarget.classList.remove("-translate-x-full")
    }
  }
} 