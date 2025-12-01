// Configure your import map in config/importmap.rb.
import "@hotwired/turbo-rails"
import "controllers"
import "trix"
import "@rails/actiontext"
import { DirectUpload } from "@rails/activestorage"
import "flowbite"

// ---- Trix toolbar fixes and icon styling ----
document.addEventListener("trix-initialize", (event) => {
  const trixEditor = event.target

  // Heading and quote buttons
  const headingButton = trixEditor.toolbarElement.querySelector(".trix-button--icon-heading-1")
  const quoteButton   = trixEditor.toolbarElement.querySelector(".trix-button--icon-quote")

  if (headingButton) {
    headingButton.addEventListener("click", () => {
      trixEditor.editor.activateAttribute("heading1")
    })
  }
  if (quoteButton) {
    quoteButton.addEventListener("click", () => {
      trixEditor.editor.activateAttribute("quote")
    })
  }

  // Make all toolbar icons white for dark backgrounds
  trixEditor.toolbarElement
    .querySelectorAll(".trix-button")
    .forEach(button => {
      const icon = button.querySelector("svg") || button
      icon.style.filter = "brightness(0) invert(1)"
    })
})

// ---- Handle file upload and proper metadata storage ----
document.addEventListener("trix-attachment-add", (event) => {
  const attachment = event.attachment

  if (attachment.file) {
    const upload = new DirectUpload(
      attachment.file,
      "/rails/active_storage/direct_uploads",
      {
        directUploadWillStoreFileWithXHR: (xhr) => {
          xhr.upload.addEventListener("progress", (e) => {
            const pct = (e.loaded / e.total) * 100
            attachment.setUploadProgress(pct)
          })
        }
      }
    )

    upload.create((error, blob) => {
      if (error) {
        console.error(`Error uploading file: ${error.message}`)
        attachment.remove()
        return
      }

      // Build a signed‐blobs URL that includes the filename
      const url = `/rails/active_storage/blobs/redirect/` +
                  `${blob.signed_id}/` +
                  `${encodeURIComponent(blob.filename)}`

      // **Important**: include filename, contentType, and byteSize
      attachment.setAttributes({
        sgid:        blob.signed_id,
        url:         url,
        href:        url,
        filename:    blob.filename,        // <-- here!
        contentType: blob.content_type,    // <-- and here
        byteSize:    blob.byte_size        // <-- and here
      })
    })
  }
})

// ---- Validate accepted file types ----
document.addEventListener("trix-file-accept", (event) => {
  const allowed = ['image/jpeg', 'image/png', 'image/gif', 'image/webp']
  if (!allowed.includes(event.file.type)) {
    event.preventDefault()
    alert("Only JPEG, PNG, GIF, and WebP images are supported.")
  }
})

// ---- Flowbite initialization (no more attachment hack) ----
function initializeFlowbite() {
  if (typeof window.initFlowbite === 'function') {
    window.initFlowbite()
  }

  // Close dropdowns when links/buttons inside are clicked
  document
    .querySelectorAll('[id^="dropdown-"]')
    .forEach(dropdown => {
      dropdown.querySelectorAll('a, button:not([type="button"])')
        .forEach(el => {
          el.addEventListener('click', () => {
            if (window.Dropdown) {
              new window.Dropdown(dropdown).hide()
            } else {
              dropdown.classList.add('hidden')
            }
          })
        })
    })
}

;["turbo:load", "turbo:render", "DOMContentLoaded"].forEach(evt =>
  document.addEventListener(evt, initializeFlowbite)
)
