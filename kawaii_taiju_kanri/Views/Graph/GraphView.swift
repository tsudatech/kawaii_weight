//
//  GraphView.swift
//  kawaii_taiju_kanri
//
//  ふりかえり（モック taikan-mock-a.html）。「グラフ」と「カレンダー」を切りかえて見る
//    グラフ：7日平均・もくひょう・あと／体重の推移（なぞると、その日の記録）／もどるまで見守り／期間の変化／もくひょうまで／BMI
//    カレンダー：月ごとの記録（体重と、7日平均とくらべた点）／えらんだ日の1行／この月の平均など
//

import SwiftUI

struct GraphView: View {
    @EnvironmentObject private var store: WeightStore

    var body: some View {
        ScreenScroll {
            ScreenHeader(caption: L("からだのうつりかわり"), title: L("ふりかえり"))
            LookSegment(calendar: $store.lookCalendar)
                .coachTarget("graph.seg")
                .padding(.bottom, 12)
            if store.lookCalendar {
                LookCalendar()
            } else {
                graphPage
            }
        }
    }

    private var graphPage: some View {
        VStack(spacing: 10) {
            topStats
            chartCard.coachTarget("graph.chart")
            if store.watches.active != nil || store.clearedWatchToday != nil { WatchStrip() }
            periodStats
            // ネイティブ広告。カードの並びの中ほどに1枚だけ（読み込めなければ何も出ない）
            NativeAdCard()
            GoalBar()
            BMICard()
        }
    }

    /// 7日平均・もくひょう・あと
    private var topStats: some View {
        let avg = store.recentAverage
        return HStack(spacing: 7) {
            MiniStat(label: L("7日平均"), value: avg.map { Fmt.kg($0) })
            MiniStat(label: L("もくひょう"), value: Fmt.kg(store.settings.goal))
            if let avg, avg <= store.settings.goal {
                MiniStat(label: L("あと"), text: L("達成！"), color: Palette.mintInk)
            } else {
                MiniStat(label: L("あと"), value: avg.map { Fmt.kg($0 - store.settings.goal) })
            }
        }
        .fixedSize(horizontal: false, vertical: true)
    }

    private var chartCard: some View {
        VStack(alignment: .leading, spacing: 0) {
            CardTitle(title: L("体重")) {
                PillSegment(options: [(7, L("1週")), (30, L("1か月")), (90, L("3か月"))], selection: $store.graphRange)
            }
            WeightChart(range: store.graphRange, height: 200, showAverage: true) { store.openDay($0, from: L("ふりかえり")) }
            HStack(spacing: 14) {
                legend(label: L("体重")) { Capsule().fill(Palette.rose).frame(width: 16, height: 3) }
                legend(label: L("7日平均")) { Rectangle().fill(Palette.ink.opacity(0.45)).frame(width: 16, height: 2) }
                legend(label: L("もくひょう")) {
                    Line().stroke(Palette.mint, style: StrokeStyle(lineWidth: 2, dash: [4, 2])).frame(width: 16, height: 2)
                }
            }
            .padding(.top, 6)
            Text(L("グラフをなぞると、その日の記録が出るよ"))
                .font(.ui(12)).foregroundStyle(Palette.inkFaint)
                .frame(maxWidth: .infinity)
                .padding(.top, 4)
        }
        .card(padding: 14, radius: 22)
    }

    private func legend<M: View>(label: String, @ViewBuilder mark: () -> M) -> some View {
        HStack(spacing: 4) {
            mark()
            Text(label).font(.ui(12)).foregroundStyle(Palette.inkSoft)
        }
    }

    /// この期間の変化（7日平均のはじめとおわり）・いちばん軽い・いちばん重い
    @ViewBuilder
    private var periodStats: some View {
        let pts = store.points(lastDays: store.graphRange)
        let ws = pts.map(\.weight)
        if let lo = ws.min(), let hi = ws.max(), let first = pts.first, let last = pts.last {
            let a0 = store.average7(before: first.date.adding(days: 1)) ?? first.weight
            let a1 = store.average7(before: last.date.adding(days: 1)) ?? last.weight
            let ch = ((a1 - a0) * 10).rounded() / 10
            let label = store.graphRange == 7 ? L("この1週間の変化") : store.graphRange == 30 ? L("この1か月の変化") : L("この3か月の変化")
            HStack(spacing: 7) {
                MiniStat(label: label, value: Fmt.signed(ch), color: deltaColor(ch))
                MiniStat(label: L("いちばん軽い"), value: Fmt.kg(lo))
                MiniStat(label: L("いちばん重い"), value: Fmt.kg(hi))
            }
            .fixedSize(horizontal: false, vertical: true)
        }
    }
}

