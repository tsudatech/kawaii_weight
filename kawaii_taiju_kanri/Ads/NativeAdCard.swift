//
//  NativeAdCard.swift
//  kawaii_taiju_kanri
//
//  ふりかえりのカードの並びに 1 枚だけ混ぜるネイティブ広告（hakaru の NativeAdCard と同じ考え方）。
//  見た目は、ふりかえりのほかのカード（白・角丸・線）と、書体（SF Pro Rounded）にそろえる。
//  App Store と AdMob の決まりのため、左上に必ず「広告」の札を出す。
//
//  ・同意と SDK の初期化が済むまで読み込まない
//  ・ユニット ID が空（本番のユニット未設定）なら何もしない
//  ・読み込めるまで・読み込めなかったときは何も出さない（場所も取らない）
//  ・1 つ読み込んだら使いまわし、30 分たったら次に開いたときに読みなおす。失敗したら間をあけて読みなおす
//

import Combine
import GoogleMobileAds
import SwiftUI
import UIKit

// MARK: - 読み込み

@MainActor
final class NativeAdStore: NSObject, ObservableObject {
    static let shared = NativeAdStore()

    @Published private(set) var ad: NativeAd?
    private var loadedAt: Date?
    private var loader: AdLoader?
    private var isLoading = false
    private var failures = 0
    private var retryTask: Task<Void, Never>?
    private var observer: NSObjectProtocol?

    /// 読みなおすまでの時間
    private let refreshAfter: TimeInterval = 30 * 60

    var isEnabled: Bool { AdService.shared.isEnabled && !AdMobConfig.nativeAdUnitID.isEmpty }

    private override init() {
        super.init()
        // カードを開いたまま同意と初期化が終わることもあるので、終わった時点でも読みにいく
        observer = NotificationCenter.default.addObserver(forName: .adMobDidInitialize, object: nil, queue: .main) { _ in
            MainActor.assumeIsolated { NativeAdStore.shared.loadIfNeeded() }
        }
    }

    /// ふりかえりを開いたとき・前面にもどったときに呼ぶ。手元になければ（古ければ）読みにいく
    func loadIfNeeded() {
        guard isEnabled, ConsentManager.shared.isStarted, !isLoading else { return }
        if ad != nil, let loadedAt, Date().timeIntervalSince(loadedAt) < refreshAfter { return }
        retryTask?.cancel()
        isLoading = true
        let loader = AdLoader(adUnitID: AdMobConfig.nativeAdUnitID,
                              rootViewController: UIApplication.shared.topViewController(),
                              adTypes: [.native], options: nil)
        loader.delegate = self
        self.loader = loader
        loader.load(Request())
    }
}

extension NativeAdStore: NativeAdLoaderDelegate {
    nonisolated func adLoader(_ adLoader: AdLoader, didReceive nativeAd: NativeAd) {
        MainActor.assumeIsolated {
            isLoading = false
            failures = 0
            ad = nativeAd
            loadedAt = Date()
            AdLog.info("ネイティブ広告を読み込んだ")
        }
    }

    nonisolated func adLoader(_ adLoader: AdLoader, didFailToReceiveAdWithError error: Error) {
        MainActor.assumeIsolated {
            isLoading = false
            failures += 1
            let wait = AdRetry.delay(afterFailures: failures)
            AdLog.error("ネイティブ広告の読み込みに失敗（\(failures)回目・\(Int(wait))秒後に読みなおす）", error)
            retryTask = Task { @MainActor in
                try? await Task.sleep(for: .seconds(wait))
                guard !Task.isCancelled else { return }
                NativeAdStore.shared.loadIfNeeded()
            }
        }
    }
}

// MARK: - カード

struct NativeAdCard: View {
    @ObservedObject private var store = NativeAdStore.shared

    var body: some View {
        Group {
            if let ad = store.ad {
                NativeAdContainer(ad: ad)
                    .frame(maxWidth: .infinity)
                    .fixedSize(horizontal: false, vertical: true)
                    .background(RoundedRectangle(cornerRadius: 22).fill(Palette.card))
                    .overlay(RoundedRectangle(cornerRadius: 22).strokeBorder(Palette.line, lineWidth: 1.5))
                    .clipShape(RoundedRectangle(cornerRadius: 22))
            } else {
                Color.clear.frame(height: 0)
            }
        }
        .onAppear { store.loadIfNeeded() }
    }
}

/// AdMob の NativeAdView（UIKit）を SwiftUI に置く。
/// 見出し・本文・アイコン・メディア・ボタンを登録しないと、クリックや計測が正しく動かない
private struct NativeAdContainer: UIViewRepresentable {
    let ad: NativeAd

    func makeUIView(context: Context) -> KawaiiNativeAdView { KawaiiNativeAdView() }

    func updateUIView(_ view: KawaiiNativeAdView, context: Context) { view.show(ad) }

    func sizeThatFits(_ proposal: ProposedViewSize, uiView: KawaiiNativeAdView, context: Context) -> CGSize? {
        let width = proposal.width ?? UIScreen.main.bounds.width - 36
        let size = uiView.systemLayoutSizeFitting(
            CGSize(width: width, height: UIView.layoutFittingCompressedSize.height),
            withHorizontalFittingPriority: .required,
            verticalFittingPriority: .fittingSizeLevel
        )
        return CGSize(width: width, height: size.height)
    }
}

