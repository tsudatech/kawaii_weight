//
//  kawaii_taiju_kanriApp.swift
//  kawaii_taiju_kanri
//
//  Created by 津田準 on 2026/10/28.
//

import Combine
import SwiftUI

@main
struct kawaii_taiju_kanriApp: App {
    @StateObject private var store = WeightStore.shared
    @Environment(\.scenePhase) private var scenePhase
    #if DEBUG
    @AppStorage(DebugFont.key) private var debugFont = false
    #endif

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(store)
                #if DEBUG
                // デバッグの書体の切りかえで、画面を全部作りなおす
                .id(debugFont)
                #endif
                // 開いたまま日付が変わったら、きょうの表示に切りかえる
                .onReceive(NotificationCenter.default.publisher(for: .NSCalendarDayChanged).receive(on: RunLoop.main)) { _ in
                    store.didBecomeActive()
                }
        }
        .onChange(of: scenePhase) { _, phase in
            switch phase {
            case .active:
                store.didBecomeActive()
                AdService.shared.didBecomeActive()
                Task { await AppLock.shared.promptIfNeeded() }
            case .background:
                store.saveNow()
                store.setPeekingNumbers(false)
                // つぎに開いたときは、きょうから
                store.homeOffset = 0
                // 非アクティブ（確かめるダイアログが出ただけ）ではロックしない。背景に回ったときだけ
                AppLock.shared.lock()
                AdService.shared.didEnterBackground()
            default: break
            }
        }
    }
}
