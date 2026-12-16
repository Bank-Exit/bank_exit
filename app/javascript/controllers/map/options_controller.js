import { Controller } from "@hotwired/stimulus";
import {
  storedMapView,
  storeMapView,
} from "controllers/helpers/map_view";

export default class extends Controller {
  static targets = ["view", "gestureHandling"];

  changeView({ target: { value } }) {
    storeMapView(value);

    this.dispatch("changeView", { detail: { view: value } });
  }

  toggleGestureHandling(e) {
    if (e.target.checked) {
      localStorage.setItem("force-gesture-handling", true);
    } else {
      localStorage.removeItem("force-gesture-handling");
    }

    this.dispatch("toggleGestureHandling");
  }

  // Before showing the options: the server renders them unset, the
  // filters morph them back, and the map can reset the view.
  sync() {
    const view = storedMapView();

    this.viewTargets.forEach((radio) => {
      radio.checked = radio.value === view;
    });
    this.gestureHandlingTarget.checked =
      localStorage.getItem("force-gesture-handling") === "true";
  }
}
