//
//  BadgeViews.swift
//  kawaii_taiju_kanri
//
//  ごほうび（メダル）の一覧。グラフのタブのカードと、ホームの「🔥◯日」から開くシートで使う
//  （もとはキャラのタブにあった。キャラのタブは一旦かくしている → AppTab.charaHidden）
//

import SwiftUI

/// メダルを4列に並べたもの。もらったメダルをタップすると、お祝いをもう一度見られる
struct BadgeGrid: View {
    @EnvironmentObject private var store: WeightStore

    var body: some View {
        LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 6, alignment: .top), count: 4), spacing: 10) {
            ForEach(Badge.all) { b in
                let on = store.earnedBadges.contains(b.id)
                Button { store.celebrating = b } label: { BadgeView(badge: b, earned: on) }
                    .buttonStyle(.plain)
                    .disabled(!on)
            }
        }
    }
}

/// グラフのタブ・キャラのタブのカード
struct BadgeCard: View {
    @EnvironmentObject private var store: WeightStore

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            CardTitle(L("ごほうび"), note: "\(store.earnedBadges.count) / \(Badge.all.count)")
            BadgeGrid()
            Hint(L("もらったメダルをタップすると、お祝いをもう一度見られるよ"))
        }
        .card()
    }
}

/// ホームの「🔥◯日」から開くシート（下から出る）
struct BadgeSheet: View {
    @EnvironmentObject private var store: WeightStore

    var body: some View {
        VStack(spacing: 0) {
            Spacer(minLength: 0)
            VStack(spacing: 0) {
                Capsule().fill(Color(hex: 0xDCCBBE)).frame(width: 40, height: 5)
                HStack {
                    Color.clear.frame(width: 32, height: 32)
                    Spacer(minLength: 0)
                    Text(L("ごほうび")).font(.ui(17, .black)).foregroundStyle(Palette.ink)
                    Spacer(minLength: 0)
                    Button { store.showBadges = false } label: {
                        Text("×").font(.ui(14, .black)).foregroundStyle(Palette.ink)
                            .frame(width: 32, height: 32)
                            .background(Circle().fill(Palette.card))
                            .overlay(Circle().strokeBorder(Palette.line, lineWidth: 2))
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(L("閉じる"))
                }
                .padding(.top, 10)
                // いまの連続日数と、つぎの「れんぞく」メダルまで
                HStack(spacing: 6) {
                    Text("🔥")
                    Text(LF("いま %d日れんぞく", store.streak)).font(.ui(14, .black)).foregroundStyle(Palette.ink)
                    if let next = nextStreak {
                        Text(LF("あと%1$d日で「%2$d日れんぞく」", next - store.streak, next))
                            .font(.ui(12)).foregroundStyle(Palette.inkSoft)
                    }
                }
                .padding(.top, 8)
                Text(LF("もらったメダル %1$d / %2$d", store.earnedBadges.count, Badge.all.count))
                    .font(.ui(12)).foregroundStyle(Palette.inkSoft)
                    .padding(.top, 2)
                BadgeGrid().padding(.top, 16)
                Hint(L("もらったメダルをタップすると、お祝いをもう一度見られるよ"))
            }
            .padding(.horizontal, 20).padding(.top, 10).padding(.bottom, 28)
            .background(UnevenRoundedRectangle(topLeadingRadius: 30, topTrailingRadius: 30).fill(Palette.paper).ignoresSafeArea(edges: .bottom))
        }
    }

    /// つぎにもらえる「れんぞく」メダルの日数（もうぜんぶもらっていれば nil）
    private var nextStreak: Int? {
        [7, 30, 100].first { store.streak < $0 && !store.earnedBadges.contains("streak\($0)") }
    }
}
