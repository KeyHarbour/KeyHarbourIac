import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static values = { url: String }

  refresh() {
    const form = this.element.closest("form")
    const params = new URLSearchParams(new FormData(form))
    this.element.src = `${this.urlValue}?${params.toString()}`
  }
}
