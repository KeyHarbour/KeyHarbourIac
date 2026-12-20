// Configure your import map in config/importmap.rb. Read more: https://github.com/rails/importmap-rails
import "@hotwired/turbo-rails"
import "controllers"
import "tabler"
import "tom-select"

document.addEventListener("turbo:load", () => {
  document.querySelectorAll('[data-bs-toggle="tooltip"]').forEach((el) => {
    window.bootstrap?.Tooltip.getOrCreateInstance(el)
  })
  document.querySelectorAll('[data-bs-toggle="popover"]').forEach((el) => {
    window.bootstrap?.Popover.getOrCreateInstance(el)
  })
  document.querySelectorAll('[data-bs-toggle="dropdown"]').forEach((el) => {
    window.bootstrap?.Dropdown.getOrCreateInstance(el)
  })
})

document.addEventListener("turbo:before-cache", () => {
  document.querySelectorAll('.dropdown-menu.show').forEach((menu) => {
    menu.classList.remove('show')
  })
  document.querySelectorAll('.tooltip, .popover').forEach((el) => el.remove())
})

document.addEventListener("turbo:load", () => {
  const navbar = document.querySelector(".navbar-nav")
  if (navbar) {
    // Force le navigateur à recalculer les pseudo-éléments ::after de Tabler
    navbar.style.display = "none"
    navbar.offsetHeight // Déclenche un reflow immédiat (invisible à l'œil nu)
    navbar.style.display = ""
  }
})
