確認したところ，**改善余地はかなりあります**．現状の`veryl.sublime-syntax`は，Verylのキーワード，文字列，コメントを最低限ハイライトする程度の比較的簡素な定義です．しかも，単なる機能追加候補だけでなく，現行Veryl文法との明確な不一致もあります．

特に重要な点を整理すると，次の通りです．

| 優先度 | 項目                    | 現状                        |
| --- | --------------------- | ------------------------- |
| 高   | クロックドメイン              | **現行文法と不一致**              |
| 高   | 数値リテラル                | 専用ハイライトなし                 |
| 高   | identifier            | 現行lexerの規則と不一致            |
| 高   | operator              | 専用ハイライトなし                 |
| 中〜高 | embedded SV/Python    | Sublime側では未対応             |
| 中   | punctuation           | 専用ハイライトなし                 |
| 中   | declaration名          | module/function等の名前を区別しない |
| 中   | attribute             | `#[...]`を区別しない            |
| 中   | documentation comment | `///`を通常コメントとして扱う         |
| 低〜中 | syntax version        | `version: 2`がない           |
| 中   | syntax test           | `support/sublime`にはテストがない |

まず，かなり明確な問題がクロックドメインです．現在のSublime定義は，

```yaml
- match: '`[a-zA-Z0-9_]+'
  scope: constant.language.veryl
```

となっています．つまり`` `clock ``を認識します．

しかし，現在のVeryl grammarではクロックドメインは

```text
ClockDomain: Quote Identifier;
```

であり，実際のVerylコードも，

```veryl
let a: 'v logic = 0;
var b: 'w logic;
```

です．

したがって，ここは少なくとも

```yaml
- match: "'[a-zA-Z_][a-zA-Z0-9_$]*"
```

など，現在の文法に合わせる必要があります．これは改善というより**バグ修正に近いです**．

次に大きいのが数値です．現行Sublime定義には数値用contextがありません．最終的に

```yaml
- match: '[a-zA-Z0-9_]+'
  scope: identifier.veryl
```

へ落ちます．

一方，Verylのlexerには明確に，

```text
Exponent
FixedPoint
Based
AllBit
BaseLess
```

という数値tokenがあります．例えばbased literalは

```text
(?:[0-9]+(?:_[0-9]+)*)?'s?[bodh][0-9a-fA-FxzXZ]+...
```

として定義されています．

Sublime Textにも`constant.numeric`，`constant.numeric.integer.binary`，`constant.numeric.float`などの標準的なscopeがあります．([Sublime Text][1])

例えば，

```veryl
let a = 123;
let b = 8'hff;
let c = 1.25;
```

は現在まともに数値としてscopeされません．ここはかなり改善効果があります．

identifierのregexも問題があります．Sublime側は，

```regex
[a-zA-Z0-9_]+
```

ですが，現在のVeryl lexerは，

```regex
(?:r#)?[a-zA-Z_][0-9a-zA-Z_$]*
```

です．さらに，

```regex
\$[a-zA-Z_][0-9a-zA-Z_$]*
```

という`DollarIdentifier`もあります．

そのため，例えば，

```veryl
r#type
foo$bar
$display
```

などをSublime側では適切に1 tokenとして認識できません．反対にSublime側のregexは数字から始まる`123`までidentifierとして受理してしまいます．

operatorもかなり抜けています．Veryl grammarでは，

```text
+= -= *= /= ...
<<< >>>
== != <= >=
&& ||
& ^ ~^ |
~& ~| ! ~
**
```

などが明示的なtokenとして定義されています．

Sublime Text側には`keyword.operator`，`keyword.operator.assignment`，`keyword.operator.arithmetic`，`keyword.operator.bitwise`，`keyword.operator.logical`という標準scopeがあります．([Sublime Text][1])

現行`veryl.sublime-syntax`ではこれらを全くscopeしていません．

さらに面白い改善候補がVerylの`embed`です．Verylには実際に，

```veryl
embed (inline) sv{{{
    ...
}}}
```

や，

```veryl
embed (cocotb) py{{{
    import cocotb
    ...
}}}
```

があります．

しかし，Sublime定義では`embed`という単語自体をkeywordとして色付けするだけで，中身は別言語として扱いません．

これはSublime Textの機能と非常に相性が良いです．`.sublime-syntax`にはまさに他言語を埋め込むための`embed`と`escape`が用意されています．公式ドキュメントでも，Markdown内にJavaScriptを埋め込む例が掲載されています．([Sublime Text][2])

したがって，将来的には概念的に，

