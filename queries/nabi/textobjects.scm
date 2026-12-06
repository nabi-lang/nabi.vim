; Text objects for nvim-treesitter-textobjects (@function.outer and the
; rest). Not from nabi-syntax: edited here.

(function_item
  body: (block
    .
    "{"
    _+ @function.inner
    "}")) @function.outer

(function_signature_item) @function.outer

(closure_expression
  body: (_) @function.inner) @function.outer

(struct_item
  body: (_
    .
    [
      "{"
      "("
    ]
    _+ @class.inner
    [
      "}"
      ")"
    ])) @class.outer

(enum_item
  body: (_
    .
    "{"
    _+ @class.inner
    "}")) @class.outer

(union_item
  body: (_
    .
    "{"
    _+ @class.inner
    "}")) @class.outer

(trait_item
  body: (_
    .
    "{"
    _+ @class.inner
    "}")) @class.outer

(impl_item
  body: (_
    .
    "{"
    _+ @class.inner
    "}")) @class.outer

(mod_item
  body: (_
    .
    "{"
    _+ @class.inner
    "}")) @class.outer

(parameters
  [
    (parameter)
    (self_parameter)
  ] @parameter.inner)

(closure_parameters
  (_) @parameter.inner)

(arguments
  (_) @parameter.inner)

(call_expression) @call.outer

(call_expression
  arguments: (arguments
    .
    "("
    _+ @call.inner
    ")"))

[
  (line_comment)
  (block_comment)
] @comment.outer

(attribute_item) @attribute.outer
