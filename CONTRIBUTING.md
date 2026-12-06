# Contributing to nabi.vim

The Vim and Neovim plugin for Nabi: filetype detection, syntax, indentation,
`:compiler nabi`, text objects, tree-sitter queries, and LSP wiring to
`nabils`.

## Development

Point your plugin manager at a local checkout, or add this directory to your
`runtimepath`. The LSP needs `nabils` on your `PATH` (install Nabi).

`queries/` and the keyword lines of `syntax/` come from
[nabi-syntax](https://github.com/nabi-lang/nabi-syntax): change them there,
then run `scripts/sync --from ../nabi-syntax`. The one exception is
`queries/nabi/textobjects.scm`, the plugin's own, which the sync keeps.

## Testing

```sh
nvim --headless -u NONE -l test/run.lua
```

runs the plugin on `test/fixture` in a headless Neovim: filetypes,
settings, indent, highlighting, the compiler's errorformat, text objects,
and `nabils` (attach, settings, lenses, `nabi.test` in a terminal, hover,
diagnostics as you type). `NABILS=/path/to/nabils` tests another server. To test the
tree-sitter side, build the parsers from a nabi-syntax checkout and point
`NABI_PARSERS` at them:

```sh
for g in nabi nabion; do
  tree-sitter build -o /tmp/nabi-parsers/parser/$g.so ../nabi-syntax/tree-sitter/$g
done
NABI_PARSERS=/tmp/nabi-parsers nvim --headless -u NONE -l test/run.lua
```

## Submitting

Open a pull request against `main` with `scripts/sync --check` and the test
passing. By contributing you agree that your work is licensed under both MIT
and Apache-2.0, the project's dual license.

## Sign your work

Nabi uses the [Developer Certificate of Origin 1.1](https://developercertificate.org/)
(DCO) instead of a CLA. By adding a `Signed-off-by` line to a commit you
certify that you wrote the change, or otherwise have the right to submit it
under this repository's license. `git commit -s` adds the line:

```text
Signed-off-by: Your Name <you@example.com>
```

Use your name and an email you can be reached at; the email must be the
commit's author email. The `DCO / Check sign-off` check fails a pull request with an
unsigned commit. To fix it, run `git commit --amend -s` (last commit) or
`git rebase --signoff main` (every commit), then push again. The full text
of the DCO is in the
[organization's CONTRIBUTING.md](https://github.com/nabi-lang/.github/blob/main/CONTRIBUTING.md#developer-certificate-of-origin).
