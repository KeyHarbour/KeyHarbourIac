import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["checkbox", "select"]

  connect() {
    this.toggle() // Vérifie l'état dès le chargement de la page
  }

  toggle() {
    this.selectTarget.disabled = this.checkboxTarget.checked
  }
}
