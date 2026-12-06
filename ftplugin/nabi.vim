if exists("b:did_ftplugin")
  finish
endif
let b:did_ftplugin = 1

setlocal commentstring=//\ %s
setlocal comments=sO:*\ -,mO:*\ \ ,exO:*/,s1:/*,mb:*,ex:*/,://
setlocal expandtab
setlocal shiftwidth=4
setlocal softtabstop=4
setlocal textwidth=0

let b:undo_ftplugin = "setlocal commentstring< comments< expandtab< shiftwidth< softtabstop< textwidth<"

" :make build, :make check, :make test (compiler/nabi.vim).
if get(g:, "nabi_compiler", 1)
  compiler nabi
  let b:undo_ftplugin .= " | setlocal makeprg< errorformat< | unlet! b:current_compiler"
endif

" af / if: a function, its body. ac / ic: an item (struct, enum, union,
" trait, impl, mod), its body. See autoload/nabi.vim.
if get(g:, "nabi_textobjects", 1)
  for [s:key, s:kind, s:inner] in [["af", "fn", 0], ["if", "fn", 1], ["ac", "item", 0], ["ic", "item", 1]]
    for s:mode in ["x", "o"]
      execute s:mode . "noremap <silent> <buffer> " . s:key
            \ . " :<C-u>call nabi#textobj('" . s:kind . "', " . s:inner . ")<CR>"
      let b:undo_ftplugin .= " | silent! " . s:mode . "unmap <buffer> " . s:key
    endfor
  endfor
  unlet s:key s:kind s:inner s:mode
endif
