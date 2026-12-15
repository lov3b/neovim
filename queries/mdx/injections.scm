; Markdown's injections, except that JavaScript gets tsx. Not inherited from
; markdown: that would also read the JavaScript as Markdown, where a `*` or
; `_` starts emphasis.
(fenced_code_block
  (info_string
    (language) @injection.language)
  (code_fence_content) @injection.content)

((minus_metadata) @injection.content
  (#set! injection.language "yaml")
  (#offset! @injection.content 1 0 -1 0)
  (#set! injection.include-children))

((plus_metadata) @injection.content
  (#set! injection.language "toml")
  (#offset! @injection.content 1 0 -1 0)
  (#set! injection.include-children))

; HTML rather than tsx: a blank line ends the block, so an element with
; Markdown in it has its tags in separate blocks. HTML accepts an unclosed
; tag, where tsx reads the text after it as code.
((html_block) @injection.content
  (#set! injection.language "html")
  (#set! injection.combined)
  (#set! injection.include-children))

; Text that is JavaScript or JSX as a whole: an import or export, an
; {expression}, or an element with props that are not valid HTML.
((inline) @injection.content
  (#match? @injection.content "^((import|export) |\\{\\_.*\\}$|\\<\\_.*\\>$)")
  (#set! injection.language "tsx")
  (#set! injection.include-children))

((inline) @injection.content
  (#not-match? @injection.content "^((import|export) |\\{\\_.*\\}$|\\<\\_.*\\>$)")
  (#set! injection.language "markdown_inline"))

((pipe_table_cell) @injection.content
  (#set! injection.language "markdown_inline"))
