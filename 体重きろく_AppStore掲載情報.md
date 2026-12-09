# 体重かんり — App Store 掲載情報（日英併記）

作成日: 2026年11月4日（10月29日版「かわいい体重きろく」を書き直し）／更新: 2026年12月9日（作り直したアプリに合わせて書き直し）
対象: iOS版「体重かんり」（ホーム画面の表示名は日本語「体重かんり」・英語「Weight Care」・`jp.jntech.kawaii-taiju-kanri` / v1.0）

App Store Connect にそのまま貼れる形でまとめています。コードブロックの中が貼り付ける本文です。

> **今回の書き直しの方針（2026年12月9日）**
> 打ち出しかたを「キャラといっしょに」から **「かわいい体重記録」** に変えました（`kawaii_travel_memo` の `旅行メモ_AppStore掲載文.md` と同じ書き方）。
> 名前の後ろに「かわいい」を検索語としておき、キャラ（ハムスター）は概要の中ほどの1段だけにしています。
> **もどるまで見守り・ごほうびの日・キャラのタブ（なかよし度・ずかん）・メダル・体重よそうは、いまのアプリではかくしています**（`Feature`・コードとデータは残してある）。書いたままだと、ガイドライン 2.3（正確なメタデータ）でリジェクトされるので、掲載情報には書きません。
> **4.3（スパム）について**：前に4.3でリジェクトされたとき、「かわいい〜」シリーズに見えないよう、名前から「かわいい」を外しました。今回また名前の後ろに入れるので、同じ指摘を受けるおそれがあります。
> 返信では、名前とキャラ（ハムスター）がほかのアプリとちがうこと、いま入っている機能（目盛りの記録・かわる表情・見ないモード・Face ID でロック・ロック画面と Siri）で中身もちがうことを説明します。**`体重きろく_審査対応.md`（返信文・4.3 への返信・画面収録の流れ）も、提出前に書き直しが必要です。**

> **ロケールの設定**
> App Store Connect で **日本語** と **英語（U.S.）** の2つのローカリゼーションを作ってください。
> 日本ストアは日本語に加えて **English (U.S.)** のキーワードもインデックスするため、英語版を入れると日本ストアのキーワード枠が実質2倍になります。
> **English (U.K.) ではありません**（日本は U.K. の例外国です）。

---

## 提出前に必ず確認すること

**掲載情報には、提出するビルドに実際に入っている機能だけを書いてください。** 書いてある機能がアプリにないと、ガイドライン 2.3（正確なメタデータ）でリジェクトされます。
下の機能は SwiftUI 版に実装ずみです。ただし「実機で確認」が残っているものは、提出前に iPhone で動くのを確かめてください。

| 機能                                       | 掲載している場所                     | 実装 | 確認の状況                                   |
| ------------------------------------------ | ------------------------------------ | ---- | -------------------------------------------- |
| 体重にあわせてかわる表情（9つ）・きょうのきぶん | 概要、審査メモ                     | ☑    | シミュレータの UI テストで通過               |
| 目盛りでかんたん記録・記録したときの演出   | プロモ、概要、What's New             | ☑    | シミュレータの UI テストで通過               |
| まえの日をスワイプでふりかえり・あとから入力 | 概要                               | ☑    | シミュレータの UI テストで通過               |
| メモ・タグ（タグは自分で足せる）           | 概要                                 | ☑    | シミュレータの UI テストで通過               |
| 見ないモード                               | プロモ、概要、審査メモ               | ☑    | シミュレータの UI テストで通過               |
| 見ないモードの長押し（そのあいだだけ見る） | 概要                                 | ☑    | シミュレータで確認。☐ 実機で触り心地を確認   |
| Face ID でロック（初期オフ）               | プロモ、概要、キーワード、審査メモ   | ☑    | シミュレータで確認。☐ 実機で確認             |
| シェアカード                               | 概要                                 | ☑    | シミュレータの UI テストでカードの表示まで   |
| グラフ・カレンダー（きぶんの顔も出せる）・日の詳細 | 概要                         | ☑    | シミュレータの UI テストで通過               |
| ホーム画面ウィジェット                     | 概要                                 | ☑    | ☐ 実機で確認                                 |
| ロック画面ウィジェット・記録コントロール   | 概要                                 | ☑    | ☐ 実機で確認                                 |
| Siri・ショートカット                       | 概要                                 | ☑    | ☐ 実機で確認                                 |

