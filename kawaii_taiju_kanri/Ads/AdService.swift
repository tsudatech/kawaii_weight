//
//  AdService.swift
//  kawaii_taiju_kanri
//
//  広告をいつ出すかを決める（hakaru の出し方にならう）。SDK の扱いは InterstitialAdManager・NativeAdStore・AdBannerView に任せる。
//
//  ・バナーはタブバーの上に出す。広告が届くまで・届かないときは高さ0なので、
//    審査が通るまで（在庫がないあいだ）は何も出ず、場所も取らない
//  ・ネイティブ広告は、ふりかえりのカードの並びに1枚だけ（NativeAdCard）
//  ・全画面広告は、ひと区切りついたところだけ（Placement）。上限は「前回から3分」「1日2回」。
//    記録が3日分たまるまでは出さない。記録した直後（ハートの演出・きょうのきぶん）には出さない
//  ・アプリ起動広告は、きょうの記録が済んだ日に、背景から戻ってきたときだけ（AppOpenAdManager）
//  ・読み込みに失敗したら、30秒・60秒…と間をあけて読みなおす（AdRetry）。前面にもどったときも読みなおす
//

import Combine
import Foundation
import GoogleMobileAds
import UIKit

extension Notification.Name {
    /// 前面にもどったとき。まだ読み込めていない広告（バナー）を読みなおすきっかけにする
    static let adsShouldRefresh = Notification.Name("kawaii-taiju-kanri.adsShouldRefresh")
}

/// 読み込みに失敗したときの待ち時間。30 秒から倍々に、5 分で頭打ち（hakaru と同じ）
enum AdRetry {
    static func delay(afterFailures n: Int) -> TimeInterval {
        min(300, 30 * pow(2, Double(max(0, n - 1))))
    }
}

@MainActor
final class AdService: ObservableObject {
    static let shared = AdService()

    /// 全画面広告を出すところ
    enum Placement: String {
        /// シェアカードを閉じたとき
        case share
        /// 日の詳細を閉じたとき
        case dayDetail
        /// ふりかえりから別のタブへ移ったとき
        case leaveGraph
    }

    /// 記録がこれだけたまるまでは、全画面広告を出さない（はじめて使う人には出さない）
    static let minRecordsForInterstitial = 3

    /// いまのバナーの高さ。スクロールする画面は、この分だけ下の余白を足す（読み込めなければ 0）
    @Published var bannerHeight: CGFloat = 0
    /// トラッキング許可（ATT）のダイアログの前に出す説明（ATTIntroView）を出しているか
    @Published private(set) var showsATTIntro = false
    private var attIntroContinuation: CheckedContinuation<Void, Never>?

    /// スクロールする画面の下の余白（タブバーの分＋広告の分）。
    /// 広告は、届く前から1枚分の場所をとっておく（届いたときに最後の行がかくれないように）
    var scrollBottomInset: CGFloat {
        let ad = isEnabled ? max(bannerHeight, AdBannerView.size.size.height) : 0
        return 110 + ad + 24
    }

    /// 広告を出すか。紹介動画の自動の流れ・スクリーンショット（デバッグ）では、テスト広告が映らないよう出さない
    var isEnabled: Bool {
        #if DEBUG
        !PreviewTour.isOn
        #else
        true
        #endif
    }

    private let interstitial = InterstitialAdManager()
    private let appOpen = AppOpenAdManager()
    /// 背景に回った時刻（アプリ起動広告を出すかの判断に使う）
    private var backgroundedAt: Date?

    private init() {}

    /// 同意の確認（UMP・ATT）と SDK の初期化を始める。何度呼んでも、実際に始まるのは1回だけ
    func start() {
        guard isEnabled else { return }
        ConsentManager.shared.startAdsIfPossible()
    }

    /// 前面にもどったとき。手元にない・期限切れの広告を読みなおす
    func didBecomeActive() {
        guard isEnabled, ConsentManager.shared.isStarted else { return }
        interstitial.refreshIfNeeded()
        appOpen.refreshIfNeeded()
        NativeAdStore.shared.loadIfNeeded()
        NotificationCenter.default.post(name: .adsShouldRefresh, object: nil)
    }

