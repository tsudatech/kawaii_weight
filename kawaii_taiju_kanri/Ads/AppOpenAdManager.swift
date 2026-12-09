//
//  AppOpenAdManager.swift
//  kawaii_taiju_kanri
//
//  アプリ起動広告（App Open）の読み込み・表示（tasks・TimerDiary の AppOpenAdManager と同じ考え方）。
//
//  出すとき：きょうの記録が済んでいる日に、アプリを背景に回してから戻ってきたとき。
//  体重は朝に1回記録するアプリなので、記録しに開いたとき（まだ記録していない日）はじゃましない。
//  出す・出さないの判断は AdService（記録の数・きょう記録したか・画面の状態）とここ（上限・広告の用意）で分ける。
//
//  出さないとき：
//  ・アプリを起動しなおしたとき（同意・SDK の初期化の前で、広告がまだ手元にない）
//  ・ロック画面・コントロールセンターの「体重をきろく」や Siri から開いたとき（AdService 側）
//  ・前に全画面広告かアプリ起動広告を出してから 3 分たっていない／アプリ起動広告はきょうもう出した
//
//  読み込んだ広告は 4 時間で切れるので、少し手前で捨てて読みなおす。
//

import GoogleMobileAds
import UIKit

@MainActor
final class AppOpenAdManager: NSObject {

    /// ほかの全画面広告のあと、これだけは出さない（秒）
    private let minInterval: TimeInterval = 180
    /// 1 日に出す上限
    private let maxPerDay = 1
    /// 読み込んだ広告の有効期限（アプリ起動広告は 4 時間で切れる）
    private let maxAge: TimeInterval = 3 * 60 * 60 + 50 * 60

    private var ad: AppOpenAd?
    private var loadedAt: Date?
    private var isLoading = false
    private var isShowing = false
    private var failures = 0
    private var retryTask: Task<Void, Never>?
    private var observer: NSObjectProtocol?

    private let defaults = UserDefaults.standard
    private enum Key {
        static let day = "ads.appOpen.day"
        static let count = "ads.appOpen.count"
        static let lastShown = "ads.appOpen.lastShown"
    }

    /// 前に出した時刻（全画面広告の間隔にも使う）
    static var lastShownAt: Date? { UserDefaults.standard.object(forKey: Key.lastShown) as? Date }

    var isEnabled: Bool { !AdMobConfig.appOpenAdUnitID.isEmpty }

    override init() {
        super.init()
        observer = NotificationCenter.default.addObserver(
            forName: .adMobDidInitialize, object: nil, queue: .main
        ) { [weak self] _ in
            MainActor.assumeIsolated { self?.load() }
        }
    }

    // MARK: - 読み込み

    func load() {
        guard isEnabled, ConsentManager.shared.isStarted, !isLoading, ad == nil else { return }
        isLoading = true
        retryTask?.cancel()
        AppOpenAd.load(with: AdMobConfig.appOpenAdUnitID, request: Request()) { [weak self] ad, error in
            MainActor.assumeIsolated { self?.didLoad(ad, error: error) }
        }
    }

    private func didLoad(_ ad: AppOpenAd?, error: Error?) {
        isLoading = false
        if let error {
            failures += 1
            let wait = AdRetry.delay(afterFailures: failures)
            AdLog.error("アプリ起動広告の読み込みに失敗（\(failures)回目・\(Int(wait))秒後に読みなおす）", error)
            retryTask = Task { @MainActor [weak self] in
                try? await Task.sleep(for: .seconds(wait))
                guard !Task.isCancelled else { return }
                self?.load()
            }
            return
        }
        failures = 0
        ad?.fullScreenContentDelegate = self
        self.ad = ad
        loadedAt = Date()
        AdLog.info("アプリ起動広告を読み込んだ")
    }

    /// 背景に回ったとき・前面にもどったとき。期限切れは捨て、手元になければ読みにいく
    func refreshIfNeeded() {
        if let loadedAt, Date().timeIntervalSince(loadedAt) > maxAge {
            AdLog.info("アプリ起動広告が期限切れなので読みなおす")
            ad = nil
            self.loadedAt = nil
        }
        if ad == nil { load() }
    }

    // MARK: - 表示

    /// 用意ができていて、上限にかかっていなければ出す
    @discardableResult
    func showIfReady() -> Bool {
        refreshIfNeeded()
        guard isEnabled, !isShowing else { return false }
        guard let ad else {
            AdLog.info("アプリ起動広告：用意できていないので出さない")
            return false
        }
        let lastFullScreen = [Self.lastShownAt, InterstitialAdManager.lastShownAt].compactMap { $0 }.max()
        if let lastFullScreen, Date().timeIntervalSince(lastFullScreen) < minInterval { return false }
        guard todayCount < maxPerDay else {
            AdLog.info("アプリ起動広告：きょうはもう出した")
            return false
        }
        guard let presenter = UIApplication.shared.topViewController() else { return false }
        // 出せない広告（期限切れ・表示済み）は、出そうとせずに読みなおす（「表示中」のまま残らないように）
        do {
            try ad.canPresent(from: presenter)
        } catch {
            AdLog.error("アプリ起動広告を出せない", error)
            reloadAfterUse()
            return false
        }
        isShowing = true
        defaults.set(Date(), forKey: Key.lastShown)
        incrementTodayCount()
        AdLog.info("アプリ起動広告を出す")
        ad.present(from: presenter)
        return true
    }

    // MARK: - 1 日の回数

    private var todayKey: String {
        let c = Calendar.current.dateComponents([.year, .month, .day], from: Date())
        return "\(c.year ?? 0)-\(c.month ?? 0)-\(c.day ?? 0)"
    }

    private var todayCount: Int {
        defaults.string(forKey: Key.day) == todayKey ? defaults.integer(forKey: Key.count) : 0
    }

    private func incrementTodayCount() {
        let next = todayCount + 1
        defaults.set(todayKey, forKey: Key.day)
        defaults.set(next, forKey: Key.count)
    }

    private func reloadAfterUse() {
        isShowing = false
        ad = nil
        loadedAt = nil
        load()
    }
}

extension AppOpenAdManager: FullScreenContentDelegate {

    nonisolated func adDidDismissFullScreenContent(_ ad: FullScreenPresentingAd) {
        MainActor.assumeIsolated { reloadAfterUse() }
    }

    nonisolated func ad(_ ad: FullScreenPresentingAd, didFailToPresentFullScreenContentWithError error: Error) {
        MainActor.assumeIsolated {
            AdLog.error("アプリ起動広告の表示に失敗", error)
            reloadAfterUse()
        }
    }
}
