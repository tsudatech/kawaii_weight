//
//  DayDetailView.swift
//  kawaii_taiju_kanri
//
//  日の詳細（日記ページ）。カレンダー／りれきから右からすべりこむ
//

import SwiftUI

struct DayDetailView: View {
    let date: Date

    @EnvironmentObject private var store: WeightStore
    @ObservedObject private var ads = AdService.shared
        @State private var position = ScrollPosition(edge: .top)
    /// 左端から右へスワイプしているときのずれ
    @State private var swipe: CGFloat = 0
    /// 日を切りかえるスライド（スワイプ中は指についてくる）
    @StateObject private var slide = DaySlide()

    /// 記録のある、まえの日・つぎの日
    private var prevDate: Date? { store.sortedDates.last { $0 < date } }
    private var nextDate: Date? { store.sortedDates.first { $0 > date } }

    var body: some View {
        ScrollView {
            LazyVStack(alignment: .leading, spacing: 0, pinnedViews: .sectionHeaders) {
                Section {
                    // 日を切りかえるときは、指について横にすべる
                    if let entry = store.entries[date], let face = store.dayFace(date) {
                        VStack(alignment: .leading, spacing: 0) {
                            head(face: face)
                            weightCard(entry: entry).padding(.top, 12)
                            metrics(entry: entry).padding(.top, 10)
                            memoCard(entry: entry).padding(.top, 10)
                            weekCard.padding(.top, 10)
                            shareButton.padding(.top, 14)
                        }
                        .id(date)
                        .offset(x: slide.x)
                    }
                } header: {
                    nav
                }
            }
            .padding(.horizontal, 18)
            .padding(.top, 14)
            .padding(.bottom, ads.scrollBottomInset)
        }
        .scrollPosition($position)
        .scrollIndicators(.hidden)
        // 左右のスワイプで、記録のある まえの日・つぎの日へ
        .onGeometryChange(for: CGFloat.self) { $0.size.width } action: { slide.width = $0 }
        .gesture(SideSwipe { dx in
            slide.changed(dx, canGo: canGo)
        } onEnd: { dx, vx in
            slide.ended(dx, vx, canGo: canGo) { dir in move(to: dir > 0 ? prevDate : nextDate) }
        })
        .sensoryFeedback(.selection, trigger: date)
        .background(Palette.paper)
        // ステータスバーの下に記事が透けないようにする
        .overlay(alignment: .top) {
            Color.clear.frame(height: 0).background(Palette.paper.ignoresSafeArea(edges: .top))
        }
        // 左端から右へスワイプでもどる
        .overlay(alignment: .leading) { edgeSwipeArea }
        .offset(x: swipe)
        .shadow(color: Palette.ink.opacity(swipe > 0 ? 0.12 : 0), radius: 10, x: -4)
    }

    /// 左端の細い帯。ここから右へ引っぱると、指について動き、離したときに半分ほど進んでいればもどる
    private var edgeSwipeArea: some View {
        GeometryReader { geo in
            Color.clear
                .frame(width: 20)
                .contentShape(Rectangle())
                .gesture(
                    DragGesture(minimumDistance: 10, coordinateSpace: .global)
                        .onChanged { v in swipe = max(0, v.translation.width) }
                        .onEnded { v in
                            let width = geo.size.width
                            if v.translation.width > width * 0.35 || v.predictedEndTranslation.width > width * 0.6 {
                                store.detailDate = nil
                            } else {
                                withAnimation(.slide) { swipe = 0 }
                            }
                        }
                )
        }
        .frame(width: 20)
        .ignoresSafeArea()
    }

    /// dir: +1 = まえの日、−1 = つぎの日
    private func canGo(_ dir: Int) -> Bool { (dir > 0 ? prevDate : nextDate) != nil }

    /// 矢印から：スワイプと同じ動きで切りかえる
    private func go(_ to: Date?) {
        guard let to, to != date else { return }
        slide.slide(to < date ? 1 : -1) { move(to: to) }
    }