// MARK: - グラフ／カレンダーの切りかえ（.seg）

struct LookSegment: View {
    @Binding var calendar: Bool

    var body: some View {
        HStack(spacing: 0) {
            item(L("グラフ"), on: !calendar) { calendar = false }
            item(L("カレンダー"), on: calendar) { calendar = true }
        }
        .padding(3)
        .background(RoundedRectangle(cornerRadius: 14).fill(Palette.seg))
    }

    private func item(_ title: String, on: Bool, action: @escaping () -> Void) -> some View {
        Button {
            withAnimation(.cssEase(0.2)) { action() }
        } label: {
            Text(title)
                .font(.ui(14, .black))
                .foregroundStyle(on ? Palette.ink : Palette.inkSoft)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 8)
                .background(RoundedRectangle(cornerRadius: 11).fill(on ? Palette.card : .clear).shadow(color: Palette.ink.opacity(on ? 0.08 : 0), radius: 2, y: 1))
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(on ? .isSelected : [])
    }
}

// MARK: - 小さな数字のタイル（.mini）

struct MiniStat: View {
    let label: String
    var value: String?
    var text: String?
    var color: Color = Palette.ink
    /// value のうしろの小さな単位
    var unit = "kg"
    /// 見ないモードでぼかすか（体重でない数字は false）
    var hides = true

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(label).font(.ui(11)).foregroundStyle(Palette.inkSoft).lineLimit(1).minimumScaleFactor(0.8)
            Group {
                if let text {
                    Text(text).font(.ui(17, .black)).foregroundStyle(color)
                } else if let value {
                    let line = Text("\(Text(value).font(.num(21, .heavy)).foregroundStyle(color))\(Text(unit).font(.ui(11.5)).foregroundStyle(Palette.inkSoft))")
                    if hides { line.hiddenNumber() } else { line }
                } else {
                    Text("—").font(.num(21, .heavy)).foregroundStyle(Palette.ink)
                }
            }
            .lineLimit(1)
            .minimumScaleFactor(0.7)
            .numLineHeight(1.3, size: 21)
        }
        .padding(.vertical, 8).padding(.horizontal, 11)
        // ならべた行の中で高さをそろえる（行のほうに .fixedSize(horizontal: false, vertical: true)）
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(RoundedRectangle(cornerRadius: 15).fill(Palette.card))
        .overlay(RoundedRectangle(cornerRadius: 15).strokeBorder(Palette.line, lineWidth: 1.5))
    }
}

// MARK: - もどるまで見守り（水色の帯。押すと、増えた日の詳細）

struct WatchStrip: View {
    @EnvironmentObject private var store: WeightStore

    var body: some View {
        let w = store.watches
        if let cleared = store.clearedWatchToday {
            strip(
                note: "\(Fmt.slash(cleared.start))〜\(Fmt.slash(cleared.end ?? .today))",
                title: LF("%@のもやもや、はれた！", L(cleared.label)),
                sub: LF("%@でもとの体重にもどったよ", LF("%d日", cleared.days)),
                progress: 1, clear: true, open: cleared.start
            )
        } else if let a = w.active {
            let span = a.peak - a.base
            let progress = span > 0 ? max(0.06, min(1, (a.peak - a.current) / span)) : 0.06
            let left = max(0.1, ((a.current - a.base - 0.1) * 10).rounded() / 10)
            strip(
                note: LF("%1$@から %2$d日目", Fmt.slash(a.start), a.start.days(to: .today) + 1),
                title: LF("%@のもやもや", L(a.label)),
                sub: store.hidesNumbers
                    ? L("もとの体重にもどったら はれるよ")
                    : LF("もとの %1$@kg まで あと %2$@kg", Fmt.kg(a.base), Fmt.kg(left)),
                progress: progress, clear: false, open: a.start
            )
        }
    }