**書いてはいけない機能（いまはかくしている）**：もどるまで見守り（もやもや雲）・ごほうびの日・キャラのタブ（おへや・なかよし度・ひょうじょうずかん）・メダル・体重よそう・くらべかた／きびしめモード。
キャラのセリフ（ひとこと）もなくしたので、「キャラが声をかけてくれる」とは書きません（おしらせの文だけは、キャラの名前で届きます）。

ヘルスケア（HealthKit）連携は入れません。概要・キーワード・審査メモ・スクリーンショットにも書いていません。

---

## 早見表

| 項目                   | 日本語                                                          | 英語（U.S.）                                     |
| ---------------------- | --------------------------------------------------------------- | ------------------------------------------------ |
| 名前                   | 体重かんり かわいい体重記録・ダイエット・グラフ | Weight Care: Cute Weight Log |
| 文字数                 | 24 / 30 | 28 / 30 |
| サブタイトル           | 毎日かんたん、カレンダーとBMIでふりかえる | Diet tracker, graph & calendar |
| 文字数                 | 22 / 30 | 30 / 30 |
| キーワード文字数       | 92 / 100 | 99 / 100 |
| プロモーションテキスト | 102 / 170 | 163 / 170 |
| カテゴリ               | 主: ヘルスケア／フィットネス / 副: ライフスタイル               | Primary: Health & Fitness / Secondary: Lifestyle |
| 年齢レーティング       | 4+                                                              | 4+                                               |
| 価格                   | 無料・App内課金なし・**広告あり**（AdMob のバナーと全画面広告） | Free, no in-app purchases, **with ads**          |

---

## 1. 名前（30文字）

App Store の名前です。ホーム画面に出る名前（体重かんり / Weight Care）とは別に決められます。
**名前・サブタイトル・キーワードで、同じ単独語をくり返さない**のが決まりです（`体重かんり` と `体重記録` のような複合語は、別の検索語なので重複にしません）。

| | 日本語 | English (U.S.) |
|---|---|---|
| **本命** | `体重かんり かわいい体重記録・ダイエット・グラフ`（24） | `Weight Care: Cute Weight Log`（28） |
| 代替A（読みやすさ優先） | `体重かんり｜かわいいダイエット記録とグラフ`（21） | `Weight Care: Cute Diet Tracker`（30） |
| 代替B（日記を前に） | `体重かんり かわいい体重管理・ダイエット日記`（22） | — |

- 本命は「体重かんり」で始めて、`かわいい` `体重記録` `ダイエット` `グラフ` を一度に押さえます。ホーム画面の表示名と、掲載名がかけ離れているとは言われません。
- 「体重かんり」だけでは、ほかのアプリと名前が重なって登録できないおそれがあります。後ろの語で、名前を他と区別しています。
- 英語は `cute` を名前に入れました（旅行メモでは英語の名前から外しましたが、このアプリは「かわいい」がいちばんの売りなので入れます）。

---

## 2. サブタイトル（30文字）

名前で使った単独語（体重／かわいい／記録／ダイエット／グラフ、weight／care／cute／log）は使いません。

| | 日本語 | English (U.S.) |
|---|---|---|
| **本命** | `毎日かんたん、カレンダーとBMIでふりかえる`（22） | `Diet tracker, graph & calendar`（30） |
| 代替 | `数字を見たくない日も、ぼかして続けられる`（20） | `Easy daily weigh-ins & a diary`（30） |

- 日本語の本命は `毎日` `かんたん` `カレンダー` `BMI` `ふりかえる`。毎朝の記録と、あとから見返すことの両方を一文で伝えます。
- 代替は見ないモードを前に出す案です。その場合は、キーワードに `カレンダー` を足してください。

