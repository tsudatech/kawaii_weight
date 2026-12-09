# 体重かんり（Weight Care・kawaii_taiju_kanri）

SwiftUI の iPhone アプリ ＋ ホーム画面ウィジェット（`KawaiiWidget/`）。見た目の参考元は `kawaii-weight-demo/`（HTML 版）。

## ローカライズ

- 日本語の文言をそのままキーにして、`L("…")` / `LF("…", 値)` で訳を引く（`Shared/Localization.swift`）。
  `Text("…")` に直接書かず、`Text(L("…"))` にする（デバッグ用の `--lang` の切りかえが効かなくなるため）。
- 文言を足したら `Shared/ja.lproj` と `Shared/en.lproj` の両方の `Localizable.strings` に追加する。
  英語の単数・複数は `Shared/en.lproj/Localizable.stringsdict`。`Shared/` はアプリとウィジェットの両方に入る。
- 追加したら `python3 tools/check_strings.py` で足りないキーがないか確かめる（最後に OK が出ればよい）。
- 日のタグ（`DayTag.all`）は日本語のまま保存するキー。表示するときだけ `L(tag)` で訳す。キーは変えないこと。
  「きょうのこと」に出すタグの一覧は `AppSettings.tags`（せってい › タグ・`Views/Settings/TagsView.swift`。はじめは `DayTag.all`）。
  自分で足したタグは訳がないので、`L(tag)` でも書いたとおりに出る。一覧はせっていなので端末ごと（iCloud には預けない）。
- 日付は `Fmt`（`Shared/Formatters.swift`）が言語ごとに出し分ける（10月28日（水） / Wed, Oct 28）。
- アプリの表示名は `kawaii_taiju_kanri/{ja,en}.lproj/InfoPlist.strings`。
  表示名は日本語「体重かんり」・英語「Weight Care」（もとは「たいかん！」「Taikan!」）。アプリの中の名前は `L("体重かんり")`（`Localizable.strings`）。
  シェアカードのハッシュタグは `L("体重かんり:ハッシュタグ")`（英語はスペースなしの「WeightCare」）。
- 開発中は起動引数 `--lang en` / `--lang ja` で、端末の設定を変えずに言語を切りかえられる（デバッグビルドのみ・保存しない）。

## 画面の作り（モック `taikan-mock-a.html` に合わせて作り直し）

- タブは「きろく（`HomeView`）・ふりかえり（`GraphView`）・せってい」の3つ。`AppTab` の名前（home / graph）はそのまま。
- きろく：記録の前は体重の目盛り（`Views/Components/WeightDial.swift`・目盛り＋−／＋・数字をタップで打ちこみ）と「＋ メモ・タグ」（シート `MemoTagSheet`・中身は `store.draft`）と「きろくする」。
  記録のあとは `RecordedView`（きょうの体重・くらべた差・タグ・きょうのきぶん（`MoodRow`）・シェア・記録を修正・ふりかえりを見る）。
  きょうはじめて記録したときは演出を出す（`store.recordPop`：数字のまわりにハートがはじける `RecordBurst`・数字と顔がぽんっと出る・成功の振動。視差効果を減らす設定ではハートと動きを出さない）。デバッグは `--preview-shot record-pop`。
  どちらも下に「この1週間」（`Views/Home/WeekStrip.swift`。押すとその日を上に出す）。
  見出しの下に大きな日付。左右のスワイプ・矢印・「この1週間」で、まえの日を見られる（`store.homeOffset`。0 がきょう。背景に回ったらきょうにもどす）。
  日の詳細（`DayDetailView`）も、左右のスワイプ・見出しの ‹ › で、記録のある前後の日へ（`SideSwipe`。横に動かしはじめたときだけ見るので縦スクロールをじゃましない。左のはしの帯はもどる）。
  ホームも同じ `SideSwipe` と `DaySlide`（指についてすべり、はなすと出ていって反対から入る。速さと送る距離は kawaiidiary の `SwipeToPage` と同じ：60pt か素早く払ったら送る・送り出し 0.1 秒＋差しこみ 0.12 秒）。スワイプが始まると指の下のボタンは押されない。
  横にドラッグする部品（体重の目盛り・きぶんの列）には `.blocksSideSwipe()` をつけて、その上ではスワイプを始めない。
  まえの日は、記録があれば `RecordedView(date:)`（修正・シェア・きぶんのえらびなおしもその日に）、なければ `EmptyDayCard`（120日前までは記録シートを開ける）。
