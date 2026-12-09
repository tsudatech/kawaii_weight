//
//  RecordedView.swift
//  kawaii_taiju_kanri
//
//  きろく：記録したあと（きょうの体重・くらべた差・タグ・きょうのきぶん・修正／ふりかえり）
//  と、記録する前の「メモ・タグ」のシート
//

import SwiftUI

struct RecordedView: View {
    /// 見ている日（きろくで、まえの日にもどったとき）
    var date: Date = .today
    @EnvironmentObject private var store: WeightStore
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    /// 記録したばかりのとき、数字がぽんっと出おわったか
    @State private var popped = false

    /// 記録の演出を出すか（きょうはじめて記録した直後だけ）
    private var popping: Bool { date == .today && store.recordPop != nil && !reduceMotion }

    var body: some View {
        VStack(spacing: 0) {
            resultCard
            HStack(spacing: 8) {
                lightButton(L("記録を修正")) { store.editing = SheetTarget(date: date) }
                lightButton(L("ふりかえりを見る")) { store.selectedTab = .graph }
            }
            .padding(.top, 10)
            if Feature.treat && date == .today { treatLink.padding(.top, 14) }
        }
        .padding(.top, 16)
    }

    // MARK: - きょうの体重

    private var resultCard: some View {
        let entry = store.entries[date]
        let hide = store.hidesNumbers
        return VStack(spacing: 0) {
            HStack {
                Color.clear.frame(width: 60, height: 1)
                Spacer(minLength: 0)
                Text(date == .today ? L("きょうの体重") : L("この日の体重")).font(.ui(12, .black)).foregroundStyle(Palette.inkSoft)
                Spacer(minLength: 0)
                shareButton.frame(width: 60, alignment: .trailing)
            }
            Group {
                if hide {
                    Text(L("きろくしたよ")).font(.ui(28, .black))
                } else {
                    HStack(alignment: .firstTextBaseline, spacing: 4) {
                        Text(entry.map { Fmt.kg($0.weight) } ?? "—").font(.num(58, .heavy)).numLineHeight(1, size: 58)
                        Text("kg").font(.ui(15)).foregroundStyle(Palette.inkSoft)
                    }
                }
            }
            .foregroundStyle(Palette.ink)
            .scaleEffect(popping && !popped ? 0.4 : 1)
            .opacity(popping && !popped ? 0 : 1)
            .background {
                if let key = store.recordPop, date == .today, !reduceMotion {
                    RecordBurst().id(key).allowsHitTesting(false)
                }
            }
            .padding(.top, 8)
            diffLine.padding(.top, 6)
            if let tags = entry?.tags, !tags.isEmpty {
                FlowLayout(spacing: 6) {
                    ForEach(tags, id: \.self) { TagChip(title: L($0), on: true) }
                }
                .padding(.top, 12)
            }
            MoodRow(date: date).padding(.top, 14)
        }
        .padding(.top, 18).padding(.horizontal, 16).padding(.bottom, 16)
        .frame(maxWidth: .infinity)
        .background(RoundedRectangle(cornerRadius: 28).fill(Palette.card))
        .overlay(RoundedRectangle(cornerRadius: 28).strokeBorder(Palette.line, lineWidth: 2))
        .onAppear {
            guard popping else { return }
            withAnimation(.spring(response: 0.45, dampingFraction: 0.5).delay(0.08)) { popped = true }
        }
    }

    /// 「7日平均から +0.3kg」（前回とくらべる設定なら「まえの日から」）。見ないモードでは言葉だけ
    @ViewBuilder
    private var diffLine: some View {
        let j = store.judge(date)
        let prev = store.sortedDates.last { $0 < date }
        let label = store.settings.judgeMode == .trend ? L("7日平均から")
            : prev.map { $0.days(to: date) == 1 } ?? true ? L("まえの日から") : L("まえの記録から")
        Group {
            if store.hidesNumbers, let diff = j?.diff {
                Text(diff <= -0.1 ? L("いい流れだよ") : diff <= 0.1 ? L("いつもどおり") : L("ちょっとふえ気味"))
                    .font(.ui(14, .black))
                    .foregroundStyle(abs(diff) <= 0.1 ? Palette.ink : deltaColor(diff))
            } else if let diff = j?.diff {
                Text("\(Text(label + " ").font(.ui(12)).foregroundStyle(Palette.inkSoft))\(Text(num: "\(Fmt.signed(diff))kg", size: 16, weight: .bold).foregroundStyle(deltaColor(diff)))")
            } else if store.sortedDates.first == date {
                Text(L("はじめての記録だよ")).font(.ui(12)).foregroundStyle(Palette.inkSoft)
            } else {
                Text(L("この7日はくらべる記録がないよ")).font(.ui(12)).foregroundStyle(Palette.inkSoft)
            }
        }
    }

