// KarawangDev Journal: Standard Academic Typst Preprint Template (Pakisjaya Palette)
// Defaults follow 10pt single-column CS/cryptography preprint conventions (A4, 0.9in margins).
// Compile: typst compile --root . your-paper.typ your-paper.pdf
// Website: https://journal.karawangdev.com

#let kd_paper_bg = rgb("#F7F5EE")
#let kd_ink = rgb("#161B18")
#let kd_muted = rgb("#56665E")
#let kd_border = rgb("#E2DFD4")
#let kd_accent = rgb("#047857")
#let kd_warn = rgb("#B93829")

#let karawangdev_paper(
  title: "Paper Title",
  authors: ("Author Name",),
  affiliation: "Independent Researcher (KarawangDev)",
  author_email: none,
  author_url: none,
  date: "YYYY-MM-DD",
  version: "Preprint v0.1.0",
  repo_url: "https://github.com/karawangdev/your-repo",
  doi: "Pending Zenodo upload",
  license: "MIT",
  paper: "a4",
  keywords: (),
  abstract: [],
  disclaimer: none,
  body,
) = {
  set document(title: title, author: authors)
  set page(
    paper: paper,
    margin: (x: 0.9in, y: 0.9in),
    header: context {
      if counter(page).get().first() > 1 [
        #text(size: 8.2pt, fill: kd_muted)[
          KarawangDev Journal · #version
          #h(1fr)
          #link("https://journal.karawangdev.com")[journal.karawangdev.com]
        ]
        #v(-0.4em)
        #line(length: 100%, stroke: 0.45pt + kd_border)
      ]
    },
    footer: context [
      #line(length: 100%, stroke: 0.45pt + kd_border)
      #v(0.25em)
      #text(size: 8.2pt, fill: kd_muted)[
        DOI: #doi · License: #license · #link("mailto:halo@karawangdev.com")[halo\@karawangdev.com]
        #h(1fr)
        Page #counter(page).display("1 / 1", both: true)
      ]
    ],
  )
  set text(font: "New Computer Modern", size: 10pt, fill: kd_ink)
  set par(justify: true, leading: 0.65em, spacing: 0.85em)
  set heading(numbering: "1.")

  show heading.where(level: 1): it => block(above: 1.45em, below: 0.6em)[
    #text(size: 12pt, weight: "bold", fill: kd_accent)[#it]
  ]
  show heading.where(level: 2): it => block(above: 1.15em, below: 0.5em)[
    #text(size: 10.5pt, weight: "bold", fill: kd_ink)[#it]
  ]
  show link: set text(fill: kd_accent)
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.caption: it => block(below: 0.45em)[
    #text(size: 9pt)[
      #strong(text(fill: kd_accent)[#it.supplement #context it.counter.display(it.numbering):#h(0.35em)])#it.body
    ]
  ]

  // Title & author metadata block
  block(width: 100%, stroke: (bottom: 1.5pt + kd_accent), inset: (bottom: 11pt))[
    #grid(
      columns: (28pt, 1fr),
      gutter: 8pt,
      align: horizon,
      image("../assets/logo-square.png", width: 26pt, height: 26pt),
      [
        #text(size: 8pt, weight: "bold", fill: kd_accent)[KARAWANGDEV JOURNAL · OPEN PREPRINT ARCHIVE] \
        #text(size: 7.8pt, fill: kd_muted)[journal.karawangdev.com · halo\@karawangdev.com]
      ],
    )
    #v(0.6em)
    #text(size: 16.5pt, weight: "bold", fill: kd_ink)[#title]
    #v(0.6em)
    #text(size: 10.5pt, weight: "bold")[#authors.join(", ")] \
    #text(size: 9pt, fill: kd_muted)[
      #affiliation
      #if author_email != none [ · #link("mailto:" + author_email)[#raw(author_email)]]
      #if author_url != none [ · #link(author_url)[#author_url]]
    ] \
    #text(size: 8.5pt, fill: kd_muted)[#date · #version · Artifact: #link(repo_url)[#repo_url] · DOI: #doi · #license]
  ]

  v(0.85em)

  // Abstract + Keywords box
  rect(width: 100%, fill: kd_paper_bg, stroke: 0.6pt + kd_border, radius: 3pt, inset: 11pt)[
    #text(size: 9.4pt)[#text(weight: "bold", fill: kd_accent)[Abstract.] #abstract]
    #if keywords.len() > 0 [
      #v(0.55em)
      #line(length: 100%, stroke: 0.4pt + kd_border)
      #v(0.35em)
      #text(size: 9pt)[#text(weight: "bold", fill: kd_accent)[Keywords:] #keywords.join(", ")]
    ]
  ]

  if disclaimer != none [
    #v(0.45em)
    #rect(width: 100%, fill: rgb("#FFFFFF"), stroke: (left: 2.5pt + kd_warn, rest: 0.4pt + kd_border), inset: 8.5pt)[
      #text(size: 8.9pt)[#text(weight: "bold", fill: kd_warn)[Notice.] #disclaimer]
    ]
  ]

  v(0.6em)
  body
}

#let kd_table(columns, align: auto, caption: none, header, ..rows) = block(breakable: false)[
  #if caption != none [
    #figure(
      caption: caption,
      table(
        columns: columns,
        align: align,
        stroke: 0.45pt + kd_border,
        fill: (_, y) => if y == 0 { kd_paper_bg } else { none },
        inset: 5.5pt,
        ..header.map(h => strong(h)),
        ..rows.pos(),
      ),
    )
  ] else [
    #table(
      columns: columns,
      align: align,
      stroke: 0.45pt + kd_border,
      fill: (_, y) => if y == 0 { kd_paper_bg } else { none },
      inset: 5.5pt,
      ..header.map(h => strong(h)),
      ..rows.pos(),
    )
  ]
]

#let kd_bib(items) = {
  set text(size: 9.2pt)
  set par(justify: true, leading: 0.58em)
  for (idx, entry) in items.enumerate() {
    grid(
      columns: (2.2em, 1fr),
      column-gutter: 0.25em,
      row-gutter: 0pt,
      align: (left + top, left + top),
      text(fill: kd_muted)[[#{idx + 1}]],
      entry,
    )
    v(0.35em)
  }
}