```yaml
- match: 'sv\{\{\{'
  embed: ...
  escape: '\}\}\}'
```

としてSystemVerilog syntaxを使わせたり，`py{{{`ならPython syntaxを使わせたりできます．実際，VerylのVim用syntaxではすでにPythonとSystemVerilogのsyntaxを読み込んでembedded blockへ適用しています．

つまり，Sublime版だけ機能が弱い状態です．

宣言部分も改善できます．現在，

```veryl
module Foo
function bar
struct Data
```

では`module`，`function`，`struct`はkeywordになりますが，`Foo`，`bar`，`Data`はすべて単なる

```text
identifier.veryl
```

です．

Sublime Textでは，例えば関数名に`entity.name.function`を与えるとsymbolとして扱えるなど，単なる色分け以上の効果があります．公式ドキュメントでも，`entity.name.function`はsymbol listとindexへ含まれるとされています．([Sublime Text][1])

Verylなら，

```text
module      → entity.name.* 
interface   → entity.name.interface
struct      → entity.name.struct
enum        → entity.name.enum
union       → entity.name.union
function    → entity.name.function
```

など，構文に応じたscopeを設計できます．これはSublime TextでのGoto Symbol等にもつながる可能性があります．

attributeも現在は特別扱いされません．Verylには，

```veryl
#[test(test_s)]
```

などがあります．

Sublime Textには`meta.annotation`，`meta.annotation.identifier`，`meta.annotation.parameters`，`punctuation.definition.annotation`という推奨scopeがあります．([Sublime Text][1])

さらにVerylには`///`のdocumentation commentもあり，READMEでもMarkdown形式のdocumentation commentとして使われています． 現在は普通の`//`コメントと完全に同じ扱いなので，これも改善候補です．

もう1点，ファイルヘッダには，

```yaml
version: 2
```

がありません．したがってSublime Text上ではsyntax version 1として扱われます．公式ドキュメントでは，現在の新しいsyntax definitionは`version: 2`を対象にすることが推奨されており，`version`省略時はversion 1になります．([Sublime Text][2]) ([Sublime Text][2])

テストについても改善できます．現在`support/sublime`には`veryl.sublime-syntax`しかありません． Sublime Textは`syntax_test_*`ファイルによるscopeの自動テストを公式にサポートしています．([Sublime Text][2])

今回見つかったクロックドメインの`` `a ``対`'a`の不一致などは，syntax testがあればかなり検出しやすい問題です．

そして最終更新日ですが，ここは少し重要な事情があります．

**生成された`support/sublime/veryl.sublime-syntax`自体の最終更新は2026年7月16日です**．最新の該当commitは`75500ce4390d...`で，commit時刻は2026-07-16 03:01:34 UTC，つまり日本時間では**2026年7月16日 12:01:34 JST**です．内容は`mixin` declarationの導入に伴う更新でした．

一方で，もっと重要なのは**生成元である`support/highlightgen/src/templates/sublime.rs`のsyntaxロジック自体です**．こちらの履歴を確認すると，commitは2025年7月31日の

```text
534930a9e88d...
Add syntax highlight for sublime text
```

だけです．つまり，**Sublime用テンプレートは2025年7月31日に追加されて以降，実質的に一度も改善されていません**．

したがって，

```text
2025-07-31
Sublime syntaxの初期実装
      │
      │  syntaxロジック自体はほぼそのまま
      │
      ├─ キーワード追加
      ├─ キーワード追加
      ├─ ...
      ▼
2026-07-16
mixin追加に伴って生成物を再生成
```

という状態です．

これを踏まえると，LatteさんがVerylへcontributeする対象としては**かなり良い候補だと思います**．特に，

1. クロックドメイン修正
2. 数値リテラル
3. identifier／raw identifier／dollar identifier
4. operatorとpunctuation
5. syntax tests

あたりは，現在のVeryl lexerとほぼ機械的に対応付けられるため，仕様判断が少なく，PRとして切り出しやすいです．その後にembedded SystemVerilog/Python，attribute，declaration nameのsemantic scopeまで進めると，かなり本格的なSublime Text対応になります．

なお，修正すべきなのは生成物の`support/sublime/veryl.sublime-syntax`を直接編集するのではなく，基本的には**`support/highlightgen/src/templates/sublime.rs`側**です．その後`highlightgen build`で生成物を更新する構造です．

[1]: https://www.sublimetext.com/docs/scope_naming.html "Scope Naming"
[2]: https://www.sublimetext.com/docs/syntax.html "Syntax Definitions"

