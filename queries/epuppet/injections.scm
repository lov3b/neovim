; The tags hold Puppet, combined into one document so a block opened in one
; tag and closed in another still parses. The text between the tags gets
; the rendered file's regex syntax instead (lua/plugins/treesitter.lua).
((code) @injection.content
  (#set! injection.language "puppet")
  (#set! injection.combined))
