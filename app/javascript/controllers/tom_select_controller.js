import { Controller } from "@hotwired/stimulus"
import "tom-select"

export default class extends Controller {
  static values = {
    create: { type: Boolean, default: false }
  }

  connect() {
    // Utilise window.TomSelect exposé par tom-select.complete.min.js
    this.select = new window.TomSelect(this.element, {
      plugins: this.element.multiple ? ["remove_button"] : [],
      create: this.createValue,
      createOnBlur: true,
      copyClassesToDropdown: false,
      dropdownParent: "body",
      controlInput: "<input>",
      render: {
        item: (data, escape) => `<div>${escape(data.text)}</div>`,
        option: (data, escape) => `<div>${escape(data.text)}</div>`,
        option_create: (data, escape) => {
          return `<div class="create">Créer <strong>${escape(data.input)}</strong>&hellip;</div>`
        }
      }
    })
  }

  disconnect() {
    this.select?.destroy()
  }
}
