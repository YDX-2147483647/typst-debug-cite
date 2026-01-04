#import "template.typ": debug-cite, template
#show: template

// The three citations below match different types.
// Explanation can be found in README.

= BibTeX
#debug-cite(<youtube-bib>)
= YAML
#debug-cite(<youtube-yaml>)
= YAML + parent
#debug-cite(<youtube-yaml-parent>)

#bibliography((
  bytes(
    ```yaml
    youtube-yaml:
      type: video
      author: John Doe
      title: How to Use BibLaTeX for Video Citations
      date: 2025-03-15
      url:
        value: https://www.youtube.com/watch?v=abc123def456
        date: 2025-10-23
    youtube-yaml-parent:
      type: video
      author: John Doe
      title: How to Use BibLaTeX for Video Citations
      date: 2025-03-15
      url:
        value: https://www.youtube.com/watch?v=abc123def456
        date: 2025-10-23
      parent:
        title: A list
    ```.text,
  ),
  bytes(
    ```bib
    @video{youtube-bib,
      author       = {John Doe},
      title        = {How to Use BibLaTeX for Video Citations},
      date         = {2025-03-15},
      url          = {https://www.youtube.com/watch?v=abc123def456},
      urldate      = {2025-10-23},
    }
    ```.text,
  ),
))
