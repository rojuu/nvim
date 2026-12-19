; Later patterns take priority over earlier ones

; Identifiers
;------------

(identifier) @variable

(member_expression
  member: (identifier) @variable.member)

((identifier) @variable.builtin
  (#any-of? @variable.builtin "request" "resource"))

; `foo.request` is a plain member, not the builtin
(member_expression
  member: (identifier) @variable.member
  (#any-of? @variable.member "request" "resource"))

(function_argument
  arg: (identifier) @variable.parameter)

(typecheck_expression
  type: (identifier) @type.builtin)

(service_name_identifier) @module

; Functions
;----------

(function_declaration
  name: (identifier) @function)

(function_call_expression
  name: (identifier) @function.call)

((function_call_expression
  name: (identifier) @function.builtin)
  (#any-of? @function.builtin "get" "getAfter" "exists" "existsAfter" "debug"))

(member_expression
  member: (function_call_expression
    name: (identifier) @function.method.call))

; Keywords
;---------

[
  "rules_version"
  "service"
  "match"
  "allow"
  "let"
] @keyword

"function" @keyword.function

"return" @keyword.return

"if" @keyword.conditional

[
  "in"
  "is"
] @keyword.operator

(allow_operation_literal) @attribute

; Operators
;----------

[
  "="
  "=="
  "!="
  "<"
  "<="
  ">"
  ">="
  "+"
  "-"
  "*"
  "/"
  "%"
  "&&"
  "||"
  "!"
] @operator

(ternary_expression
  [
    "?"
    ":"
  ] @keyword.conditional.ternary)

; Punctuation
;------------

[
  ";"
  ","
  "."
] @punctuation.delimiter

(allow_declaration
  ":" @punctuation.delimiter)

(entry
  ":" @punctuation.delimiter)

[
  "("
  ")"
  "["
  "]"
  "{"
  "}"
] @punctuation.bracket

; Literals
;---------

(string) @string

(int) @number

(float) @number.float

(boolean) @boolean

(null) @constant.builtin

(entry
  key: (string) @property)

; Paths
;------

(path_string) @string.special.path

(path_string
  "/" @punctuation.delimiter)

(path_capture_string
  "/" @punctuation.delimiter)

(path_capture_group_string
  "/" @punctuation.delimiter)

(path_reference_string
  "/" @punctuation.delimiter)

(path_bind_string
  "/" @punctuation.delimiter)

(path_reference_string
  "$" @punctuation.special)

(path_capture_group_string
  "=**" @operator)

(path_capture_string
  value: (identifier) @variable.parameter)

(path_capture_group_string
  value: (identifier) @variable.parameter)

; Comments
;---------

(comment) @comment @spell
