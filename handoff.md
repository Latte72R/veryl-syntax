# Veryl syntax highlighting 調査・改善 引継ぎ

## 2026-09-17の更新（以下の旧調査記録より優先）

- 実リポジトリは `/home/latte/veryl`。一時clone `/tmp/veryl-upstream` は現在存在しない。
- 公式masterを取得し、`c24a5fd3` ベースの `fix/sublime-highlighting` branchへ切り替えた。
- 既存の `fix/synth-ram-net-allocation` branchは保持している。
- `/home/latte/veryl/support/highlightgen/src/templates/sublime.rs` へ試作を移植済み。
- 生成物 `support/sublime/veryl.sublime-syntax`、テスト依存、README、CIも更新済み。
- `cargo test -p highlightgen`: 10テスト成功。
- `cargo run --bin highlightgen -- check`: 全backendの生成物一致。
- `cargo clippy -p highlightgen --all-targets -- -D warnings` と `cargo fmt -p highlightgen --check`: 成功。
- keyword一覧は元のlexerカテゴリから生成し、Sublimeの変数参照 `{{...}}` はHandlebarsからescapeして保持。
- `'data_bus` の先頭 `'da` がBased数値として部分一致する不具合はnumeric regexの末尾境界で修正済み。
- 埋め込みbodyは言語名を問わず無着色にし、内側の波括弧の深さを追跡して外側の終端で復帰。
- 同じscopeテストでclock domain、5数値分類、全keywordカテゴリ、identifier境界、宣言名、演算子、コメント、文字列復帰を検証。
- `doc` / `support/rouge` / `support/vim` submoduleはcheckに必要な固定revisionを取得済み。
- 比較用試作は `veryl-pr-prototype.sublime-syntax`、表示確認は `memo-reproduction-4.typ` / `.pdf` / `-1.png`〜`-3.png`。
- modport宣言名のentity scopeは未対応。外国語grammarへの委譲も行わない。
- 変更は未コミット。push、PR作成、issueコメント等のGitHub書き込みは一切行っていない。

以下は移植前の調査記録であり、「まだ生成器未修正」「一時cloneが存在」等の記述は上記で更新されている。

## 目的

Verylight自体を改造するのではなく、Verylightが同梱しているVeryl上流のsyntax highlighting定義と、その生成器 `support/highlightgen` の改善点を調査する。

VerylightはVeryl上流の次の生成物をほぼそのまま利用している。

- `support/sublime/veryl.sublime-syntax`
- ローカルの同梱先: `verylight/veryl.sublime-syntax`
- 読み込み処理: `verylight/lib.typ`

調査結果はTypst文書 `memo-reproduction-2.typ` にまとめ、PDFとPNGへ出力している。

## 作業場所と環境

- workspace: `/home/latte/veryl_syntax`
- Typst: 0.15.1
- ユーザー環境のTypst: `/snap/bin/typst`
- このセッションでコンパイルに使用した同版バイナリ: `/tmp/typst-x86_64-unknown-linux-musl/typst`
- Veryl上流の調査用clone: `/tmp/veryl-upstream`
- 調査時の上流HEAD: `63db6f87fa30b54ea2dcb84aaafc27daa5d691f8`

Verylight同梱のSublime syntaxと上流生成物は、調査時点ではbyte-for-byteで一致していた。

## 現在の成果物

- `memo-reproduction-2.typ`: 修正候補を絞った本体
- `memo-reproduction-2.pdf`: 3ページ
- `memo-reproduction-2-1.png`
- `memo-reproduction-2-2.png`
- `memo-reproduction-2-3.png`
- 旧版の詳細調査: `memo-reproduction.typ` とそのPDF・PNG

フォント指定:

- 本文・見出し: Noto Sans JP
- コード: Bizin Gothic Discord

文書は行間、見出し前後、コードブロック前後の余白を広めに設定済み。全3ページを画像で目視確認している。

## 最重要の前提修正

当初は埋め込み部分を「`sv{{{...}}}` はSystemVerilog、`py{{{...}}}` はPythonとして表示」と記述した。しかし対象はTypst/Verylightの実装ではなく、Veryl上流の複数backend向けhighlight生成器である。

上流コードを確認した結果:

- Vim templateは既にPython/SystemVerilogへ委譲している。
  - `support/highlightgen/src/templates/vim.rs`
  - `syn include @python syntax/python.vim`
  - `syn include @systemverilog syntax/systemverilog.vim`
- Sublime templateとVS Code templateには埋め込みbody用contextがない。
- そのため現在のSublime/VS Code生成物では、埋め込みbody内の単語がVerylとして誤着色される。

確定した最低要件は次のとおり。

> 言語名にかかわらず、埋め込みbodyをVeryl contextから隔離し、終端 `}}}` でVerylへ戻す。外部grammarへ安全に委譲できないbackendではbodyを無着色にする。

Python/SystemVerilogのhighlight規則をVeryl側へ複製しない。外部grammarへの委譲はbackend別の追加機能として扱う。

Typst 0.15.1ではカスタムsyntaxから `include: scope:source.python` する実験も行ったが、Python規則は適用されなかった。これはTypst側の制約であり、Veryl上流生成器の共通仕様を決める根拠にはしない。

## `memo-reproduction-2.typ` に残した修正候補

### A. correctness: 誤認識を直す

