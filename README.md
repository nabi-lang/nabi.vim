<img src="https://raw.githubusercontent.com/nabi-lang/nabi/main/assets/icons/icon-512-transparent.png" alt="Nabi" width="96">

# Nabi for Vim and Neovim

[![CI](https://github.com/nabi-lang/nabi.vim/actions/workflows/ci.yml/badge.svg)](https://github.com/nabi-lang/nabi.vim/actions/workflows/ci.yml) [![License: MIT OR Apache-2.0](https://img.shields.io/badge/license-MIT%20OR%20Apache--2.0-blue)](#license)

Nabi language support for Vim and Neovim: syntax highlighting and filetype
settings for `.nabi` and `.nabion` (and `nabi.lock`), tree-sitter
highlighting on Neovim, plus (on Neovim) the Nabi language server `nabils`
wired up through the built-in LSP client.

## Install

Point your plugin manager at this repository:

```vim
" vim-plug
Plug 'nabi-lang/nabi.vim'
```

```lua
-- lazy.nvim
{ "nabi-lang/nabi.vim" }
```

Or add it to your runtimepath directly:

```vim
set runtimepath^=/path/to/nabi.vim
```

`:help nabi` covers the same in Vim's help.

## Highlighting

Neovim highlights with tree-sitter when the `nabi` and `nabion` parsers are
installed, and with the Vim syntax in `syntax/` otherwise. The parsers
are built from [nabi-syntax](https://github.com/nabi-lang/nabi-syntax);
this plugin registers them with
[nvim-treesitter](https://github.com/nvim-treesitter/nvim-treesitter)
(`master` or `main` branch) and ships the queries, so:

```vim
:TSInstall nabi nabion
```

Load nvim-treesitter before this plugin, or `:TSInstall` will not know
`nabi`. Without nvim-treesitter, build the parsers from a nabi-syntax
checkout with the tree-sitter CLI:

```sh
tree-sitter build -o ~/.local/share/nvim/site/parser/nabi.so tree-sitter/nabi
tree-sitter build -o ~/.local/share/nvim/site/parser/nabion.so tree-sitter/nabion
```

```lua
vim.g.nabi_treesitter = 0   -- keep the Vim syntax on Neovim
```

Vim uses `syntax/nabi.vim` and `syntax/nabion.vim`; their keyword lines
come from nabi-syntax's keyword lists, and the NABION syntax knows only
NABION's values.

## Language server (Neovim)

Install Nabi 0.1 or later so `nabils` is on your `PATH`
(<https://nabi-lang.org/download>); `plugin/nabi.lua` then starts the
server for every nabi buffer, rooted at the nearest `nabi.nabion`.

```lua
vim.g.nabi_lsp = 0                 -- turn the server off (highlighting stays)
vim.g.nabi_server = "/path/nabils"  -- override the command (string or table)
```

The server gives hover (`K`), go to definition, completion (`<C-x><C-o>`),
signature help (`<C-s>` in insert mode), rename (`grn`) and quick fixes
(`gra`), including `nabi add` for a missing package. The keys are Neovim 0.11's
defaults.

### Classic Vim, coc.nvim, vim-lsp

`nabils` speaks LSP over stdin/stdout, so point any client at it:

```jsonc
// coc-settings.json
{ "languageserver": { "nabi": { "command": "nabils", "filetypes": ["nabi"] } } }
```

```vim
" vim-lsp
if executable('nabils')
  au User lsp_setup call lsp#register_server({
    \ 'name': 'nabils', 'cmd': {->['nabils']}, 'allowlist': ['nabi'] })
endif
```

## Development

`queries/` and the keyword lines of `syntax/` (between `" BEGIN keywords`
and `" END keywords`) are copies of nabi-syntax at the commit in
`nabi-syntax.rev`. Change them there, then sync:

```sh
scripts/sync --from ../nabi-syntax   # copy from a checkout, pin its HEAD
scripts/sync                         # fetch at the pinned commit
scripts/sync --check                 # what CI runs
```

`nvim --headless -u NONE -l test/run.lua` tests the plugin; see
[CONTRIBUTING.md](CONTRIBUTING.md).

## License

Licensed under either of [MIT](LICENSE-MIT) or [Apache-2.0](LICENSE-APACHE), at your option.
