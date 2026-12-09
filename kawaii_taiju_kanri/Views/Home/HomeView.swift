//
//  HomeView.swift
//  kawaii_taiju_kanri
//
//  ホーム（記録前：入力カードを上に／記録後：結果を大きく）
//

import SwiftUI

struct HomeView: View {
    @EnvironmentObject private var store: WeightStore
    /// 日を切りかえるスライド（スワイプ中は指についてくる）
    @StateObject private var slide = DaySlide()

    var body: some View {
        ScreenScroll {
            ScreenHeader(caption: nil, title: L("きろく"), badge: store.settings.hideNumbers ? L("見ないモード") : nil) {
                streakPill
            }
            if store.simulateAbsent { absentBar.padding(.bottom, 10) }
            VStack(spacing: 0) {
                dayBar
                dayContent
                    .id(store.homeOffset)
                    .offset(x: slide.x)
                WeekStrip { go(to: $0) }.padding(.top, 18)
            }
            .contentShape(Rectangle())
            .onGeometryChange(for: CGFloat.self) { $0.size.width } action: { slide.width = $0 + 40 }
            // 左右のスワイプで、まえの日・つぎの日（体重の目盛りときぶんの列の上からは始めない）
            .gesture(SideSwipe { dx in
                slide.changed(dx, canGo: canGo)
            } onEnd: { dx, vx in
                slide.ended(dx, vx, canGo: canGo) { dir in store.homeOffset += dir }
            })
        }
        .animation(.cssEase(0.25), value: store.isTodayRecorded)
        // 記録したら「できた」の手ごたえ
        .sensoryFeedback(trigger: store.recordPop) { _, new in new != nil ? .success : nil }
        .sensoryFeedback(.selection, trigger: store.homeOffset)
    }

    /// 見ている日の中身（きょうは入力か結果、まえの日は結果か「記録がないよ」）
    @ViewBuilder
    private var dayContent: some View {
        let date = store.homeDate
        if store.homeOffset == 0 {
            if store.isTodayRecorded {
                RecordedView()
                    .transition(.opacity.combined(with: .scale(scale: 0.94)))
            } else {
                RecordCard()
                    .transition(.opacity)
            }
        } else if store.entries[date] != nil {
            RecordedView(date: date)
        } else {
            EmptyDayCard(date: date)
        }
    }

    /// dir: +1 = まえの日、−1 = つぎの日
    private func canGo(_ dir: Int) -> Bool {
        dir > 0 ? store.homeOffset < store.homeMaxOffset : store.homeOffset > 0
    }

    private func go(to offset: Int) {
        let o = min(store.homeMaxOffset, max(0, offset))
        guard o != store.homeOffset else { return }
        slide.slide(o > store.homeOffset ? 1 : -1) { store.homeOffset = o }
    }

    // MARK: - 日付（大きく。左右の矢印で、まえの日・つぎの日）

    private var dayBar: some View {
        let o = store.homeOffset
        let sub = o == 0 ? L("きょう") : o == 1 ? L("きのう:日付") : LF("%d日前", o)
        return HStack(spacing: 8) {
            dayArrow("chevron.left", label: L("まえの日"), enabled: o < store.homeMaxOffset) { go(to: o + 1) }
            VStack(spacing: 2) {
                Text(Fmt.dayTitle(store.homeDate))
                    .font(.ui(22, .black)).foregroundStyle(Palette.ink)
                    .lineLimit(1).minimumScaleFactor(0.7)
                if o == 0 {
                    Text(sub).font(.ui(11, .black)).foregroundStyle(Palette.inkSoft)
                } else {
                    Button { go(to: 0) } label: {
                        Text("\(Text(sub).foregroundStyle(Palette.inkSoft))\(Text(L(" ・ ")).foregroundStyle(Palette.inkFaint))\(Text(L("きょうにもどる ›")).foregroundStyle(Palette.rose))")
                            .font(.ui(11, .black))
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                }
            }
            .frame(maxWidth: .infinity)
            dayArrow("chevron.right", label: L("つぎの日"), enabled: o > 0) { go(to: o - 1) }
        }
        .padding(.top, 4)
    }

    /// 矢印は SF Symbols（丸フォントの「‹」は字の上下の余白で下にずれるため）
    private func dayArrow(_ symbol: String, label: String, enabled: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: symbol).font(.system(size: 13, weight: .heavy)).foregroundStyle(Palette.ink)
                .frame(width: 34, height: 34)
                .background(Circle().fill(Palette.card))
                .overlay(Circle().strokeBorder(Palette.line, lineWidth: 1.5))
        }
        .buttonStyle(.plain)
        .disabled(!enabled)
        .opacity(enabled ? 1 : 0.3)
        .accessibilityLabel(label)
    }

    @ViewBuilder
    private var streakPill: some View {
        let pill = Pill(prefix: "🔥", value: "\(store.streak)", suffix: LF("%d日:単位", store.streak))
            .coachTarget("home.streak")
            .accessibilityLabel(LF("連続記録日数 %d日", store.streak))
        if Feature.badges {
            // 押すと、ごほうび（メダル）の一覧
            Button { store.showBadges = true } label: { pill }
                .buttonStyle(.plain)
                .accessibilityHint(L("ごほうびのメダルを見る"))
        } else {
            pill
        }
    }

    /// .demoBar
    private var absentBar: some View {
        HStack(spacing: 8) {
            Text(L("デモ：3日ぶりにアプリを開いた状態を再現しています"))
                .font(.ui(12))
                .foregroundStyle(Palette.ink)
                .frame(maxWidth: .infinity, alignment: .leading)
            Button(L("もどす")) { store.simulateAbsent = false }
                .font(.ui(12))
                .foregroundStyle(Palette.onInk)
                .padding(.vertical, 4).padding(.horizontal, 12)
                .background(Capsule().fill(Palette.ink))
                .buttonStyle(.plain)
        }
        .padding(.vertical, 10).padding(.horizontal, 14)
        .background(RoundedRectangle(cornerRadius: 16).fill(Color(hex: 0xFFF3D9)))
        .overlay(RoundedRectangle(cornerRadius: 16).strokeBorder(Palette.gold, style: StrokeStyle(lineWidth: 2, dash: [6, 4])))
    }
}