    // MARK: - 2回目以降の起動

    private static let returningKey = "ads.returningUser"

    /// 前の起動ではじめの設定を終えている（＝ 2 回目以降の起動）。記録がまだなくても、広告を始めてよい
    var isReturningUser: Bool { UserDefaults.standard.bool(forKey: Self.returningKey) }

    /// 起動したときに呼ぶ。はじめの設定がすでに済んでいれば、2 回目以降の起動として覚える
    func noteLaunch(onboarded: Bool) {
        if onboarded { UserDefaults.standard.set(true, forKey: Self.returningKey) }
    }

    // MARK: - 全画面広告

    /// ひと区切りついたところで全画面広告を出す（上限は InterstitialAdManager 側）。
    /// 画面の切りかわりが落ち着くのを少し待ってから、そのとき出してよいか（`canShow`）を見なおす。
    /// - Parameters:
    ///   - records: いまの記録の数（少ないうちは出さない）
    ///   - canShow: 出す直前に呼ぶ。ほかの画面・演出・案内が出ていなければ true
    func scheduleInterstitial(_ placement: Placement, records: Int, canShow: @escaping @MainActor () -> Bool) {
        guard isEnabled, records >= Self.minRecordsForInterstitial else { return }
        Task { @MainActor in
            // タブを続けて押しているとき、次に押した指が広告に当たらないよう、タブの移動は長めに待つ
            try? await Task.sleep(for: placement == .leaveGraph ? .milliseconds(1200) : .milliseconds(450))
            guard !self.showsATTIntro, !AppLock.shared.isLocked,
                  UIApplication.shared.applicationState == .active, canShow() else { return }
            self.interstitial.showIfReady(placement)
        }
    }

    // MARK: - アプリ起動広告

    /// 背景に回ったとき。もどってきたときに出せるよう、読み込んでおく
    func didEnterBackground() {
        backgroundedAt = Date()
        guard isEnabled, ConsentManager.shared.isStarted else { return }
        appOpen.refreshIfNeeded()
    }

    /// 前面にもどったとき（RootView から）。きょうの記録が済んでいたら、アプリ起動広告を出す。
    /// 記録の前（体重をはかりに開いたとき）はじゃましない。ロックを開けるのを待ってから、出してよいか見なおす
    func scheduleAppOpen(records: Int, todayRecorded: Bool, canShow: @escaping @MainActor () -> Bool) {
        guard backgroundedAt != nil else { return }   // コントロールセンターを開いただけなど（背景に回っていない）
        backgroundedAt = nil
        guard isEnabled, ConsentManager.shared.isStarted, appOpen.isEnabled,
              records >= Self.minRecordsForInterstitial, todayRecorded else { return }
        Task { @MainActor in
            // 画面の切りかわり・「体重をきろく」から開いたときの入力シートが落ち着くのを待つ
            try? await Task.sleep(for: .milliseconds(700))
            // Face ID のロックを開けるまで待つ（開けなければ出さない）
            var waited = 0
            while AppLock.shared.isLocked, waited < 20 {
                try? await Task.sleep(for: .milliseconds(500))
                waited += 1
            }
            if waited > 0 { try? await Task.sleep(for: .milliseconds(500)) }
            guard !AppLock.shared.isLocked, !self.showsATTIntro,
                  UIApplication.shared.applicationState == .active, canShow() else { return }
            self.appOpen.showIfReady()
        }
    }

    // MARK: - トラッキング許可の前の説明

    /// 説明を出して、「つづける」が押されるまで待つ
    func presentATTIntro() async {
        await withCheckedContinuation { continuation in
            attIntroContinuation = continuation
            showsATTIntro = true
        }
    }

    func finishATTIntro() {
        showsATTIntro = false
        attIntroContinuation?.resume()
        attIntroContinuation = nil
    }
}
