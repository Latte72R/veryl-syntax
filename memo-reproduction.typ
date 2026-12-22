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
    VERYLIGHT / SYNTAX AUDIT · 2026-09-11
  ]),
)
#set text(font: "Noto Sans JP", size: 9pt, fill: ink)
#set par(justify: false, leading: 0.9em)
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
  stroke: 0.65pt + border,
  radius: 5pt,
  inset: (x: 8pt, y: 7pt),
  [
    #set par(leading: 0.78em)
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

#let reference(label, url) = link(url, box(
  fill: blue.lighten(94%),
  radius: 3pt,
  inset: (x: 5pt, y: 2pt),
  text(size: 7.2pt, weight: "medium", fill: blue)[↗ #label],
))

#let compare-heading(label, tone: blue) = text(
  size: 7.5pt,
  weight: "bold",
  fill: tone,
  [COMPARISON · #label],
)

#let policy(body) = block(
  width: 100%,
  fill: rgb("fff8eb"),
  stroke: (left: 2.4pt + warn),
  inset: (x: 8pt, y: 6pt),
  [
    #set par(leading: 0.88em)
    #text(size: 8.2pt, body)
  ],
)

#let card(title, body, tone: blue) = block(
  width: 100%,
  fill: white,
  stroke: 0.65pt + border,
  radius: 6pt,
  inset: 9pt,
  [
    #text(size: 10pt, weight: "bold", fill: tone)[#title]
    #v(4pt)
    #body
  ],
)

#let observation(body) = block(
  width: 100%,
  fill: rgb("edf4fc"),
  stroke: (left: 2.4pt + blue),
  inset: (x: 8pt, y: 5pt),
  [
    #set par(leading: 0.88em)
    #text(size: 8.2pt, body)
  ],
)

#let finding(title, level, detail, tone: danger) = grid(
  columns: (27mm, 19mm, 1fr),
  gutter: 5pt,
  align: (left, left, left),
  text(weight: "bold", fill: navy, title),
  pill(level, tone: tone),
  text(size: 8.2pt, fill: muted, detail),
)

#block(fill: navy, radius: 8pt, inset: 15pt, width: 100%)[
  #text(size: 8pt, weight: "bold", fill: rgb("9fc4ec"))[VERYL SYNTAX HIGHLIGHTING AUDIT]
  #v(5pt)
  #text(size: 25pt, weight: "bold", fill: white)[Verylight 再現・追加調査]
  #v(3pt)
  #text(size: 10pt, fill: rgb("d7e6f7"))[
    `memo.md` の検証と、現行 lexer との追加差分
  ]
]

#v(9pt)
#grid(
  columns: (1.12fr, .88fr),
  gutter: 8pt,
  card([調査方法], [
    同梱された #raw("veryl.sublime-syntax") を Verylight 経由で Typst の
    #raw("raw(syntaxes: ...)") に登録し、実際の描画を確認した。

    #v(4pt)
    現行 Veryl lexer、形式文法、2026-09-11時点の upstream HEAD とも照合した。
  ]),
  card([結論], [
    #pill("再現", tone: good) #h(3pt)
    memo の主要指摘は再現した。

    #v(5pt)
    #pill("追加", tone: danger) #h(3pt)
    token境界・文字列context・semantic scopeにも問題がある。
  ], tone: good),
)

= Findings at a glance

