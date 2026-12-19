; extends

; The queries in nvim-treesitter already handle styled.div`<css>`, styled.div<T>`<css>`,
; styled.div<{ prop: type }>`<css>`, styled(Component)`<css>` and css`<css>`.
; These are the typed forms they miss.

; styled(Component)<{ prop: type }>`<css>`
(call_expression
  function: (non_null_expression
    (instantiation_expression
      (call_expression
        function: (identifier) @_name
        (#eq? @_name "styled"))
      type_arguments: (type_arguments)))
  arguments: ((template_string) @injection.content
    (#offset! @injection.content 0 1 0 -1)
    (#set! injection.include-children)
    (#set! injection.language "styled")))

; styled.div.attrs({ prop: "foo" })<{ prop: type }>`<css>`
(call_expression
  function: (non_null_expression
    (instantiation_expression
      (call_expression
        function: (member_expression
          object: (member_expression
            object: (identifier) @_name
            (#eq? @_name "styled"))))
      type_arguments: (type_arguments)))
  arguments: ((template_string) @injection.content
    (#offset! @injection.content 0 1 0 -1)
    (#set! injection.include-children)
    (#set! injection.language "styled")))

; styled.div<{ prop: "a" | "b" }>`<css>`, which is parsed as comparisons with an object
(binary_expression
  left: (binary_expression
    left: (member_expression
      object: (identifier) @_name
      (#eq? @_name "styled")
      property: (property_identifier))
    right: (object))
  right: (template_string) @injection.content
  (#offset! @injection.content 0 1 0 -1)
  (#set! injection.include-children)
  (#set! injection.language "styled"))
