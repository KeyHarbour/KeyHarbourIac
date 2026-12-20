import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["target", "template"]

  add(event) {
    event.preventDefault()

    // Remplace l'index temporaire NEW_RECORD par un timestamp unique pour éviter tout conflit
    const content = this.templateTarget.innerHTML.replace(/NEW_RECORD/g, new Date().getTime().toString())
    this.targetTarget.insertAdjacentHTML("beforebegin", content)
  }

  remove(event) {
    event.preventDefault()

    const wrapper = event.target.closest(".nested-fields")

    // Si l'enregistrement existe déjà en base, on le masque et on coche _destroy = 1
    if (wrapper.dataset.newRecord === "false") {
      wrapper.style.display = "none"
      wrapper.querySelector("input[name*='_destroy']").value = "1"
    } else {
      // Sinon, on supprime simplement l'élément du DOM
      wrapper.remove()
    }
  }
}
