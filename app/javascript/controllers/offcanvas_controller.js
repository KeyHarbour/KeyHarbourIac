import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["frame"]

  connect() {
    // Récupère l'instance Tabler ou Bootstrap disponible globalement
    const OffcanvasClass = window.tabler?.Offcanvas || window.bootstrap?.Offcanvas
    this.panel = OffcanvasClass ? OffcanvasClass.getOrCreateInstance(this.element) : null

    // Ouvre le panneau dès que le turbo-frame a chargé la réponse
    this.frameTarget.addEventListener("turbo:frame-load", () => {
      this.panel?.show()
    })

    // Vide le cadre à la fermeture
    this.element.addEventListener("hidden.bs.offcanvas", () => {
      this.frameTarget.innerHTML = ""
      this.frameTarget.removeAttribute("src")
    })
  }
}
