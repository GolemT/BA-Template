#import "/lib/deps.typ": *
#import "/lib/common.typ": *

#let base-project(
  type: "",
  language: "de",
  sans-font: "Noto Sans",
  serif-font: "Times New Roman",
  par-leading: .65em,
  par-spacing: 1.2em,
  title: "",
  authors: (),
  keywords: (),
  description: "",
  study-group: "",
  module: "",
  contact-details: "",
  academic-reviewer: "",
  company-reviewer: "",
  submission-date: "",
  header-logo: none,
  header-logo-everywhere: false,
  university-logo: none,
  company-logo: none,
  show-list-of-figures: false,
  show-list-of-tables: false,
  show-list-of-code: false,
  show-list-of-todos: false,
  acronyms: none,
  appendix: none,
  glossary: none,
  bibliography: none,
  restriction-notice: none,
  foreword: none,
  gendering-note: none,
  title-page,
  body,
) = {
  transl(data: yaml("/translations.yml"))
  set document(
    author: authors.map(a => a.name).join(", "),
    title: title,
    keywords: keywords,
    description: description,
  )
  set text(size: 12pt)

  set page(
    background: if header-logo != none and header-logo-everywhere {
      align(top, header-logo)
    } else { none },
    margin: (
      left: 25mm,
      right: 25mm,
      top: 25mm,
      bottom: 25mm,
    ),
    numbering: none,
    number-align: end,
  )
  set cite(style: "american-psychological-association", form: "prose")
  set par(justify: true, linebreaks: "optimized", leading: 1.5em, spacing: 2.3em)

  set linebreak(justify: false)
  set text(
    font: sans-font,
    lang: language,
    hyphenate: false,
  )
  set figure(gap: 2em)
  show table: set par(justify: false)
  show footnote.entry: set text(size: 10pt)
  show footnote.entry: set footnote.entry(gap: 1em)
  show figure.caption: set text(size: 10pt)
  show figure.caption: set par(leading: 1em)
  show math.equation: set text(weight: 400)
  show heading: set block(above: 2em, below: 1.5em)
  show heading: set text(size: 12pt, weight: "bold")
  show heading.where(level: 1): set text(size: 14pt, weight: "bold")
  show heading.where(level: 4): it => text(it.body, weight: "bold")
  set heading(bookmarked: true)

  show outline: clean-footnote
  show cite: count
  show footnote: count
  show footnote.entry: it => {
    [
      #show: none
      #count(
        if it.note.body.has("children") {
          it.note.body.children.filter(e => e.func() != ref).join("")
        } else {
          it.note.body
        },
        type: "footnote",
      )
    ]
    it
  }

  show figure: it => if it.kind != "glossarium_entry" { [\ #it \ ] } else { it }
  show figure.where(kind: image): it => {
    set text(size: 10pt)
    pad(
      it.gap,
      [#pad(it.gap, it.body) #transl("FigAcr") #it.counter.display(it.numbering): #it.caption.body],
    )
  }

  if (acronyms != none) {
    init-acronyms(acronyms)
  }

  if (glossary != none) {
    show: make-glossary
    register-glossary(glossary)
  }

  set heading(numbering: "1.1")

  set text(
    font: sans-font,
    lang: language,
    hyphenate: false,
  )

  title-page

  set text(
    font: serif-font,
    lang: language,
    hyphenate: false,
  )

  if (show-list-of-todos) {
    outline(title: "TODOs", target: figure.where(kind: "todo"))
  }

  if foreword != none {
    pagebreak(weak: true)
    heading(outlined: false, numbering: none, text(
      smallcaps(transl("TitleForeword")),
    ))
    foreword
  }

  if restriction-notice != none {
    pagebreak(weak: true)
    heading(outlined: false, numbering: none, text(smallcaps(
      transl("TitleRestrictionNotice"),
    )))
    restriction-notice
  }

  if gendering-note != none {
    pagebreak(weak: true)
    heading(outlined: false, numbering: none, text(
      smallcaps(transl("TitleGenderingNote")),
    ))
    gendering-note
  }

  set page(numbering: "I")
  counter(page).update(1)

  // Table of contents.
  pagebreak(weak: true)
  [
    #show outline.entry.where(level: 1): set text(weight: "bold")
    #outline(
      depth: 3,
      indent: auto,
      title: transl("Toc"),
    )
  ]

  if (show-list-of-figures) {
    show outline.entry: it => {
      let new_prefix = transl("FigAcr") + " " + it.prefix().children.at(2)
      it.indented(new_prefix, it.inner())
    }
    pagebreak(weak: true)
    outline(
      title: heading(
        transl("ListOfFigures"),
        numbering: none,
        outlined: true,
        level: 1,
      ),
      target: figure.where(kind: image),
    )
  }

  if (show-list-of-tables) {
    pagebreak(weak: true)
    outline(
      title: heading(
        transl("ListOfTables"),
        numbering: none,
        outlined: true,
        level: 1,
      ),
      target: figure.where(kind: table),
    )
  }

  if (show-list-of-code) {
    pagebreak(weak: true)
    outline(
      title: heading(numbering: none, outlined: true, transl("ListOfCode")),
      target: figure.where(kind: raw),
    )
  }

  if (acronyms != none) {
    pagebreak(weak: true)
    print-index(
      title: heading(numbering: none, outlined: true, transl("ListOfAcronyms")),
      row-gutter: 1.5em,
      delimiter: "",
      used-only: true,
      sorted: "up",
      //1em,
    )
  }

  // Main body.
  set par(justify: true)
  set page(numbering: "1")
  context {

  let pagecount = counter(page).get()
  counter(page).update(1)

  show: word-count

  body

  set heading(numbering: none, outlined: false)

  if (appendix != none) {
    pagebreak(weak: true)
    heading(
      level: 1,
      numbering: none,
      outlined: true,
      transl("Appendix"),
    )
    appendix
  }
  set page(numbering: "I")
  counter(page).update(pagecount)
  if (glossary != none) {
    pagebreak(weak: true)
    heading(numbering: none, outlined: true, transl("Glossary"))
    print-glossary(
      glossary,
      disable-back-references: true,
      //1em,
    )
  }

  if (bibliography != none) {
    pagebreak(weak: true)
    heading(
      level: 1,
      numbering: none,
      outlined: true,
      transl("Bibliography"),
    )
    linebreak()
    bibliography
  }
}

  pagebreak(weak: true)
  set page(numbering: none)
  align(left)[
    #heading(
      outlined: false,
      numbering: none,
      transl("Affidavit"),
    )
    #transl("StatementUnderOath1")
    #transl(type.replace(type.first(), upper(type.first())))
    #transl("statementUnderOath2")
  ]

  grid(
    columns: 1fr,
    ..for author in authors {
      (
        v(3.5em),
        line(length: 100%),
        v(1em),
        transl("Signature") + " " + author.name,
      )
    }
  )
}
