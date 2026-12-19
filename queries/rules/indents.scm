[
  (service_declaration)
  (match_declaration)
  (function_declaration)
  (function_argument)
  (function_params)
  (allow_declaration)
  (let_declaration)
  (return_statement)
  (paran)
  (list)
  (map)
] @indent.begin

; A block that is still being typed does not parse as a declaration yet
(ERROR
  "{") @indent.begin

[
  "}"
  "]"
  ")"
] @indent.branch

; Lines after a closed block go back to the level of the block itself
"}" @indent.end

(comment) @indent.ignore