    private func strip(note: String, title: String, sub: String, progress: Double, clear: Bool, open: Date) -> some View {
        Button { store.openDay(open, from: L("ふりかえり")) } label: {
            VStack(alignment: .leading, spacing: 0) {
                HStack {
                    Text(clear ? L("☀ もどるまで見守り") : L("☁ もどるまで見守り")).font(.ui(13, .black)).foregroundStyle(Palette.inkSoft)
                    Spacer()
                    Text(note).font(.ui(12)).foregroundStyle(Palette.inkSoft)
                }
                HStack(alignment: .firstTextBaseline, spacing: 8) {
                    Text(title).font(.ui(14, .black)).foregroundStyle(Palette.ink)
                    Text(sub).font(.ui(12)).foregroundStyle(Palette.inkSoft).lineLimit(1).minimumScaleFactor(0.8)
                }
                .padding(.top, 3)
                GeometryReader { geo in
                    ZStack(alignment: .leading) {
                        Capsule().fill(.white)
                        Capsule()
                            .fill(LinearGradient(colors: clear ? [Palette.gold, Color(hex: 0xE9A94F)] : [Color(hex: 0x7FBFA8), Color(hex: 0xA8D5C4)], startPoint: .leading, endPoint: .trailing))
                            .frame(width: geo.size.width * progress)
                    }
                }
                .frame(height: 7)
                .padding(.top, 8)
            }
            .padding(.vertical, 14).padding(.horizontal, 15)
            .background(RoundedRectangle(cornerRadius: 22).fill(clear ? Color(hex: 0xFFF6DC) : Color(hex: 0xE6F1F4)))
            .contentShape(RoundedRectangle(cornerRadius: 22))
        }
        .buttonStyle(.plain)
    }
}

// MARK: - もくひょうまで（棒）

struct GoalBar: View {
    @EnvironmentObject private var store: WeightStore

    var body: some View {
        let info = store.goalInfo()
        let pct = max(0, min(100, info?.pct ?? 0))
        VStack(alignment: .leading, spacing: 0) {
            HStack {
                Text(L("もくひょうまで")).font(.ui(13, .black)).foregroundStyle(Palette.inkSoft)
                Spacer()
                Text("\(Int(floor(pct)))%").font(.num(17, .heavy)).foregroundStyle(Palette.rose)
            }
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule().fill(Palette.seg)
                    Capsule()
                        .fill(LinearGradient(colors: [Palette.cheek, Palette.rose], startPoint: .leading, endPoint: .trailing))
                        .frame(width: geo.size.width * pct / 100)
                }
            }
            .frame(height: 10)
            .padding(.top, 10)
            HStack {
                Text("\(L("スタート")) \(info.map { Fmt.kg($0.start) } ?? "—")kg").hiddenNumber()
                Spacer()
                Text("\(L("ゴール")) \(Fmt.kg(store.settings.goal))kg").hiddenNumber()
            }
            .font(.ui(11.5))
            .foregroundStyle(Palette.inkSoft)
            .padding(.top, 5)
        }
        .card(padding: 14, radius: 22)
    }
}

// MARK: - BMI

struct BMICard: View {
    @EnvironmentObject private var store: WeightStore

    var body: some View {
        let latest = store.latestWeight
        let h = Double(store.settings.height) / 100
        let bmi = latest.map { $0 / (h * h) }
        VStack(alignment: .leading, spacing: 0) {
            HStack {
                Text("BMI").font(.ui(13, .black)).foregroundStyle(Palette.inkSoft)
                Spacer()
                Text(LF("身長 %dcm で計算", store.settings.height)).font(.ui(12)).foregroundStyle(Palette.inkFaint)
            }
            HStack(alignment: .firstTextBaseline, spacing: 8) {
                Text(bmi.map { String(format: "%.1f", $0) } ?? "—")
                    .font(.num(29, .heavy)).foregroundStyle(Palette.ink)
                    .hiddenNumber()
                Text(bmi.map(category) ?? L("体重をきろくすると計算するよ")).font(.ui(12)).foregroundStyle(Palette.mintInk)
            }
            .padding(.top, 2)
            gauge(bmi: bmi).padding(.top, 8)
            if let fat = latestFat {
                HStack {
                    Text(L("体脂肪率（さいしん）")).font(.ui(13)).foregroundStyle(Palette.inkSoft)
                    Spacer()
                    Text("\(Text(Fmt.kg(fat)).font(.num(17, .bold)))%").font(.ui(13)).foregroundStyle(Palette.ink).hiddenNumber()
                }
                .padding(.top, 10)
            }
        }
        .card(padding: 14, radius: 22)
    }