// MARK: - まえの日で、記録がない日

struct EmptyDayCard: View {
    let date: Date
    @EnvironmentObject private var store: WeightStore

    var body: some View {
        VStack(spacing: 12) {
            Text(L("この日は記録がないよ")).font(.ui(15, .black)).foregroundStyle(Palette.inkSoft)
            // 記録シートで入れられるのは、カレンダーと同じく120日前まで
            if date.days(to: .today) <= 119 {
                Button(L("この日をきろくする")) { store.editing = SheetTarget(date: date) }
                    .buttonStyle(.primary)
            }
        }
        .padding(.vertical, 28).padding(.horizontal, 16)
        .frame(maxWidth: .infinity)
        .background(RoundedRectangle(cornerRadius: 28).fill(Palette.card))
        .overlay(RoundedRectangle(cornerRadius: 28).strokeBorder(Palette.line, style: StrokeStyle(lineWidth: 2, dash: [6, 5])))
        .padding(.top, 16)
    }
}

// MARK: - 記録する前（体重の目盛り・メモ・タグ・きろくする）

struct RecordCard: View {
    @EnvironmentObject private var store: WeightStore
    @State private var weight: Double = 58

    var body: some View {
        VStack(spacing: 0) {
            VStack(alignment: .leading, spacing: 0) {
                HStack {
                    Text(L("きょうの体重")).font(.ui(12, .black)).foregroundStyle(Palette.inkSoft)
                    Spacer()
                    #if HEALTH_SYNC
                    if store.settings.health { healthButton }
                    #endif
                    Text(L("まだ記録してないよ")).font(.ui(12)).foregroundStyle(Palette.inkFaint)
                }
                .padding(.horizontal, 4)
                WeightDial(value: $weight) { diffNote }
                    .blocksSideSwipe()
                    .padding(.top, 14)
            }
            .card(padding: 14)
            .coachTarget("home.record")
            draftRow.padding(.top, 10)
            Button(L("きろくする")) { save() }
                .buttonStyle(.primary)
                .padding(.top, 12)
        }
        .padding(.top, 16)
        .onAppear { weight = store.draft.weight ?? store.lastWeightOrDefault }
        .onChange(of: weight) { _, w in store.draft.weight = w == store.lastWeightOrDefault ? nil : w }
        #if DEBUG
        // プレビュー動画の自動の流れ（Debug/PreviewTour.swift）から、ボタンを押したのと同じように動かす
        .onReceive(NotificationCenter.default.publisher(for: PreviewTour.bump)) { n in
            weight = ((weight + (n.object as? Double ?? 0)) * 10).rounded() / 10
        }
        .onReceive(NotificationCenter.default.publisher(for: PreviewTour.tag)) { n in
            if let t = n.object as? String, !store.draft.tags.contains(t) { store.draft.tags.append(t) }
        }
        .onReceive(NotificationCenter.default.publisher(for: PreviewTour.save)) { _ in save() }
        #endif
    }

