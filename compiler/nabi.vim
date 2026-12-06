" Vim compiler file for nabi, the Nabi package manager and build tool.
"   :compiler nabi
"   :make build   :make check   :make test   :make run   :make lint
" Diagnostics are nabic's: a head line, then where it is, then the
" snippet and its notes:
"   error[E0040]: mismatched types: `let x` expects `i64`, found `str`
"     --> src/main.nabi:2:18
"      |
"    2 |     let x: i64 = "a";
"      |                  ^^^
"      = help: or, to keep the `str`, drop `: i64`
" A label in another file is a `::: file:line:col: msg` line in between.
" Paths are relative to the directory nabi runs in: Vim's.

if exists("current_compiler")
  finish
endif
let current_compiler = "nabi"

if exists(":CompilerSet") != 2
  command -nargs=* CompilerSet setlocal <args>
endif

let s:cpo_save = &cpo
set cpo&vim

CompilerSet makeprg=nabi\ $*

CompilerSet errorformat=
      \%-Gerror:\ could\ not\ %.%#,
      \%Eerror[E%n]:\ %m,
      \%Efatal[E%n]:\ %m,
      \%Wwarning[E%n]:\ %m,
      \%Inote[E%n]:\ %m,
      \%Eerror:\ %m,
      \%C%\\s%#-->\ %f:%l:%c,
      \%C%\\s%#=\ %m,
      \%C%\\s%#\|%.%#,
      \%C%\\s%#%\\d%\\+\ \|%.%#,
      \%C%\\s%#...,
      \%C%\\s%#:::\ %.%#,
      \%-G%.%#

let &cpo = s:cpo_save
unlet s:cpo_save
