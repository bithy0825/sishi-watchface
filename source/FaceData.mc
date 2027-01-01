import Toybox.ActivityMonitor;
import Toybox.Lang;
import Toybox.System;
import Toybox.Time;
import Toybox.Time.Gregorian;
import Toybox.Weather;

//! A display-ready snapshot. One Moment supplies the clock and the calendar.
class FaceData {
    private const WEEKDAYS as Array<String> = ["日", "一", "二", "三", "四", "五", "六"];
    private const WEATHER_INTERVAL = 600;
    private var _minuteStart as Number = 0;
    private var _validSeconds as Number = 0;
    private var _sleeping as Boolean = false;
    private var _sampleMinute as Number?;
    private var _weatherAt as Number?;
    private var _date as Number = -1;
    private var _civilDay as Number = 0;
    private var _term as Number = -1;
    private var _branch as Number = -1;

    var hours as String = "00";
    var minutes as String = "00";
    var second as Number = 0;
    var evenMinute as Boolean = true;
    var period as String = "明";
    var solarDate as String = "";
    var lunarDate as String = "";
    var termTop as String = "";
    var termBottom as String = "";
    var pillars as Array<String> = ["", "", "", ""];
    var weatherIcon as String = "";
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

    function invalidateClock() as Void {
        _validSeconds = 0;
    }

    function update(now as Time.Moment, sleeping as Boolean) as Void {
        var stamp = now.value();
        var elapsed = stamp - _minuteStart;
        // Recompute on clock rollback, wake, or a solar transition mid-minute.
        if (elapsed >= second && elapsed < _validSeconds && _sleeping == sleeping) {
            second = elapsed;
            return;
        }

        var date = Gregorian.info(now, Time.FORMAT_SHORT);
        second = date.sec as Number;
        _minuteStart = stamp - second;
        _validSeconds = 60;
        _sleeping = sleeping;
        var hour = date.hour as Number;
        hours = DataText.TWO_DIGITS[hour];
        var minute = date.min as Number;
        minutes = DataText.TWO_DIGITS[minute];
        if (sleeping) {
            evenMinute = (minute % 2 == 0);
            return;
        }

        period = hour < 12 ? "明" : "夕";
        var dateChanged = updateCalendar(date, stamp);
        if (_sampleMinute == _minuteStart && !dateChanged) { return; }
        _sampleMinute = _minuteStart;
        updateBody();
        battery = DataText.percent(System.getSystemStats().battery);
        var last = _weatherAt;
        if (dateChanged || last == null || stamp - last < 0 || stamp - last >= WEATHER_INTERVAL) {
            _weatherAt = stamp;
            updateWeather();
        }
    }

    private function updateCalendar(date as Gregorian.Info, stamp as Number) as Boolean {
        var year = date.year as Number;
        var month = date.month as Number;
        var day = date.day as Number;
        var key = year * 10000 + month * 100 + day;
        var changed = key != _date;
        if (changed) {
            _date = key;
            solarDate = year.toString() + "年" + DataText.TWO_DIGITS[month] + "月"
                + DataText.TWO_DIGITS[day] + "日 周" + WEEKDAYS[(date.day_of_week as Number) - 1];
            if (year < SolarTermData.FIRST_YEAR || year > SolarTermData.LAST_YEAR) {
                // A watch without a valid date must still display its clock safely.
                _term = -1;
                lunarDate = "";
                termTop = "";
                termBottom = "";
                pillars = ["", "", "", ""];
                return true;
            }
            _civilDay = BaziData.civilDayNumber(year, month, day);
            lunarDate = LunarData.displayText(date, _civilDay);
        } else if (_term == -1) {
            return false;
        }

        var next = SolarTermData.nextIndex(year, month, stamp);
        if (next < SolarTermData.EVENTS.size()) {
            var due = SolarTermData.EVENTS[next] - _minuteStart;
            if (due < 60) { _validSeconds = due; }
        }
        var term = next % 24;
        var branch = ((date.hour as Number) + 1) / 2;
        if (changed || term != _term || branch != _branch) {
            pillars = BaziData.pillars(date, term, _civilDay);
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
        var weather = Weather.getCurrentConditions();
        if (weather == null) {
            weatherIcon = "";
            temperature = "--°";
            rangeText = "--° / --°";
            wind = "-- m/s";
            return;
        }
        weatherIcon = EnvironmentData.conditionIcon(weather.condition);
        temperature = DataText.temperature(weather.temperature);
        rangeText = DataText.highLow(weather.highTemperature, weather.lowTemperature);
        wind = EnvironmentData.directionText(weather.windBearing) + " " + DataText.windSpeed(weather.windSpeed);
    }

    private function updateBody() as Void {
        var activity = ActivityMonitor.getInfo();
        heartRate = DataText.integer(BodyData.heartRate());
        energy = DataText.integer(BodyData.bodyBattery());
        calories = DataText.calories(activity.calories);
        steps = DataText.integer(activity.steps);
        compactSteps = steps.length() > 5;
        compactCalories = calories.length() > 8;
        progress = stepWidth(activity.steps, activity.stepGoal);
    }

    function stepWidth(count as Number?, goal as Number?) as Number {
        if (count == null || count <= 0) { return 0; }
        if (goal == null || goal <= 0) { goal = 10000; }
        return count >= goal ? 188 : count * 188 / goal;
    }
}
