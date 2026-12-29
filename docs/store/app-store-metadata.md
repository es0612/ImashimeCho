# いましめ帳: App Store に出す文と申告

- 作った日: 2026-12-28。2026-12-29 に夜間の改善（#11・#14）に合わせて直した。状態: 2026-12-29 19:28 に 1.0 (3) を審査に提出し、「審査待ち」。App Store Connect（ASC）には、この文書のとおり入れて読み戻した
- 元にしたもの: main の 63689df のコードと `docs/concept.md`。アプリ ID 6852593738、Bundle ID com.asapapalab.ImashimeCho
- ページの公開は 2026-12-28 に shinya がカードで OK。ASC への入力と審査への提出も、2026-12-29 に shinya がカードで OK。審査に通った後の公開は、別に OK をもらう
- 形は、さかいめ（es0612/Sakaime の `docs/store/`）にそろえた

## 1. 名前・サブタイトル・カテゴリ

| 項目 | 内容 | 字数（上限） |
| --- | --- | --- |
| 名前 | いましめ帳 - 買う前に、前の失敗を思い出す | 22（30） |
| サブタイトル | 買い物の後悔を、次の判断の1行に | 16（30） |
| 1 番目のカテゴリ | ライフスタイル | — |
| 2 番目のカテゴリ | ファイナンス | — |
| 価格 | 無料（広告・アプリ内課金なし） | — |
| 端末 | iPhone だけ（iOS 17 以上） | — |

ホーム画面の名前は「いましめ帳」のまま。金額の記録や家計簿の機能は無いので、1 番目は「ファイナンス」にしない。

## 2. プロモーション用テキスト（170 字まで。今 78 字）

届いてから「前と同じ失敗だ」と気づいたことはありませんか。失敗した買い物を「次はこうする」の1行にしておくと、似た物を買う前に、前の自分の言葉が出てきます。

## 3. 説明文（4000 字まで。今 619 字）

レビューがよくて買ったイヤホンが、1回使って引き出しへ。
「そういえば、前も同じことをした」と思い出すのは、いつも買った後です。

いましめ帳は、失敗した買い物から作った自分のルールを、次に買う前に思い出すためのアプリです。

【使い方】
1. 失敗した買い物を「次はこうする」の1行にして残す
2. 思い出すきっかけの言葉を付ける（例: マイク、イヤホン）
3. 何かを買いたくなったら、その物の名前を入れる
4. きっかけの言葉が合う戒めだけが、「前にやった」の印付きで出てくる
5. 「やめる」「寝かせる」「それでも買う」から選ぶ

【止めるのは、前の自分の言葉】
アプリが買わない理由を考えたり、お説教をしたりはしません。出てくるのは、自分で書いた言葉だけ。関係のない物のときは出てきません。

【守れた回数が残る】
戒めが出てきて、やめたり寝かせたりすると「守れた」が増えます。同じ失敗をしたときは、「またやった」を自分で付けられます。

【知っておいてほしいこと】
・ほかの買い物アプリやWebサイトの上に、自動で出てくることはありません。買う前に、このアプリを開いて物の名前を入れます
・合うかどうかは、言葉が同じかで決まります。意味の近い言葉までは探しません
・「寝かせる」を選んでも、後からの通知はありません
・通信はしません。書いたことはiPhoneの中だけに残ります
・広告、アプリ内課金、アカウント登録はありません

## 4. キーワード（100 字まで、カンマ区切り。今 96 字）

衝動買い,無駄遣い,節約,買わない,我慢,反省,教訓,ルール,メモ,記録,ガジェット,欲しいもの,リスト,浪費,見直し,ミニマリスト,断捨離,お金,積み,自制,通販,セール,振り返り,ブレーキ

## 5. スクリーンショット（2026-12-29 に撮った）

`docs/store/screenshots/` にある。iPhone 6.9 インチ（1320x2868）の 4 枚。`screenshots` ワークフローと同じ手順で本物の画面を撮り、一言を付けた（撮影だけに使うアプリは `app/StoreShots/`、設定は `app/screenshots.yml`。配信するアプリには入らない）。名前や記録は架空の見本。画面を変えた版を出す前に撮り直す。

| 順 | 一言 | 画面 |
| --- | --- | --- |
| 1 | 買う前に、前の自分が止める | 買う前に（戒めが 2 件出ている） |
| 2 | 失敗を、次の1行に | 戒めを足す |
| 3 | 守れた回数が、たまっていく | 戒め帳 |
| 4 | 関係のある物のときだけ出る | 買う前に（物の名前を入れて 1 件） |