#card([優先度と影響], [
  #finding([クロックドメイン], [高], [現行の `'v` を認識せず、古い backtick 形式を着色])
  #line(length: 100%, stroke: .4pt + border)
  #finding([数値リテラル], [高], [5種類すべて専用scopeなし])
  #line(length: 100%, stroke: .4pt + border)
  #finding([token境界], [高・追加], [`r#type` や `foo$module` の内部を誤着色])
  #line(length: 100%, stroke: .4pt + border)
  #finding([operator / 記号], [中・一貫性], [operatorは全分類、punctuationは通常色にする], tone: warn)
  #line(length: 100%, stroke: .4pt + border)
  #finding([未閉鎖文字列], [高・追加], [改行で復帰せず、後続コードまで文字列色])
  #line(length: 100%, stroke: .4pt + border)
  #finding([文字列escape], [任意], [Rustも表示上は区別なし。診断側へ委ねられる], tone: blue)
  #line(length: 100%, stroke: .4pt + border)
  #finding([embedded言語], [中〜高], [SV / Pythonへcontextを切り替えない], tone: warn)
  #line(length: 100%, stroke: .4pt + border)
  #finding([宣言名], [中・一貫性], [Verilog / Rust同様にentity nameを区別], tone: warn)
  #line(length: 100%, stroke: .4pt + border)
  #finding([attribute / doc], [任意], [Rust標準表示も控えめ。semantic scopeは任意], tone: blue)
])

#v(7pt)
#observation[
  *読み方* — 赤は主にVerylのキーワード、緑は文字列、灰色はコメントである。
  本来異なるtokenが同じ色、またはtoken内部の一部だけ赤くなる箇所に注目する。
]

#pagebreak()

= 1. Lexerとの不一致

== クロックドメイン #pill[高]

#reference([Veryl公式: Clock Domain Annotation], "https://doc.veryl-lang.org/book/05_language_reference/15_clock_domain_annotation.html")

```veryl
module ClockDomainDemo {
    let inferred: logic = 0;  // 通常例: domainを省略
    let current: 'v logic = 0; // 現行文法: Quote Identifier
    var next   : 'w logic;
    let legacy : `clock logic = 0; // 古い形式だけ赤くなる
    let bogus  : `123 logic = 0;   // 数字始まりまで誤って定数扱い
}
```

#observation[
  *観察* — domain省略の通常例では #raw("let/logic") が期待どおり色付く。
  `'v` / `'w` は通常色。対して `` `clock`` と、文法上のidentifierですらない
  `` `123`` が同じ定数色になる。定義の #raw("`[a-zA-Z0-9_]+") が原因である。
]

#compare-heading([SystemVerilog: apostropheは数値リテラルの一部])
```verilog
logic [7:0] cleared = '0;
logic [7:0] pattern = 8'hff;
```

#text(size: 8pt, fill: muted)[
  SystemVerilogにはクロックドメイン注釈がない。Verylの #raw("'a") は独自構文なので、
  Verilog由来の数値quoteと区別して認識する必要がある。
]

== 数値リテラルの全分類 #pill[高]

#reference([Veryl公式: Number], "https://doc.veryl-lang.org/book/05_language_reference/02_lexical_structure/02_number.html")

```veryl
module NumberDemo {
    let zero    = 0;           // 日常的な十進数
    let width   = 42;          // 日常的な十進数
    let integer = 1_024;       // BaseLess
    let based   = 16'shff_x0;  // Based
    let allbit  = 32'x;        // AllBit
    let fixed   = 3.141_592;   // FixedPoint
    let exp     = 1.25e-10;    // Exponent
}
```

#observation[
  *追加確認* — 日常的な #raw("0") / #raw("42") を含め、lexerが持つ5分類すべてが
  通常のidentifier色になる。
  `8'hff` だけでなく、桁区切り、all-bit、指数形式まで影響する。
]

#compare-heading([Rust / Verilog: 数値は専用色])
#grid(
  columns: (1fr, 1fr),
  gutter: 7pt,
  [
    ```rust
    let mask = 0xff_u32;
    let rate = 1.25e-10_f64;
    ```
  ],
  [
    ```verilog
    logic [7:0] mask = 8'hff;
    real rate = 1.25e-10;
    ```
  ],
)

== identifier境界の誤判定 #pill[高・追加]

