// Import and register the controllers from the importmap via controllers/**/*_controller,
// only once a page uses them: some import heavy libraries (Leaflet, Pelé...).
import { application } from "controllers/application"
import { lazyLoadControllersFrom } from "@hotwired/stimulus-loading"
lazyLoadControllersFrom("controllers", application)
