import { Controller } from "@hotwired/stimulus"
import FullCalendar from "fullcalendar"

// Expose FullCalendar globalement pour que le fichier de locales puisse le trouver
window.FullCalendar = FullCalendar

export default class extends Controller {
  static values = {
    url: String,
    locale: { type: String, default: "fr" },
    translations: Object
  }

  async connect() {
    // Charge les locales APRÈS que window.FullCalendar soit défini
    await import("fullcalendar-locales")

    this.calendar = new FullCalendar.Calendar(this.element, {
      locale: this.localeValue,
      initialView: 'listYear',
      displayEventTime: false,
      allDayText: '',
      headerToolbar: {
        left: 'prev,next today',
        center: 'title',
        right: 'dayGridMonth,listMonth,listYear'
      },
      buttonText: this.hasTranslationsValue ? this.translationsValue : {
        today:        "Aujourd'hui",
        dayGridMonth: "Vue Mensuelle",
        timeGridWeek: "Planning Heures",
        listMonth:    "Liste du Mois",
        listYear:     "Agenda Annuel"
      },
      editable: false,
      selectable: true,
      events: this.urlValue
    })

    this.calendar.render()
  }

  disconnect() {
    if (this.calendar) {
      this.calendar.destroy()
    }
  }
}