    private var latestFat: Double? {
        store.sortedDates.reversed().lazy.compactMap { store.entries[$0]?.fat }.first
    }

    private func category(_ bmi: Double) -> String {
        if bmi < 18.5 { return L("やせぎみ") }
        if bmi < 25 { return L("ふつう") }
        if bmi < 30 { return L("ちょっと多め") }
        return L("多め")
    }

    /// 15〜35 の帯（18.5 / 25 / 30 で色を分ける）と目印
    private func gauge(bmi: Double?) -> some View {
        let pos = { (b: Double) in min(1, max(0, (b - 15) / 20)) }
        let stops: [(Double, Color)] = [(18.5, Color(hex: 0xA8D5E2)), (25, Color(hex: 0x9CD3BF)), (30, Color(hex: 0xF2D48A)), (35, Color(hex: 0xEE9E95))]
        return VStack(spacing: 3) {
            GeometryReader { geo in
                let w = geo.size.width
                HStack(spacing: 0) {
                    ForEach(stops.indices, id: \.self) { i in
                        let from = i == 0 ? 15 : stops[i - 1].0
                        Rectangle().fill(stops[i].1).frame(width: w * (pos(stops[i].0) - pos(from)))
                    }
                }
                .frame(height: 8)
                .clipShape(Capsule())
                .overlay(alignment: .topLeading) {
                    if let bmi {
                        RoundedRectangle(cornerRadius: 2).fill(Palette.ink)
                            .frame(width: 4, height: 16)
                            .offset(x: w * pos(bmi) - 2, y: -4)
                    }
                }
            }
            .frame(height: 8)
            GeometryReader { geo in
                ForEach([18.5, 25, 30], id: \.self) { b in
                    Text(b == 18.5 ? "18.5" : "\(Int(b))").font(.num(11, .semibold)).foregroundStyle(Palette.inkSoft)
                        .fixedSize()
                        .position(x: geo.size.width * pos(b), y: 7)
                }
            }
            .frame(height: 14)
        }
    }
}

// MARK: - カレンダー

struct LookCalendar: View {
    @EnvironmentObject private var store: WeightStore
    /// えらんだ日（もう一度押すと日の詳細）
    @State private var selected: Date?
    /// 左右のスワイプ・矢印で、月のマスをすべらせる（ホームの日の切りかえと同じ動き）
    @StateObject private var slide = DaySlide()

    private var month: Date { store.calendarMonth }
    private var minOffset: Int { store.calendarMinOffset }

    var body: some View {
        VStack(spacing: 10) {
            nav
            // 右へスワイプで前の月、左へスワイプで次の月
            grid
                .id(store.calendarOffset)
                .offset(x: slide.x)
                .onGeometryChange(for: CGFloat.self) { $0.size.width } action: { slide.width = $0 + 40 }
                .contentShape(Rectangle())
                .gesture(SideSwipe { dx in
                    slide.changed(dx, canGo: canGo)
                } onEnd: { dx, vx in
                    slide.ended(dx, vx, canGo: canGo) { dir in store.calendarOffset -= dir }
                })
            preview
            monthStats
            // ネイティブ広告（グラフと同じ1枚を使いまわす。読み込めなければ何も出ない）
            NativeAdCard()
        }
        .onChange(of: store.calendarOffset) { _, _ in selected = nil }
        .sensoryFeedback(.selection, trigger: store.calendarOffset)
    }

    /// dir: +1 = 前の月、−1 = 次の月
    private func canGo(_ dir: Int) -> Bool {
        dir > 0 ? store.calendarOffset > minOffset : store.calendarOffset < 0
    }

