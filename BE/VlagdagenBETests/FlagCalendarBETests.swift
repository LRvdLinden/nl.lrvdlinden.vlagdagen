import XCTest
import UserNotifications
@testable import VlagdagenBE

final class FlagCalendarBETests: XCTestCase {
    private func keys(_ year: Int, _ region: Region = .all) -> [String] {
        FlagCalendar.flagDays(in: year, region: region).map { "\($0.kind.rawValue)=\(FlagCalendar.key($0.date))" }
    }

    func testNationalDays2026() {
        let k = keys(2026, .none)
        XCTAssertEqual(k, [
            "queenMathilde=2026-01-20", "royalFamily=2026-02-17", "peacekeepers=2026-04-07",
            "kingPhilippe=2026-04-15", "labourDay=2026-05-01", "councilOfEurope=2026-05-05",
            "victoryDay=2026-05-08", "europeDay=2026-05-09", "kingAlbert=2026-06-06",
            "albertPaolaWedding=2026-07-02", "nationalDay=2026-07-21", "nationalDay2=2026-07-22",
            "nationalDay3=2026-07-23", "queenPaola=2026-09-11", "unitedNations=2026-10-24",
            "armistice=2026-11-11", "kingsFeast=2026-11-15", "philippeMathildeWedding=2026-12-04",
        ])
    }

    func testNoSundayShift() {
        // 20 januari 2030 is een zondag: blijft staan
        XCTAssertTrue(keys(2030, .none).contains("queenMathilde=2030-01-20"))
    }

    func testWalloonThirdSundayOfSeptember() {
        XCTAssertTrue(keys(2026).contains("walloonRegion=2026-09-20"))
        XCTAssertTrue(keys(2027).contains("walloonRegion=2027-09-19"))
    }

    func testRegionFilter() {
        let flanders = Set(FlagCalendar.flagDays(in: 2026, region: .flanders).filter(\.kind.isRegional).map(\.kind))
        XCTAssertEqual(flanders, [.flemishCommunity])
        let brussels = Set(FlagCalendar.flagDays(in: 2026, region: .brussels).filter(\.kind.isRegional).map(\.kind))
        XCTAssertEqual(brussels, [.brusselsDay, .flemishCommunity, .frenchCommunity])
        XCTAssertTrue(FlagCalendar.flagDays(in: 2026, region: .none).allSatisfy { !$0.kind.isRegional })
    }

    func testSameDayNationalFirst() {
        let days = FlagCalendar.flagDays(on: FlagCalendar.date(2026, 11, 15), region: .all)
        XCTAssertEqual(days.map(\.kind), [.kingsFeast, .germanCommunity])
    }

    func testHalfMastAndFlags() {
        XCTAssertTrue(FlagDayKind.royalFamily.isHalfMast)
        XCTAssertEqual(FlagDayKind.europeDay.flags, [.europe])
        XCTAssertEqual(FlagDayKind.armistice.flags, [.belgium])
    }

    func testNextAfter() {
        let next = FlagCalendar.next(after: FlagCalendar.date(2026, 11, 10), region: .all)
        XCTAssertEqual(next.map(\.kind), [.armistice])
        let after = FlagCalendar.next(after: FlagCalendar.date(2026, 11, 12), region: .all)
        XCTAssertEqual(after.map(\.kind), [.kingsFeast, .germanCommunity])
    }

    func testNotificationsGroupedPerDay() {
        let prefs = NotificationPreferences(enabled: true, hour: 8, minute: 0, eveningBefore: true,
                                            region: .all, enabledKinds: Set(FlagDayKind.allCases))
        let requests = NotificationScheduler.makeRequests(prefs, now: FlagCalendar.date(2026, 11, 12))
        XCTAssertLessThanOrEqual(requests.count, 64)
        // 15 november: één ochtendmelding voor twee vlagdagen
        XCTAssertEqual(requests.filter { $0.identifier.hasSuffix("2026-11-15.morning") }.count, 1)
    }

    func testReviewRules() {
        let start = Date(timeIntervalSince1970: 1_800_000_000)
        XCTAssertFalse(ReviewPrompter.isEligible(now: start.addingTimeInterval(3 * 3600), firstUse: start, lastAsk: nil))
        XCTAssertTrue(ReviewPrompter.isEligible(now: start.addingTimeInterval(4 * 3600), firstUse: start, lastAsk: nil))
        let asked = start.addingTimeInterval(5 * 3600)
        XCTAssertFalse(ReviewPrompter.isEligible(now: asked.addingTimeInterval(6 * 86_400), firstUse: start, lastAsk: asked))
        XCTAssertTrue(ReviewPrompter.isEligible(now: asked.addingTimeInterval(7 * 86_400), firstUse: start, lastAsk: asked))
    }

    func testAllStringsTranslated() {
        for kind in FlagDayKind.allCases {
            XCTAssertNotEqual(kind.title, "day.\(kind.rawValue).title", "Ontbrekende vertaling voor \(kind)")
        }
    }
}
