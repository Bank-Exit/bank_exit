# Contributing to This Rails Project

Thanks for your interest in contributing! This guide will help you get started and ensure that your contributions align with the project's practices.

## ✍️ How to Contribute

1. Create a new branch, prefixed with the type of change (`feat/`, `fix/`, `refactor/`, ...):

   ```bash
   git switch -c feat/your-feature-name
   ```

2. Make your changes, with tests.

3. Run the whole CI locally (RuboCop, Herb, security audits, Minitest and RSpec suites, seeds):

   ```bash
   bin/ci
   ```

4. Commit your changes following [Conventional Commits](https://www.conventionalcommits.org/):

   ```bash
   git commit -m "feat(maps): add the X filter to the map"
   ```

5. Push your branch:

   ```bash
   git push origin feat/your-feature-name
   ```

6. Open a **pull request** (PR) on GitHub.

---

## ✅ Contribution Guidelines

- Keep PRs focused and concise: one change per commit.
- Follow Ruby/Rails conventions (use RuboCop).
- Write ERB views as the Herb formatter would output them, and lint them with `bundle exec herb lint`.
- Write new tests with Minitest in `test/`. The RSpec suite in `spec/` is being migrated: do not add new specs.
- Avoid adding unnecessary dependencies: small features can live in `lib/` instead of requiring a gem.
- JavaScript is loaded with Importmap: no bundler and no `package.json`.
- Be respectful and constructive in all discussions.

### Commit messages

Commits are grouped by type in the changelog so their title must start with one of these types, followed by an optional scope:

- `feat` – A new feature.
- `fix` – A bug fix.
- `refactor` – A code change that neither fixes a bug nor adds a feature.
- `perf` – A performance improvement.
- `docs` – Documentation only.
- `style` – Formatting, without code change.
- `test` – Adding or fixing tests.
- `chore` / `ci` – Maintenance and CI tasks.

Wrap code identifiers in backticks, e.g. ``refactor(coins): remove `CoinDecorator` ``.

---

## 📄 License

By contributing, you agree that your code will be released under the project's license (see `LICENSE` file).

---

Thank you for contributing 🙌
