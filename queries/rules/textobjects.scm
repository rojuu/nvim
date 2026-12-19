; Functions
;----------

(function_declaration
  body: (function_body) @function.inner) @function.outer

(function_call_expression
  params: (function_params) @call.inner) @call.outer

(function_argument
  arg: (identifier) @parameter.inner)

(function_params
  param: (_) @parameter.inner)

; Blocks
;-------

(service_declaration) @block.outer

(match_declaration) @block.outer

(match_declaration
  [
    (function_declaration)
    (match_declaration)
    (allow_declaration)
  ]+ @block.inner)

(allow_declaration
  expression: (_) @conditional.inner) @conditional.outer

; Comments
;---------

(comment) @comment.inner

(comment)+ @comment.outer
