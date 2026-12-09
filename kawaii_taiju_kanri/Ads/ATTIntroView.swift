//
//  ATTIntroView.swift
//  kawaii_taiju_kanri
//
//  トラッキング許可（ATT）のダイアログの前に出す 1 枚の説明（hakaru の ATTIntroView と同じ考え方）。
//  何のために聞くのか、記録は広告に使わないこと、どちらを選んでも機能は変わらないことを先に伝える。
//
//  審査（ガイドライン 5.1.1(iv)）に合わせて：
//  - 許可を選ばせるための見返りは付けない
//  - ボタンは「つづける」だけ（「許可する」のように、OS のダイアログの答えを先取りしない）
//

import SwiftUI

struct ATTIntroView: View {
    var body: some View {
        ZStack {
            Color(hex: 0x2B1C12).opacity(0.45).ignoresSafeArea()

            VStack(alignment: .leading, spacing: 0) {
                Image(Mood.good.smallAsset).resizable().scaledToFit()
                    .frame(width: 52, height: 52)
                    .background(Circle().fill(Palette.blush))
                    .accessibilityHidden(true)

                Text(L("広告についてのお願い"))
                    .font(.ui(18, .black))
                    .foregroundStyle(Palette.ink)
                    .padding(.top, 14)

                VStack(alignment: .leading, spacing: 10) {
                    point(L("体重かんりは、無料で使えるように広告を出しています。"))
                    point(L("つぎの確認で「許可」を選ぶと、あなたに合った広告が出やすくなります。体重などの記録が広告に使われることはありません。"))
                    point(L("どちらを選んでも、アプリの機能は変わりません。"))
                }
                .padding(.top, 14)

                Button(L("つづける")) { AdService.shared.finishATTIntro() }
                    .buttonStyle(.primary)
                    .padding(.top, 22)
            }
            .padding(22)
            .background(RoundedRectangle(cornerRadius: 28).fill(Palette.paper))
            .overlay(RoundedRectangle(cornerRadius: 28).strokeBorder(Palette.line, lineWidth: 1.5))
            .padding(.horizontal, 24)
        }
    }

    private func point(_ text: String) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 8) {
            Circle().fill(Palette.rose).frame(width: 5, height: 5).offset(y: -2)
            Text(text)
                .font(.ui(13, .medium))
                .lineSpacing(4)
                .foregroundStyle(Palette.inkSoft)
                .fixedSize(horizontal: false, vertical: true)
        }
    }
}
