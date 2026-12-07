// Calls `appear()` on the controller, only once, when its element becomes
// visible. The returned observer must be disconnected in `disconnect()`.
export function useIntersection(controller, options = {}) {
  const observer = new IntersectionObserver((entries) => {
    if (!entries.some((entry) => entry.isIntersecting)) return;

    observer.disconnect();
    controller.appear();
  }, options);

  observer.observe(controller.element);

  return observer;
}
