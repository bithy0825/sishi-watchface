import Toybox.Lang;
import Toybox.System;
import Toybox.Time;
import Toybox.Time.Gregorian;

//! A display-ready snapshot. Never read sensors or calculate the calendar in draw methods.
class FaceData {
    private const WEEKDAYS as Array<String> = ["日", "一", "二", "三", "四", "五", "六"];
    private const WEATHER_INTERVAL = 600;
    private var _hour as Number = -1;
    private var _minute as Number = -1;
    private var _sampleMinute as Number = -1;
    private var _sampleLocal as Number = -1;
    private var _weatherAt as Number = -1;
    private var _date as Number = -1;
    private var _term as Number = -1;
    private var _branch as Number = -1;

    var hours as String = "00";
    var minutes as String = "00";
    var period as String = "明";
    var solarDate as String = "";
    var lunarDate as String = "";
    var termTop as String = "";
    var termBottom as String = "";
    var pillars as Array<String> = ["", "", "", ""];
    var weatherIcon as String = "云";
    var temperature as String = "--°";
    var rangeText as String = "";
    var wind as String = "";
    var battery as String = "";
    var heartRate as String = "";
    var calories as String = "";
    var energy as String = "";
    var steps as String = "";
    var compactSteps as Boolean = false;
    var compactCalories as Boolean = false;
    var progress as Number = 0;

    // Also refresh after sleep: the same local HH:mm can recur on another day.
    function invalidateClock() as Void {
        _minute = -1;
    }

    function update(clock as System.ClockTime, sleeping as Boolean) as Void {
        if (_hour == clock.hour && _minute == clock.min) { return; }
        _hour = clock.hour;
        _minute = clock.min;
        hours = _hour.format("%02d");
        minutes = _minute.format("%02d");
        if (sleeping) { return; }

        period = _hour < 12 ? "明" : "夕";
        var now = Time.now();
        var stamp = now.value();
        var local = _hour * 60 + _minute;
        if (_sampleMinute == stamp / 60 && _sampleLocal == local) { return; }
        _sampleMinute = stamp / 60;
        _sampleLocal = local;
        var dateChanged = updateCalendar(now);
        updateBody();
        battery = DataText.percent(System.getSystemStats().battery);
        if (dateChanged || stamp < _weatherAt || stamp - _weatherAt >= WEATHER_INTERVAL) {
            _weatherAt = stamp;
            updateWeather();
        }
    }

    private function updateCalendar(now as Time.Moment) as Boolean {
        var date = Gregorian.info(now, Time.FORMAT_SHORT);
        var key = (date.year as Number) * 10000 + (date.month as Number) * 100 + (date.day as Number);
        var changed = key != _date;
        if (changed) {
            _date = key;
            solarDate = (date.year as Number).format("%04d") + "年"
                + (date.month as Number).format("%02d") + "月"
                + (date.day as Number).format("%02d") + "日 周"
                + WEEKDAYS[(date.day_of_week as Number) - 1];
            lunarDate = LunarData.displayText(now);
        }
        // A solar term can change in the middle of a double-hour.
        var term = SolarTermData.latestIndex(now);
        var branch = (_hour + 1) / 2;
        if (changed || term != _term || branch != _branch) {
            pillars = BaziData.pillars(date, term);
            _branch = branch;
        }
        if (term != _term) {
            _term = term;
            var name = SolarTermData.NAMES[term];
            termTop = name.substring(0, 1) as String;
            termBottom = name.substring(1, 2) as String;
        }
        return changed;
    }

    private function updateWeather() as Void {
        var weather = EnvironmentData.snapshot();
        weatherIcon = EnvironmentData.conditionIcon(weather[:condition] as Number?);
        temperature = DataText.temperature(weather[:temperatureC] as Numeric?);
        rangeText = DataText.highLow(weather[:highTemperatureC] as Numeric?, weather[:lowTemperatureC] as Numeric?);
        wind = EnvironmentData.directionText(weather[:windDirectionDeg] as Number?)
            + " " + DataText.windSpeed(weather[:windSpeedMps] as Float?);
    }

    private function updateBody() as Void {
        var body = BodyData.snapshot();
        var count = body[:steps] as Number?;
        var goal = body[:goal] as Number?;
        heartRate = DataText.integer(body[:heartRateBpm] as Numeric?);
        energy = DataText.integer(body[:bodyBattery] as Numeric?);
        calories = DataText.calories(body[:caloriesKcal] as Numeric?);
        steps = DataText.integer(count);
        compactSteps = steps.length() > 5;
        compactCalories = calories.length() > 8;
        progress = stepWidth(count, goal);
    }

    function stepWidth(count as Number?, goal as Number?) as Number {
        if (count == null || count <= 0) { return 0; }
        if (goal == null || goal <= 0) { goal = 10000; }
        return count >= goal ? 188 : count * 188 / goal;
    }
}