---

## 3. カテゴリ

|                  | 設定                         |
| ---------------- | ---------------------------- |
| 主カテゴリ       | **ヘルスケア／フィットネス** |
| 副カテゴリ       | **ライフスタイル**           |
| 年齢レーティング | **4+**                       |

- 競合（あすけん・SmartDiet・ハミング・シンプルダイエット・カナヘイなど）は **ヘルスケア／フィットネス** にいます。同じ棚に並ぶためにここを主にします。
- 副カテゴリはキャラの雰囲気に合う **ライフスタイル**。
- **4+ を想定しています。** 暴力表現・アプリ内課金・ユーザー生成コンテンツ・外部とのやりとりはありません。年齢レーティングの質問票の「医療・治療の情報」は「なし」です。
- **広告（AdMob のバナーと全画面広告）があります。** 質問票で「広告」を「あり」と答えてください。広告があっても 4+ にできます。

---

## 4. プロモーションテキスト（170文字）

検索には効きませんが、**審査なしでいつでも差し替えられます**。概要の上に出ます。

### 日本語（通年で使う本命）

```
かわいい見た目で、毎朝の体重きろくがちょっと楽しみに。目盛りをすべらせるだけでかんたんに記録して、グラフとカレンダーでふりかえり。数字を見たくない日は、ぼかしたまま続けられます。登録不要・無料で使えます。
```

102文字。

### English (U.S.)

```
A cute weight log that makes your morning weigh-in something to look forward to. Slide to log, look back on a graph and calendar, or blur the numbers on hard days.
```

163文字。

### ストック（季節・アップデート用）

| 時期     | 日本語 | English (U.S.) |
| -------- | ------ | -------------- |
| 年末年始 | 忘年会や帰省で増えても、気にしすぎなくて大丈夫。タグとメモを残しておけば、あとでカレンダーでふりかえれます。 | Holiday parties? Tag the day and add a note, then look back on your calendar later. |
| 年始     | ことしこそ、続けられる体重記録を。かわいい見た目と、目盛りをすべらせるだけのかんたん記録で、毎朝がちょっと楽しみに。 | Make this the year you keep logging. Cute looks and a quick slide-to-log make mornings fun. |
| 夏前     | 夏までに、ゆっくり確実に。グラフの7日平均の線で、毎日の上下に振り回されずに進めます。 | Slow and steady before summer. The 7-day average line keeps daily swings in perspective. |

---

## 5. 概要（Description・4000文字まで）

最初の3行（「さらに表示」の前）で、「かわいい体重記録」であることを言い切ります。
そのあと、困りごと（数字ばかりで続かない）→ かんたんな記録 → ふりかえり → かわる表情 → 見ないモード → シェア・iPhone の機能 → 安心、の順です。最後に【こんな方におすすめです】【対応】と、ひとことでしめます（旅行メモと同じ形）。

### 日本語

