require 'application_system_test_case'

class AutocompleteTest < ApplicationSystemTestCase
  test 'should ignore late suggestions from an obsolete request' do
    visit_with_stimulus '/en/directory'

    result = evaluate_async_script(<<~JS)
      const done = arguments[arguments.length - 1];
      const originalFetch = window.fetch;

      (async () => {
        const element = document.querySelector('[data-controller="directories"]');
        const controller = window.Stimulus.getControllerForElementAndIdentifier(
          element,
          "directories",
        );
        const pending = [];

        window.fetch = (_url, options) => new Promise((resolve) => {
          pending.push({ resolve, signal: options.signal });
        });

        try {
          const first = controller.fetchResults("Old");
          const second = controller.fetchResults("New");
          const response = (value) => new Response(
            JSON.stringify([{ value }]),
            { status: 200, headers: { "Content-Type": "application/json" } },
          );

          pending[1].resolve(response("New"));
          await second;
          pending[0].resolve(response("Old"));
          await first;

          return {
            aborted: pending[0].signal?.aborted ?? false,
            suggestions: [...controller.datalistTarget.options].map((option) => option.value),
          };
        } finally {
          window.fetch = originalFetch;
        }
      })().then(done).catch((error) => done({ error: error.message }));
    JS

    assert_nil result['error']
    assert_equal ['New'], result['suggestions']
    assert result['aborted']
  end

  test 'should connect the address autocomplete controller' do
    visit_with_stimulus '/en/directory/new'

    assert page.evaluate_script(<<~JS)
      (() => {
        const element = document.querySelector(
          '[data-controller="admin--address"]',
        );
        const controller = window.Stimulus.getControllerForElementAndIdentifier(
          element,
          "admin--address",
        );

        return controller?.inputTarget === element.querySelector("input") &&
          typeof controller?.fetchResults === "function";
      })()
    JS
  end
end