#reference([Veryl公式: SystemVerilog Interoperation / raw identifier], "https://doc.veryl-lang.org/book/05_language_reference/10_systemverilog_interoperation.html")
#h(4pt)
#reference([Veryl公式: Formal Syntax / IdentifierTerm], "https://doc.veryl-lang.org/book/07_appendix/01_formal_syntax.html")
#h(4pt)
#reference([Rust Reference: Raw Identifiers], "https://doc.rust-lang.org/reference/identifiers.html#raw-identifiers")

```veryl
module IdentifierDemo {
    let normal_name = data_value; // 通常のidentifier
    let a = r#type;       // 1 tokenだが type だけ赤い
    let b = foo$module;   // 1 tokenだが module だけ赤い
    let c = $prop::DATA_WIDTH;
    let d = $display;
}
```

#observation[
  *観察* — 通常の #raw("normal_name/data_value") は1 tokenのまま表示される。
  lexerでは #raw("(?:r#)?[a-zA-Z_][0-9a-zA-Z_$]*") が1 tokenを作るが、
  syntax側は #raw("#") / #raw("$") で分断し、#raw("\\b") の内側に現れた予約語を
  別tokenとして赤くする。単なる色不足ではなく、明確な誤着色である。
]

#compare-heading([Rust: raw identifierを1 tokenとして扱う])
```rust
fn r#type() {}
let value = r#type();
```

#text(size: 8pt, fill: muted)[
  Rustでも #raw("r#type") は予約語をidentifierとして使う構文だが、内部の
  #raw("type") だけがキーワード色になることはない。
]

#pagebreak()

= 2. Scopeとcontextの不足

== operator・range・generic・array literal #pill("中・一貫性", tone: warn)

#reference([Veryl公式: Operator], "https://doc.veryl-lang.org/book/05_language_reference/02_lexical_structure/01_operator.html")
#h(4pt)
#reference([Generics], "https://doc.veryl-lang.org/book/05_language_reference/14_generics.html")
#h(4pt)
#reference([Array Literal], "https://doc.veryl-lang.org/book/05_language_reference/02_lexical_structure/03_array_literal.html")
#h(4pt)
#reference([Rust Reference: Operators], "https://doc.rust-lang.org/reference/syntax-index.html#operators-and-punctuation")

```veryl
module SymbolDemo::<T: type> {
    let calc = ((a + b) <<< 1) & 8'hff;
    let cmp  = (a ==? b) && !(a inside {0, 1});
    let part = data[base +: 8];
    let span = 0..=LIMIT;
    let list: logic [3] = '{1, 2, default: 3};
    connect lhs <> rhs;
}
```

#observation[
  *追加確認* — `+:`、`..=`、`::<>`、`'{}`、`<>` など、Veryl固有の構造を含め
  punctuation/operator用scopeは一切ない。テーマ上すべて通常文字になる。
]

#compare-heading([Verilog / Rust: 演算子は着色、delimiterは通常色])
#grid(
  columns: (1fr, 1fr),
  gutter: 7pt,
  [
    ```verilog
    assign y = (a + b) << 1;
    assign eq = (a == b) && valid;
    ```
  ],
  [
    ```rust
    let y = (a + b) << 1;
    let eq = (a == b) && valid;
    ```
  ],
)

#policy[
  *判断* — 演算子の着色自体は構文の正しさに必須ではない。しかしTypst標準のVerilog/Rustは、
  このテーマで演算子を赤、括弧やcomma等を通常色にしている。横断的な一貫性を優先するなら、
  Verylightも assignment / arithmetic / comparison / logical / bitwise を全種類追加し、
  punctuationは無着色のままにする。算術演算子だけの部分対応は行わない。
]

== 宣言名と意味上の分類 #pill[中] #pill("追加", tone: warn)

#reference([Veryl公式: Module], "https://doc.veryl-lang.org/book/05_language_reference/07_module.html")
#h(4pt)
#reference([User Defined Type], "https://doc.veryl-lang.org/book/05_language_reference/03_data_type/02_user_defined_type.html")
#h(4pt)
#reference([Builtin Type], "https://doc.veryl-lang.org/book/05_language_reference/03_data_type/01_builtin_type.html")

