// Delays the methods listed in the `static debounces` of the controller until
// they have not been called for `wait` milliseconds. Call it in `connect()`.
export function useDebounce(controller, { wait }) {
  const { debounces, prototype } = controller.constructor;
  const timeouts = {};

  debounces.forEach((name) => {
    // Read from the prototype: the method of the instance is already
    // debounced when the controller reconnects.
    const method = prototype[name];

    controller[name] = (...args) => {
      clearTimeout(timeouts[name]);
      timeouts[name] = setTimeout(() => method.apply(controller, args), wait);
    };
  });

  // Pending calls must not run on the next page.
  const { disconnect } = controller;

  controller.disconnect = () => {
    Object.values(timeouts).forEach((timeout) => clearTimeout(timeout));

    controller.disconnect = disconnect;
    controller.disconnect();
  };
}
