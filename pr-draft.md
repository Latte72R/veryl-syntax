# Fix Sublime syntax highlighting

Closes #3403.

## Summary

Update the Sublime syntax template in `highlightgen` and regenerate
`support/sublime/veryl.sublime-syntax`.

- Keep embedded-language bodies unhighlighted instead of applying Veryl rules.
  Track nested braces and return to Veryl at the outer `}}}` without requiring
  SystemVerilog, Python, or other external grammars.
- Highlight numeric literals and quote-prefixed clock domains. Avoid matching
  numeric prefixes inside domain names such as `'data_bus`, `'xray`, and `'hclk`.
- Give language literals and declaration names their appropriate scopes.
- Highlight operator families consistently with `keyword.operator`.

The changes also preserve raw/dollar identifier boundaries, prioritize comments
and strings over other rules, and recover unclosed strings at the end of a line.
Keyword lists continue to come from the parser's keyword categories.

## Validation

- Ran `cargo run -p highlightgen -- check` at each of the four commits.
- Ran `cargo clippy -p highlightgen --all-targets -- -D warnings` and
  `cargo fmt -p highlightgen --check` on the final version.
- Rendered the generated syntax in Typst and visually checked the before/after
  PDF. This is a rendering comparison, not validation in the Sublime application.

## Before / after

The attached PDF compares the original syntax with the generated syntax using
identical source text and the same theme.

<!-- Upload highlighting-fixed.pdf here using GitHub's attachment UI.
     Replace this comment with the Markdown link returned by GitHub. -->
