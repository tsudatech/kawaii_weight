//
//  WeekStrip.swift
//  kawaii_taiju_kanri
//
//  きろく：画面の下の「この1週間」（きょうまでの7日。記録した日は体重と点、まだの日は空欄。押すとその日を上に出す）
//

import SwiftUI

/// 7日平均とくらべた点の色（ふりかえりのカレンダーと同じ）
enum DayDot {
    static let same = Color(hex: 0xD8CCC4)

    static func color(_ store: WeightStore, _ date: Date) -> Color {
        guard let w = store.entries[date]?.weight, let a = store.average7(before: date) else { return same }
        let d = w - a
        return d <= -0.15 ? Palette.mintInk : d >= 0.15 ? Palette.up : same
    }
}

struct WeekStrip: View {
    /// 押した日を、きろくで見る（0 = きょう、1 = きのう…）
    let onPick: (Int) -> Void
    @EnvironmentObject private var store: WeightStore

    private var days: [Date] { (0..<7).reversed().map { Date.today.adding(days: -$0) } }

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Text(L("この1週間")).font(.ui(12, .black)).foregroundStyle(Palette.inkSoft)
                Spacer()
                Button {
                    store.lookCalendar = false
                    store.selectedTab = .graph
                } label: {
                    Text(L("ふりかえり ›")).font(.ui(12, .black)).foregroundStyle(Palette.rose)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
            .padding(.horizontal, 6)
            HStack(spacing: 0) {
                ForEach(days, id: \.self) { cell($0) }
            }
            .padding(.top, 8)
        }
        .padding(.vertical, 12).padding(.horizontal, 8)
        .background(RoundedRectangle(cornerRadius: 22).fill(Palette.card))
        .overlay(RoundedRectangle(cornerRadius: 22).strokeBorder(Palette.line, lineWidth: 1.5))
    }

    @ViewBuilder
    private func cell(_ date: Date) -> some View {
        let entry = store.entries[date]
        let today = date == .today
        let on = date == store.homeDate
        let content = VStack(spacing: 3) {
            Text(Fmt.weekday(date))
                .font(.ui(11, today ? .black : .bold))
                .foregroundStyle(today ? Palette.onInk : Palette.inkSoft)
                .frame(minWidth: 22, minHeight: 20)
                .background(Capsule().fill(today ? Palette.ink : .clear))
            if let entry {
                Text(Fmt.kg(entry.weight)).font(.num(12, .bold)).foregroundStyle(Palette.ink).tracking(-0.2)
                    .lineLimit(1).minimumScaleFactor(0.8)
                    .hiddenNumber(peek: false)
                Circle().fill(DayDot.color(store, date)).frame(width: 5, height: 5)
            } else {
                Text(today ? L("まだ") : "・").font(.ui(11)).foregroundStyle(Palette.inkFaint)
                    .frame(minHeight: 16)
                Color.clear.frame(width: 5, height: 5)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 4)
        // いま上に出している日
        .background(RoundedRectangle(cornerRadius: 12).fill(on ? Palette.blush : .clear))
        .padding(.horizontal, 1)
        .contentShape(Rectangle())
        // 押すと、その日を上に出す
        Button {
            guard !store.justPeeked else { return }
            onPick(date.days(to: .today))
        } label: { content }
            .buttonStyle(.plain)
            .peekNumbers()
            .accessibilityLabel(entry.map { store.hidesNumbers ? Fmt.monthDay(date) : LF("%@ %@kg", Fmt.monthDay(date), Fmt.kg($0.weight)) } ?? LF("%@ 未記録", Fmt.monthDay(date)))
            .accessibilityAddTraits(on ? .isSelected : [])
    }
}
