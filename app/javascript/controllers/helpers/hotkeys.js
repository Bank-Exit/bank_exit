// Shared rules of the keyboard shortcuts, used by the `hotkey`, `theme` and
// `settings` controllers. Not a controller, so Stimulus does not register it.

const TYPING_FIELDS = "input:not([type='checkbox']), textarea, select";

// Keys typed in a field belong to the field, not to the shortcuts.
export function isTyping(event) {
  return (
    event.target.closest(TYPING_FIELDS) !== null ||
    event.target.isContentEditable
  );
}

// WCAG 2.1.4: shortcuts made of a single character (letter, digit or symbol,
// with or without Shift) only work once enabled with Shift + H.
export function isDisabledCharacterKey(event) {
  const isCharacterKey =
    event.key.length === 1 && !event.ctrlKey && !event.metaKey && !event.altKey;

  return (
    isCharacterKey && !document.body.classList.contains("has-shortcuts")
  );
}
