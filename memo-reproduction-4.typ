#let old-syntax = read("verylight/veryl.sublime-syntax", encoding: none)
#let prototype = read("veryl-pr-prototype.sublime-syntax", encoding: none)
#set raw(syntaxes: (old-syntax, prototype))
#let navy = rgb("142747")
#let muted = rgb("64748b")
#let border = rgb("d8e1ed")
#set page(paper: "a4", margin: (x: 15mm, top: 16mm, bottom: 17mm),
  fill: rgb("f8fafc"), numbering: "1 / 1",
  header: align(right, text(size: 7.5pt, fill: muted)[VERYL HIGHLIGHTGEN / PR PROTOTYPE · 2026-09-17]))
#set text(font: "Noto Sans JP", size: 9pt, fill: navy)
#set par(leading: .95em)
#show heading.where(level: 1): it => block(above: 12pt, below: 9pt,
  text(size: 17pt, weight: "bold", it.body))
#show heading.where(level: 2): it => block(above: 12pt, below: 8pt,
  text(size: 11pt, weight: "bold", it.body))
#show raw.where(block: true): it => block(width: 100%, breakable: false,
  above: 5pt, below: 9pt, fill: white, stroke: .6pt + border,
  radius: 5pt, inset: 8pt)[
  #set par(leading: .85em)
  #text(font: "Bizin Gothic Discord", size: 8pt, it)
]
#show raw.where(block: false): it => text(font: "Bizin Gothic Discord", it)
#let note(body) = block(above: 3pt, below: 9pt, fill: rgb("edf3fb"),
  inset: 8pt, stroke: (left: 2pt + rgb("2867ac")), body)
#let compare(code) = grid(columns: (1fr, 1fr), gutter: 8pt,
  [#text(size: 8pt, weight: "bold", fill: muted)[現行 — BEFORE]
   #raw(code, lang: "veryl", block: true)],
  [#text(size: 8pt, weight: "bold", fill: rgb("087747"))[試作 — AFTER]
   #raw(code, lang: "verylpr", block: true)])
#let ref(label, url) = text(size: 7.5pt, fill: rgb("2867ac"), link(url)[↗ #label])

= Veryl上流highlightgen — PR試作

#note[
  #link("https://github.com/veryl-lang/veryl/issues/3403")[issue \#3403] の4項目とclock domain／identifierを確認する。
  同じコードを同じテーマで比較。Sublime syntaxの単独試作であり、上流生成器やGitHubは未変更。
]

== 1. Clock domain・数値・identifier

#ref([Veryl: Formal Syntax], "https://doc.veryl-lang.org/book/07_appendix/01_formal_syntax.html")
#compare(```
let normal: logic = 42;
let domain: 'v logic = 0;
let domain2: 'data_bus logic = 1;
let domain3: 'xray logic = 0;
let domain4: 'hclk logic = 0;
let based = 'hff;
let allbit = '1;
let sized = 32'x;
let array = '{1, 2};
let raw_name = r#type;
let joined = foo$module;
let prop = $prop::DATA_WIDTH;
```.text)
#note[
  `'v`／`'data_bus`／`'xray`／`'hclk` は名前全体をclock domain色にする。
  `'da`／`'x`／`'hc` だけを数値として部分一致させない。
  `'hff`／`'1`／`32'x` は数値、`'{` は配列。`r#type` と `foo$module` も分割しない。
]

== 2. 通常の数値も含めた5分類