    private var shareButton: some View {
        Button { store.sharingDate = date } label: {
            Label(L("シェア"), systemImage: "square.and.arrow.up")
                .labelStyle(ShareLabelStyle())
                .font(.ui(11, .black))
                .foregroundStyle(Palette.rose)
                .padding(.vertical, 4).padding(.horizontal, 9)
                .background(Capsule().fill(Palette.blush))
                .fixedSize()
        }
        .buttonStyle(.plain)
    }

    private func lightButton(_ title: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(.ui(13, .black))
                .foregroundStyle(Palette.ink)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 12)
                .background(Capsule().fill(Palette.card))
                .overlay(Capsule().strokeBorder(Palette.line, lineWidth: 1.5))
                .contentShape(Capsule())
        }
        .buttonStyle(PressScaleStyle())
    }

    /// 「🍰 あしたは ごほうびの日にする ›」
    private var treatLink: some View {
        let on = store.isTreat(Date.today.adding(days: 1))
        return Button { store.toggleTomorrowTreat() } label: {
            VStack(spacing: 2) {
                Text(on ? L("🍰 あしたは ごほうびの日（とりけす）") : L("🍰 あしたは ごほうびの日にする ›"))
                    .font(.ui(12, .black))
                    .foregroundStyle(on ? Palette.rose : Palette.inkSoft)
                if on {
                    Text(L("ふえてもだいじょうぶ。もどるまで見守るよ")).font(.ui(11)).foregroundStyle(Palette.inkSoft)
                }
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 6)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

// MARK: - メモ・タグのシート（記録する前）

struct MemoTagSheet: View {
    @EnvironmentObject private var store: WeightStore
    @FocusState private var memoFocused: Bool

    var body: some View {
        VStack(spacing: 0) {
            Spacer(minLength: 0)
            VStack(alignment: .leading, spacing: 0) {
                Capsule().fill(Color(hex: 0xDCCBBE)).frame(width: 40, height: 5).frame(maxWidth: .infinity)
                HStack {
                    Text(L("メモ・タグ")).font(.ui(16, .black)).foregroundStyle(Palette.ink)
                    Spacer()
                    Button(L("かんりょう")) { close() }
                        .font(.ui(14, .black))
                        .foregroundStyle(Palette.rose)
                        .buttonStyle(.plain)
                }
                .padding(.top, 12)
                section(L("きょうのこと"))
                TagPicker(selected: $store.draft.tags)
                section(L("ひとことメモ"))
                MemoField(text: $store.draft.memo, focused: $memoFocused, reservedLines: 1)
                HStack {
                    section(L("体脂肪率もきろく"))
                    Spacer()
                    CSSSwitch(isOn: $store.draft.fatOn, label: L("体脂肪率もきろく")).padding(.top, 8)
                }
                if store.draft.fatOn {
                    HStack(spacing: 10) {
                        RoundStepButton.mini("−") { store.draft.fat = max(3, ((store.draft.fat - 0.1) * 10).rounded() / 10) }
                            .accessibilityLabel(L("0.1% 減らす"))
                        Text("\(Text(Fmt.kg(store.draft.fat)).font(.num(26)))\(Text("%").font(.num(13)))")
                            .foregroundStyle(Palette.ink)
                            .hiddenNumber()
                            .frame(maxWidth: .infinity)
                        RoundStepButton.mini("+") { store.draft.fat = min(70, ((store.draft.fat + 0.1) * 10).rounded() / 10) }
                            .accessibilityLabel(L("0.1% 増やす"))
                    }
                }
            }
            .padding(.top, 10).padding(.horizontal, 18).padding(.bottom, 30)
            .background(UnevenRoundedRectangle(topLeadingRadius: 30, topTrailingRadius: 30).fill(Palette.paper).ignoresSafeArea(edges: .bottom))
        }
        .onAppear {
            // まえに体脂肪率を記録していれば、その値から
            if !store.draft.fatOn, let last = store.sortedDates.reversed().lazy.compactMap({ store.entries[$0]?.fat }).first {
                store.draft.fat = last
            }
        }
    }

    private func section(_ title: String) -> some View {
        Text(title).font(.ui(12, .black)).foregroundStyle(Palette.inkSoft)
            .padding(.top, 16).padding(.bottom, 8)
    }

    private func close() {
        memoFocused = false
        store.draft.memo = MemoField.clip(store.draft.memo)
        store.showMemoSheet = false
    }
}

// MARK: - きょうのきぶん（表情をならべて、いまの顔を大きく。押すとえらびなおせる）

struct MoodRow: View {
    var date: Date = .today
    @EnvironmentObject private var store: WeightStore
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    /// 記録したばかりのとき、顔がぽんっと出おわったか
    @State private var popped = false

    var body: some View {
        let today = date == .today
        let face = store.dayFace(date)
        let mood = (today ? store.todayState.mood : face?.mood ?? .good).stand
        let popping = today && store.recordPop != nil && !reduceMotion && !popped
        VStack(spacing: 2) {
            ScrollViewReader { proxy in
                // 横にスクロールする列なので、日を切りかえるスワイプは始めない
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 6) {
                        ForEach(Mood.shown) { m in
                            let on = m == mood
                            Button {
                                guard !on else { return }
                                store.pickFace(m, on: date)
                                store.homeBounce += 1
                            } label: {
                                Image(m.smallAsset).resizable().scaledToFit()
                                    .frame(width: on ? 56 : 38, height: on ? 56 : 38)
                                    .padding(on ? 5 : 0)
                                    .background(Circle().fill(on ? Palette.cheek : .clear))
                                    .opacity(on ? 1 : 0.45)
                                    .scaleEffect(on && popping ? 0.2 : 1)
                                    .rotationEffect(.degrees(on && popping ? -25 : 0))
                                    .frame(height: 72)
                                    .contentShape(Rectangle())
                            }
                            .buttonStyle(.plain)
                            .id(m)
                            .accessibilityLabel(m.label)
                            .accessibilityAddTraits(on ? .isSelected : [])
                        }
                    }
                    .padding(.horizontal, 12)
                }
                // いまの顔をまん中に
                .onAppear {
                    proxy.scrollTo(mood, anchor: .center)
                    // 記録したばかりなら、数字のあとに顔が跳ねて出る
                    if today && store.recordPop != nil && !reduceMotion {
                        withAnimation(.spring(response: 0.5, dampingFraction: 0.45).delay(0.35)) { popped = true }
                    }
                }
                .onChange(of: mood) { _, m in
                    withAnimation(.cssEase(0.25)) { proxy.scrollTo(m, anchor: .center) }
                }
            }
            .animation(.cssEase(0.2), value: mood)
            .blocksSideSwipe()
            Text(today ? LF("きょうのきぶん：%@", mood.label) : LF("この日のきぶん：%@", mood.label))
                .font(.ui(13, .black)).foregroundStyle(Palette.ink)
            Text(face?.picked == true ? L("じぶんでえらんだよ") : L("体重から自動できめたよ。押すとえらびなおせるよ"))
                .font(.ui(10)).foregroundStyle(Palette.inkSoft)
        }
        .padding(.top, 4).padding(.bottom, 10)
        .frame(maxWidth: .infinity)
        .background(RoundedRectangle(cornerRadius: 18).fill(Palette.blush))
        .clipShape(RoundedRectangle(cornerRadius: 18))
        .sensoryFeedback(.selection, trigger: mood)
    }
}

