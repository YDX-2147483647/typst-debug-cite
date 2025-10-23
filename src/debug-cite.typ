// The lists of types and varieables are copied from the CSL spec.
// https://docs.citationstyles.org/en/v1.0.2/specification.html

#let types = (
  "article",
  "article-journal",
  "article-magazine",
  "article-newspaper",
  "bill",
  "book",
  "broadcast",
  "chapter",
  "classic",
  "collection",
  "dataset",
  "document",
  "entry",
  "entry-dictionary",
  "entry-encyclopedia",
  "event",
  "figure",
  "graphic",
  "hearing",
  "interview",
  "legal_case",
  "legislation",
  "manuscript",
  "map",
  "motion_picture",
  "musical_score",
  "pamphlet",
  "paper-conference",
  "patent",
  "performance",
  "periodical",
  "personal_communication",
  "post",
  "post-weblog",
  "regulation",
  "report",
  "review",
  "review-book",
  "software",
  "song",
  "speech",
  "standard",
  "thesis",
  "treaty",
  "webpage",
)

#let non-number-standard-variables = (
  "abstract",
  "annote",
  "archive",
  "archive_collection",
  "archive_location",
  "archive-place",
  "authority",
  "call-number",
  "citation-key",
  "citation-label",
  "collection-title",
  "container-title",
  "container-title-short",
  "dimensions",
  "division",
  "DOI",
  "event",
  "event-title",
  "event-place",
  "genre",
  "ISBN",
  "ISSN",
  "jurisdiction",
  "keyword",
  "language",
  "license",
  "medium",
  "note",
  "original-publisher",
  "original-publisher-place",
  "original-title",
  "part-title",
  "PMCID",
  "PMID",
  "publisher",
  "publisher-place",
  "references",
  "reviewed-genre",
  "reviewed-title",
  "scale",
  "source",
  "status",
  "title",
  "title-short",
  "URL",
  "volume-title",
  "year-suffix",
)

#let number-standard-variables = (
  "chapter-number",
  "citation-number",
  "collection-number",
  "edition",
  "first-reference-note-number",
  "issue",
  "locator",
  "number",
  "number-of-pages",
  "number-of-volumes",
  "page",
  "page-first",
  "part-number",
  "printing-number",
  "section",
  "supplement-number",
  "version",
  "volume",
)

#let date-variables = (
  "accessed",
  "available-date",
  "event-date",
  "issued",
  "original-date",
  "submitted",
)

#let name-variables = (
  "author",
  "chair",
  "collection-editor",
  "compiler",
  "composer",
  "container-author",
  "contributor",
  "curator",
  "director",
  "editor",
  "editorial-director",
  "editor-translator",
  "executive-producer",
  "guest",
  "host",
  "illustrator",
  "interviewer",
  "narrator",
  "organizer",
  "original-author",
  "performer",
  "producer",
  "recipient",
  "reviewed-author",
  "script-writer",
  "series-creator",
  "translator",
)

#let match-type = (
  ```xml
  <text value='"type": ['/>
  <group delimiter=", ">
    [[inner]]
  </group>
  <text value="], "/>
  ```
    .text
    .replace(
      "[[inner]]",
      {
        let template = ```xml
        <choose><if type="[[type]]">
          <text value="[[type]]" prefix='"' suffix='"' />
        </if></choose>
        ```.text
        types.map(t => template.replace("[[type]]", t)).join()
      },
    )
)

#let match-standard-variable(group, variables) = {
  ```xml
  <text value='"[[group]]": { '/>
  <group delimiter=", ">
    [[inner]]
  </group>
  <text value=" }, "/>
  ```
    .text
    .replace("[[group]]", group)
    .replace("[[inner]]", {
      let template = ```xml
      <text variable="[[variable]]" prefix='"[[variable]]": "' suffix='"' />
      ```.text
      variables.map(v => template.replace("[[variable]]", v)).join()
    })
}

#let match-date-variable = {
  ```xml
  <text value='"date-variable": { '/>
  <group delimiter=", ">
    [[inner]]
  </group>
  <text value=' }, '/>
  ```
    .text
    .replace(
      "[[inner]]",
      date-variables
        .map(
          v => `<date variable="[[v]]" form="numeric" prefix='"[[v]]": "' suffix='"' />`
            .text
            .replace("[[v]]", v),
        )
        .join(),
    )
}

#let match-name-variable = {
  ```xml
  <text value='"name-variable": { '/>
  <group delimiter=", ">
    [[inner]]
  </group>
  <text value='} '/>
  ```
    // There might be a typst bug for the trailing suffix.
    .text
    .replace(
      "[[inner]]",
      name-variables
        .map(
          v => `<names variable="[[v]]" prefix='"[[v]]": "' suffix='"' />`
            .text
            .replace("[[v]]", v),
        )
        .join(),
    )
}


#let csl = (
  ```xml
  <?xml version='1.0' encoding='utf-8'?>
  <style xmlns="http://purl.org/net/xbiblio/csl" class="in-text" version="1.0">
    <info>
      <title>Which CSL</title>
      <id>https://typst.app/universe/package/which-csl</id>
    </info>
    <macro name="debug">
      <group prefix="{ " suffix=" }">
        [[match-type]]
        [[match-standard-variables]]
        [[match-date-variable]]
        [[match-name-variable]]
      </group>
    </macro>
    <citation>
      <layout>
        <text macro="debug" />
      </layout>
    </citation>
    <bibliography>
      <layout>
        <text value="This CSL style is only intended for citations, not bibliography." />
      </layout>
    </bibliography>
  </style>
  ```
    .text
    .replace("[[match-type]]", match-type)
    .replace(
      "[[match-standard-variables]]",
      (
        match-standard-variable(
          "non-number-standard-variables",
          non-number-standard-variables,
        ),
        match-standard-variable(
          "number-standard-variables",
          number-standard-variables,
        ),
      ).join(),
    )
    .replace("[[match-date-variable]]", match-date-variable)
    .replace("[[match-name-variable]]", match-name-variable)
)

#let debug-cite(key, pretty-print: true, ..args) = {
  show: body => if pretty-print {
    // Convert the URL to plain text
    show link: it => it.body
    // Parse as JSON
    show regex(".+"): it => json(bytes(it.text))
    body
  } else {
    body
  }

  cite(key, style: bytes(csl), ..args)
}