    private func go(_ dir: Int) {
        guard canGo(dir) else { return }
        slide.slide(dir) { store.calendarOffset -= dir }
    }

    private var nav: some View {
        HStack {
            monthButton("chevron.left", enabled: canGo(1)) { go(1) }
                .accessibilityLabel(L("前の月"))
            Spacer()
            // 押すと、月をえらぶダイアログ
            Button { store.showMonthPicker = true } label: {
                HStack(spacing: 5) {
                    Text(Fmt.monthTitle(month)).font(.ui(17, .black)).foregroundStyle(Palette.ink)
                    Image(systemName: "chevron.down").font(.system(size: 10, weight: .heavy)).foregroundStyle(Palette.inkSoft)
                }
                .padding(.vertical, 5).padding(.horizontal, 10)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(LF("%@（月をえらぶ）", Fmt.monthTitle(month)))
            Spacer()
            monthButton("chevron.right", enabled: canGo(-1)) { go(-1) }
                .accessibilityLabel(L("次の月"))
        }
        .padding(.horizontal, 4)
    }

    /// 矢印は SF Symbols（丸フォントの「‹」は字の上下の余白で下にずれるため）
    private func monthButton(_ symbol: String, enabled: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: symbol).font(.system(size: 13, weight: .heavy)).foregroundStyle(Palette.ink)
                .frame(width: 32, height: 32)
                .background(Circle().fill(Palette.card))
                .overlay(Circle().strokeBorder(Palette.line, lineWidth: 1.5))
        }
        .buttonStyle(.plain)
        .disabled(!enabled)
        .opacity(enabled ? 1 : 0.3)
    }

    private var grid: some View {
        let c = Calendar.app
        let leading = c.component(.weekday, from: month) - 1
        let days = c.range(of: .day, in: .month, for: month)?.count ?? 30
        let weekdays = Fmt.weekdayInitials
        let weeks = (leading + days + 6) / 7
        return VStack(spacing: 3) {
            HStack(spacing: 3) {
                ForEach(weekdays.indices, id: \.self) { i in
                    Text(weekdays[i])
                        .font(.ui(11))
                        .foregroundStyle(i == 0 ? Color(hex: 0xE3A59D) : i == 6 ? Color(hex: 0x8BB8C9) : Palette.inkFaint)
                        .frame(maxWidth: .infinity)
                }
            }
            .padding(.bottom, 2)
            // LazyVGrid は使わない（まだ描いていない行の高さを見積もりで数え、カードの高さがずれることがあるため）
            ForEach(0..<weeks, id: \.self) { week in
                HStack(spacing: 3) {
                    ForEach(0..<7, id: \.self) { weekday in
                        let day = week * 7 + weekday - leading + 1
                        if (1...days).contains(day) {
                            cell(month.adding(days: day - 1), day: day)
                        } else {
                            Color.clear.frame(maxWidth: .infinity, minHeight: 46)
                        }
                    }
                }
            }
            HStack(spacing: 10) {
                legendDot(Palette.mintInk, L("へった"))
                legendDot(DayDot.same, L("おなじ"))
                legendDot(Palette.up, L("ふえた"))
                if Feature.treat {
                    Text(L("🍰 ごほうび")).font(.ui(11)).foregroundStyle(Palette.inkSoft)
                }
                Spacer(minLength: 0)
                moodToggle
            }
            .padding(.horizontal, 6)
            .padding(.top, 8)
        }
        .padding(.vertical, 10).padding(.horizontal, 8)
        .background(RoundedRectangle(cornerRadius: 22).fill(Palette.card))
        .overlay(RoundedRectangle(cornerRadius: 22).strokeBorder(Palette.line, lineWidth: 1.5))
    }

    /// 「きぶん」：マスに、その日の顔を出す（はじめは出さない・せっていに残す）
    private var moodToggle: some View {
        let on = store.settings.calendarMood
        return Button {
            withAnimation(.cssEase(0.2)) { store.settings.calendarMood.toggle() }
        } label: {
            HStack(spacing: 3) {
                Image(Mood.good.smallAsset).resizable().scaledToFit().frame(width: 16, height: 16)
                Text(L("きぶん")).font(.ui(11, .black))
            }
            .foregroundStyle(on ? Palette.ink : Palette.inkSoft)
            .padding(.vertical, 4).padding(.leading, 5).padding(.trailing, 9)
            .background(Capsule().fill(on ? Palette.cheek : Palette.seg))
            .overlay(Capsule().strokeBorder(on ? Palette.rose.opacity(0.5) : .clear, lineWidth: 1))
            .contentShape(Capsule())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(L("カレンダーにきぶんを出す"))
        .accessibilityAddTraits(on ? .isSelected : [])
    }

    private func legendDot(_ color: Color, _ label: String) -> some View {
        HStack(spacing: 3) {
            Circle().fill(color).frame(width: 7, height: 7)
            Text(label).font(.ui(11)).foregroundStyle(Palette.inkSoft)
        }
    }

    /// 7日平均とくらべた点の色
    @ViewBuilder
    private func cell(_ date: Date, day: Int) -> some View {
        let entry = store.entries[date]
        let future = date > .today
        let tappable = !future && (entry != nil || date.days(to: .today) <= 119)
        let on = selected == date
        let content = VStack(spacing: 1) {
            // きょうは日付を丸でかこむ（マスの枠はつけない）
            Text("\(day)").font(.num(11, date == .today ? .heavy : .semibold))
                .foregroundStyle(date == .today ? Palette.onInk : entry != nil ? Palette.inkSoft : Palette.inkFaint)
                .frame(minWidth: 18, minHeight: 16)
                .background(Capsule().fill(date == .today ? Palette.ink : .clear))
            if let entry {
                if store.settings.calendarMood, let mood = store.dayFace(date)?.mood {
                    Image(mood.smallAsset).resizable().scaledToFit().frame(width: 34, height: 34)
                        .accessibilityHidden(true)
                }
                Text(Fmt.kg(entry.weight)).font(.num(11, .bold)).foregroundStyle(Palette.ink).tracking(-0.2)
                    .hiddenNumber(peek: false)
                if store.isTreat(date) {
                    Text("🍰").font(.system(size: 8))
                } else {
                    Circle().fill(DayDot.color(store, date)).frame(width: 5, height: 5)
                }
            }
        }
        .padding(.top, 4).padding(.bottom, 3)
        .frame(maxWidth: .infinity, minHeight: 46, alignment: .top)
        // 枠はなし。えらんだ日だけ、うすく塗る
        .background(RoundedRectangle(cornerRadius: 10).fill(on ? Palette.cheek : .clear))
        .opacity(future ? 0.35 : 1)
        .contentShape(Rectangle())
        if tappable {
            Button {
                guard !store.justPeeked else { return }
                if entry == nil {
                    // 記録のない日は、記録シートで入力
                    store.editing = SheetTarget(date: date)
                } else if on {
                    store.openDay(date, from: L("ふりかえり"))
                } else {
                    selected = date
                }
            } label: { content }
                .buttonStyle(.plain)
                .peekNumbers()
                .accessibilityLabel(entry.map { store.hidesNumbers ? Fmt.monthDay(date) : LF("%@ %@kg", Fmt.monthDay(date), Fmt.kg($0.weight)) } ?? LF("%@ 未記録", Fmt.monthDay(date)))
        } else {
            content
        }
    }

    /// えらんだ日の1行（押すと日の詳細）
    @ViewBuilder
    private var preview: some View {
        if let d = selected, let e = store.entries[d] {
            let a = store.average7(before: d).map { ((e.weight - $0) * 10).rounded() / 10 }
            Button { store.openDay(d, from: L("ふりかえり")) } label: {
                HStack(spacing: 10) {
                    VStack(alignment: .leading, spacing: 2) {
                        HStack(spacing: 4) {
                            Text(Fmt.dayTitle(d)).font(.ui(12)).foregroundStyle(Palette.inkSoft)
                            ForEach(e.tags, id: \.self) { t in
                                Text(L(t)).font(.ui(11, .black)).foregroundStyle(Palette.ink)
                                    .padding(.horizontal, 7)
                                    .background(Capsule().fill(Palette.cheek))
                            }
                        }
                        HStack(alignment: .firstTextBaseline, spacing: 6) {
                            Text("\(Text(Fmt.kg(e.weight)).font(.num(25, .heavy)))\(Text("kg").font(.ui(12)))").foregroundStyle(Palette.ink)
                            if let a {
                                Text("\(Text(L("7日平均から ")).font(.ui(12)).foregroundStyle(Palette.inkSoft))\(Text(Fmt.signed(a)).font(.num(14, .bold)).foregroundStyle(deltaColor(a)))")
                            }
                        }
                        .hiddenNumber(peek: false)
                    }
                    Spacer(minLength: 0)
                    Text(L("日の詳細 ›")).font(.ui(12, .black)).foregroundStyle(Palette.rose)
                }
                .padding(.vertical, 12).padding(.horizontal, 15)
                .background(RoundedRectangle(cornerRadius: 22).fill(Palette.card))
                .overlay(RoundedRectangle(cornerRadius: 22).strokeBorder(Palette.line, lineWidth: 1.5))
                .contentShape(RoundedRectangle(cornerRadius: 22))
            }
            .buttonStyle(.plain)
            .peekNumbers()
        } else {
            Text(L("日をタップすると、その日の記録が出るよ"))
                .font(.ui(13)).foregroundStyle(Palette.inkFaint)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.vertical, 14).padding(.horizontal, 15)
                .background(RoundedRectangle(cornerRadius: 22).fill(Palette.card))
                .overlay(RoundedRectangle(cornerRadius: 22).strokeBorder(Palette.line, lineWidth: 1.5))
        }
    }

    /// この月の平均・記録した日・先月から
    private var monthStats: some View {
        let c = Calendar.app
        let inMonth = { (m: Date) in store.sortedDates.filter { c.isDate($0, equalTo: m, toGranularity: .month) }.compactMap { store.entries[$0]?.weight } }
        let ws = inMonth(month)
        let prev = inMonth(c.date(byAdding: .month, value: -1, to: month) ?? month)
        let avg = ws.isEmpty ? nil : ws.reduce(0, +) / Double(ws.count)
        let pavg = prev.isEmpty ? nil : prev.reduce(0, +) / Double(prev.count)
        let ch = avg.flatMap { a in pavg.map { ((a - $0) * 10).rounded() / 10 } }
        return HStack(spacing: 7) {
            MiniStat(label: L("この月の平均"), value: avg.map { Fmt.kg($0) })
            MiniStat(label: L("記録した日"), value: "\(ws.count)", unit: LF("%d日:単位", ws.count), hides: false)
            if let ch {
                MiniStat(label: L("先月から"), value: Fmt.signed(ch), color: deltaColor(ch))
            } else {
                MiniStat(label: L("先月から"), value: nil)
            }
        }
        .fixedSize(horizontal: false, vertical: true)
    }
}

