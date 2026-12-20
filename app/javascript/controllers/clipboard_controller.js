import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["source", "button"]
  static values = {
    successText: String
  }

  copy() {
    const text = this.sourceTarget.value ?? this.sourceTarget.textContent.trim()

    navigator.clipboard.writeText(text).then(() => {
      this.showFeedback()
    })
  }

  showFeedback() {
    const originalHTML = this.buttonTarget.innerHTML
    const label = this.hasSuccessTextValue ? this.successTextValue : this.defaultLabel

    this.buttonTarget.innerHTML = `
      <svg xmlns="http://w3.org" class="icon text-success" width="24" height="24" viewBox="0 0 24 24" stroke-width="2" stroke="currentColor" fill="none" stroke-linecap="round" stroke-linejoin="round"><path stroke="none" d="M0 0h24v24H0z" fill="none"/><path d="M5 12l5 5l10 -10" /></svg>
      ${label}
    `
    this.buttonTarget.classList.add("text-success")

    setTimeout(() => {
      this.buttonTarget.innerHTML = originalHTML
      this.buttonTarget.classList.remove("text-success")
    }, 2000)
  }

  get defaultLabel() {
    const lang = document.documentElement.lang?.slice(0, 2)
    return lang === "fr" ? "Copié !" : "Copied!"
  }
}
