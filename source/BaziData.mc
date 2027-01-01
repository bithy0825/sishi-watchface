import Toybox.Lang;
import Toybox.Time.Gregorian;

//! Four Pillars calculated from local civil time and exact solar-term transitions.
module BaziData {
    const STEMS as Array<String> = ["甲", "乙", "丙", "丁", "戊", "己", "庚", "辛", "壬", "癸"];
    const BRANCHES as Array<String> = ["子", "丑", "寅", "卯", "辰", "巳", "午", "未", "申", "酉", "戌", "亥"];
    const BASE_DAY_PILLAR = 54; // 2000-01-01 = 戊午, verified with sxtwl.
    const MONTH_START as Array<Number> = [0, 31, 59, 90, 120, 151, 181, 212, 243, 273, 304, 334];

    function pillars(info as Gregorian.Info, term as Number, civilDay as Number) as Array<String> {
        var year = info.year as Number;
        var month = info.month as Number;
        var hour = info.hour as Number;

        // The year pillar changes at 立春, not at lunar new year.
        var pillarYear = year;
        if (month == 1 || (month == 2 && term < 3)) {
            pillarYear -= 1;
        }
        var yearStem = (pillarYear - 4) % 10;
        var yearBranch = (pillarYear - 4) % 12;

        // Solar-term indices alternate between 节 and 中气. Map them to 子..亥.
        var monthBranch = ((term + 1) / 2) % 12;
        var firstMonthStem = (yearStem % 5) * 2 + 2;
        var monthOffset = (monthBranch + 10) % 12; // 寅=0, 卯=1, …, 子=10, 丑=11.
        var monthStem = (firstMonthStem + monthOffset) % 10;

        var dayPillar = (BASE_DAY_PILLAR + civilDay) % 60;
        var dayStem = dayPillar % 10;
        var dayBranch = dayPillar % 12;

        // 子时 spans 23:00..00:59. At 23:00 the hour stem uses the next day stem.
        var hourBranch = ((hour + 1) / 2) % 12;
        var hourDayStem = hour == 23 ? (dayStem + 1) % 10 : dayStem;
        var hourStem = ((hourDayStem % 5) * 2 + hourBranch) % 10;

        return [
            STEMS[yearStem] + BRANCHES[yearBranch],
            STEMS[monthStem] + BRANCHES[monthBranch],
            STEMS[dayStem] + BRANCHES[dayBranch],
            STEMS[hourStem] + BRANCHES[hourBranch]
        ];
    }

    function civilDayNumber(year as Number, month as Number, day as Number) as Number {
        // Count Gregorian days before this year relative to 2000-01-01.
        var y = year - 1;
        var days = 365 * y + y / 4 - y / 100 + y / 400 - 730119;
        if (month > 2 && isLeapYear(year)) { days += 1; }
        return days + MONTH_START[month - 1] + day - 1;
    }

    function isLeapYear(year as Number) as Boolean {
        return year % 400 == 0 || (year % 4 == 0 && year % 100 != 0);
    }
}