/// ふりかえりのカードと同じ並び：上に「広告」の札、アイコンと見出し・広告主、本文、メディア、ボタン
final class KawaiiNativeAdView: NativeAdView {
    private let badge = PaddedLabel()
    private let icon = UIImageView()
    private let headline = UILabel()
    private let advertiser = UILabel()
    private let body = UILabel()
    private let media = MediaView()
    private let cta = UIButton(type: .custom)

    init() {
        super.init(frame: .zero)
        backgroundColor = .clear

        badge.text = L("広告")
        badge.font = Self.rounded(10.5, .bold)
        badge.textColor = UIColor(Palette.inkSoft)
        badge.backgroundColor = UIColor(Palette.seg)
        badge.layer.cornerRadius = 5
        badge.layer.masksToBounds = true

        icon.contentMode = .scaleAspectFill
        icon.layer.cornerRadius = 10
        icon.layer.masksToBounds = true
        icon.backgroundColor = UIColor(Palette.seg)

        headline.font = Self.rounded(14.5, .heavy)
        headline.textColor = UIColor(Palette.ink)
        headline.numberOfLines = 1
        advertiser.font = Self.rounded(11.5, .medium)
        advertiser.textColor = UIColor(Palette.inkSoft)
        advertiser.numberOfLines = 1
        body.font = Self.rounded(12.5, .medium)
        body.textColor = UIColor(Palette.inkSoft)
        body.numberOfLines = 2

        media.contentMode = .scaleAspectFill
        media.clipsToBounds = true
        media.layer.cornerRadius = 14
        media.backgroundColor = UIColor(Palette.seg)

        cta.titleLabel?.font = Self.rounded(14, .heavy)
        cta.backgroundColor = UIColor(Palette.ink)
        cta.setTitleColor(UIColor(Palette.onInk), for: .normal)
        cta.layer.cornerRadius = 22
        // ボタンの押下は NativeAdView のほうで受ける（AdMob の決まり）
        cta.isUserInteractionEnabled = false

        let titles = UIStackView(arrangedSubviews: [headline, advertiser])
        titles.axis = .vertical
        titles.spacing = 2
        let top = UIStackView(arrangedSubviews: [icon, titles])
        top.axis = .horizontal
        top.alignment = .center
        top.spacing = 10

        // 「広告」の札は左寄せの小さな札にする（横いっぱいに伸ばさない）
        badge.setContentHuggingPriority(.required, for: .horizontal)
        let badgeRow = UIStackView(arrangedSubviews: [badge, UIView()])
        badgeRow.axis = .horizontal

        let stack = UIStackView(arrangedSubviews: [badgeRow, top, body, media, cta])
        stack.axis = .vertical
        stack.alignment = .fill
        stack.spacing = 10
        stack.setCustomSpacing(8, after: badgeRow)
        stack.translatesAutoresizingMaskIntoConstraints = false
        addSubview(stack)

        NSLayoutConstraint.activate([
            stack.topAnchor.constraint(equalTo: topAnchor, constant: 14),
            stack.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 16),
            stack.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -16),
            stack.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -16),
            icon.widthAnchor.constraint(equalToConstant: 40),
            icon.heightAnchor.constraint(equalToConstant: 40),
            media.heightAnchor.constraint(equalTo: media.widthAnchor, multiplier: 9.0 / 16.0),
            cta.heightAnchor.constraint(equalToConstant: 44),
        ])

        headlineView = headline
        advertiserView = advertiser
        bodyView = body
        iconView = icon
        mediaView = media
        callToActionView = cta
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    func show(_ ad: NativeAd) {
        guard nativeAd !== ad else { return }
        headline.text = ad.headline
        advertiser.text = ad.advertiser
        advertiser.isHidden = ad.advertiser == nil
        body.text = ad.body
        body.isHidden = ad.body == nil
        icon.image = ad.icon?.image
        icon.isHidden = ad.icon == nil
        media.mediaContent = ad.mediaContent
        cta.setTitle(ad.callToAction, for: .normal)
        cta.isHidden = ad.callToAction == nil
        // 最後に入れる。ここで計測とクリックの受け付けが始まる
        nativeAd = ad
    }

    /// アプリの書体（SF Pro Rounded・少し小さめ）と同じ UIKit の書体
    private static func rounded(_ size: CGFloat, _ weight: UIFont.Weight) -> UIFont {
        let base = UIFont.systemFont(ofSize: size * DebugFont.scale, weight: weight)
        guard let d = base.fontDescriptor.withDesign(.rounded) else { return base }
        return UIFont(descriptor: d, size: 0)
    }
}

/// 余白つきのラベル（「広告」の札）
private final class PaddedLabel: UILabel {
    private let inset = UIEdgeInsets(top: 2, left: 7, bottom: 2, right: 7)
    override func drawText(in rect: CGRect) { super.drawText(in: rect.inset(by: inset)) }
    override var intrinsicContentSize: CGSize {
        let s = super.intrinsicContentSize
        return CGSize(width: s.width + inset.left + inset.right, height: s.height + inset.top + inset.bottom)
    }
}
