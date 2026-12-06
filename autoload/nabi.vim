" Text objects for Nabi buffers, set up by ftplugin/nabi.vim:
"   af  a function: its attributes and doc comments, `fn` line, body
"   if  inside a function: the lines of its body
"   ac  an item: struct, enum, union, trait, impl or mod, as af
"   ic  inside an item: the lines of its body
" A count selects the count-th enclosing one.

" A line that starts a fn, after visibility and qualifiers.
let s:fn = '^\s*\%(pub\%((\_[^)]*)\)\=\s\+\)\=\%(\%(const\|unsafe\|async\|yield\|extern\%(\s\+"[^"]*"\)\=\)\s\+\)*fn\>'
" A line that starts an item with a body.
let s:item = '^\s*\%(pub\%((\_[^)]*)\)\=\s\+\)\=\%(unsafe\s\+\)\=\%(struct\|enum\|union\|trait\|impl\|mod\)\>'

" Whether the cursor is in a string or comment, by syntax or tree-sitter
" highlight.
function! s:in_text() abort
  let l:names = map(synstack(line('.'), col('.')), 'synIDattr(v:val, "name")')
  return !empty(filter(l:names, 'v:val =~? "string\\|comment\\|char"'))
endfunction

" The body of the definition starting on line `start`: [open, close]
" lines of its braces, or [] when it has none (a `;` comes first).
function! s:body(start) abort
  let l:view = winsaveview()
  call cursor(a:start, 1)
  let l:open = search('[{;]', 'cW')
  while l:open > 0 && s:in_text()
    let l:open = search('[{;]', 'W')
  endwhile
  let l:out = []
  if l:open > 0 && getline('.')[col('.') - 1] ==# '{'
    let l:open = line('.')
    let l:close = searchpair('{', '', '}', 'W', 's:in_text()')
    if l:close > 0
      let l:out = [l:open, l:close]
    endif
  endif
  call winrestview(l:view)
  return l:out
endfunction

" The first line of the attributes and doc comments right above `start`.
function! s:head(start) abort
  let l:top = a:start
  while l:top > 1 && getline(l:top - 1) =~# '^\s*\%(#\[\|///\|//!\)'
    let l:top -= 1
  endwhile
  return l:top
endfunction

" The count-th definition matching `pat` around the cursor: [head, start,
" open, close], or [] when there is none.
function! s:find(pat, count) abort
  let l:view = winsaveview()
  let l:here = line('.')
  let l:found = []
  let l:left = a:count
  let l:flags = 'bcW'
  while 1
    let l:start = search(a:pat, l:flags)
    let l:flags = 'bW'
    if l:start == 0
      break
    endif
    let l:b = s:body(l:start)
    if !empty(l:b) && l:b[1] >= l:here
      let l:found = [s:head(l:start), l:start] + l:b
      let l:left -= 1
      if l:left == 0
        break
      endif
    endif
  endwhile
  call winrestview(l:view)
  return l:left == 0 ? l:found : []
endfunction

" Select definition `kind` ("fn" or "item"), whole (`inner` 0) or its
" body (`inner` 1).
function! nabi#textobj(kind, inner) abort
  let l:d = s:find(a:kind ==# 'fn' ? s:fn : s:item, v:count1)
  if empty(l:d)
    return
  endif
  let [l:head, l:start, l:open, l:close] = l:d
  if !a:inner
    execute 'normal! ' . l:head . 'GV' . l:close . 'G'
  elseif l:close - l:open > 1
    execute 'normal! ' . (l:open + 1) . 'GV' . (l:close - 1) . 'G'
  else
    " A body on one line, or an empty one: what is between the braces.
    call cursor(l:open, 1)
    call search('{', 'cW')
    normal! vi{
  endif
endfunction
