import XCTest
import SwiftUI
import UIKit
@testable import YeetDesignSystem

/// Garderob I-0250: лента (`axis: .horizontal`) — системный `ScrollView` с привязкой к странице. Своего `DragGesture`
/// у неё нет: вертикаль с карточки уходит скроллу экрана (I-0246: свой жест её забирал, экран не листался).
@MainActor
final class PagerStripTests: XCTestCase {
    private func looks(_ n: Int, footer: Bool = true) -> [YeetPagerLook] {
        (0..<n).map { i in
            let look = YeetPagerLook(id: "\(i)", items: [])
            return footer ? look.footer { Color.red } : look
        }
    }

    /// Пейджер в окне шириной 393: `UIScrollView` ленты и окно (держать, пока идёт проверка).
    private func вОкне<V: View>(_ v: V) -> (UIWindow, UIScrollView?) {
        let окно = UIWindow(frame: CGRect(x: 0, y: 0, width: 393, height: 600))
        окно.rootViewController = UIHostingController(rootView: v.frame(width: 393).frame(maxHeight: .infinity, alignment: .top))
        окно.makeKeyAndVisible()
        for _ in 0..<5 { окно.layoutIfNeeded(); RunLoop.current.run(until: Date().addingTimeInterval(0.05)) }
        func найти(_ v: UIView) -> UIScrollView? {
            if let s = v as? UIScrollView { return s }
            for c in v.subviews { if let s = найти(c) { return s } }
            return nil
        }
        return (окно, найти(окно))
    }

    func test_лента_системныйСкролл_своегоЖестаНет() {
        let (окно, скролл) = вОкне(YeetOutfitPager(looks: looks(3), axis: .horizontal, gap: 12, defaultIndex: 0, page: 313, leadingInset: 20))
        defer { окно.isHidden = true }
        let s = try? XCTUnwrap(скролл, "🔴 у ленты нет системного скролла")
        XCTAssertEqual(s?.isPagingEnabled, false, "привязка — viewAligned, не paging")
        XCTAssertFalse(s?.alwaysBounceVertical ?? true, "лента вертикально не скроллится")
        func жестов(_ v: UIView) -> [UIGestureRecognizer] { (v.gestureRecognizers ?? []) + v.subviews.flatMap(жестов) }
        let своиПаны = жестов(окно).filter { $0 is UIPanGestureRecognizer && $0 !== s?.panGestureRecognizer }
        XCTAssertEqual(своиПаны.count, 0, "🔴 у ленты свой жест перетаскивания — он заберёт вертикаль у экрана")
    }

    /// Контроль: стопка жест держит (её вертикаль — листание образов).
    func test_контроль_стопка_своимЖестом() {
        let (окно, скролл) = вОкне(YeetOutfitPager(looks: looks(3, footer: false), defaultIndex: 1))
        defer { окно.isHidden = true }
        XCTAssertNil(скролл)
        func жестов(_ v: UIView) -> [UIGestureRecognizer] { (v.gestureRecognizers ?? []) + v.subviews.flatMap(жестов) }
        XCTAssertFalse(жестов(окно).isEmpty, "у стопки жест листания")
    }

    func test_страницаПоИндексу_иСменаИндексаСнаружи() {
        final class Хранилище: ObservableObject { @Published var i = 2 }
        struct Обёртка: View {
            @ObservedObject var х: Хранилище
            let looks: [YeetPagerLook]
            var body: some View {
                YeetOutfitPager(looks: looks, axis: .horizontal, gap: 12, index: $х.i, page: 313, leadingInset: 20)
            }
        }
        let х = Хранилище()
        let (окно, скролл) = вОкне(Обёртка(х: х, looks: looks(4)))
        defer { окно.isHidden = true }
        let s = try? XCTUnwrap(скролл)
        XCTAssertEqual(s?.contentOffset.x ?? -1, 2 * (313 + 12) - 20, accuracy: 1, "🔴 лента открылась не на странице индекса")
        х.i = 0
        for _ in 0..<20 { RunLoop.current.run(until: Date().addingTimeInterval(0.05)) }
        XCTAssertEqual(s?.contentOffset.x ?? -1, -20, accuracy: 1, "🔴 смена индекса снаружи не прокрутила ленту")
    }

    func test_высота_страницаПлюсМестоПодПлиткой() {
        func высота<V: View>(_ v: V) -> CGFloat {
            UIHostingController(rootView: v).sizeThatFits(in: CGSize(width: 393, height: CGFloat.greatestFiniteMagnitude)).height
        }
        XCTAssertEqual(высота(YeetOutfitPager(looks: looks(3), axis: .horizontal, gap: 12, footerHeight: 64, defaultIndex: 0,
                                              page: 313, leadingInset: 20)), 377)
        XCTAssertEqual(высота(YeetOutfitPager(looks: looks(3), axis: .horizontal, defaultIndex: 0, page: 313)), 313)
    }
}