- ふりかえり：「グラフ／カレンダー」（`store.lookCalendar`）。グラフはなぞると吹き出し（`WeightChart(onOpen:)`）、押すと日の詳細。
  もどるまで見守り（`WatchStrip`）・もくひょうまで（`GoalBar`）・BMI もここ。見守り中はタブに赤い点。
  カレンダーは、記録のある日を1回押すと下に1行、もう一度で日の詳細。記録のない日は記録シート。
  カレンダーの月は、左右のスワイプ・矢印（ホームと同じ `SideSwipe`・`DaySlide`）と、見出しの「2026年 12月 ⌄」を押して出す「月をえらぶ」ダイアログ（`MonthPickerSheet`・`store.showMonthPicker`。年を切りかえて12か月のマスから選ぶ。さかのぼれない月・これからの月は押せない。記録のある月に点）。
  凡例の右の「きぶん」で、マスにその日の顔を出せる（`settings.calendarMood`・はじめは出さない・端末ごと）。
- キャラが出るのは、記録したあとの「きょうのきぶん」と、日の詳細の小さな顔だけ。
- **セリフ（キャラのひとこと）はなくした。** 記録後・シェアカード・ウィジェットには、表情ときぶんの名前（`Mood.label`）だけを出す。
  `Mood.lines` や `Judgement.line` は、かくしているキャラのタブのために残してある。新しい画面でセリフを出さないこと。
- 一旦かくしている機能は `Feature`（`Store/WeightStore.swift`）：キャラのタブ・体重よそう・ごほうびのメダル。コードとデータは残してある。
  - もどるまで見守り（飲み会などのもやもや・`Feature.watch`）もかくしている。`watches` が空を返すので、ふりかえりの帯・タブの赤い点・もどった日の「るんるん」も出ない。
  - ごほうびの日（`Feature.treat`）もかくしている。`isTreat` が false を返すので、カレンダーの🍰・やさしい顔・日の詳細の文も出ない（データは残す）。
  - きょうのきぶん（`Feature.facePick`）はもどした：記録後の `MoodRow` に表情をならべ、いまの顔を大きく出す。ほかの顔を押すとえらびなおせる。
  - 体重よそうは `settings.guessOn` で読む（`settings.game` を直接見ない）。
  - せってい › キャラ の「くらべかた」「きびしめモード」もかくしている（`Feature.judgeOptions`）。読むときは `settings.judgeMode` / `settings.strictOn`（かくしているあいだは 7日平均・やさしめ）。
  - メダルの部品は `Views/Components/BadgeViews.swift`。もらったときのお祝いも、かくしているあいだは出さない。
- キャラの名前は せってい › キャラ の「キャラの名前」。
- ウィジェット・Siri のみためは、せっていの1行から開く1つの画面（`Views/Overlays/DevicePreviewView.swift`）。上の切りかえ（`store.previewPlace`）でホーム画面・ロック画面・Siri を出し分ける。
- 表情は 9つだけ出す。`nightcap`・`lonely`（新しい絵がない）と、`trouble`（なきそうとかぶる）・`sleepy`（つかれとかぶる）・`cheer`（るんるんとかぶる）はかくしている。
  かくした表情は `Mood.stand` の顔で代わりに出す（名前も絵も。`label`・`largeAsset`・`smallAsset` は自動で代わる）。体重から決まる顔や保存したデータは trouble などのままなので、くらべるときは `.stand` でそろえる。
  画像の名前（`"lg_…"`）を直接書かず、`Mood.x.largeAsset` を使うこと。
