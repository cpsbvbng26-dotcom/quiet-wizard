# 稿

このサイトの原典と原理を、一階述語論理の公理の体系として読んだ稿の原稿です。
題は「言い伝えの公理系 ―― 一階述語論理の模型による無矛盾性と独立性、科学哲学から見た反証の範囲」です。
名義は、ステルス・ウィザード（quiet-wizard）です。
外の記録の場に置いてあり、記録の番号は DOI 10.5281/zenodo.25267142 です。

`axiom-system.ja.html` が原稿で、`render.js` が PDF に組みます。
DOI は、外の記録の場で予約したあとに、`DOI_PAPER` に入れて組みます。

```
SNAPSHOT=a68ecbfc461e996d63eb6cabe9009df708da1443 PAPER_DATE=<公開の日> \
DOI_PAPER=<予約した DOI> \
node paper/render.js paper/axiom-system.ja.html out.pdf .
```

原稿と台本は、運営者の求めで Claude Code（Anthropic）が書きました。Claude は著者ではありません。