```veryl
module DemoModule {}
interface DemoInterface {}
struct DemoStruct { value: logic, }
enum DemoEnum: logic<2> { A, B }
function demo_function(a: input logic) -> logic { return a; }

let hi = true;
let bitpos = msb;
```

#observation[
  *観察* — 宣言名は一般identifierのままで symbol index向けscopeがない。
  さらに #raw("true/false") と #raw("msb/lsb") は literal ではなく
  #raw("keyword.other") に分類され、テーマ上キーワードと同色になる。
]

#compare-heading([Verilog / Rust: 宣言名とliteral])
#grid(
  columns: (1fr, 1fr),
  gutter: 7pt,
  [
    ```verilog
    module DemoModule;
      logic enabled = 1'b1;
    endmodule
    ```
  ],
  [
    ```rust
    fn demo_function() -> bool {
        true
    }
    ```
  ],
)

#text(size: 8pt, fill: muted)[
  比較言語ではbooleanや数値はliteralとしてキーワードとは異なる色になる。
  宣言名の色はsyntaxとテーマの組合せで異なるため、色より正しいsemantic scopeを優先する。
]

#pagebreak()

= 2. Scopeとcontextの不足（続き）

== attributeとdocumentation comment #pill("任意", tone: blue)

#reference([Veryl公式: Attribute], "https://doc.veryl-lang.org/book/05_language_reference/06_declaration/08_attribute.html")
#h(4pt)
#reference([Documentation Comment], "https://doc.veryl-lang.org/book/06_development_environment/10_documentation.html")
#h(4pt)
#reference([Rust Reference: Attributes / Comments], "https://doc.rust-lang.org/reference/attributes.html")

```veryl
/// Markdown documentation with **bold** and `code`.
// Ordinary implementation comment.
#[sv("ram_style=\"block\"")]
#[allow(unused_variable)]
module AttributeDemo {}
```

#observation[
  *観察* — `///` と `//` は完全に同色で、Markdownも解釈しない。
  `#[...]` はannotationとしてまとまらず、文字列だけが通常の文字列scopeになる。
]

#compare-heading([Rust: attributeとdoc comment])
```rust
/// Markdown documentation with **bold** and `code`.
// Ordinary implementation comment.
#[allow(unused_variables)]
fn attribute_demo() {}
```

#text(size: 8pt, fill: muted)[
  Rust標準表示でもattributeは控えめで、#raw("///") と #raw("//") は同じ灰色、Markdown内部も
  色分けしない。したがってVerylで装飾を増やす必要性は低い。ツール連携が必要な場合だけ
  annotation / documentation用semantic scopeを追加するのが一貫した方針である。
]

== 文字列escapeと未閉鎖時の色漏れ #pill[高・追加]

#reference([Veryl公式: Formal Syntax / StringLiteralTerm], "https://doc.veryl-lang.org/book/07_appendix/01_formal_syntax.html")
#h(4pt)
#reference([Rust Reference: Tokens], "https://doc.rust-lang.org/reference/tokens.html")

```veryl
module BrokenString {
    let valid   = "line\n";
    let invalid = "bad\q"; // lexerは \q を許可しない
    let message = "closing quote is missing;
    let should_be_code: logic = 1;
    assign output_value = should_be_code;
}
```

#observation[
  *追加確認* — syntaxの #raw("\\\\.") は文法外の #raw("\\q") までescape扱いする。
  またVerylの文字列は改行を許さないが、syntaxのstring contextには
  行末で #raw("pop") する規則がない。このため2行目以降も緑の文字列色に飲み込まれる。
  編集途中の視認性を大きく損なう。
]

#compare-heading([Rust: 行末でcontextを回復])
```rust
let valid = "line\n";
let invalid = "bad\q";
let after = 1;
```