- キャラの画像（`Shared/Characters.xcassets`）は体の中を白で塗ってから入れる（もとの絵は体の中が透明で、うしろが透けるため）。もとの絵は `AppStore/characters/`。

- 書体は kawaiidiary と同じ iOS の丸い書体（SF Pro Rounded）。画面の大きさは Zen Maru Gothic で決めてあったので、0.94 倍に小さくして使う（`DebugFont.scale`・`Shared/Theme.swift`。ウィジェットも同じ）。デバッグビルドだけ、せってい › デバッグ「もとの書体にもどす」で Zen Maru Gothic（文字）と Baloo 2（数字）にもどして見くらべられる（`DebugFont`・端末ごと。切りかえると画面を作りなおす）。
  書体は `Font.ui` / `Font.num` / `Text(num:)` を通すこと（`.system` を直接書くと切りかえが効かない）。

## はじめての案内（コーチマーク）

- 初回起動は、まず「はじめの設定」（`Views/Onboarding/OnboardingView.swift`、4ステップ）。
  終わったあと、各タブをはじめて開いたときに、そのタブの案内（コーチマーク）を出す（ぽこりんと同じ作り）。
- 案内の部品は `Views/Onboarding/CoachMarks.swift`。暗幕に穴を開けて部品を見せ、どこを押しても次へ・「スキップ」で最後まで飛ばす。
- 見せる部品には `.coachTarget("home.record")` のように印をつけ、ページは `RootView.coachPages` に書く。
  画面に見えていない部品のページは飛ばすので、スクロールしないと見えない部品は選ばないこと。
- 見たかどうかはタブごとに UserDefaults（`onboarding.seen.<tab>.v1`）。「すべてのデータを消す」で未読にもどる。
  デバッグビルドでは、せってい › デバッグ「案内をもう一度見る」で未読にもどせる。起動引数 `--coach-page N` で N ページ目から見られる。
- 記録シート・日の詳細・お祝いなどが出ているあいだは出さない（閉じてから出す）。

## iCloud バックアップ

- iCloud のキーバリューストアに、体重の記録・ごほうび・キャラの名前を預ける（`Store/ICloudBackup.swift`、ぽこりんと同じ考え方）。
  せってい（身長・もくひょう・通知・表示）と案内の既読は端末ごとに残す。画面は せってい › データ › バックアップ（`Views/Settings/BackupView.swift`）。
- 起動時・記録の保存時（`WeightStore.saveNow`）・ほかの端末の変更時に合わせる（`BackupData.merge`）。
  - 同じ日の記録は `updatedAt`（書きかえた時刻）が新しいほう。消した日は `DeletedEntry`（消した時刻）を残し、ほかの端末から戻ってこないようにする。
  - `updatedAt` と消した印は `WeightStore.entries` の didSet で自動で付く。iCloud から入れるとき・起動時の読みこみでは付けない（`applyingBackup`）。
    ここを外すと、起動するたびに全部の記録が「いま書きかえた」扱いになり、合わせ方が壊れる。
  - 時刻は秒で切りそろえる（保存ファイルは ISO 8601 で端数が落ちるため、そろえないと毎回ちがうと判定される）。
  - ごほうびは足し合わせ、名前はあとで変えたほう。
  - ごほうびの日は `TreatMark`（`on` と変えた時刻）で、日ごとにあとで変えたほう。とりけしも消さずに `on: false` で残す。
- 預ける項目を足したら `BackupData`（`init(from:)` も）・`merge`・`WeightStore.backupData` / `applyBackup` の4か所に足すこと。
  `BackupData` は古い中身も読めるように `decodeIfPresent` にする（読めないと空とみなして、合わせずに上書きしてしまう）。
- 「すべてのデータを消す」は、合わせずに iCloud 側も上書きする（`replaceRemote`。合わせるとごほうびなどが戻ってくるため）。
- 権限は `kawaii_taiju_kanri.entitlements`（`com.apple.developer.ubiquity-kvstore-identifier`）。

## 差別化の機能（デモ v0.5 から）

