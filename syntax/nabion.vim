" Vim syntax for NABION, Nabi's data format: values, no Nabi keywords.
if exists("b:current_syntax")
  finish
endif

" BEGIN keywords: scripts/gen-syntax, from nabi-syntax's grammars/keywords.nabion
syn keyword nabionBoolean true false
syn keyword nabionNone none
" END keywords

syn match   nabionType "\<\u\w*\>"
syn match   nabionPath "\<\h\w*\ze::"
" A name before a single `:` is a field; true, false and none stay values.
syn match   nabionField "\<\%(r#\)\=\h\w*\ze\s*:\%(:\)\@!"

syn match   nabionNumber "\<0x[0-9a-fA-F_]\+\>"
syn match   nabionNumber "\<0b[01_]\+\>"
syn match   nabionNumber "\<0o[0-7_]\+\>"
syn match   nabionNumber "\<\d[0-9_]*\%(\.\d[0-9_]*\)\=\%([eE][+-]\=\d\+\)\=\>"

syn region  nabionString start=+"+ skip=+\\\\\|\\"+ end=+"+ contains=nabionEscape
syn region  nabionRawString start=+\<r\z(#*\)"+ end=+"\z1+
syn match   nabionEscape "\\\%(u{[0-9a-fA-F_]*}\|x\x\x\|.\)" contained
syn match   nabionChar "'\%(\\\%(u{[0-9a-fA-F_]*}\|x\x\x\|.\)\|[^'\\]\)'" contains=nabionEscape

syn match   nabionComment "//.*$" contains=nabionTodo
syn region  nabionComment start="/\*" end="\*/" contains=nabionComment,nabionTodo
syn keyword nabionTodo TODO FIXME XXX NOTE contained

hi def link nabionBoolean    Boolean
hi def link nabionNone       Constant
hi def link nabionType       Type
hi def link nabionPath       Include
hi def link nabionField      Identifier
hi def link nabionNumber     Number
hi def link nabionString     String
hi def link nabionRawString  String
hi def link nabionEscape     SpecialChar
hi def link nabionChar       Character
hi def link nabionComment    Comment
hi def link nabionTodo       Todo

let b:current_syntax = "nabion"
