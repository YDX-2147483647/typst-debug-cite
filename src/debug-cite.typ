#import "spec.typ"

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
        spec.types.map(t => template.replace("[[type]]", t)).join()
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
      spec
        .date-variables
        .map(
          v => ```xml
          <date variable="[[v]]" form="numeric" prefix='"[[v]]": "' suffix='"' />
          ```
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
    // The space after `}` is intentional. Typst has a special design/bug for the trailing suffix.
    // https://github.com/typst/hayagriva/issues/411
    .text
    .replace(
      "[[inner]]",
      spec
        .name-variables
        .map(
          v => ```xml
          <names variable="[[v]]" prefix='"[[v]]": "' suffix='"' />
          ```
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
          spec.non-number-standard-variables,
        ),
        match-standard-variable(
          "number-standard-variables",
          spec.number-standard-variables,
        ),
      ).join(),
    )
    .replace("[[match-date-variable]]", match-date-variable)
    .replace("[[match-name-variable]]", match-name-variable)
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
