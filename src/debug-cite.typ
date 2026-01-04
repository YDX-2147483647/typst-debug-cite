#import "spec.typ"

#let match-types(types) = (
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

/// `tag` can be `"text" | "date" | "names"`.
#let match-vars(group, variables, tag: "text", suffix: " }, ") = {
  ```xml
  <text value='"[[group]]": { '/>
  <group delimiter=", ">
    [[inner]]
  </group>
  <text value='[[suffix]]'/>
  ```
    .text
    .replace("[[group]]", group)
    .replace("[[suffix]]", suffix)
    .replace(
      "[[inner]]",
      variables
        .map(v => (
          if tag == "date" {
            ```xml
            <date variable="[[v]]" form="numeric" prefix='"[[v]]": "' suffix='"' />
            ```.text
          } else {
            ```xml
            <TAG variable="[[v]]" prefix='"[[v]]": "' suffix='"' />
            ```
              .text
              .replace("TAG", tag)
          }
        ).replace("[[v]]", v))
        .join(),
    )
}


#let csl = (
  ```xml
  <?xml version='1.0' encoding='utf-8'?>
  <style xmlns="http://purl.org/net/xbiblio/csl" class="in-text" version="1.0">
    <info>
      <title>debug-cite</title>
      <id>https://typst.app/universe/package/debug-cite</id>
    </info>
    <macro name="debug">
      <group prefix="{ " suffix=" }">
        [[inner]]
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
    .replace("[[inner]]", {
      match-types(spec.types)

      match-vars("non-number-standard-variables", spec.non-number-standard-variables)
      match-vars("number-standard-variables", spec.number-standard-variables)
      match-vars("date-variable", spec.date-variables, tag: "date")
      match-vars("name-variable", spec.name-variables, tag: "names", suffix: "} ")
      // The space after `}` is intentional. Typst has a special design/bug for the trailing suffix.
      // https://github.com/typst/hayagriva/issues/411
    })
)

#let debug-cite(key, pretty-print: true, __internal-formatter: x => x, ..args) = {
  // `__internal-formatter` is a function that receives the result dictionary and generates the content to be displayed.
  // It is for HTML testing, and not meant to be used by regular end users.

  show: body => if pretty-print {
    // Convert the URL to plain text
    show link: it => it.body
    // Parse as JSON
    show regex(".+"): it => __internal-formatter(json(bytes(it.text)))
    body
  } else {
    body
  }

  cite(key, style: bytes(csl), ..args)
}