```
目盛りをすべらせて、毎朝の体重をきろく。
グラフもカレンダーも、ぜんぶかわいい。
「体重かんり」は、続けたくなる、かわいい体重記録アプリです。

数字ばかりの体重アプリは、なんだか続かない。
増えた日は、ひらくのも気が重い。
体重かんりは、やさしい色と丸い文字、体重にあわせて表情がかわるハムスターで、毎朝の体重きろくをちょっと楽しみにしてくれます。


■ 毎朝かんたんにきろく
目盛りを左右にすべらせるか、数字をタップして打ちこむだけ。
その日はじめて記録すると、数字のまわりにハートがはじけます。
飲み会・外食・寝不足・のんびり・運動した、のタグとメモも残せます（タグは自分で足せます）。
体脂肪率もいっしょにきろくできます。

■ まえの日も、スワイプでふりかえり
左右にスワイプすると、きのう、おととい……と前の日の記録へ。
記録を忘れた日も、あとから入力できます。
「この1週間」をタップすれば、その日へすぐ移れます。

■ グラフとカレンダーでふりかえる
1週・1か月・3か月のグラフに、7日平均の線。なぞると、その日の記録が出ます。
カレンダーには、へった日・ふえた日が色でならびます。きぶんの顔も出せます。
日の詳細では、前後1週間の流れと、その日のメモ・タグを見返せます。
BMI と体脂肪率、もくひょうまでの進み具合も。

■ 体重にあわせて、かわる表情
前の7日の平均とくらべて、ハムスターの表情がかわります。
減った日は「るんるん」、いちばん軽い記録を更新したら「どやっ」、増えた日は「なきそう」。
日々の水分の上下で表情がころころ変わらないので、増えた日も気にしすぎずに続けられます。
気分に合わない日は、「きょうのきぶん」でえらびなおせます。名前もつけられます。

■ 数字を見たくない日は、見ないモード
体重の数字とグラフの目もりをぼかして、「いい流れだよ」「いつもどおり」とことばで伝えます。
記録はいつもどおりできます。見たいときは、ぼかした数字を長押ししているあいだだけ見られます。

■ 数字なしでシェア
その日のハムスターが、1枚のかわいいカードになります。
体重の数字は「のせる」を選んだときだけ。「この日」と「1週間」の2種類、色は4つから。

■ ホーム画面・ロック画面・Siri
・ホーム画面ウィジェット（小・中）で、きょうの表情と体重、連続日数
・ロック画面ウィジェットと、1タップで体重の入力画面を開けるボタン
・「体重かんりで体重をきろく」と話しかけると、Siri が何キロかを聞いて記録。ショートカットにも対応
・決まった時間に、はかるのを忘れないようにおしらせ

■ 記録は、あなたの端末に
アカウント登録もログインも不要で、記録は端末の中に保存されます。開発者のサーバーには送りません。
Face ID でロックできます。オンのあいだは、ウィジェットと Siri でも体重の数字を出しません。
iCloud バックアップは任意で、機種変更しても続きから使えます。CSV で書き出すこともできます。


【こんな方におすすめです】
・かわいい見た目のアプリで、体重きろくを続けたい方
・毎朝さっと、かんたんに記録したい方
・グラフやカレンダーで、ゆるやかな流れを見たい方
・体重の数字を、毎日は見たくない方
・人に見られないように、アプリにロックをかけたい方


【対応】
・iPhone / iOS 18.0 以降
・日本語・英語（端末の言語に合わせて切り替わります）
・無料でお使いいただけます（アプリ内に広告を表示します）

※ 本アプリは体重の記録とふりかえりのためのものです。医療上の診断や助言は行いません。BMI は目安としてご利用ください。


あしたの朝から、かわいく はかってみませんか。
```

1583文字。

### English (U.S.)