1. Clock domain
   - 現行文法の `'a` 形式を一体で認識する。
   - 生成済みSublime/Vim定義に残るbacktick形式 `` `a `` は古い。

2. Identifier boundary
   - `r#type`
   - `foo$module`
   - `$prop`
   - これらを途中でkeywordへ分割せず、1 tokenとして扱う。
   - keywordの境界に単純な `\b` を使わず、Verylのidentifier規則と揃える。

3. String context recovery
   - Verylの文字列は改行禁止。
   - 編集途中の未閉鎖文字列が次行以降を飲み込まないよう、行末でもcontextを戻す。
   - 不正escape専用のinvalid scope追加は対象外。

4. Embedded foreign-language body
   - headerはVerylとして扱う。
   - `{{{...}}}` のbodyをVerylとして解釈しない。
   - `}}}` でVeryl contextへ戻す。
   - 外部grammarへ委譲できなければ無着色。
   - Vimの既存委譲は維持する。

### B. consistency: Verilog/Rust等と表示を揃える

5. Number literals
   - 通常の `0`、`42` も含めてnumeric scopeを付ける。
   - Veryl lexer上の `BaseLess`、`Based`、`AllBit`、`FixedPoint`、`Exponent` を一貫して扱う。

6. Literal / declaration name
   - `true` / `false`、`msb` / `lsb` をliteral相当のscopeへ。
   - module/function等の宣言名を `entity.name.*` 相当へ。

7. Operators
   - 対応するならassignment/arithmetic/comparison/logical/bitwise/diamondをまとめて行う。
   - 一部の演算子だけを着色しない。
   - 括弧、bracket、comma、semicolon等の装飾目的のpunctuation scopeは追加しない。

### C. regression prevention

8. Sublime syntaxへ `version: 2` を明示する。

9. Syntax testsを追加する。
   - identifier境界
   - clock domain
   - 未閉鎖文字列の行末復帰
   - embedded bodyの隔離と `}}}` 復帰

## 今回見送る項目

- 装飾目的のpunctuation着色
- doc comment内Markdownの着色
- 不正escape専用色
- attributeの装飾

これらは認識の正しさに直接影響しないため、今回の上流修正から外す。

## 上流生成器の構造

中心は `/tmp/veryl-upstream/support/highlightgen`。

- `src/main.rs`
  - `crates/parser/veryl.par` からkeyword分類をロード
  - Ace、Highlight.js、Rouge、Sublime、Vim、VS Codeを生成
- `src/keywords.rs`
  - `// Keyword: ...` コメントを読み、7カテゴリへ分類
- `src/templates/sublime.rs`
  - `support/sublime/veryl.sublime-syntax` を生成
- `src/templates/vscode.rs`
  - `support/vscode/syntaxes/veryl.tmLanguage.json` を生成
- `src/templates/vim.rs`
  - 数値・演算子・記号・埋め込み言語対応が既に比較的充実

実行方法:

```sh
cd /tmp/veryl-upstream
cargo run --bin highlightgen -- check
cargo run --bin highlightgen -- build
```

`build` はHighlight.js生成時に外部clone/npmも実行するため注意すること。単一templateの試行やunit testを先に行う方がよい。

## Veryl文法上の根拠

字句・scanner定義:

- `/tmp/veryl-upstream/crates/parser/veryl.par`
- `IdentifierTerm`: `(?:r#)?[a-zA-Z_][0-9a-zA-Z_$]*`
- `DollarIdentifierTerm`: `\$[a-zA-Z_][0-9a-zA-Z_$]*`
- `StringLiteralTerm`: 改行を含む制御文字を禁止
- `EmbedHeader` / `EmbedBody` / `EmbedBodyInner` scannerが存在
- `TripleLBraceTerm`: `{{{`
- `TripleRBraceTerm`: `}}}`

公式文法・解説へのリンクは `memo-reproduction-2.typ` の各節へ配置済み。

## 次に行うべき作業

まだVeryl上流cloneやworkspaceの生成器自体には修正を入れていない。次の担当は、まず上流cloneの作業branchで以下を行う。

1. Sublime templateにembedded bodyを隔離するcontextを追加する。
2. VS Code TextMate templateにも同じ最低限のbegin/end regionを追加する。
3. `sv` / `py` 以外の任意の埋め込み言語名でもbodyがVerylとして着色されないことを確認する。
4. Vim版の既存 `pyBlock` / `svBlock` について、未知言語用fallbackが必要か検討する。
5. generator単体で生成物をsnapshot比較できるtestを追加する。
6. correctness修正を先に行い、その後numeric/literal/entity/operator scopeをまとめて検討する。

埋め込みheaderを検出する際は、固定の `sv` / `py` だけでなく、文法上のIdentifierを言語名として受け取ること。body側でVerylの `main` contextをincludeしないことが重要。

## 文書の再生成と確認

```sh
cd /home/latte/veryl_syntax
/tmp/typst-x86_64-unknown-linux-musl/typst compile \
  --root . memo-reproduction-2.typ memo-reproduction-2.pdf
pdftoppm -png -r 144 memo-reproduction-2.pdf memo-reproduction-2
pdfinfo memo-reproduction-2.pdf
```

`pdftoppm` は `Syntax Error: Suspects object is wrong type (boolean)` というwarningを出す場合があるが、PNG生成は成功し、現行3ページは目視上問題ない。

ページ数を減らした後は、古い `memo-reproduction-2-4.png` 等が残ることがある。現行成果物は1〜3ページのみ。
