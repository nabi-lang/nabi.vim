" Vim syntax for Nabi.
if exists("b:current_syntax")
  finish
endif

" BEGIN keywords: scripts/gen-syntax, from nabi-syntax's grammars/keywords.nabion
syn keyword nabiKeyword if else match while loop for in return break
syn keyword nabiKeyword continue try throw yield await catch finally
syn keyword nabiKeyword using
syn keyword nabiStorage fn let struct enum trait impl mod type union
syn keyword nabiStorage any
syn keyword nabiModifier pub unsafe async ref const static extern mut
syn keyword nabiOther use where throws rethrows
syn keyword nabiOperatorWord as is
syn keyword nabiBoolean true false
syn keyword nabiNone none
syn keyword nabiSelf self Self
syn keyword nabiType i8 i16 i32 i64 i128 isize u8 u16 u32 u64 u128
syn keyword nabiType usize f16 bf16 f32 f64 bool char str int float
syn keyword nabiType c_char
syn keyword nabiOther macro defer dyn move gen do
" END keywords

" pkg and sup only before ::; pkg and sub only in pub( ).
syn match   nabiPathRoot "\<\%(pkg\|sup\)\ze::"
syn match   nabiModifier "\%(\<pub\s*(\s*\)\@<=\%(pkg\|sub\)\>"

syn match   nabiUserType "\<\u\w*\>"

" x !in xs: one word operator. some only before a bound after : or ->.
syn match   nabiOperatorWord "!in\>"
syn match   nabiStorage "\%(\%(->\|[^:]:\)\s*\)\@<=\<some\ze\s\+[(A-Za-z_]"

" return@each: the label names the closure's callee.
syn match   nabiLabel "\%(\<return\)\@<=@\h\w*"

" r#name is an identifier, never a keyword; r#"..."# is a raw string.
syn match   nabiRawIdent "\<r#\h\w*"
syn match   nabiFunction "\<\%(r#\)\=\h\w*\>\ze\s*("
syn match   nabiFuncDef "\%(\<fn\s\+\)\@<=\%(r#\)\=\h\w*"
" name!(..), dep::name!(..), use dep::name!; but not try! or !=.
syn match   nabiMacro "\<\%(try!\)\@!\%(r#\)\=\h\w*!=\@!"

syn match   nabiNumber "\<0x[0-9a-fA-F_]\+\%(\%(i\|u\)\%(8\|16\|32\|64\|size\)\)\=\>"
syn match   nabiNumber "\<0b[01_]\+\%(\h\w*\)\=\>"
syn match   nabiNumber "\<0o[0-7_]\+\%(\h\w*\)\=\>"
" 1. is a float when no ., digit or name follows.
syn match   nabiNumber "\<\d[0-9_]*\.\%([.0-9_]\|\h\)\@!"
" A suffix is a name: 1u8, 0.5f16, 2bf16, 5kg.
syn match   nabiNumber "\<\d[0-9_]*\%(\.\d[0-9_]*\)\=\%([eE][+-]\=\d\+\)\=\%(\h\w*\)\=\>"

" date"2024-01-15": a #[literal] string prefix. b", r" and f" below win.
syn region  nabiString start=+\<\h\w*"+ skip=+\\"+ end=+"+ contains=nabiEscape
syn region  nabiString start=+\%(\<b\)\="+ skip=+\\"+ end=+"+ contains=nabiEscape
syn region  nabiRawString start=+\<r\z(#*\)"+ end=+"\z1+
syn region  nabiFString matchgroup=nabiString start=+f"+ skip=+\\"+ end=+"+ contains=nabiEscape,nabiInterp
syn region  nabiInterp matchgroup=nabiInterpDelim start=+{+ end=+}+ contained contains=nabiKeyword,nabiStorage,nabiModifier,nabiOther,nabiOperatorWord,nabiPathRoot,nabiSelf,nabiFunction,nabiNumber,nabiBoolean,nabiNone,nabiType,nabiUserType,nabiString,nabiRawString,nabiFString,nabiChar,nabiRawIdent,nabiMacro
syn match   nabiEscape "\\." contained
syn match   nabiChar "\%(\<[bc]\)\='\%(\\.\|[^'\\]\)'"

syn match   nabiComment "//.*$" contains=nabiTodo
syn region  nabiComment start="/\*" end="\*/" contains=nabiTodo
syn keyword nabiTodo TODO FIXME XXX NOTE SAFETY contained
syn region  nabiAttribute start="#!\=\[" end="\]" contains=nabiString

hi def link nabiKeyword      Statement
hi def link nabiStorage      Structure
hi def link nabiModifier     StorageClass
hi def link nabiOther        Keyword
hi def link nabiOperatorWord Operator
hi def link nabiPathRoot     Include
hi def link nabiLabel        Label
hi def link nabiBoolean      Boolean
hi def link nabiNone         Constant
hi def link nabiSelf         Identifier
hi def link nabiType         Type
hi def link nabiUserType     Type
hi def link nabiFunction     Function
hi def link nabiFuncDef      Function
hi def link nabiMacro        Macro
hi def link nabiNumber       Number
hi def link nabiString       String
hi def link nabiRawString    String
hi def link nabiFString      String
hi def link nabiInterpDelim  Special
hi def link nabiEscape       SpecialChar
hi def link nabiChar         Character
hi def link nabiComment      Comment
hi def link nabiTodo         Todo
hi def link nabiAttribute    PreProc

let b:current_syntax = "nabi"