## 6. 夜間の改善に合わせて直した所（2026-12-29）

| イシュー | 直した所 |
| --- | --- |
| #11 逆向きの一致・ひらがなとカタカナ・語の終わりの「ー」 | ページの「戒めが出てこない」と「文字の違いは」。説明文の「言葉が同じかで決まります」は今も合うので変えていない |
| #14 1 行だけの戒めの見え方 | 文は変えない。画像は直った後の画面で撮る |

## 7. 年齢区分の質問の答え

暴力・性的な内容・ギャンブル・Web の自由な閲覧・ユーザー同士のやりとり・位置情報の共有・広告・課金は、どれも「なし／いいえ」。書いた戒めは端末の中だけで、ほかの人には公開されない。見込みは 4+。

ここに書いていない質問（年齢確認の仕組み・下品な言葉・恐怖・出会い系・医療の情報・コンテストなど）も、すべて「なし／いいえ」で答えた（2026-12-29 shinya がカードで決定）。結果は 4+。

## 8. App のプライバシー

「データを収集していない」。通信も計測も外部の SDK も無い。`app/ImashimeCho/PrivacyInfo.xcprivacy` とも合う。

## 9. URL（2026-12-29 に公開）

| 項目 | URL |
| --- | --- |
| サポート | https://es0612.github.io/ImashimeCho/ |
| プライバシーポリシー | https://es0612.github.io/ImashimeCho/privacy-policy.html |

元のファイルは `docs/store/site/`。公開しているのは `gh-pages` ブランチに置いた同じ中身。直すときは、両方をそろえる。

## 10. 配信の設定（さかいめにそろえた）

| 項目 | 内容 |
| --- | --- |
| 配信する国 | 中国本土を外した全部（画面は日本語だけ） |
| 公開のしかた | 審査に通った後、手動で公開 |
| 第三者のコンテンツ | 含まない |
| 著作権 | 2026 AsaPapaLab |
| サインイン | 不要 |
| Mac・Vision Pro での配信 | しない |
| 版 | 1.0 (3)（main の 1c328dd） |

## 11. 決めたことと、残っていること

- 最初の版は無料で、課金は入れなかった（今のコードに課金が無いため）。`docs/concept.md` の「売り方（仮）」の買い切りは、出した後に決める。仮の案の「無料は戒め 10 件まで」を後から入れるなら、先に入れた人の 11 件目以降をどうするかも決める。
- スクリーンショットの見本では、実在の商品名やメーカー名を使わない（見本の言葉も「マイク」「イヤホン」のような一般の名前にする）。
- 「戒めを足す」でキーボードが閉じず、タブに戻れなかったので、直してから出した（#25）。
- 小さい iPhone（SE、シミュレータ）では、キーボードを出したまま「戒め帳に入れる」を押すと、保存されない位置があった（5 か所のうち 3 か所。ボタンがキーボードの下に隠れるためと推定）。「完了」で閉じれば押せる。次の版で直すか決める。

## 12. 審査のためのメモ

最初から使い方を入れ、実機の画面収録（1 分 16 秒、iPhone 16 Pro・iOS 27.3.1）も付けた。収録は、提出したビルドと同じコードから作った撮影用の版で撮り、審査メモの最後に英語でそう書いた。

> Imashime-cho (いましめ帳, "notebook of lessons to self") helps users avoid repeating a purchase they regretted. They write a one-line rule after a bad purchase, and the app shows it again when they are about to buy something similar. No sign-in or setup is needed.
>
> How to use:
> 1. Open the second tab "戒めを足す" (add a lesson). In the third field "次はこうする" (next time I will), type any sentence. In the fourth field, type a trigger word, for example "マイク" (microphone). Tap "戒め帳に入れる" (add to the notebook).
> 2. Open the first tab "買う前に" (before buying) and type "ワイヤレスマイク" (wireless microphone). The lesson appears because the text contains the trigger word.
> 3. Tap "やめる" (don't buy) or "寝かせる" (wait). The "守れた" (kept) count of the lesson goes up by one. "それでも買う" (buy anyway) only shows a message and does not open any store.
> 4. Open the third tab "戒め帳" (notebook) to see all lessons. Tap one to edit it, record that the mistake was repeated, or delete it.
>
> The app does not sell anything, does not link to any store, and does not process payments.
>
> Privacy: The app makes no network connections. Everything the user writes stays on the device. Matching is a simple text comparison done on the device.
>
> External services: None. The app uses only Apple frameworks (SwiftUI and SwiftData). There are no third-party SDKs, servers, analytics, ads, in-app purchases, or AI services. The app works the same in every region, and its interface is in Japanese.
