//
//  DevicePreviewView.swift
//  kawaii_taiju_kanri
//
//  せってい › ウィジェット・Siri のプレビュー。上の切りかえで、ホーム画面・ロック画面・Siri のみためを見せる
//

import SwiftUI

enum PreviewPlace: CaseIterable {
    case home, lock, siri

    var title: String {
        switch self {
        case .home: L("ホーム画面")
        case .lock: L("ロック画面")
        case .siri: L("Siri")
        }
    }
}

struct DevicePreviewView: View {
    @EnvironmentObject private var store: WeightStore

    /// 各画面の上の余白（切りかえの下から中身を始める）
    static let topSpace: CGFloat = 76

    var body: some View {
        ZStack(alignment: .top) {
            Group {
                switch store.previewPlace {
                case .home: WidgetPreviewView()
                case .lock: LockPreviewView()
                case .siri: SiriPreviewView()
                }
            }
            .transition(.opacity)

            PlaceSegment(selection: $store.previewPlace)
                .padding(.horizontal, 22)
                .padding(.top, 14)
        }
        .animation(.cssEase(0.25), value: store.previewPlace)
        .modifier(SwipeToClose { store.showWidgetPreview = false })
    }
}

/// ホーム画面・ロック画面・Siri の切りかえ（どの背景の上でも読めるよう、すりガラスにする）
private struct PlaceSegment: View {
    @Binding var selection: PreviewPlace

    var body: some View {
        HStack(spacing: 4) {
            ForEach(PreviewPlace.allCases, id: \.self) { p in
                let on = p == selection
                Button {
                    selection = p
                } label: {
                    Text(p.title)
                        .font(.ui(13, on ? .black : .bold))
                        .lineLimit(1)
                        .minimumScaleFactor(0.8)
                        .foregroundStyle(on ? Palette.ink : .white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 9)
                        .background(Capsule().fill(on ? Palette.onInk : .clear))
                        .contentShape(Capsule())
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(on ? .isSelected : [])
            }
        }
        .padding(4)
        .background(Capsule().fill(Palette.ink.opacity(0.55)).background(.ultraThinMaterial, in: Capsule()))
    }
}
