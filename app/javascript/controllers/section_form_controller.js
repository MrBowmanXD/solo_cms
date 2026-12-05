import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["kind", "panel"]

  connect() {
    this.toggle()
  }

  toggle() {
    const kind = this.kindTarget.value

    this.panelTargets.forEach((panel) => {
      const kinds = (panel.dataset.kinds || "").split(" ").filter(Boolean)
      panel.hidden = !kinds.includes(kind)
    })
  }
}
