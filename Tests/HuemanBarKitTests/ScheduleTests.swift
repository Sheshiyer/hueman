import Foundation
import XCTest
@testable import HuemanBarKit

final class ScheduleTests: XCTestCase {
    func testSolarHoursUseLocalClockAndFitTheControls() throws {
        for offset in [-11, -8, 0, 5.5, 9, 14] {
            let zone = try XCTUnwrap(TimeZone(secondsFromGMT: Int(offset * 3600)))
            for day in [0, 80, 172, 265, 355] {
                let date = Date(timeIntervalSince1970: 1_767_225_600 + Double(day * 86400))
                let hours = SolarScheduleEstimator.estimatedHours(for: date, timeZone: zone)
                XCTAssertTrue((4...11).contains(hours.dayStartHour))
                XCTAssertTrue((16...22).contains(hours.nightStartHour))
                XCTAssertTrue((20...23.5).contains(hours.sleepStartHour))
                XCTAssertLessThan(hours.nightStartHour, hours.sleepStartHour)
            }
        }
    }

    func testSleepMustFollowWindDownBeforeTheNextDay() {
        XCTAssertFalse(CircadianScheduleConfig(nightStartHour: 22, sleepStartHour: 21).hasOrderedPhases)
        XCTAssertFalse(CircadianScheduleConfig(nightStartHour: 22, sleepStartHour: 22).hasOrderedPhases)
        XCTAssertTrue(CircadianScheduleConfig(sleepStartHour: 1).hasOrderedPhases)
        XCTAssertTrue(CircadianScheduleConfig(nightStartHour: 22, sleepStartHour: 21, useSleepPhase: false).hasOrderedPhases)
    }
}