// MARK: - 記録したときの「ぽんっ」（数字のまわりにハートときらきらがはじける・約1秒）

struct RecordBurst: View {
    private struct Piece {
        let angle: Double, dist: Double, size: Double, spin: Double, kind: Int, delay: Double
    }

    @State private var start = Date()
    @State private var pieces = Self.makePieces()

    var body: some View {
        TimelineView(.animation) { tl in
            Canvas { ctx, size in
                let t = tl.date.timeIntervalSince(start)
                guard t < 1.3 else { return }
                let c = CGPoint(x: size.width / 2, y: size.height / 2)
                for p in pieces {
                    let k = min(1, max(0, (t - p.delay) / 0.9))
                    guard k > 0 else { continue }
                    let ease = 1 - pow(1 - k, 3)
                    let x = c.x + cos(p.angle) * p.dist * ease
                    let y = c.y + sin(p.angle) * p.dist * 0.62 * ease - 10 * k
                    let grow = k < 0.2 ? k / 0.2 : 1 - (k - 0.2) * 0.5
                    var g = ctx
                    g.opacity = k < 0.6 ? 1 : 1 - (k - 0.6) / 0.4
                    g.translateBy(x: x, y: y)
                    g.rotate(by: .radians(p.spin * ease))
                    g.scaleBy(x: grow, y: grow)
                    if let sym = g.resolveSymbol(id: p.kind) {
                        let s = p.size
                        g.draw(sym, in: CGRect(x: -s / 2, y: -s / 2, width: s, height: s))
                    }
                }
            } symbols: {
                Image(systemName: "heart.fill").resizable().scaledToFit().foregroundStyle(Palette.rose).tag(0)
                Image(systemName: "heart.fill").resizable().scaledToFit().foregroundStyle(Palette.cheek).tag(1)
                Image(systemName: "sparkle").resizable().scaledToFit().foregroundStyle(Palette.gold).tag(2)
                Circle().fill(Palette.mint).frame(width: 10, height: 10).tag(3)
                Circle().fill(Palette.sky).frame(width: 10, height: 10).tag(4)
            }
        }
        .frame(width: 300, height: 180)
        .onAppear { start = Date() }
    }

    private static func makePieces() -> [Piece] {
        let n = 18
        return (0..<n).map { i in
            let kind = [0, 2, 1, 3, 0, 2, 4, 1][i % 8]
            return Piece(
                angle: Double(i) / Double(n) * .pi * 2 + Double.random(in: -0.15...0.15),
                dist: Double.random(in: 95...140),
                size: kind >= 3 ? Double.random(in: 6...9) : Double.random(in: 13...20),
                spin: Double.random(in: -1.2...1.2),
                kind: kind,
                delay: Double.random(in: 0...0.12)
            )
        }
    }
}