    /// 切りかえる（動きはつけない。スライドの途中で入れかえる）
    private func move(to: Date?) {
        guard let to else { return }
        store.detailDate = to
        position.scrollTo(edge: .top)
    }

    /// .dNav（‹ もどる ・ ‹ 日付 › ・ 編集）
    private var nav: some View {
        HStack(spacing: 8) {
            Button("‹ \(store.detailFrom)") { store.detailDate = nil }
                .frame(maxWidth: .infinity, alignment: .leading)
            HStack(spacing: 4) {
                dayArrow("chevron.left", label: L("まえの日"), to: prevDate)
                Text(Fmt.dayTitle(date)).font(.ui(16, .black)).foregroundStyle(Palette.ink)
                    .lineLimit(1).minimumScaleFactor(0.8)
                dayArrow("chevron.right", label: L("つぎの日"), to: nextDate)
            }
            .fixedSize()
            Button(L("編集")) { store.editing = SheetTarget(date: date) }
                .frame(maxWidth: .infinity, alignment: .trailing)
        }
        .font(.ui(15, .black))
        .foregroundStyle(Palette.rose)
        .buttonStyle(.plain)
        .padding(.vertical, 4)
        .padding(.top, 6).padding(.bottom, 10)
        .background(Palette.paper)
    }

    /// 記録のある まえの日・つぎの日へ（ない向きはうすく）
    private func dayArrow(_ symbol: String, label: String, to: Date?) -> some View {
        Button { go(to) } label: {
            Image(systemName: symbol).font(.system(size: 12, weight: .heavy)).foregroundStyle(Palette.ink)
                .frame(width: 28, height: 28)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .disabled(to == nil)
        .opacity(to == nil ? 0.25 : 1)
        .accessibilityLabel(label)
    }

    /// 小さな顔・日付・きぶん
    private func head(face: DayFace) -> some View {
        HStack(spacing: 10) {
            Image(face.mood.smallAsset).resizable().scaledToFit()
                .frame(width: 50, height: 50)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 0) {
                Text(Fmt.dayTitle(date)).font(.ui(18, .black)).foregroundStyle(Palette.ink)
                Text(LF("きぶん：%@", face.mood.label)).font(.ui(12)).foregroundStyle(Palette.inkSoft)
            }
            Spacer(minLength: 0)
        }
        .padding(.horizontal, 2)
    }

    private func weightCard(entry: WeightEntry) -> some View {
        VStack(spacing: 4) {
            HStack(alignment: .firstTextBaseline, spacing: 4) {
                Text(Fmt.kg(entry.weight)).font(.num(50, .heavy)).numLineHeight(1, size: 50)
                Text("kg").font(.ui(15)).foregroundStyle(Palette.inkSoft)
            }
            .foregroundStyle(Palette.ink)
            .hiddenNumber()
            if let fat = entry.fat, !store.hidesNumbers {
                Text(LF("体脂肪 %@%%", Fmt.kg(fat))).font(.ui(12)).foregroundStyle(Palette.inkSoft)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 18)
        .background(RoundedRectangle(cornerRadius: 22).fill(Palette.card))
        .overlay(RoundedRectangle(cornerRadius: 22).strokeBorder(Palette.line, lineWidth: 1.5))
    }

    private var shareButton: some View {
        Button { store.sharingDate = date } label: {
            Label(L("この日をカードにしてシェア"), systemImage: "square.and.arrow.up")
                .labelStyle(ShareLabelStyle())
                .font(.ui(13, .black))
                .foregroundStyle(Palette.ink)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 12)
                .background(Capsule().fill(Palette.card))
                .overlay(Capsule().strokeBorder(Palette.line, lineWidth: 1.5))
                .contentShape(Capsule())
        }
        .buttonStyle(PressScaleStyle())
    }