- もどるまで見守り：`WeightStore.watches`。「飲み会」「外食」タグ、ごほうびの日とその翌朝に、その前の7日平均より 0.1kg を超えて増えた日から、平均＋0.1kg 以下にもどるまで。2週間もどらなければ静かに終わる（失敗にしない）。もどった日の顔は `judge` で「るんるん」にする（どの画面でも同じ顔にするため）。`watches` から `judge` を呼ばないこと（呼び合いになる）。
- ごほうびの日：`WeightStore.treats`・`treatHit`（その日と翌日）。増えても `cozy` で受け止める。
- 体重よそう（せっていでオンにした人だけ）：記録の前は `pendingGuess`、記録したら `WeightEntry.guess` / `bot` に移す。記録シートは前のよそうを残す（`WeightStore.save`）。
- 見ないモード（`settings.hideNumbers`）：体重の数字には `.hiddenNumber()` を付ける。**数字を出す画面を足したら忘れないこと。** 数字を文に入れるときは、かくすときの文言も用意する。ウィジェットはぼかさず「••.•」に置きかえる。
  アプリの画面では `store.hidesNumbers`（見ないモード、ただし長押しのあいだは false）を見る。せっていの値そのものは `settings.hideNumbers`、ウィジェット・Siri は `settings.hidesNumbersOutside`（ロック中もかくす）。
  ぼかした数字を長押ししているあいだは、画面の数字をぜんぶ見せる（`.peekNumbers()`・`WeightStore.peekingNumbers`）。
  ボタンの中の数字は `.hiddenNumber(peek: false)` にしてボタンのほうに `.peekNumbers()` をつけ、ボタンの処理は `store.justPeeked` なら何もしない（中の部品に長押しをつけるとタップが効かなくなり、長押しのあとにはボタンが押されたことになるため）。
  長押しは UIKit の `UILongPressGestureRecognizer`（`PeekPress`・ほかの動きと同時に見る）。SwiftUI の LongPressGesture＋DragGesture にすると、りれきなどの上からスクロールできなくなる。
- シェア（`Views/Share/ShareCardView.swift`）：`ImageRenderer` で 1080×1350 の画像を作り、`ShareLink` で共有メニューへ。数字は「のせる」を選んだときだけ。
- ヘルスケア（`Store/HealthSync.swift`）：**いまの提出には入れていない**（iCloud バックアップと併存すると、ガイドライン 5.1.3 に触れるおそれがあるため）。コードは `#if HEALTH_SYNC` で残してある。
  もどすときは、コンパイル条件 `HEALTH_SYNC` を定義し、`com.apple.developer.healthkit`（entitlements）と `NSHealthShareUsageDescription` / `NSHealthUpdateUsageDescription`（pbxproj の INFOPLIST_KEY・InfoPlist.strings）を足す。紹介ページ・掲載情報・審査メモ・UI テストも直す。データは広告に渡さない。
- ロック画面（`KawaiiWidget/LockScreenWidgets.swift`）：表情・7日平均・もくひょう％と、「体重をきろく」のコントロール（`Shared/OpenRecordIntent.swift`。アプリを開いて入力へ）。
- Siri・ショートカット（`Intents/WeightIntents.swift`）：言いかたは `{ja,en}.lproj/AppShortcuts.strings`。アプリ名を入れた言いかたしか登録できないので「体重かんりで体重をきろく」→ 何キロかを聞く、の流れ。

## アプリのロック（Face ID・`Store/AppLock.swift`）

- かわいい日記（kawaiidiary）の AppLockService と同じ考え方。せってい › ロック でオン（`AppSettings.appLock`・端末ごと）。
  オン・オフどちらに切りかえるときも、先に本人か確かめる。確かめかたは `.deviceOwnerAuthentication`（Face ID がだめならパスコード）。
- 背景に回ったら（`.background`）ロックし、前面に戻ったら1回だけ自動で確かめる。非アクティブではロックしない（確かめるダイアログで非アクティブになるため）。
- ロック画面は別の `UIWindow`（`.alert + 1`）に出す。シェアのメニュー・確認ダイアログ・全画面広告の上にもかぶせるため。
  RootView にも、窓が出るまでのあいだ中身をかくす覆いがある。ロック中は広告の同意（UMP・ATT）を始めない。