#text(size: 8pt, fill: muted)[
  Rust側でも #raw("\\q") の正誤はこの配色だけでは区別できないため、不正escape専用着色は必須ではない。
  一方、文字列の範囲は後続コードへ無制限に漏れない。行末でのcontext回復は配色ではなく、
  編集時のerror recoveryとしてVeryl側にも必要である。
]

#pagebreak()

= 3. Embedded languageと総合判定

== SystemVerilog / Pythonへ切り替わらない #pill("中〜高", tone: warn)

#reference([Veryl公式: Foreign Language Integration], "https://doc.veryl-lang.org/book/05_language_reference/12_foreign_language_integration.html")

```veryl
embed (inline) sv{{{
    always_ff @(posedge clk) begin
        if (rst) q <= '0;
        else     q <= d;
        $display("q=%0h", q);
    end
}}}

embed (cocotb) py{{{
    import cocotb
    from cocotb.triggers import RisingEdge

    @cocotb.test()
    async def smoke_test(dut):
        await RisingEdge(dut.clk)
        assert dut.q.value == 0
}}}
```

#observation[
  *観察* — Pythonの #raw("def/async/await/assert/from") は通常色なのに、Verylにもある
  #raw("import") だけ赤い。SV側も同様に、埋め込み言語ではなくVerylの規則が漏れている。
  埋め込み中の #raw("\\{ VerylName \\}") 参照も専用contextを持たない。
]

#compare-heading([同じ断片を本来の言語として表示])
#grid(
  columns: (1fr, 1fr),
  gutter: 7pt,
  [
    ```verilog
    always_ff @(posedge clk)
      if (rst) q <= '0;
    ```
  ],
  [
    ```python
    async def smoke_test(dut):
        await RisingEdge(dut.clk)
    ```
  ],
)

#text(size: 8pt, fill: muted)[
  直接Verilog/Pythonとして指定すると、それぞれのキーワードが一貫して認識される。
  embedded対応では #raw("sv{{{") / #raw("py{{{") から終了delimiterまでsyntaxを切り替える。
]

== 問題がなかった点 #pill("確認済み", tone: good)

#reference([Veryl upstream: veryl.sublime-syntax], "https://github.com/veryl-lang/veryl/blob/master/support/sublime/veryl.sublime-syntax")

#card([キーワード語彙は最新], [
  2026-09-11の upstream HEAD #raw("63db6f87…") と同梱ファイルを比較し、内容は同一だった。
  現行lexerのキーワード *85語* とsyntax側を機械的に照合した結果も、欠落0・余分0である。

  #v(4pt)
  したがって、今回の中心課題はキーワード一覧の更新ではなく、数値・identifier・記号・
  context・semantic scopeの設計である。
], tone: good)

== 総合判定

#grid(
  columns: (1fr, 1fr),
  gutter: 8pt,
  card([画像で再現], [
    #pill("YES", tone: good)
    #v(5pt)
    memo記載の主要8項目は、現在のVerylightでも確認できた。
  ], tone: good),
  card([追加で確認], [
    #pill("優先度を再評価", tone: warn)
    #v(5pt)
    correctness、他言語との一貫性、任意の装飾に分類した。
  ], tone: danger),
)

#v(8pt)
#observation[
  #pill("結論", tone: navy) #h(4pt)
  Verylight固有の変換バグではない。同梱Sublime syntaxをTypstが忠実に適用した結果である。
  clock/token境界/context回復を最優先し、数値・宣言名・演算子はVerilog/Rustに合わせて追加する。
  演算子は全分類を揃え、punctuation、doc内Markdown、不正escapeの装飾は追加しない。
  `version: 2` の欠落とsyntax testの不在は、
  レンダリング画像ではなくファイル構成で確認した。
]

#v(8pt)
#text(size: 7.2pt, fill: muted)[
  Sources: Veryl formal syntax / language reference / upstream
  `support/sublime/veryl.sublime-syntax` (checked 2026-09-11).
]
