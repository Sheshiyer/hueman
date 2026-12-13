import Foundation

/// Approximate civil sunrise/sunset hours for circadian scheduling without requiring location permission.
public enum SolarScheduleEstimator: Sendable {
    public struct Hours: Sendable, Equatable {
        public var dayStartHour: Double
        public var nightStartHour: Double
        public var sleepStartHour: Double

        public init(dayStartHour: Double, nightStartHour: Double, sleepStartHour: Double) {
            self.dayStartHour = dayStartHour
            self.nightStartHour = nightStartHour
            self.sleepStartHour = sleepStartHour
        }
    }

    /// A time zone tells us the local date and daylight saving offset, not latitude.
    /// Use a mid-latitude seasonal estimate until the user supplies their own hours.
    public static func estimatedHours(for date: Date = .now, timeZone: TimeZone = .current) -> Hours {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = timeZone
        let day = calendar.ordinality(of: .day, in: .year, for: date) ?? 180
        let declination = solarDeclination(dayOfYear: day)
        let halfDay = solarHourAngle(latitude: 35, declination: declination)
        let noon = 12 + timeZone.daylightSavingTimeOffset(for: date) / 3600
        let rise = max(4, min(11, ((noon - halfDay) * 2).rounded() / 2))
        let set = max(16, min(22, ((noon + halfDay) * 2).rounded() / 2))
        return Hours(dayStartHour: rise, nightStartHour: set, sleepStartHour: min(23.5, max(20, set + 2)))
    }

    private static func solarDeclination(dayOfYear: Int) -> Double {
        let n = Double(dayOfYear)
        return 23.44 * sin((360.0 / 365.0) * (n - 81.0) * .pi / 180.0)
    }

    private static func solarHourAngle(latitude: Double, declination: Double) -> Double {
        let latRad = latitude * .pi / 180.0
        let decRad = declination * .pi / 180.0
        let cosH = -tan(latRad) * tan(decRad)
        let clamped = max(-1, min(1, cosH))
        return acos(clamped) * 180.0 / .pi / 15.0
    }
}
