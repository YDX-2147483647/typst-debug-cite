# typst-debug-cite

A snippet to debug bibliography entries by showing what CSL actually receives.

## Example usage

```typst
#import "debug-cite.typ": debug-cite

#debug-cite(<key>)

#bibliography("path/to/your.bib") // or *.yaml
```

<details>
<summary>Full code</summary>

```typst
#set page(height: auto, width: 300pt, margin: 15pt)

#import "debug-cite.typ": debug-cite

#debug-cite(<key>)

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
```

</details>

Output:

```typc
(
  type: ("broadcast",),
  non-number-standard-variables: (
    annote: "Season 1, Episode 1.",
    archive: "Streaming Platform",
    citation-key: "key",
    citation-label: "C61",
    note: "Season 1, Episode 1.",
    title: "Title of Episode",
    title-short: "Title of Episode",
    URL: "https://example.com/",
  ),
  number-standard-variables: (citation-number: "1"),
  date-variable: (issued: "2161"),
  name-variable: (author: "Creator, Another contributor "),
)

Bibliography
[1] Creator and Another contributor, “Title of Episode,” 2161. [Online]. Available: https://example.com/
```

## Why?

Biliography sources will be converted multiple times. Occasionally it is really difficult to predict which type and what variables the CSL style will receive.

Therefore, it would be helpful if we can inspect the bibliography entry.
The [citegeist package](https://typst.app/universe/package/citegeist) tells you what biblatex thinks, and this `debug-cite` snippet tells you what citationberg thinks.

Let’s take the entry type for an example.

```mermaid
flowchart TB

subgraph source
  bib
  yaml
end

subgraph typst
  biblatex
  hayagriva
  citationberg
end

bib["“@type” in *.bib file"]
-->|🔍 citegeist| biblatex["biblatex::EntryType<br>(33 types + 1 Unknown)"]
--> hayagriva["hayagriva::types::EntryType<br>(30 types)"]
-->|🔍 debug-cite| citationberg["citationberg::taxonomy::Kind<br>(45 CSL types)"]
--> output["Output<br>(PDF/SVG/PNG/HTML)"]

yaml["“type: …” in *.yaml file"] <-->|identical| hayagriva
csl[CSL style] --> output
```

1.  We write a certain type in a BibLaTeX `*.bib` file.

    Say, `@video`.

2.  When typst loads the `*.bib` file using the `biblatex` crate, the type is classified into one of the [34 `biblatex::EntryType`s](https://github.com/typst/biblatex/blob/4ed6a780d878e76512e41ccfaa899e34f5589f04/src/mechanics.rs#L19).

    In this case, `@video` becomes `biblatex::EntryType::Unknown("video")`.

3.  Now typst uses the `hayagriva` crate to manage bibliography, and further converts it to one of the [30 `hayagriva::types::EntryType`s](https://github.com/typst/hayagriva/blob/799cfdcc5811894f62949a63b155878e2f30b879/src/types/mod.rs#L143).

    Here, [all biblatex’s unknown type turn into hayagriva’s `EntryType::Misc`](https://github.com/typst/hayagriva/blob/799cfdcc5811894f62949a63b155878e2f30b879/src/interop.rs#L215). Although hayagriva does have a `EntryType::Video` variant, `Unknown("video")` is no exception.

4.  Finally typst passes data to the `citationberg` crate, and typesets the biliography with a CSL style. The CSL file might leverage `<if type="…">` for conditional rendering. [The CSL specification defines 45 types](https://docs.citationstyles.org/en/stable/specification.html#appendix-iii-types), so `citationberg::taxonomy::Kind` has 45 variants.

    Guess which citationberg’s type will match hayagriva’s `EntryType::Misc`? [`Kind::Document`](https://github.com/typst/hayagriva/blob/799cfdcc5811894f62949a63b155878e2f30b879/src/csl/taxonomy.rs#L697), and _also_ [`Kind::Webpage` if it has `url`](https://github.com/typst/hayagriva/blob/799cfdcc5811894f62949a63b155878e2f30b879/src/csl/taxonomy.rs#L676).

    Note that the above only applies to `*.bib`. If we use `*.yaml` instead, then there’s always a single match, which is
    
    - `Kind::MotionPicture` if the video does not have a parent (not an episode in a series), or

    - `Kind::Broadcast` if it has.

`(@_@)`

<details>
<summary>Test code for the above behaviour</summary>

```typst
#import "debug-cite.typ": debug-cite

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
```

</details>

## Links and future plan

This snippet is inspired by [How to parse BibTex `@incollection` or Hayagriva `type: anthos, parent-type: anthology` entry in CSL? - #3 by DiegoCasas](https://forum.typst.app/t/how-to-parse-bibtex-incollection-or-hayagriva-type-anthos-parent-type-anthology-entry-in-csl/2997/3).

It was developed while I was debugging [How do I determine which type a legislation bibentry will have in CSL?](https://forum.typst.app/t/how-do-i-determine-which-type-a-legislation-bibentry-will-have-in-csl/6481) and [Is there a way to cite TV Shows and Episodes with the MLA style?](https://forum.typst.app/t/is-there-a-way-to-cite-tv-shows-and-episodes-with-the-mla-style/6522).

I may publish it as a typst package later.
However, I seem to have found a bug of typst for nested `<group suffix="}">` in CSL. I won’t publish it until it’s further tested.

**Update**: Confirmed. [Nested group's suffixes may get trimmed · Issue #411 · typst/hayagriva · GitHub](https://github.com/typst/hayagriva/issues/411)

## Changelog

### 0.0.1

Initial version [posted on the forum](https://forum.typst.app/t/a-snippet-to-debug-bibliography-entries-by-showing-what-csl-receives/6539). It was never published to the Typst Universe.