```
Slide the scale to log your weight each morning.
The graph, the calendar, all of it is cute.
Weight Care is a cute weight log you'll actually want to keep using.

Weight apps full of numbers are hard to stick with.
And on days you've gone up, you'd rather not open them at all.
Weight Care uses soft colors, rounded type and a little hamster whose face changes with your weight, so your morning weigh-in becomes something to look forward to.


■ Log in seconds every morning
Slide the scale left or right, or tap the number and type it in.
Log for the first time today and hearts pop around the number.
Add a note and tags like Night out, Ate out, Short sleep, Lazy day or Worked out (add your own tags too).
Log your body fat along with your weight.

■ Swipe back through earlier days
Swipe left or right to see yesterday, the day before, and so on.
Forgot a day? Log it later.
Tap a day in "This week" to jump straight to it.

■ Look back on a graph and calendar
Graphs for 1 week, 1 month or 3 months, with a 7-day average line. Trace the graph to see each day.
The calendar shows down days and up days in color, and Buddy's face if you like.
Day details show the week before and after, plus that day's notes and tags.
BMI, body fat and progress to your goal, too.

■ Faces that change with your weight
The hamster's face changes compared to the average of the previous 7 days.
Down a little? "Happy." A new lightest record? "Proud." Up? "Teary."
Daily water swings won't keep changing the face, so an up day is no big deal.
If the face doesn't match your mood, pick another with "Today's mood." You can name your buddy, too.

■ Hide the numbers on hard days
Blur your weight and the graph scale, and see a few words like "Going well" or "As usual" instead.
You can log just like usual. Want a quick look? Press and hold a blurred number to peek.

■ Share without numbers
Turn today's hamster into a cute card.
Your weight is only shown if you choose to add it. A day card or a week card, in 4 colors.

■ Home Screen, Lock Screen and Siri
• Home Screen widgets (small and medium) with today's face, weight and streak
• Lock Screen widgets and a button that opens weight entry in one tap
• Say "Log my weight in Weight Care" and Siri asks how much, then logs it. Works with Shortcuts
• A daily reminder at the time you choose

■ Your logs stay on your device
No account, no sign-in. Your logs are stored on your iPhone and never sent to the developer's servers.
Lock the app with Face ID. While it's on, widgets and Siri don't show your weight either.
iCloud backup is optional, so a new phone can pick up where you left off. Export to CSV anytime.


【Made for you if】
• You want a cute app that makes weight logging easy to keep up
• You'd like to log in a few seconds each morning
• You want to see the gentle trend on a graph or calendar
• You'd rather not see the number every day
• You want to lock the app so no one else can see it


【Details】
• iPhone / iOS 18.0 or later
• English and Japanese (follows your device language)
• Free to use (the app shows ads)

Note: This app is for logging and looking back on your weight. It does not provide medical diagnosis or advice. Please treat the BMI as a rough guide.


Why not start weighing in, the cute way, tomorrow morning?
```

3281文字。

---

## 6. キーワード（100文字）

カンマ区切り・スペースなし。名前・サブタイトルの単独語は入れていません。
日本のストアは、日本語に加えて **English (U.S.) のキーワードもインデックスする**ので、両方埋めてください。

### 日本語（92文字）

```
体重計,減量,痩せる,体脂肪率,目標,管理,日記,習慣化,無料,ウィジェット,通知,メモ,癒し,健康,ログイン不要,推移,平均,ハムスター,シェア,ロック,気分,シンプル,可愛い,簡単
```

- `体重` `かわいい` `記録` `ダイエット` `グラフ`（名前）、`毎日` `かんたん` `カレンダー` `BMI`（サブタイトル）は入れていません。
- `可愛い`（漢字）・`簡単`（漢字）は、ひらがなとは別の検索語なので入れています。`管理` も、名前の「かんり」とは別の語です。
- `ハムスター`（キャラ）、`ロック`（人に見られたくない人向け）、`気分`（きょうのきぶん）。
- `Face ID` は Apple の商標なので、キーワードには入れません（概要で機能を説明するのはかまいません）。

### English (U.S.)（99文字）

```
loss,lose,bmi,body,fat,goal,scale,habit,mood,streak,health,hamster,lock,widget,journal,diary,simple
```

- `weight` `care` `cute` `log`（名前）、`diet` `tracker` `graph` `calendar`（サブタイトル）は入れていません。
- `kawaii` は、4.3 の「かわいい〜」シリーズに見えるおそれを少しでも減らすため、入れていません。

### 使ってはいけない語（商標）

名前・サブタイトル・キーワード・概要のどこにも入れません（審査ガイドライン 2.3.7）。

- あすけん、SmartDiet、ハミング、FiNC、カロミル、RecStyle、Yasegram、Happy Scale、WeightBuddy
- ハローキティ、マイメロディ、サンリオ、カナヘイ、ピスケ
- **要確認**：レコーディングダイエット（商標登録の可能性。J-PlatPat で確認するまで使わない）
- **要確認**：体重かんり（自分のアプリ名。申請前に J-PlatPat で同じ区分の商標がないか確認）

---

## 7. 審査メモ（App Review Information › Notes）

**メモ欄には `体重きろく_審査対応.md` §1 の文を入れる決まりですが、その文は「もどるまで見守り・ごほうびの日」を前提にしているので、いまのアプリには合いません。提出前に書き直してください。** 下は、いまのアプリに合わせた控えです。

