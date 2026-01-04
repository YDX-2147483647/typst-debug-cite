#import "template.typ": debug-cite, template
#show: template

#let sources = ()

// Suggested by vmartel08 on 2025-12-17
// https://forum.typst.app/t/a-snippet-to-debug-bibliography-entries-by-showing-what-csl-receives/6539/5
#debug-cite(
  <editor-translator>,
  extra-names: ("editor", "translator", "editor-translator", "editortranslator"),
)
#sources.push(
  ```bib
  @book{editor-translator,
    editor = {The Editor},
    translator = {The Editor},
  }
  ```.text,
)

// https://zotero-chinese.com/styles/ conventions
// https://github.com/zotero-chinese/csl-m-schema-rng/blob/31461c910231fc0749044bae9780e5a69f734558/patches/csl-schema.patch
// https://github.com/zotero-chinese/styles/blob/b12ff646e48d114b0d993224de1d2e030f0e6bfa/lib/data/items/gbt7714-data.json#L228-L264
#debug-cite(
  <gbt7714.b.1:12.edited>,
  extra-vars: ("DOI",),
  extra-names: ("original-author",),
  extra-dates: ("accessed",),
)
#sources.push(
  ```yaml
  gbt7714.b.1:12.edited:
    type: book
    title: 递归宏观经济理论
    author:
      - 扬奎斯特
      - 萨金特
    affiliated:
      - role: translator
        names:
          - 杨斌
          - 王忠玉
          - 陈彦斌
          - 严高剑
    edition: 2
    page-range: 798
    page-total: 813
    language: zh-CN
    serial-number:
      isbn: 978-7-300-11595-5
      # CSTR is a nonstandard variable for GB/T 32843—2016《科技资源标识》
      cstr: 32003.36.ChinaXiv.202303.00020.V1
    url:
      value: https://example.com
      date: 2026-01-04
    publisher:
      name: 中国人民大学出版社
      location: 北京
    parent:
      - type: book
        title: 经济科学译库
        date: 2010
        issue: 1
      - type: original
        title: Recursive macroeconomic theory
        author:
          - Lars Ljungqvist
          - Thomas J. Sargent
        publisher:
          name: China Renmin University Press
          location: Beijing
        # original-jurisdiction is a zotero-chinese convention.
        jurisdiction: Earth
  ```.text,
)


#bibliography(sources.map(bytes))
