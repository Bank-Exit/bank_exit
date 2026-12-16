// Calls `callback` after each Turbo Stream is rendered. A morph updates the
// elements without reconnecting their controllers, nor their targets. The
// returned function removes the listener, in `disconnect()`.
export function afterStreamRender(callback) {
  const listener = (event) => {
    const render = event.detail.render;

    event.detail.render = async (stream) => {
      await render(stream);
      callback();
    };
  };

  document.addEventListener("turbo:before-stream-render", listener);

  return () => {
    document.removeEventListener("turbo:before-stream-render", listener);
  };
}