    /// .dMetrics
    private func metrics(entry: WeightEntry) -> some View {
        let ds = store.sortedDates
        let i = ds.firstIndex(of: date) ?? 0
        let prev = i > 0 ? ds[i - 1] : nil
        let prevLabel = prev.map { $0.days(to: date) == 1 ? L("まえの日から") : L("まえの記録から") } ?? L("まえの記録から")
        let prevDiff = prev.flatMap { store.entries[$0] }.map { ((entry.weight - $0.weight) * 10).rounded() / 10 }
        let avgDiff = store.average7(before: date).map { ((entry.weight - $0) * 10).rounded() / 10 }
        let left = entry.weight - store.settings.goal
        return HStack(spacing: 8) {
            metric(prevLabel) { diffValue(prevDiff).hiddenNumber() }
            metric(L("7日平均から")) { diffValue(avgDiff).hiddenNumber() }
            metric(L("もくひょうまで")) {
                if left <= 0 {
                    Text(L("達成！")).font(.ui(15)).foregroundStyle(Palette.mintInk)
                } else {
                    Text("\(Text(Fmt.kg(left)).font(.num(19, .bold)))\(Text("kg").font(.num(11, .bold)))").foregroundStyle(Palette.ink).hiddenNumber()
                }
            }
        }
    }

    private func diffValue(_ v: Double?) -> Text {
        guard let v else { return Text("—").font(.num(19, .bold)).foregroundStyle(Palette.ink) }
        return Text("\(Text(Fmt.signed(v)).font(.num(19, .bold)))\(Text("kg").font(.num(11, .bold)))").foregroundStyle(deltaColor(v))
    }

    private func metric<V: View>(_ label: String, @ViewBuilder value: () -> V) -> some View {
        VStack(spacing: 0) {
            Text(label).font(.ui(10.5)).foregroundStyle(Palette.inkSoft)
            value().numLineHeight(1.3, size: 19)
        }
        .padding(.vertical, 10).padding(.horizontal, 6)
        .frame(maxWidth: .infinity)
        .background(RoundedRectangle(cornerRadius: 18).fill(Palette.card))
        .overlay(RoundedRectangle(cornerRadius: 18).strokeBorder(Palette.line, lineWidth: 2))
    }

    private var weekCard: some View {
        VStack(alignment: .leading, spacing: 0) {
            CardTitle(L("前後1週間"), note: L("この日を●で表示"))
            WeekChart(center: date)
        }
        .card(padding: 14, radius: 22)
    }

    /// .dMemo
    private func memoCard(entry: WeightEntry) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            CardTitle(L("この日のこと"))
            if !entry.tags.isEmpty {
                FlowLayout(spacing: 6) {
                    ForEach(entry.tags, id: \.self) { TagChip(title: L($0), on: true) }
                }
                .padding(.bottom, 6)
            }
            if let memo = entry.memo {
                Text(memo).font(.ui(14)).foregroundStyle(Palette.ink).lineHeight(1.6, size: 14)
            } else if entry.tags.isEmpty {
                Text(L("メモはありません"))
                    .font(.ui(13)).foregroundStyle(Palette.inkSoft).lineHeight(1.6, size: 13)
            }
            if let note = dayNote {
                Text(note).font(.ui(12)).foregroundStyle(Palette.inkSoft).lineHeight(1.6, size: 12).padding(.top, 8)
            }
        }
        .card(padding: 14, radius: 22)
    }

    /// .dGuess（ごほうびの日・よそうの結果）
    private var dayNote: String? {
        var parts: [String] = []
        if store.isTreat(date.adding(days: -1)) {
            parts.append(L("🍰 まえの日は ごほうびの日"))
        } else if store.isTreat(date) {
            parts.append(L("🍰 この日は ごほうびの日"))
        }
        if store.settings.guessOn, let g = store.guessResult(date) {
            let result = g.hit ? LF("あたり！+%dpt", g.points) : L("はずれ")
            parts.append(LF("よそう「%1$@」→ %2$@（キャラは「%3$@」）", g.guess.label, result, g.bot.label))
        }
        return parts.isEmpty ? nil : parts.joined(separator: "　")
    }
}
