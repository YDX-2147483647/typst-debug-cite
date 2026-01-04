#import "../src/lib.typ": debug-cite as _debug-cite

// Simplify outputs for comparison.
#let debug-cite = _debug-cite.with(
  __internal-formatter: x => html.script(repr(x)),
)
#show bibliography: none

#debug-cite(<key>)

#{
  // Fix “error: failed to determine link anchor”
  show link: it => it.body

  // Test raw result
  debug-cite(<key>, pretty-print: false)
}

#bibliography(bytes(
  ```yaml
  key:
    type: video
    title: Title of Episode
    author:
      - Creator
      - Another contributor
    director: Director
    date: 2161
    note: Season 1, Episode 1.
    archive: Streaming Platform
    url: https://example.com
    parent:
      title: Title of TV Series
      author: Production company
  ```.text,
))