// MARK: - 月をえらぶダイアログ（カレンダーの「2026年 12月」を押すと出る。TimerDiary の選択シートと同じ考え方）

/// 下からせり出す、月をえらぶダイアログ。上で年を切りかえ、12か月のマスから押してえらぶ（押すと閉じる）。
/// さかのぼれない月・これからの月は押せない。記録のある月には点をつける
struct MonthPickerSheet: View {
    @EnvironmentObject private var store: WeightStore
    /// いま見ている年（はじめは、カレンダーで見ている月の年）
    @State private var year = Calendar.app.component(.year, from: .today)

    private var thisYear: Int { Calendar.app.component(.year, from: .today) }
    private var thisMonth: Int { Calendar.app.component(.month, from: .today) }
    private var minYear: Int { Calendar.app.component(.year, from: Calendar.app.date(byAdding: .month, value: store.calendarMinOffset, to: .today) ?? .today) }

    /// 記録のある月（"2026-12" の形）
    private var recordedMonths: Set<String> {
        Set(store.entries.keys.map { d in
            let c = Calendar.app.dateComponents([.year, .month], from: d)
            return "\(c.year ?? 0)-\(c.month ?? 0)"
        })
    }

    var body: some View {
        VStack(spacing: 0) {
            Spacer(minLength: 0)
            VStack(spacing: 0) {
                Capsule().fill(Color(hex: 0xDCCBBE)).frame(width: 40, height: 5)
                HStack {
                    Text(L("月をえらぶ")).font(.ui(16, .black)).foregroundStyle(Palette.ink)
                    Spacer()
                    Button(L("とじる")) { store.showMonthPicker = false }
                        .font(.ui(14, .black))
                        .foregroundStyle(Palette.rose)
                        .buttonStyle(.plain)
                }
                .padding(.top, 12)
                yearRow.padding(.top, 14)
                monthGrid.padding(.top, 12)
                if store.calendarOffset != 0 {
                    Button(L("今月にもどる")) { pick(year: thisYear, month: thisMonth) }
                        .font(.ui(13, .black))
                        .foregroundStyle(Palette.rose)
                        .buttonStyle(.plain)
                        .padding(.top, 14)
                }
            }
            .padding(.top, 10).padding(.horizontal, 18).padding(.bottom, 30)
            .background(UnevenRoundedRectangle(topLeadingRadius: 30, topTrailingRadius: 30).fill(Palette.paper).ignoresSafeArea(edges: .bottom))
        }
        .onAppear { year = Calendar.app.component(.year, from: store.calendarMonth) }
    }

