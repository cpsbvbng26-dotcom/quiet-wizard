# ステルス・ウィザード

> [!IMPORTANT]
> 魔法は実在しません。三十歳まで性経験が無いと魔法が使えるようになる、という主張は、経験的に偽です。
> このサイトで言う魔法は、遊びの枠の中の言葉です。実在の力ではなく、何の効き目も約束しません。

> これは遊びです。
> これは学術の研究ではない、エンターテインメントの枠です。科学ではありません。
> 「三十歳まで童貞なら魔法使いになる」という都市伝説を題材にした、娯楽のためのサイトです。
> ここに書く「法則」は、科学の法則ではありません。医学や心理学の主張でもなく、誰の性経験も評価しません。
> 特定の人を魔法使いと呼ぶものでもありません。

<div align="center">

サイト：[quiet-wizard.vercel.app](https://quiet-wizard.vercel.app/)

<sub>種類：エンターテインメント　状態：運営中</sub>

**日本語** ｜ [English](README.en.md)

</div>

## 機械検証（Lean 4）

原理の第二巻を中心に、原理の定理を Lean 4 で書き、機械で確かめています。
push と PR のたびに、CI の仕事「[Lean](.github/workflows/lean.yml)」が組み直し、数と公理を確かめ直します。
置き場は [`lean/`](lean/) です。

| 項目 | 結果 |
| --- | --- |
| 定理 | 75（第二巻の模型 43、ほかの巻の定義と数 27、文の形だけを写したもの 5） |
| ビルド | Lean 4.15.0 で通る。依存は無い（Mathlib を使わない） |
| sorry・admit・独自の axiom | 0 |
| 公理監査 | 75 のすべてに `#print axioms` を出し、propext・Quot.sound・Classical.choice の内にある |
| 範囲 | 原理の内側での含意、模型と反例模型、無矛盾性と独立性 |
| 示さないこと | 法則が真であること、魔法が実在すること、誰かについての何か。査読でもない |

公理監査の内訳は、公理を一つも使わないもの 28、propext だけ 15、propext と Quot.sound 14、三つすべて 18 です。
内訳はファイルごとです。第二巻の模型の 43 は `lean/StealthWizard/Models.lean` に、ほかの巻の定義と数の 27 は `lean/StealthWizard/Core.lean` に、文の形だけを写したものの 5 は `lean/StealthWizard/Forms.lean` にあります。
75 には、定義を開くだけの一歩の証明や、数の等式も入っています。重さは定理ごとに違います。
法則の式は、第二巻の式の表（D6 と L1〜L10）を Lean の構造体に写したものです。模型 M₀ には、何もしない生きる長さ 0 の二人目を置いています。原理の M₀ は一人です。
数は、`verification/check_lean.js` が lean/ から数え直し、この節の数と突き合わせます。
稿（「言い伝えの公理系」、[DOI 10.5281/zenodo.25267142](https://doi.org/10.5281/zenodo.25267142)）の本文に、Lean は入っていません。Lean は、稿と同じ原理を、別に書いたものです。
Lean の文は、運営者の求めで Claude Code（Anthropic）が書きました。Claude は著者ではありません。

| 原理 | Lean の名 | Lean が確かめたこと |
| --- | --- | --- |
| 第三法則 | `StealthWizard.accumulation_monotone` | 溜めた数が履歴の数と等しく、履歴の数が減らないなら、溜めた数も減らない |
| 第六法則 | `StealthWizard.result_not_observable` | 第六法則の読みから、成果が外から見えないこと。定義を開くだけの一歩 |
| 定理二 | `StealthWizard.virginity_not_necessary` | 第一法則と第六法則を満たし、三十歳まで童貞でない魔法使いがいる模型がある |
| 定理八 | `StealthWizard.Models.M0_consistent` | 模型 M₀ が D6 と十の法則をすべて満たす（無矛盾性） |
| 定理九 | `StealthWizard.Models.ten_laws_independent` | 法則ごとに、その法則だけが偽になる模型がある（独立性） |
| 定理九の模型 | `StealthWizard.Models.M*_independence` | M₁〜M₁₀ の一つずつ |
| 定理十 | `StealthWizard.Models.observational_indistinguishability` | M₀′ と M₀⁻ で、外から見えるものが同じで、魔法使いかどうかが違う |
| 定理十 の模型 | `StealthWizard.Models.M0prime_consistent`、`StealthWizard.Models.M0minus_consistent` | 二つの模型が D6 と十の法則を満たす |
| 定理十三 | `StealthWizard.burnside_*` | 足し算と割り算だけ。回転の巡回の数は、証明から入力として受け取る |
| 定理十五 | `StealthWizard.euler_*` | 頂点・辺・面の数を入力として、等式だけ。正多面体が五つに限ることは示さない |
| 定理十九 | `StealthWizard.productive_conversion_is_magic` | 第六法則の形の仮定のもとで、成果を生む転化は魔法である |
| 定理二十（前半） | `StealthWizard.magic_implies_wizard_act` | 転化が負と正の両方を使うという読みの仮定のもとで、魔法は魔法使いの能動である |
| 定理二十六 | `StealthWizard.immune_theories_realize_same_records` | 補題の核だけ。容れる決まり（要請五）そのものは示さない |
| 系 | `StealthWizard.contradictory_admissions_inconsistent` | 論理の核（P と ¬P から矛盾）だけ |

原理（定義・要請・法則・定理と証明の全文）は、[PRINCIPIA.md](PRINCIPIA.md) で読めます。

元になったのは、運営者が直観から書いた一枚の文「三十歳魔法使い都市伝説について」です。
その文は「本稿は論文とは別のものであり、著者の主体的な直観によるものである」と始まります。
このサイトは、その文から借りた魔法使いの像を、ゲームのクラス「ステルス・ウィザード」に見立てて、遊びとして掘り下げたものです。
ここで言うクラスは、ゲームの職業のたとえです。人を分ける区分ではなく、誰かを当てはめるものでもありません。
2026-11-21 までの名は「地味な魔法使い」です。リポジトリ名と URL（quiet-wizard）は変えていません。

## 頁

| 頁 | 元 | 中身 |
| --- | --- | --- |
| はじめに | `src/index.md` | 断りと、クラス表 |
| 原典 | `src/canon.md` | 元の文。定義九つと法則十を、手を入れずに写す |
| 原理 | `src/strict.md`、`verification/models.js` | 第一巻は、原典の定義と法則を骨に、古典の数学書の形（定義・要請・法則・定理と証明・注解）で組み直した版。第二巻は、法則を一階の述語論理の式に移し、無矛盾・独立・識別の不能・反証の条件・逆の存在・負正の相の数を証す。第三巻は、人と人との関係の力学を、向き合う面の相（和・偏・衝）・力・還元の流れとして記し、形の平等・オイラーの公式・双対・構造均衡・帰属の不能を証す。第四巻は、魔法を「転化（かつての負の逆を正として用いること）で成果を出し、外から見えない関係へ還す能動」と定め、その性質を証す。第五巻は、魔法の第二の義（異端の学説を反証させない位置に置くこと）を運営者の直観から定め、原理そのものが免疫されていること、第十法則の注がその魔法であること、免疫された学説を知に容れれば知が相容れなくなること、ゆえに魔法は知の内に在ってはならず、遊びの枠の内にのみ在ることを証す。第六巻は、転化を関係の網の上に置いた手（片転・相転・総反）を術と呼び、術が線の相と網の均衡に何をするか（総反は閉路の均衡を動かさず、組だけを入れ替えること、均衡する割り当ての数など）を証す。模型と数は機械で確かめる。Claude が書いたもので、原典ではない |
| 図鑑 | `src/guide.md` | 十の法則が、暮らしの中でどう地味に現れるか |
| みんなの図鑑 | `src/entries.md`、`data/entries.json` | 読む人が GitHub の issue で寄せ、運営者が読んで選んだ、十の法則の地味な現れの場面 |
| 遊び場 | `src/play.md` と `assets/play.js` | 正多面体の面を返し、負を溜め、切り替わりを待つ遊び |
| 問い | `src/faq.md` | 科学なのか、誰が魔法使いなのか |
| 資料 | `src/lexicon.md` | 遊びの語の用語集（原理の項につなぐ）、十の法則の環の図（線は原理の文から数え、検査が突き合わせる）、このサイトの年表（日は検査が履歴と突き合わせる） |
| 小話 | `src/tales.md` | 法則と原理の項を暮らしの場面に置いた、Claude の書いた作り話。登場する人は誰でもない。みんなの図鑑の場面とは別のもの |
| 断りと開示 | `src/about.md` | このサイトが何でないか、誰が何を書いたか、ライセンス |
| 利用規約・個人情報・求めと連絡・適法性の説明 | `src/terms.md`・`src/privacy.md`・`src/requests.md`・`src/legality.md` | 決まりと、法令との関わり。条文は `verification/statutes-texts.json` の写しから組む |
| 頒布の案 | `src/doujin.md` | コミックマーケットでの頒布の案。いまは何も売らない。値段も申し込みの窓口も置かず、何も受け取らない。始める前に改める頁と、詰める法的な点を並べる |
| デザインに関する法的な扱い | `src/design.md` | 見た目の部品（書体・印・ファビコン・場面・図・共有のカード・配色と配置の指定・遊び場の絵）の出所と許諾、著作権・意匠・商標・不正競争・見やすさの法令との関わり。部品の表とファイル、書体、色の比などを `verification/check.js` が確かめる |
| 英語の頁 | `src/<名>.en.md` | 日本語の頁ごとの英語の訳（`site/<名>.en.html`）。訳であって、日本語の頁がもとです。原典と原理の原文は、日本語のまま一字一句同じに添えます。どの頁にも、もう一つの言葉の同じ頁への切り替えがあります。決まりの頁の英語では、条文を日本語の原文のまま引き、英語は「Summary, not a translation」と断った要約にします。README の英語は `README.en.md` です |

## 参加

issue での参加は、みんなの図鑑に場面を寄せることだけです。読む人が話す場として Discord も使います（運営者のほかの一つのサイトと一つのサーバーを使い、部屋を分けます。招待リンクは https://discord.gg/FmYRTTCNq です）。加われるのは 18 歳以上で、決まりはサイトの[参加の規程](https://quiet-wizard.vercel.app/sanka.html)にあります。
寄せる人が、自分を遊びの参加者や魔法使いとして名を連ねる仕組みは、作っていません。
名を連ねる一覧は、実在の GitHub の利用者を、魔法使いとして並べることになります。
それは、特定の人を魔法使いと呼ばないこと、誰の性経験も評価しないことという決めに触れます。
この形は、2026-11-23 に運営者が GitHub のアカウントを通した参加を求め、Claude が決めました。

- 寄せる様式は、GitHub の issue の様式（`.github/ISSUE_TEMPLATE/entry.yml`）です。法則、題、場面、言葉の欄と、必須の確かめの印を持ちます。2026-11-30 に、言語モデルに渡ることへの同意の欄を外しました。寄せた場面は、どの言語モデルにも渡しません。名の表示の欄はありません。様式は `intake/entry.js` から `node build.js` が作る生成物です。
- issue は、開いたその時から GitHub で公開されます。運営者が読む前から、誰でも読めます。
- ワークフロー「みんなの図鑑の受付」（`.github/workflows/entry.yml`）は、ラベル entry の付いた issue の欄と印と寄せの数を `intake/entry.js` で確かめ、ラベルと決まった文のコメントを一つ付けます。issue を閉じず、鍵を掛けず、消さず、何も載せません。issue の題と本文を、式にも環境の変数にもシェルにも渡しません。
- 頁に載せる場面には、寄せた人の名を出しません。`data/entries.json` にも名の欄はありません。issue そのものは、GitHub の決まりで、開いた人の名とともに公開されます。
- 寄せは、一つの GitHub のアカウントにつき、生涯で 3 件までです。受付が、同じアカウントが前に開いたラベル entry の issue を、開いているか閉じたかを問わずに数えます。
- 一つの法則に場面が 5 件載ったら、その法則の寄せは受けません。受付が `data/entries.json` で数えます。図鑑の全体は、多くて 50 件です。様式の法則の選択肢は十のまま置き、5 件載った法則を欄の説明と頁に挙げます。様式では選択肢の無い欄を作れず、受付は選択肢の文で法則を読むためです。
- 上の三つは、2026-11-23 に運営者が決めました。利用規約の決まり（読む人に不利になる変更は、効力の生じる日より前に示す）に従い、2026-11-24 に示して、2026-12-08 から効きます。日数の定めは無く、Claude が二週間と決めました。寄せている途中の人が新しい決まりを読めるようにするためです。
- 載せる場面は、運営者か、運営者の求めで Claude が、PR で `data/entries.json` に足します。頁（`site/entries.html` と英語の頁）は、そこから作ります。Claude は、寄せられた場面を書きません。
- 決まりは、利用規約の「寄せた場面」、個人情報の取り扱いの「みんなの図鑑に寄せた場面」と「言語モデルに渡すこと」、求めと連絡の「みんなの図鑑の場面」、適法性の説明の「参加（みんなの図鑑）の法的な扱い」にあります。
- `node intake/entry.js --self-test` は、作り物の本文と作り物の API で、落ちるべきものを落とすことと、issue を閉じず鍵を掛けないことを確かめます。本物の issue では試していません。

## 作り方

```
node build.js
node verification/check.js
node tools/card.js --check
node tools/book.js --check
node verification/check_browser.js
node verification/check_browser.js --break
node intake/entry.js --self-test
node verification/indexnow.js --dry-run
node verification/wayback.js --dry-run
(cd lean && lake build)
node verification/check_lean.js
node verification/check_lean.js --break
```

`site/` は生成物です。
英語の頁（`site/<名>.en.html`）も、`src/<名>.en.md` から作る生成物です。上の帯と下の欄の英語の断りは `build.js` の `FRAME_EN` と `FOOT_EN` にあり、検査が日本語の断りと同じく固めています。
共有のカードとホーム画面のアイコン（`assets/card.png`、`assets/apple-touch-icon.png`）は、`tools/card.js` が紋と色と書体から描いた PNG です。描き直すときは `node tools/card.js` を使います。Playwright の Chromium が要ります。`src/` と `assets/` を直して作り直します。
本の形の PDF（`book/quiet-wizard.pdf` と英語の `book/quiet-wizard.en.pdf`）は、`tools/book.js` がサイトの原典・原理・資料・小話・断りと開示の頁から組んだ生成物です。日付を付けて、その日のサイトの作品を記録します。編者と発行者はサイトの名で、元の文はコミットの番号で示します。`node tools/book.js --check` は、組み直して同じバイトかを確かめます。`node build.js` が `site/book/` へ写します。
`verification/check_browser.js` は、ブラウザでの検査です。`site/` を手元の小さなサーバーで配り、配信の見出しは `site/vercel.json` と同じにします。Playwright の Chromium で、二つの言葉のすべての頁を開きます。
確かめるのは、コンソールの誤りと CSP の違反、携帯と机の幅で明るい配色と暗い配色のどれでも横にはみ出さないこと、キーボードでの移り方とフォーカスの輪、拡大したときの文字、動きを減らす設定、遊び場の動きと読み上げ、言葉の切り替え、ディレクトリの中の存在しない所在で出る 404 の頁、ページ内のリンクとアンカーです。
確かめの数は、走らせたときに出ます。`--break` は `site/` の写しを壊し、壊し方のどれでも落ちることを確かめます。
CI は、push と PR のたびに、この二つを走らせます。
頁は、ほかのサーバーへ何も要求しません。cookie も、アクセスの解析もありません。
頁そのものは、入力を受け取りません。参加は、GitHub の issue の様式で行います（上の「参加」）。
配信は Vercel で、`site/` を根にしています。
`verification/live.js` は、本番の日本語と英語のはじめにの頁と共有のカードを、ログインなしで外から取り寄せて確かめます。一般の取り寄せ役の名と、X の取り寄せ役の名（Twitterbot）の二つで取り寄せます。ワークフロー「本番」が毎日一度回します。`--self-test` は、作り物の答えで、落ちるべきものを落とすかを見ます。
`verification/indexnow.js` は、`site/sitemap.xml` で lastmod の変わった頁と、増えた頁と消えた頁を、IndexNow（Bing などの検索の仕組みが受ける知らせ）に送ります。
ワークフロー「IndexNow」が、main への push で `site/sitemap.xml` が変わったときに回します。手で起こして all を yes にすると、sitemap の頁を全部送ります。
sitemap の lastmod は、頁の中身（`site/` の HTML）が最後に変わった日です。`node build.js` が、`data/lastmod.json` の控えから書きます。
控えは、頁ごとに、日と中身の SHA-256 を持ちます。作った頁の SHA-256 が控えと同じなら、日はそのままです。違う頁だけを、作った日（日本時間）にします。
同じ中身から作り直しても、日は変わりません。git の履歴を読まないので、浅い複製でも同じ結果になります。
lastmod は日までなので、同じ日に二度変えた頁は、二度目には送りません。
本番の sitemap がそのコミットのものと同じになり、鍵のファイルが読めるようになるまで待ってから送ります。
鍵は `build.js` の `INDEXNOW_KEY` で、`node build.js` が `site/<鍵>.txt` に、中身も鍵そのものとして書きます。鍵は秘密ではありません。
送るのはこのサイトの頁の所在だけで、読む人についての何も送りません。`--dry-run` は、送らずに、送る頁を出します。
Google は IndexNow を読みません。sitemap を読みます（robots.txt が名指しています）。
`verification/wayback.js` は、このサイトの頁の写しを、Internet Archive の Wayback Machine に頼みます（Save Page Now）。
ワークフロー「Wayback Machine」を手で起こしたときだけ回ります。頼むのは `site/sitemap.xml` の頁です。
頼んだあと、頼んだ日の写しがあるかを `archive.org/wayback/available` で確かめます。確かめられたものだけを、残ったものとして要約に出します。一つでも見えなければ、実行を落とします。
みんなの図鑑の頁（日本語と英語）は頼みません。ほかの人が寄せた場面を載せ、求めがあればすぐ外すと決めた頁です。Wayback Machine の写しは、運営者には消せません。
この頁は、`site/robots.txt` で Internet Archive の取り寄せ役（ia_archiver と archive.org_bot）に閉じています。閉じる頁は `build.js` の `ARCHIVE_CLOSED` が決め、`verification/wayback.js` は robots.txt が閉じた頁を頼みません。
本番の robots.txt がそのコミットのものと同じになるまで待ってから頼みます。`--dry-run` は、頼まずに、頼む頁と頼まない頁を出します。

## 稿

このサイトの原典を一階述語論理の公理系として読み、無矛盾性と独立性を模型で確かめた稿を、サイトの名義で、外の記録の場にプレプリントとして置いています。
題は「言い伝えの公理系 ―― 一階述語論理の模型による無矛盾性と独立性、科学哲学から見た反証の範囲」で、記録の番号は [DOI 10.5281/zenodo.25267142](https://doi.org/10.5281/zenodo.25267142) です。
査読は受けていません。同じ記録に、このサイトの本（日英）を一次資料として添えています。

## 開示とライセンス

原典は運営者の文です。
遊びの部分の文と、頁とコードの作りは、運営者の求めで Claude（Anthropic の言語モデル）が書きました。Claude は著者ではありません。2026-12-12 に、運営者の求めで、Muse（Meta）が README の冒頭の意匠を整えました。

- 文（原典を含む）：CC BY 4.0（`LICENSE`）
- コード：MIT（`LICENSE-CODE`）
- 英字の書体：Inter Tight、SIL Open Font License 1.1（`assets/OFL-InterTight.txt`）。英字だけに絞った写し

学術の研究の一部ではありません。研究の頁とは、どちらの向きにもつないでいません（2026-12-03 に利用者が決めた。それまでは、前提の文の二つの所在を、この README と、はじめにの頁と、断りと開示に置いていた）。