- オンのあいだは、ウィジェットと Siri でも体重の数字を出さない（`AppSettings.hidesNumbersOutside`）。
- 端末のパスコードを外して確かめる手段がなくなったら、閉め出さないようにそのまま開ける。
- Info.plist の `NSFaceIDUsageDescription` は pbxproj の INFOPLIST_KEY と `{ja,en}.lproj/InfoPlist.strings`。

## 広告（Google AdMob・`kawaii_taiju_kanri/Ads/`）

- かわいい日記（kawaiidiary）の広告と同じ作り。バナー（`AdBannerView`）・ネイティブ広告（`NativeAdCard`）・全画面広告（`InterstitialAdManager`）・アプリ起動広告（`AppOpenAdManager`）。ID は `AdMobConfig`（Debug は Google のテスト用 ID）。
  アプリ ID はリポジトリ直下の `Info.plist`（`GADApplicationIdentifier`・`SKAdNetworkItems`）と必ずそろえる。
- **審査前・在庫なしのときは何も出ない作り。** バナーは SDK の初期化が済んで広告が届くまで高さ0（場所を取らない）、全画面広告は読めたときだけ出す。
- バナーはタブバーの上（`TabBar`）。スクロールする画面は、下の余白を `AdService.shared.scrollBottomInset` にする（`ScreenScroll`・日の詳細・バックアップ・タグ）。
  タブバーの分＋広告1枚分（届く前からとっておく）＋ゆとり。
  新しくスクロールする画面を足したら、この余白を忘れないこと。
- 読みこみは hakaru と同じ考え方：失敗したら 30 秒から倍々（最大 5 分）で読みなおす（`AdRetry`）。全画面広告は 55 分で古いとみなして読みなおす。
  前面にもどったら `AdService.didBecomeActive` で、読めていない広告を読みなおす（`.adsShouldRefresh`）。
- ネイティブ広告（`NativeAdCard`・`NativeAdStore`）は、ふりかえりのグラフ・カレンダーの数字の下に1枚。読めていないときは何も出さない。
  アプリの見た目（白いカード・丸い書体）に合わせ、「広告」の印を必ず出す。ID は `AdMobConfig.nativeAdUnitID`。
- 全画面広告は、区切りのよいところだけ（`AdService.scheduleInterstitial`・`Placement`）：シェアカードを閉じたとき・日の詳細を閉じたとき・ふりかえりのタブを出たとき（1.2 秒待って、同じタブにいれば）。
  記録が3件たまるまでは出さない。前に出してから3分あける（アプリ起動広告も数える）・1日2回まで（`InterstitialAdManager`）。
  記録した直後（演出・お祝い）やシート・案内・ロック・ATT の説明の上には出さない（`RootView.canShowAd`）。
- アプリ起動広告は、きょうの記録が済んだ日に、背景に回してから前面にもどったときだけ（離れていた長さは問わない）（`AdService.scheduleAppOpen`・RootView の scenePhase）。
  記録しに開いたとき（まだ記録していない日）・「体重をきろく」から開いたとき・起動しなおしたときは出さない。Face ID のロックは開けるのを待つ。
  記録が3件たまるまで出さない。1日1回・前の全画面広告（どちらも）から3分あける。
  ID は `AdMobConfig.appOpenAdUnitID`。
- 同意（UMP）と ATT は、はじめの設定とホームの案内が済み、1回記録してから（2回目以降の起動ならすぐ）1回だけ（`RootView` の `canStartAds`・`AdService.isReturningUser`）。
  ATT のダイアログの前に、アプリの説明（`ATTIntroView`・「つづける」だけ）を出す。
- 紹介動画の自動の流れ（`--preview-tour`）では出さない（`AdService.isEnabled`）。
- 広告の種類や出し方を変えたら、紹介ページ（`web/`）のプライバシーポリシーと、App Store の「App のプライバシー」（`体重きろく_AppStore掲載情報.md` §8）も直すこと。