    /// 数字の下の説明（まえの記録からの差）
    @ViewBuilder
    private var diffNote: some View {
        if let prev = store.latestWeight {
            let d = ((weight - prev) * 10).rounded() / 10
            Group {
                if d == 0 {
                    Text("\(Text(L("まえの記録と ")))\(Text(L("おなじ")).font(.ui(13, .black)))")
                } else {
                    Text("\(Text(L("まえの記録から ")))\(Text(num: "\(Fmt.signed(d))kg", size: 14, weight: .bold).foregroundStyle(deltaColor(d)))")
                }
            }
            .font(.ui(12))
            .foregroundStyle(Palette.inkSoft)
            .hiddenNumber()
        } else {
            Text(L("はじめての記録だよ")).font(.ui(12)).foregroundStyle(Palette.inkSoft)
        }
    }

    /// 「＋ メモ・タグ」（点線の行。押すとシート）
    private var draftRow: some View {
        let d = store.draft
        var parts = d.tags.map { L($0) }
        if !d.memo.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty { parts.append(L("メモあり")) }
        if d.fatOn { parts.append(L("体脂肪率")) }
        return Button { store.showMemoSheet = true } label: {
            HStack(spacing: 10) {
                Text(L("＋ メモ・タグ")).font(.ui(13, .black)).foregroundStyle(Palette.ink)
                Text(parts.isEmpty ? L("飲み会・運動した など") : parts.joined(separator: L("・")))
                    .font(.ui(12)).foregroundStyle(Palette.inkSoft).lineLimit(1)
                Spacer(minLength: 0)
                Text("›").font(.ui(14, .black)).foregroundStyle(Palette.inkSoft)
            }
            .padding(.vertical, 12).padding(.horizontal, 16)
            .background(RoundedRectangle(cornerRadius: 16).fill(Palette.card))
            .overlay(RoundedRectangle(cornerRadius: 16).strokeBorder(Palette.line, style: StrokeStyle(lineWidth: 1.5, dash: [5, 4])))
            .contentShape(RoundedRectangle(cornerRadius: 16))
        }
        .buttonStyle(.plain)
        .coachTarget("home.memo")
    }

    private func save() {
        let d = store.draft
        store.saveToday(weight: weight, tags: d.tags, memo: d.memo, fat: d.fatOn ? d.fat : nil)
        store.draft = RecordDraft()
    }
}

#if HEALTH_SYNC
private extension RecordCard {
    /// .hkBtn
    var healthButton: some View {
        Button {
            Task {
                if let v = await store.readHealthWeight() { weight = min(200, max(20, v)) }
            }
        } label: {
            HStack(spacing: 3) {
                Image(systemName: "heart.fill").font(.system(size: 10))
                Text(L("ヘルスケア")).font(.ui(11, .black)).lineLimit(1)
            }
            .foregroundStyle(Color(hex: 0xD9534F))
            .padding(.vertical, 3).padding(.horizontal, 9)
            .background(Capsule().fill(Color(hex: 0xFDECEC)))
            .fixedSize()
        }
        .buttonStyle(.plain)
        .accessibilityLabel(L("ヘルスケアから体重を読みこむ"))
    }
}
#endif

/// アイコンと文字をつめて並べる（.shareBtn）
struct ShareLabelStyle: LabelStyle {
    func makeBody(configuration: Configuration) -> some View {
        HStack(spacing: 4) {
            configuration.icon
            configuration.title
        }
    }
}

/// 2行になるときは行の長さをそろえる（text-wrap: balance）見出し
struct BalancedLines: View {
    let text: String
    let font: Font
    let size: CGFloat
    var lineHeight: CGFloat = 1.5

    var body: some View {
        ViewThatFits(in: .horizontal) {
            line(text).fixedSize()
            line(BalancedText.balanced(text))
        }
    }

    private func line(_ s: String) -> some View {
        Text(s).font(font).foregroundStyle(Palette.ink).lineHeight(lineHeight, size: size)
    }
}

/// ゴールの旗（.flagG の SVG）
struct GoalFlag: View {
    var body: some View {
        Canvas { ctx, size in
            ctx.scaleBy(x: size.width / 26, y: size.height / 42)
            ctx.fill(Path(roundedRect: CGRect(x: 3, y: 2, width: 2.5, height: 40), cornerRadius: 1.2), with: .color(Palette.ink))
            ctx.fill(Path { p in
                p.move(to: CGPoint(x: 5.5, y: 3)); p.addLine(to: CGPoint(x: 22.5, y: 3)); p.addLine(to: CGPoint(x: 18.5, y: 9))
                p.addLine(to: CGPoint(x: 22.5, y: 15)); p.addLine(to: CGPoint(x: 5.5, y: 15)); p.closeSubpath()
            }, with: .color(Palette.rose))
            ctx.fill(Path(ellipseIn: CGRect(x: 1.7, y: 0, width: 5, height: 5)), with: .color(Palette.gold))
        }
    }
}

/// 横線（点線の区切りに使う）
struct Line: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        p.move(to: CGPoint(x: rect.minX, y: rect.midY))
        p.addLine(to: CGPoint(x: rect.maxX, y: rect.midY))
        return p
    }
}
