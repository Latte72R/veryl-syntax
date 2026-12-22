#let old-syntax = read("verylight/veryl.sublime-syntax", encoding: none)
#let new-syntax = read("verylfix.sublime-syntax", encoding: none)
#set raw(syntaxes: (old-syntax, new-syntax))

#let navy = rgb("132447")
#let blue = rgb("2563a8")
#let ink = rgb("1d2939")
#let muted = rgb("667085")
#let border = rgb("d7dee9")
#let paper = rgb("f7f9fc")
#let danger = rgb("b42318")
#let warn = rgb("b54708")
#let good = rgb("067647")

#set page(
  paper: "a4",
  margin: (x: 15mm, top: 14mm, bottom: 16mm),
  fill: paper,
  numbering: "1 / 1",
  number-align: center,
  header: align(right, text(font: "Noto Sans JP", size: 7.5pt, fill: muted)[
    VERYLIGHT / BEFORE-AFTER · 2026-09-11
  ]),
)
#set text(font: "Noto Sans JP", size: 9pt, fill: ink)
#set par(leading: 0.9em)
#set heading(outlined: false)
#show heading.where(level: 1): it => block(
  above: 12pt,
  below: 10pt,
  text(size: 18pt, weight: "bold", fill: navy, it.body),
)
#show heading.where(level: 2): it => block(
  above: 12pt,
  below: 7pt,
  text(size: 11.5pt, weight: "bold", fill: navy, it.body),
)
#show raw.where(block: true): it => block(
  width: 100%,
  above: 4pt,
  below: 8pt,
  fill: white,
  stroke: .65pt + border,
  radius: 5pt,
  inset: (x: 8pt, y: 7pt),
  [
    #set par(leading: .78em)
    #text(font: "Bizin Gothic Discord", size: 8pt, it)
  ],
)
#show raw.where(block: false): it => text(font: "Bizin Gothic Discord", it)

#let note(body, tone: blue, fill: rgb("edf4fc")) = block(
  width: 100%,
  fill: fill,
  stroke: (left: 2.4pt + tone),
  inset: (x: 8pt, y: 6pt),
  [
    #set par(leading: .88em)
    #text(size: 8.3pt, body)
  ],
)

#let cap(label, tone) = text(size: 7.5pt, weight: "bold", fill: tone, label)

#let before-after(before-code, after-code) = grid(
  columns: (1fr, 1fr),
  gutter: 7pt,
  [
    #cap([BEFORE — 現行], muted)
    #before-code
  ],
  [
    #cap([AFTER — 改善版], good)
    #after-code
  ],
)

#block(fill: navy, radius: 8pt, inset: 15pt, width: 100%)[
  #text(size: 8pt, weight: "bold", fill: rgb("9fc4ec"))[BEFORE / AFTER]
  #v(5pt)
  #text(size: 25pt, weight: "bold", fill: white)[改善版と元の表示比較]
  #v(3pt)
  #text(size: 10pt, fill: rgb("d7e6f7"))[
    左=現行syntax、右=改善版syntax。同一コードの着色差分
  ]
]

#v(9pt)
#note[
  改善版は上流branch `highlightgen-embed-sublime` の生成物相当
  (`source.verylfix` へ改名し同文書内で併用)。Typst側の配色は共通。
]

= 4. Embedded body の隔離

#before-after(
```veryl
embed (inline) sv{{{
    always_ff @(posedge clk) q <= d;
}}}
let after: logic = 1;
```,
```verylfix
embed (inline) sv{{{
    always_ff @(posedge clk) q <= d;
}}}
let after: logic = 1;
```)

#note[
  *差分* — BEFOREはbody内の #raw("always_ff") がVeryl keyword色。
  AFTERはbody全体が無着色になり、終了 #raw("}}}") で #raw("let") の色が戻る。
]

= 5. Number literals

#before-after(
```veryl
let zero = 0;
let decimal = 42;
let based = 8'hff;
let allbit = 32'x;
let fixed = 3.14;
let exponent = 1.25e-10;
```,
```verylfix
let zero = 0;
let decimal = 42;
let based = 8'hff;
let allbit = 32'x;
let fixed = 3.14;
let exponent = 1.25e-10;
```)

#note[
  *差分* — BEFOREは数値がすべて通常色。AFTERは5分類
  (BaseLess / Based / AllBit / FixedPoint / Exponent) がnumeric色で統一される。
]

#pagebreak()
= 6. Literal / declaration name

#before-after(
```veryl
module DemoModule {}
function demo_function() -> logic {
    return true;
}
let edge = msb;
```,
```verylfix
module DemoModule {}
function demo_function() -> logic {
    return true;
}
let edge = msb;
```)

#note[
  *差分* — BEFOREは宣言名が通常色、#raw("true")・#raw("msb") がkeyword色。
  AFTERは宣言名が #raw("entity.name.*") 色、#raw("true")・#raw("msb") がliteral色。
  #raw("->") のoperator色も同時確認できる。
]

= 7. Operators

#before-after(
```veryl
assign sum = a + b;
let same = (a == b) && valid;
let shifted = data <<< 1;
acc += value;
connect lhs <> rhs;
```,
```verylfix
assign sum = a + b;
let same = (a == b) && valid;
let shifted = data <<< 1;
acc += value;
connect lhs <> rhs;
```)

#note([
  *差分* — BEFOREは演算子がすべて通常色。AFTERは
  assignment / arithmetic / comparison / logical / bitwise / diamondが
  #raw("keyword.operator") 色で一括表示。括弧・semicolonは通常色のまま。
], tone: warn, fill: rgb("fff8eb"))
