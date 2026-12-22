#import "verylight/lib.typ": veryl-syntax
#set raw(syntaxes: veryl-syntax)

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
    VERYLIGHT / RECOMMENDED FIXES · 2026-09-11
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

#let pill(label, tone: danger) = box(
  fill: tone.lighten(91%),
  stroke: .55pt + tone.lighten(58%),
  radius: 9pt,
  inset: (x: 6pt, y: 2pt),
  text(size: 7.2pt, weight: "bold", fill: tone, label),
)

#let card(title, body, tone: blue) = block(
  width: 100%,
  fill: white,
  stroke: .65pt + border,
  radius: 6pt,
  inset: 9pt,
  [
    #text(size: 10pt, weight: "bold", fill: tone, title)
    #v(4pt)
    #body
  ],
)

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

#let reference(label, url) = link(url, box(
  fill: blue.lighten(94%),
  radius: 3pt,
  inset: (x: 5pt, y: 2pt),
  text(size: 7.2pt, weight: "medium", fill: blue)[↗ #label],
))

#let item(number, title, reason, level: [必須], tone: danger) = grid(
  columns: (8mm, 35mm, 20mm, 1fr),
  gutter: 5pt,
  align: (center, left, left, left),
  box(fill: tone, radius: 50%, width: 6mm, height: 6mm,
    align(center + horizon, text(size: 7pt, weight: "bold", fill: white, number))),
  text(weight: "bold", fill: navy, title),
  pill(level, tone: tone),
  text(size: 8.2pt, fill: muted, reason),
)

#block(fill: navy, radius: 8pt, inset: 15pt, width: 100%)[
  #text(size: 8pt, weight: "bold", fill: rgb("9fc4ec"))[IMPLEMENTATION SCOPE]
  #v(5pt)
  #text(size: 25pt, weight: "bold", fill: white)[Verylightで実際に直す箇所]
  #v(3pt)
  #text(size: 10pt, fill: rgb("d7e6f7"))[
    再現調査から、修正価値のある項目だけを抽出
  ]
]

#v(9pt)
#note[
  配色を増やすこと自体を目的にしない。誤ったtoken境界、編集時のcontext崩壊、
  埋め込み言語の誤認識を最優先し、次にTypst標準のVerilog/Rustと表示を揃える。
]

= 採用する修正

#card([A. correctness — 誤認識を直す], [
  #item([1], [Clock domain], [現行の `'a` を認識し、backtickを廃止])
  #line(length: 100%, stroke: .4pt + border)
  #item([2], [Identifier], [`r#type`、`foo$module`、`$prop`を1 token化])
  #line(length: 100%, stroke: .4pt + border)
  #item([3], [String context], [未閉鎖文字列を行末で回復])
  #line(length: 100%, stroke: .4pt + border)
  #item([4], [Embedded], [bodyをVerylとして解釈しない])
], tone: danger)

#v(7pt)
#card([B. consistency — Verilog/Rustと揃える], [
  #item([5], [Number], [通常の42を含む5分類へnumeric scope], level: [追加], tone: warn)
  #line(length: 100%, stroke: .4pt + border)
  #item([6], [Literal / name], [boolean・msb/lsb・宣言名のsemantic scope], level: [追加], tone: warn)
  #line(length: 100%, stroke: .4pt + border)
  #item([7], [Operator], [全分類を一括追加。punctuationは対象外], level: [追加], tone: warn)
], tone: warn)

#v(7pt)
#card([C. regression prevention], [
  #item([8], [Syntax v2], [`version: 2` を明示], level: [保守], tone: good)
  #line(length: 100%, stroke: .4pt + border)
  #item([9], [Syntax tests], [上記token境界とcontextを固定], level: [保守], tone: good)
], tone: good)

== 今回は見送る

#note([
  *punctuationの装飾 / doc内Markdown / 不正escape専用色 / attributeの装飾* —
  認識の正しさに影響しないため保留。括弧類は通常色のまま、#raw("\\q") の正誤はcompiler診断へ委ねる。
], tone: muted, fill: rgb("eef1f5"))

#pagebreak()

= A. correctness fixes

== 1. Clock domain / 2. Identifier

#reference([Veryl: Clock Domain Annotation], "https://doc.veryl-lang.org/book/05_language_reference/15_clock_domain_annotation.html")
#h(4pt)
#reference([Veryl: Formal Syntax], "https://doc.veryl-lang.org/book/07_appendix/01_formal_syntax.html")

```veryl
module TokenBoundary {
    let ordinary: logic = 0;          // 通常例
    let domain  : 'a logic = 0;       // 1: clock domain
    let raw     = r#type;             // 2: raw identifier
    let joined  = foo$module;         // 2: $を含むidentifier
    let property = $prop::DATA_WIDTH; // 2: dollar identifier
}
```

#note[
  *期待* — #raw("'a") をclock domainとして一体で認識する。
  #raw("r#type") と #raw("foo$module") の内部だけをkeyword色にしない。
]