> **4.3（スパム）について**：前の返信では「もどるまで見守り・ごほうびの日」を、このアプリだけの機能として説明していました。いまはこの2つをかくしているので、同じ説明は使えません。
> 4.3 へ返信するときは、いま入っている機能（体重にあわせてかわる表情ときぶんのえらびなおし、目盛りの記録、見ないモードと長押し、数字なしのシェアカード、Face ID でロックしてウィジェットと Siri でも数字をかくす、ロック画面・Siri）で、ほかのアプリとの違いを説明し直す必要があります。

```
Thank you for reviewing Weight Care

Weight Care is a cute, simple weight log. A hamster character's facial expression changes with the user's weight, and the app is designed for people who find weight tracking stressful:

1. Faces that change with weight: the character's expression is based on the user's previous 7-day average, so daily water swings do not keep changing it. Users can pick a different face with "Today's mood".
2. "Hidden" mode: users can hide weight figures and graph scales on the main screens. The character communicates progress through its face and a few words instead. Pressing and holding a blurred number shows it only while held.
3. Share cards without numbers: the day's character becomes an image card. The weight appears only if the user turns it on.
4. Lock with Face ID (off by default): while it is on, widgets and Siri do not show the weight either.

The app also supports Home Screen and Lock Screen widgets, and Siri and Shortcuts. Weight data stays on the device, or in the user's own iCloud if they turn on iCloud Backup (optional). It is never sent to our servers or to the ad SDK.

No account or login is required. To see the features:
- Logging: on the "Logs" tab, slide the scale or tap the number, then tap "Log it". Swipe left or right, or tap the arrows next to the date, to see or log earlier days.
- Today's mood: after logging, tap another face in the row under the weight.
- "Hidden": Settings tab, under "Hidden". Press and hold a blurred number to peek.
- Share card: after logging, tap "Share" on the Logs tab.
- "Lock with Face ID" (off by default): Settings tab, under "Lock".
```

- 機能の場所（ボタン名やタブ名）は、実際のアプリの表記に合わせて直してください（英語のタブ名は「Logs」「Progress」「Settings」）。
- 同じアカウントのほかのアプリとは、**キャラと名前を変えています**。配色とフォントは `kawaii_shopping_list` と同じなので、「デザインを変えた」とは書かないでください。

---

## 8. App Store Connect に入れるその他の項目

| 項目                    | 日本語                         | English (U.S.)                         |
| ----------------------- | ------------------------------ | -------------------------------------- |
| サポートURL             | https://（紹介ページの URL）   | 同左                                   |
| マーケティングURL       | https://（紹介ページの URL）   | 同左                                   |
| プライバシーポリシーURL | https://（紹介ページ）#privacy | https://（紹介ページ）?lang=en#privacy |
| 著作権                  | 2026 Jun Tsuda                 | 2026 Jun Tsuda                         |
| 問い合わせ先            | angocat215@gmail.com           | 同左                                   |

紹介ページは `web/` にあります。「体重かんり」の内容に直してありますが、手元のファイルだけです。審査に出す前に公開し、上の URL を入れてください。

### App のプライバシー（データ収集の申告）

**広告（Google Mobile Ads SDK）を入れているので、「データの収集なし」では申告できません。**
Google の案内（AdMob の「Apple の App Store のデータ開示」ページ）を見ながら、次の内容で申告します。

| データの種類                                | 用途                               | ユーザーに関連付け | トラッキング                 |
| ------------------------------------------- | ---------------------------------- | ------------------ | ---------------------------- |
| 識別子（デバイス ID＝IDFA など）            | サードパーティ広告、アナリティクス | する               | する（ATT で許可した人のみ） |
| 位置情報（おおよその位置：IP アドレスから） | サードパーティ広告、アナリティクス | する               | する                         |
| 使用状況データ（製品の操作・広告データ）    | サードパーティ広告、アナリティクス | する               | する                         |
| 診断（クラッシュ・パフォーマンスデータ）    | アナリティクス                     | しない             | しない                       |