    private var yearRow: some View {
        HStack {
            stepButton("chevron.left", enabled: year > minYear) { year -= 1 }
                .accessibilityLabel(L("前の年"))
            Spacer()
            Text(num: Fmt.yearTitle(year), size: 20, weight: .bold).foregroundStyle(Palette.ink)
            Spacer()
            stepButton("chevron.right", enabled: year < thisYear) { year += 1 }
                .accessibilityLabel(L("次の年"))
        }
        .padding(.horizontal, 4)
    }

    private var monthGrid: some View {
        let shown = Calendar.app.dateComponents([.year, .month], from: store.calendarMonth)
        let recorded = recordedMonths
        return VStack(spacing: 8) {
            ForEach(0..<3, id: \.self) { row in
                HStack(spacing: 8) {
                    ForEach(1...4, id: \.self) { col in
                        let m = row * 4 + col
                        cell(m, on: shown.year == year && shown.month == m, has: recorded.contains("\(year)-\(m)"))
                    }
                }
            }
        }
    }

    private func cell(_ m: Int, on: Bool, has: Bool) -> some View {
        let offset = (year - thisYear) * 12 + (m - thisMonth)
        let enabled = (store.calendarMinOffset...0).contains(offset)
        let current = year == thisYear && m == thisMonth
        return Button { pick(year: year, month: m) } label: {
            VStack(spacing: 3) {
                Text(Fmt.monthShort(m)).font(.ui(15, .black))
                    .foregroundStyle(on ? Palette.ink : enabled ? Palette.ink : Palette.inkFaint)
                Circle().fill(has ? Palette.rose : .clear).frame(width: 5, height: 5)
            }
            .frame(maxWidth: .infinity, minHeight: 54)
            .background(RoundedRectangle(cornerRadius: 16).fill(on ? Palette.cheek : enabled ? Palette.card : Palette.seg))
            .overlay(RoundedRectangle(cornerRadius: 16)
                .strokeBorder(on ? Palette.rose.opacity(0.6) : current ? Palette.rose.opacity(0.35) : Palette.line, lineWidth: 1.5))
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .disabled(!enabled)
        .accessibilityLabel(Fmt.monthTitle(Calendar.app.date(from: DateComponents(year: year, month: m, day: 1)) ?? .today))
        .accessibilityAddTraits(on ? .isSelected : [])
    }

    private func stepButton(_ symbol: String, enabled: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: symbol).font(.system(size: 13, weight: .heavy)).foregroundStyle(Palette.ink)
                .frame(width: 32, height: 32)
                .background(Circle().fill(Palette.card))
                .overlay(Circle().strokeBorder(Palette.line, lineWidth: 1.5))
        }
        .buttonStyle(.plain)
        .disabled(!enabled)
        .opacity(enabled ? 1 : 0.3)
    }

    private func pick(year: Int, month: Int) {
        let offset = (year - thisYear) * 12 + (month - thisMonth)
        store.calendarOffset = max(store.calendarMinOffset, min(0, offset))
        store.showMonthPicker = false
    }
}