```yaml
version: 2
variables:
  ident: '(?:r#)?[a-zA-Z_][0-9a-zA-Z_$]*'
  dollar_ident: '\$[a-zA-Z_][0-9a-zA-Z_$]*'

# keywordは \b ではなくVerylのidentifier境界でguardする
- match: '(?<![0-9a-zA-Z_$#])(?:module|type|...)(?![0-9a-zA-Z_$])'
- match: "'(?:r#)?[a-zA-Z_][0-9a-zA-Z_$]*"
  scope: constant.language.clock-domain.veryl
- match: '{{dollar_ident}}'
  scope: variable.other.veryl
- match: '{{ident}}'
  scope: variable.other.veryl
```

== 3. String context

#reference([Veryl: Formal Syntax — StringLiteral], "https://doc.veryl-lang.org/book/07_appendix/01_formal_syntax.html")

```veryl
let valid = "hello";       // 通常例
let broken = "not closed;  // 編集途中
let after: logic = 1;      // string色へ飲み込ませない
```

```yaml
- match: '"'
  push:
    - meta_scope: string.quoted.double.veryl
    - match: '\\["\\fnt]'
      scope: constant.character.escape.veryl
    - match: '"'
      pop: true
    - match: '$'
      pop: true
```

#note[
  *採用範囲* — 改行禁止というVerylの字句規則に合わせ、行末でcontextを戻す。
  不正escapeへinvalid scopeを付けることは今回の対象外とする。
]

== 4. Embedded foreign-language body

#reference([Veryl: Foreign Language Integration], "https://doc.veryl-lang.org/book/05_language_reference/12_foreign_language_integration.html")

```veryl
embed (inline) sv{{{
    always_ff @(posedge clk) q <= d;
}}}
embed (cocotb) py{{{
    async def smoke_test(dut):
        await RisingEdge(dut.clk)
}}}
```

#note[
  *必須* — headerはVerylとして表示し、言語名にかかわらず #raw("{{{...}}}") のbodyを
  Verylとして解釈しない。終了 #raw("}}}") でVerylへ戻す。外部syntaxへ委譲できないbackendでは
  bodyを無着色にする。Vimは既存の #raw("@python") / #raw("@systemverilog") 委譲を維持する。
  他backendの委譲は追加機能とし、Veryl側へ両言語の規則は複製しない。
]

= B. consistency fixes

== 5. Number literals

#reference([Veryl: Number], "https://doc.veryl-lang.org/book/05_language_reference/02_lexical_structure/02_number.html")

```veryl
let zero    = 0;          // ordinary
let decimal = 42;         // BaseLess
let based   = 8'hff;      // Based
let allbit  = 32'x;       // AllBit
let fixed   = 3.14;       // FixedPoint
let exponent = 1.25e-10;  // Exponent
```

#grid(
  columns: (1fr, 1fr),
  gutter: 7pt,
  [
    #text(size: 7.5pt, weight: "bold", fill: blue)[VERILOG]
    ```verilog
    integer n = 42;
    logic [7:0] mask = 8'hff;
    ```
  ],
  [
    #text(size: 7.5pt, weight: "bold", fill: blue)[RUST]
    ```rust
    let n = 42_u32;
    let mask = 0xff_u8;
    ```
  ],
)

#note[
  *採用理由* — 普通の #raw("42") からbased/exponentまで一貫してnumeric scopeを付ける。
  Typst標準のVerilog/Rustも数値を同じアクセント色で表示する。
]

== 6. Literal / declaration name

#reference([Veryl: Builtin Type — Boolean / String], "https://doc.veryl-lang.org/book/05_language_reference/03_data_type/01_builtin_type.html")
#h(4pt)
#reference([Veryl: Formal Syntax — declarations], "https://doc.veryl-lang.org/book/07_appendix/01_formal_syntax.html")

```veryl
module DemoModule {}
function demo_function() -> logic { return true; }
let edge = msb;
```

#note[
  *採用方針* — module/function等の名前は #raw("entity.name.*")、
  #raw("true/false") と #raw("msb/lsb") は #raw("constant.language") にする。
  symbol indexとVerilog/Rustとの見た目を同時に揃える。
]

== 7. Operators — 全分類を同時に

#reference([Veryl: Operator], "https://doc.veryl-lang.org/book/05_language_reference/02_lexical_structure/01_operator.html")

```veryl
assign sum = a + b;
let same = (a == b) && valid;
let shifted = data <<< 1;
acc += value;
connect lhs <> rhs;
```

#note([
  *採用方針* — assignment / arithmetic / comparison / logical / bitwise / diamondを
  一括して #raw("keyword.operator.*") にする。一部だけの着色は行わない。
  括弧・bracket・comma・semicolonはVerilog/Rustと同様に通常色のままにする。
], tone: warn, fill: rgb("fff8eb"))

= 実装順序

#card([1 → 2 → 3], [
  *token correctness* とembedded bodyの隔離を先に実装しsyntax testで固定する。
  その後、number / literal / entity / operator scopeをまとめて追加する。
  外部言語への委譲はbackend別の追加機能とする。
], tone: good)

#v(8pt)
#text(size: 7.2pt, fill: muted)[
  Source of truth: Veryl formal syntax and upstream
  `support/sublime/veryl.sublime-syntax` (checked 2026-09-11).
]
