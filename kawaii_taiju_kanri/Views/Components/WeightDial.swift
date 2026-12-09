//
//  WeightDial.swift
//  kawaii_taiju_kanri
//
//  体重の入力（モック taikan-mock-a.html の「目盛り」）。
//  大きな数字（タップで打ちこめる）・その下の説明・左右にすべらせる目盛り（0.1kg ごと）と −／＋ ボタン
//

import SwiftUI

struct WeightDial<Note: View>: View {
    @Binding var value: Double
    var range: ClosedRange<Double> = 20...200
    @ViewBuilder var note: Note

    @EnvironmentObject private var store: WeightStore
    @State private var text = ""
    @FocusState private var focused: Bool

    var body: some View {
        VStack(spacing: 0) {
            number
            note.padding(.top, 6)
            HStack(spacing: 6) {
                RoundStepButton(symbol: "−", size: 34, fontSize: 20) { bump(-0.1) }
                    .accessibilityLabel(LF("%1$@%2$@ 減らす", Fmt.kg(0.1), "kg"))
                WeightRuler(value: $value, range: range)
                RoundStepButton(symbol: "+", size: 34, fontSize: 20) { bump(0.1) }
                    .accessibilityLabel(LF("%1$@%2$@ 増やす", Fmt.kg(0.1), "kg"))
            }
            .padding(.top, 14)
        }
        .onAppear { text = Fmt.kg(value) }
        .onChange(of: value) { _, v in if !focused { text = Fmt.kg(v) } }
        .onChange(of: focused) { _, f in if !f { commit() } }
    }

    /// 大きな数字。タップすると数字のキーボードで打ちこめる
    private var number: some View {
        let masked = store.hidesNumbers
        return HStack(alignment: .firstTextBaseline, spacing: 4) {
            // 打った瞬間に値にも入れる（数字のキーボードには「完了」がなく、打ってすぐ保存ボタンを押すことがあるため）
            TextField("", text: Binding(get: { text }, set: { t in
                text = t
                if let v = Self.parse(t) { value = clamp(v) }
            }))
                .keyboardType(.decimalPad)
                .focused($focused)
                .multilineTextAlignment(.center)
                .font(.num(58, .heavy))
                // 見ないモードでは、数字のかわりに点を見せる
                .foregroundStyle(masked ? .clear : Palette.ink)
                .overlay {
                    if masked {
                        Text(String(repeating: "•", count: text.count))
                            .font(.num(58, .heavy))
                            .foregroundStyle(Palette.ink)
                            .allowsHitTesting(false)
                            .accessibilityHidden(true)
                    }
                }
                .fixedSize()
                .numLineHeight(1, size: 58)
                .accessibilityLabel(LF("体重 (%@)", "kg"))
            Text("kg").font(.ui(15)).foregroundStyle(Palette.inkSoft)
        }
        .frame(maxWidth: .infinity)
    }

    private func bump(_ d: Double) {
        if focused { commit() }
        value = clamp(value + d)
        text = Fmt.kg(value)
    }

    /// 入力欄からはなれたら数字に直す（読めなければ前の値）
    private func commit() {
        value = clamp(Self.parse(text) ?? value)
        text = Fmt.kg(value)
    }

    private static func parse(_ t: String) -> Double? {
        Double(t.replacingOccurrences(of: ",", with: "."))
    }

    private func clamp(_ v: Double) -> Double {
        min(range.upperBound, max(range.lowerBound, (v * 10).rounded() / 10))
    }
}

extension WeightDial where Note == EmptyView {
    init(value: Binding<Double>, range: ClosedRange<Double> = 20...200) {
        self._value = value
        self.range = range
        self.note = EmptyView()
    }
}

/// 左右にすべらせる目盛り。まん中の赤い針のところが、いまの値（0.1kg ごと・1kg ごとに数字）
struct WeightRuler: View {
    @Binding var value: Double
    var range: ClosedRange<Double> = 20...200

    @EnvironmentObject private var store: WeightStore
    /// まん中にある目盛りの番号（0 が range の下限。0.1kg ごと）
    @State private var tick: Int?
    /// 指で動かしているあいだだけ、目盛りの動きを値に入れる（ボタンや打ちこみで値が変わったときに、はね返らないように）
    @State private var dragging = false

    private static let spacing: CGFloat = 10
    private var count: Int { Int(((range.upperBound - range.lowerBound) * 10).rounded()) + 1 }

    var body: some View {
        GeometryReader { geo in
            ScrollView(.horizontal, showsIndicators: false) {
                LazyHStack(spacing: 0) {
                    ForEach(0..<count, id: \.self) { i in
                        mark(i).id(i)
                    }
                }
                .scrollTargetLayout()
            }
            .contentMargins(.horizontal, geo.size.width / 2 - Self.spacing / 2, for: .scrollContent)
            .scrollTargetBehavior(.viewAligned)
            .scrollPosition(id: $tick, anchor: .center)
            // 指で動かしているときだけ（打ちこみ・＋−で動かしたときの .animating は入れない。入れると、
            // 動いているとちゅうの目盛りが値を上書きして、打った数字とずれる）
            .onScrollPhaseChange { _, phase in dragging = phase == .interacting || phase == .decelerating }
            // 端は白くぼかす
            .mask(LinearGradient(stops: [
                .init(color: .clear, location: 0), .init(color: .black, location: 0.14),
                .init(color: .black, location: 0.86), .init(color: .clear, location: 1),
            ], startPoint: .leading, endPoint: .trailing))
            .overlay(alignment: .top) {
                Capsule().fill(Palette.rose).frame(width: 3, height: 46).padding(.top, 2)
                    .allowsHitTesting(false)
            }
        }
        .frame(height: 70)
        .onAppear { tick = index(of: value) }
        .onChange(of: tick) { _, t in
            guard dragging, let t else { return }
            let v = ((range.lowerBound + Double(t) / 10) * 10).rounded() / 10
            if v != value { value = v }
        }
        .onChange(of: value) { _, v in
            let i = index(of: v)
            if tick != i && !dragging { withAnimation(.easeOut(duration: 0.2)) { tick = i } }
        }
        .sensoryFeedback(.selection, trigger: tick) { _, _ in dragging }
        .accessibilityElement()
        .accessibilityLabel(L("体重の目盛り"))
        .accessibilityValue(store.hidesNumbers ? "" : "\(Fmt.kg(value))kg")
        .accessibilityAdjustableAction { dir in
            let d = dir == .increment ? 0.1 : -0.1
            value = min(range.upperBound, max(range.lowerBound, ((value + d) * 10).rounded() / 10))
        }
    }

    private func index(of v: Double) -> Int {
        max(0, min(count - 1, Int(((v - range.lowerBound) * 10).rounded())))
    }

    /// 1本の目盛り（1kg ごとに長く・数字つき、0.5kg ごとに中くらい）
    private func mark(_ i: Int) -> some View {
        let big = i % 10 == 0, mid = i % 5 == 0
        return VStack(spacing: 0) {
            Spacer(minLength: 0)
            RoundedRectangle(cornerRadius: 1)
                .fill(big ? Palette.inkFaint : Palette.line)
                .frame(width: big ? 2 : 1.5, height: big ? 30 : mid ? 20 : 12)
            Text(big ? "\(Int(range.lowerBound) + i / 10)" : " ")
                .font(.num(11, .semibold))
                .foregroundStyle(Palette.inkFaint)
                .fixedSize()
                .frame(width: Self.spacing, height: 18)
                .hiddenNumber(peek: false)
        }
        .frame(width: Self.spacing, height: 70)
    }
}