- 広告はバナー・ネイティブ広告（ふりかえり画面の中・「広告」と表示）・全画面広告・アプリ起動広告（きょうの記録のあと、アプリにもどったとき）の4種類。どれも Google Mobile Ads SDK なので、申告の項目は変わりません。
- ATT のダイアログの前に、アプリの説明画面（「広告についてのお願い」・ボタンは「つづける」だけ）を出します。許可を迫る言いかたや、許可しないと使えない作りにはしていません（ガイドライン 5.1.1(iv)）。
- 体重の記録・体脂肪率・メモは、開発者も Google も受け取りません（端末の中、または本人の iCloud だけ）。「健康とフィットネス」の項目は申告しません。
- 開発者のサーバーはありません。開発者が自分で集める情報はありません。
- シェアカードは端末の中で画像を作り、iPhone の共有メニューに渡すだけです。開発者には送られません。
- アカウント登録はありません。
- Face ID でロックするときの顔の情報は iOS が扱い、アプリにも開発者にも届きません（アプリが受け取るのは「本人かどうか」の結果だけ）。申告する項目は増えません。
- iCloud バックアップは**任意**で、同期先は Apple の iCloud キーバリューストア。開発者は内容を参照できません。

### スクリーンショット（日本語・8枚、`AppStore/appstore_ja_v2`）

**いまの画像は、作り直す前のアプリの画面です。8枚とも撮り直しが必要です。**
画面の作り（きろく・ふりかえり・せってい の3つのタブ、目盛りの入力など）が変わったうえ、01（もどるまで見守り）・02（ごほうびの日）・04（ひょうじょうずかん）は、いまかくしている機能です。

撮り直した画面（2026年12月9日・日英）は `AppStore/screens_v3/`。見出しの案と、予備の画面は `AppStore/screens_v3/README.md`。

| 順番 | 見出し（案）                           | 見せる画面                                         | ファイル（`screens_v3/{ja,en}/`） |
| ---- | -------------------------------------- | -------------------------------------------------- | --------------------------------- |
| 01   | かわいく、かんたん　毎朝の体重きろく   | 記録したあとのきろく（大きな数字・きょうのきぶん） | `01_home-done`                    |
| 02   | すべらせるだけで　きろくできる         | 記録の前のきろく（目盛り）                         | `02_home`                         |
| 03   | 数字を見たくない日も　ぼかしてきろく   | 見ないモードのきろく                               | `03_hidden-home`                  |
| 04   | 表情がかわる　かわいいカレンダー       | カレンダー（きぶんの顔を出す）                     | `04_calendar-mood`                |
| 05   | ゆるやかな流れを　グラフでふりかえる   | ふりかえり（グラフ）                               | `05_graph`                        |
| 06   | 数字なしで　シェアできる               | シェアカード                                       | `06_share`                        |
| 07   | Face ID で　ロックできる               | ロック画面                                         | `07_lock`                         |
| 08   | ホーム画面にも　キャラを置ける         | ホーム画面ウィジェット                             | `08_widget`                       |

- サイズは 1320×2868（6.9インチ）と 1206×2622（6.3インチ）。英語版（`AppStore/appstore_en_v2`）も同じ8枚を `--lang en` で撮る。
- 前の画像の注意（05 の LINE・X・Instagram のボタンはアプリにない、08 の「1タップできろく」はロックしたまま記録できるように読める）は、撮り直すときも気をつける。

### プレビュー動画・ヘッダ画像

| 素材                                                                              | 状態                                                       |
| --------------------------------------------------------------------------------- | ---------------------------------------------------------- |
| プレビュー動画（`AppStore/preview/out/preview_ja.mp4` / `preview_en.mp4`）        | **撮り直しが必要**。作り直す前の画面で、もどるまで見守りなども映っている |
| プロダクトページのヘッダ（`AppStore/header/out/ja/header.png` / `en/header.png`） | 作り直し済み（2026年12月9日）。きぶんの顔の列と「毎朝の体重を、かんたんに記録」／「Log your weight, simply」。左右にきょうの体重・カレンダーのカード（`AppStore/header/make_header.py`） |

