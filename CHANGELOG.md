# Changelog

All notable changes to this plugin. Versions follow semver, independent of the Nabi toolchain.

## 0.1.0 (unreleased)

First release.

- Filetype detection for `.nabi`, `.nabion` and `nabi.lock`, with
  filetype settings (4-space indents, `//` comments) and indentation.
- Vim syntax for Nabi and NABION, keywords from nabi-syntax.
- Neovim 0.9+: tree-sitter highlighting, folds, indents, injections and
  locals from the nabi-syntax queries; registers the `nabi` and `nabion`
  parsers with nvim-treesitter (`master` or `main`).
- Neovim 0.8+: starts `nabils` through the built-in LSP client, rooted at
  the nearest `nabi.nabion`; `g:nabi_lsp`, `g:nabi_server`,
  `g:nabi_treesitter` options.
- Help file `:help nabi`.
- Needs Nabi 0.1 or later for `nabils`; highlighting works without it.
