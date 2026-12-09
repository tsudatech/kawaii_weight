//
//  InterstitialAdManager.swift
//  kawaii_taiju_kanri
//
//  全画面広告の読み込み・表示・読みなおし（hakaru の InterstitialAdManager と同じ考え方）。
//  出すところ（AdService.Placement）と、出してよいかは AdService が決める。ここでは上限だけを見る。
//
//  ・上限は「前回から 3 分」「1 日 2 回」（体重は1日1回の記録で、1回に使う時間が短いので hakaru より少なめ）
//  ・読み込みに失敗したら、30 秒・60 秒…と間をあけて読みなおす（読みなおさないと、その起動中は二度と出ない）
//  ・AdMob の全画面広告は 1 時間で切れるので、55 分たったら捨てて読みなおす
//

import GoogleMobileAds
import UIKit

@MainActor
final class InterstitialAdManager: NSObject {

    /// 前に出してから、これだけたつまでは出さない（秒）
    private let minInterval: TimeInterval = 180
    /// 1 日に出す上限
    private let maxPerDay = 2
    /// 読み込んだ広告の有効期限
    private let maxAge: TimeInterval = 55 * 60

    private var ad: InterstitialAd?
    private var loadedAt: Date?
    private var isLoading = false
    private var failures = 0
    private var retryTask: Task<Void, Never>?
    private var observer: NSObjectProtocol?

    private let defaults = UserDefaults.standard
    private enum Key {
        static let day = "ads.interstitial.day"
        static let count = "ads.interstitial.count"
        static let lastShown = "ads.interstitial.lastShown"
    }

    /// 前に出した時刻。起動しなおしても間隔を守れるよう保存しておく（アプリ起動広告の間隔にも使う）
    static var lastShownAt: Date? { UserDefaults.standard.object(forKey: Key.lastShown) as? Date }
    private var lastShownAt: Date? {
        get { Self.lastShownAt }
        set { defaults.set(newValue, forKey: Key.lastShown) }
    }

    override init() {
        super.init()
        // SDK の初期化が終わってから読み込む（初期化前に読み込もうとしても失敗するだけなので待つ）
        observer = NotificationCenter.default.addObserver(
            forName: .adMobDidInitialize, object: nil, queue: .main
        ) { [weak self] _ in
            MainActor.assumeIsolated { self?.load() }
        }
    }

    // MARK: - 読み込み

    /// 次に出すぶんを読み込んでおく。読み込み中・用意ずみなら何もしない
    func load() {
        guard ConsentManager.shared.isStarted, !isLoading, ad == nil else { return }
        isLoading = true
        retryTask?.cancel()
        InterstitialAd.load(with: AdMobConfig.interstitialAdUnitID, request: Request()) { [weak self] ad, error in
            MainActor.assumeIsolated { self?.didLoad(ad, error: error) }
        }
    }

    private func didLoad(_ ad: InterstitialAd?, error: Error?) {
        isLoading = false
        if let error {
            // 在庫切れや通信のゆれで失敗しても、時間をあけて読みなおす
            failures += 1
            let wait = AdRetry.delay(afterFailures: failures)
            AdLog.error("全画面広告の読み込みに失敗（\(failures)回目・\(Int(wait))秒後に読みなおす）", error)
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
        AdLog.info("全画面広告を読み込んだ")
    }

    /// 前面にもどったとき。手元になければ読みにいく（期限切れも捨てる。待ち時間は飛ばしてよい）
    func refreshIfNeeded() {
        discardIfExpired()
        if ad == nil { load() }
    }

    private func discardIfExpired() {
        guard let loadedAt, Date().timeIntervalSince(loadedAt) > maxAge else { return }
        AdLog.info("全画面広告が期限切れなので読みなおす")
        ad = nil
        self.loadedAt = nil
        load()
    }

    // MARK: - 表示

    /// 用意ができていて、上限にかかっていなければ出す
    /// - Returns: 実際に出したかどうか
    @discardableResult
    func showIfReady(_ placement: AdService.Placement) -> Bool {
        discardIfExpired()
        guard let ad else {
            AdLog.info("全画面広告（\(placement.rawValue)）：用意できていないので出さない")
            load()
            return false
        }
        // アプリ起動広告とあわせて、前の広告から 3 分あける
        let lastFullScreen = [lastShownAt, AppOpenAdManager.lastShownAt].compactMap { $0 }.max()
        if let lastFullScreen, Date().timeIntervalSince(lastFullScreen) < minInterval { return false }
        guard todayCount < maxPerDay else {
            AdLog.info("全画面広告（\(placement.rawValue)）：きょうの上限に達している")
            return false
        }
        guard let presenter = UIApplication.shared.topViewController() else { return false }

        lastShownAt = Date()
        incrementTodayCount()
        AdLog.info("全画面広告を出す（\(placement.rawValue)・きょう\(todayCount)回目）")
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
}

extension InterstitialAdManager: FullScreenContentDelegate {

    /// 閉じられたら次のぶんを読む
    nonisolated func adDidDismissFullScreenContent(_ ad: FullScreenPresentingAd) {
        MainActor.assumeIsolated { reloadAfterUse() }
    }

    /// 出せなかったときも同じように読みなおす
    nonisolated func ad(_ ad: FullScreenPresentingAd, didFailToPresentFullScreenContentWithError error: Error) {
        MainActor.assumeIsolated {
            AdLog.error("全画面広告の表示に失敗", error)
            reloadAfterUse()
        }
    }

    private func reloadAfterUse() {
        ad = nil
        loadedAt = nil
        load()
    }
}
