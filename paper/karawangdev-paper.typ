// KarawangDev Journal: Official Typst Preprint Template (Pakisjaya Palette)
// Compile: typst compile your-paper.typ your-paper.pdf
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
  date: "YYYY-MM-DD",
  version: "Preprint v0.1.0",
  repo_url: "https://github.com/karawangdev/your-repo",
  doi: "Pending Zenodo upload",
  license: "MIT",
  abstract: [],
  disclaimer: none,
  body,
) = {
  set document(title: title, author: authors)
  set page(
    paper: "us-letter",
    margin: (x: 0.78in, y: 0.66in),
    header: context {
      if counter(page).get().first() > 1 [
        #text(size: 8pt, fill: kd_muted)[
          KarawangDev Journal · #version
          #h(1fr)
          #link("https://journal.karawangdev.com")[journal.karawangdev.com]
        ]
        #v(-0.45em)
        #line(length: 100%, stroke: 0.4pt + kd_border)
      ]
    },
    footer: context [
      #line(length: 100%, stroke: 0.4pt + kd_border)
      #v(0.2em)
      #text(size: 8pt, fill: kd_muted)[
        DOI: #doi · License: #license · #link("mailto:halo@karawangdev.com")[halo\@karawangdev.com]
        #h(1fr)
        Page #counter(page).display("1 / 1", both: true)
      ]
    ],
  )
  set text(font: "New Computer Modern", size: 9.15pt, fill: kd_ink)
  set par(justify: true, leading: 0.56em, spacing: 0.68em)
  set heading(numbering: "1.")

  show heading.where(level: 1): it => block(above: 1.3em, below: 0.55em)[
    #text(size: 11.5pt, weight: "bold", fill: kd_accent)[#it]
  ]
  show heading.where(level: 2): it => block(above: 1em, below: 0.45em)[
    #text(size: 10pt, weight: "bold", fill: kd_ink)[#it]
  ]
  show link: set text(fill: kd_accent)

  // Title block
  block(width: 100%, stroke: (bottom: 1.5pt + kd_accent), inset: (bottom: 10pt))[
    #grid(
      columns: (28pt, 1fr),
      gutter: 8pt,
      align: horizon,
      image("../assets/logo-square.png", width: 26pt, height: 26pt),
      [
        #text(size: 8pt, weight: "bold", fill: kd_accent)[KARAWANGDEV JOURNAL · OPEN PREPRINT ARCHIVE] \
        #text(size: 7.5pt, fill: kd_muted)[journal.karawangdev.com · halo\@karawangdev.com]
      ],
    )
    #v(0.5em)
    #text(size: 16pt, weight: "bold", fill: kd_ink)[#title]
    #v(0.55em)
    #text(size: 10pt, weight: "bold")[#authors.join(", ")] \
    #text(size: 8.8pt, fill: kd_muted)[#affiliation · #date · #version] \
    #text(size: 8.3pt, fill: kd_muted)[Artifact: #link(repo_url)[#repo_url] · DOI: #doi · #license]
  ]

  v(0.75em)

  // Abstract box
  rect(width: 100%, fill: kd_paper_bg, stroke: 0.6pt + kd_border, radius: 3pt, inset: 10pt)[
    #text(weight: "bold", fill: kd_accent)[Abstract.] #abstract
  ]

  if disclaimer != none [
    #v(0.4em)
    #rect(width: 100%, fill: rgb("#FFFFFF"), stroke: (left: 2.5pt + kd_warn, rest: 0.4pt + kd_border), inset: 8pt)[
      #text(size: 8.8pt)[#text(weight: "bold", fill: kd_warn)[Notice.] #disclaimer]
    ]
  ]

  v(0.5em)
  body
}

#let kd_table(columns, align: auto, header, ..rows) = block(breakable: false)[
  #table(
    columns: columns,
    align: align,
    stroke: 0.4pt + kd_border,
    fill: (_, y) => if y == 0 { kd_paper_bg } else { none },
    inset: 5pt,
    ..header.map(h => strong(h)),
    ..rows.pos(),
  )
]
