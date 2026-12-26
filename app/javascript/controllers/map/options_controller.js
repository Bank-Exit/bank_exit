import { Controller } from "@hotwired/stimulus";
import {
  storedGestureHandling,
  storedMapView,
  storeGestureHandling,
  storeMapView,
} from "controllers/helpers/map_view";

export default class extends Controller {
  static targets = ["view", "gestureHandling"];
  static values = {
    defaultView: String,
    gestureHandling: Boolean,
  };

  changeView({ target: { value } }) {
    storeMapView(value);

    this.dispatch("changeView", { detail: { view: value } });
  }

  toggleGestureHandling(e) {
    storeGestureHandling(e.target.checked);

    this.dispatch("toggleGestureHandling");
  }

  // Before showing the options: the server renders them unset, the
  // filters morph them back, and the map can reset the view.
  sync() {
    const view = storedMapView(this.defaultViewValue);

    this.viewTargets.forEach((radio) => {
      radio.checked = radio.value === view;
    });
    this.gestureHandlingTarget.checked = storedGestureHandling(
      this.gestureHandlingValue,
    );
  }
}
