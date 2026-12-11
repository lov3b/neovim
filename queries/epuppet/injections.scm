; The tags hold Puppet, combined into one document so a block opened in one
; tag and closed in another still parses. The text between the tags is
; whatever file the template renders, so it stays plain.
((code) @injection.content
  (#set! injection.language "puppet")
  (#set! injection.combined))