#ref([Veryl: Number], "https://doc.veryl-lang.org/book/05_language_reference/02_lexical_structure/02_number.html")
#compare(```
let zero = 0;
let integer = 1_024;
let based = 8'hff;
let signed = 8'sb1010;
let allbit = 32'z;
let fixed = 3.14;
let exponent = 1.25e-10;
```.text)
#note[BaseLess／Based／AllBit／FixedPoint／Exponentをnumeric scopeで統一。base指定は現行lexerと同じ小文字。]

#pagebreak()
= 埋め込みbodyとcontextの復帰

== 3. sv・py・未知言語はすべて無着色

#ref([Veryl: Foreign Language Integration], "https://doc.veryl-lang.org/book/05_language_reference/12_foreign_language_integration.html")
#compare(```
embed (inline) sv{{{
    always_ff @(posedge clk) q <= d;
    nested = {{{a}}};
    module should_stay_plain;
}}}
let after_sv: logic = 42;
embed (cocotb) py{{{
    def smoke_test(dut):
        return "module", 42
}}}
let after_py: logic = 1;
embed (custom) unknown_lang{{{
    module function let true 42 + 1
}}}
let after_unknown: logic = 0;
```.text)
#note[
  外国語grammarは実装・同梱しない。body内のkeyword／数値／文字列／演算子をすべて無着色にする。
  内側の `{{{a}}}` が閉じたあともbodyを維持し、外側の `}}}` 後はVerylへ復帰する。
  未知言語の例はhighlightのfallback検証用で、compilerの言語対応を保証するものではない。
]

== 4. コメント・文字列は他規則より優先

#compare(```
// module fake {{{ 'v 42 + 1
/* function fake {{{ 'v 42 */
let text = "module {{{ 'v 42";
let after: logic = 42 / 2;
```.text)
#note[
  `//`／`/*` を `/` 演算子より先に認識する。コメント・文字列内の `{{{` はembeddedへ遷移しない。
]

== 5. 未閉鎖文字列の行末復帰

#compare(```
let valid = "hello";
let editing = "not closed
let after: logic = 42;
```.text)
#note[編集途中の文字列を行末で終了し、次行をstring色に飲み込ませない。不正escape専用色は追加しない。]

#pagebreak()
= 宣言名・literal・演算子

== 6. 宣言名とliteralのscope

#ref([Veryl: Formal Syntax], "https://doc.veryl-lang.org/book/07_appendix/01_formal_syntax.html")
#compare(```
module DemoModule {}
interface DemoInterface {}
package DemoPackage {}
type Word = logic<8>;
function /* comment */
    r#type() -> logic {
    return true;
}
let hi = msb;
let lo = lsb;
let disabled = false;
```.text)
#note[
  function名は `entity.name.function`、module／interface／package／struct／enum／union／type名は
  `entity.name.type`。間にコメント・改行があっても名前へscopeを付ける。
  literalは `constant.language`。modport名の識別は試作では保留し、keyword色だけ維持する。
]

== 7. 演算子は全分類まとめて対応

#ref([Veryl: Operator], "https://doc.veryl-lang.org/book/05_language_reference/02_lexical_structure/01_operator.html")
#compare(```
assign sum = a + b * c ** 2;
let same = (a == b) && valid;
let relation = a < b || a >= b;
let shifted = data <<< 1;
let reduction = ~&data | ~^mask;
acc += value;
acc <<<= 1;
connect lhs <> rhs;
```.text)

#grid(columns: (1fr, 1fr), gutter: 8pt,
  [#text(size: 8pt, weight: "bold")[Typst標準 Verilog]
   ```verilog
   logic [7:0] data;
   assign sum = a + 42;
   ```],
  [#text(size: 8pt, weight: "bold")[Typst標準 Rust]
   ```rust
   fn add(a: u32) -> u32 {
       a + 42
   }
   ```])
#note[
  assignment／arithmetic／comparison／logical／bitwise／diamondをoperator scopeで統一。
  括弧・comma・semicolonへの装飾scopeは追加しない。型の `< >` も試作ではoperator色になる。
]

== PR化前に残る確認

このsyntaxを生成器templateへ移植し、scopeの自動テストを追加する必要がある。
宣言contextはparserの完全な代替ではなく、portやcast等の型参照へ宣言scopeが漏れないかを追加検証する。
今回の画像比較は表示の確認であり、compilerの文法検証やSublime実機での検証の代わりにはならない。