---

## 9. 数と名前を書いている場所（仕様を変えたら直す）

| 書いている数・名前（審査メモは §7 と `体重きろく_審査対応.md`） | 場所                                                                                                            |
| --------------------------------------------------- | --------------------------------------------------------------------------------------------------------------- |
| 体重かんり（名前）・Weight Care（英語名）               | 名前、キーワードの注記、審査メモ、`InfoPlist.strings`、紹介ページ、シェアカードの下の文字 |
| かわいい（名前の後ろ・概要の最初・プロモ）          | 名前、プロモ、概要、審査メモ、スクショ01、紹介ページ                                                            |
| かわる表情（7日平均とくらべる・きょうのきぶん）     | 概要、審査メモ、スクショ04、紹介ページ                                                                          |
| 表情の名前（るんるん・どやっ・なきそう）            | 概要                                                                                                            |
| 目盛りの記録・ハートの演出                          | プロモ、概要、What's New、スクショ01・02                                                                        |
| 見ないモード（長押しで見られる）                    | プロモ、概要、審査メモ、スクショ03                                                                              |
| Face ID でロック（ウィジェット・Siri も数字をかくす） | プロモ、概要、キーワード、審査メモ、App のプライバシーの注記、スクショ07                                      |
| タグ5つ（飲み会・外食・寝不足・のんびり・運動した）・自分で足せる | 概要                                                                                             |
| 1週・1か月・3か月                                   | 概要                                                                                                            |
| ウィジェット（小・中）・ロック画面・Siri            | 概要、キーワード、審査メモ、スクショ08                                                                          |
| シェアカード（この日・1週間・色4つ）                | 概要、審査メモ、スクショ06                                                                                      |
| アカウント登録なし・端末の中に保存                  | 概要、審査メモ、App のプライバシー                                                                              |
| 課金なし・広告あり                                  | 早見表の価格、カテゴリの注記、App のプライバシー、紹介ページ                                                    |

---

## 10. このバージョンの最新情報（What's New）— 初回リリース（v1.0）

いまのビルドは v1.0（`MARKETING_VERSION = 1.0`）で、まだ公開していません。はじめての版なので、下の文を入れます。

### 日本語

```
はじめまして。「体重かんり」の最初のバージョンです。
目盛りをすべらせるだけで毎朝の体重をきろくして、グラフとカレンダーでふりかえれます。
数字を見たくない日は見ないモード、人に見られたくないときは Face ID でロックも。

感想や「こんな機能がほしい」があれば、ぜひお聞かせください。
```

### English (U.S.)

```
Hello! This is the first release of Weight Care, a cute weight log.
Slide the scale to log your weight each morning, and look back on a graph and calendar.
Hide the numbers on hard days, or lock the app with Face ID.

If you have thoughts or requests, we'd love to hear them.
```

---

## 11. 貼り付ける前のチェック

- [ ] 名前・サブタイトル・キーワードで、**同じ単独語をくり返していない**か（複合語は別の検索語なので可）
- [ ] 日本語・英語とも、**3つの欄の文字数をできるだけ使い切っている**か
- [ ] 英語（U.S.）のローカリゼーションを作り、**英語のキーワード欄も埋めた**か
- [ ] 概要に書いた機能が**すべて入っている**か（もどるまで見守り・ごほうびの日・キャラのタブ・メダル・体重よそうは書かない）
- [ ] 「キャラが声をかけてくれる」など、**なくしたセリフを書いていない**か
- [ ] 「無料」と書くところで、**広告を出すことにふれている**か
- [ ] 「1タップで記録」と書いていないか（ロック画面のボタンは入力画面を開くだけ）
- [ ] プライバシーポリシーの URL を用意したか（紹介ページ `web/` の `#privacy`）
- [ ] App のプライバシーで、**広告 SDK が集める識別子・使用状況データ**を申告したか
