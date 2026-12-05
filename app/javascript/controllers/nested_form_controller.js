import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["template", "target"]

  add(event) {
    event.preventDefault()

    const html = this.templateTarget.innerHTML.replace(
      /NEW_RECORD/g,
      `${Date.now()}${Math.random().toString(36).slice(2)}`
    )
    this.targetTarget.insertAdjacentHTML("beforeend", html)
  }

  remove(event) {
    event.preventDefault()

    const item = event.target.closest("[data-nested-form-item]")
    if (!item) return

    const destroyField = item.querySelector("input[name*='[_destroy]']")
    if (destroyField) {
      destroyField.value = "1"
      item.classList.add("hidden")
    } else {
      item.remove()
    }
  }
}
