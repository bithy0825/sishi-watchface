import Toybox.Application;
import Toybox.Graphics;
import Toybox.Lang;
import Toybox.Time;
import Toybox.Time.Gregorian;
import Toybox.Test;
import Toybox.WatchUi;
import Toybox.Weather;

(:test)
function progressAndMissingData(logger as Test.Logger) as Boolean {
    var data = new FaceData();
    Test.assertEqual(0, data.stepWidth(null, null));
    Test.assertEqual(0, data.stepWidth(-1, 0));
    Test.assertEqual(94, data.stepWidth(5000, 0));
    Test.assertEqual(94, data.stepWidth(3000, 6000));
    Test.assertEqual(188, data.stepWidth(12000, 6000));
    Test.assertEqual("--° / -12°", DataText.highLow(null, -12));
    Test.assertEqual("--", DataText.integer(null));
    Test.assertEqual("", EnvironmentData.conditionIcon(null));
    Test.assertEqual("", EnvironmentData.conditionIcon(Weather.CONDITION_UNKNOWN));
    Test.assertEqual("雪", EnvironmentData.conditionIcon(Weather.CONDITION_CLOUDY_CHANCE_OF_SNOW));
    Test.assertEqual("北", EnvironmentData.directionText(359));
    Test.assertEqual("東北", EnvironmentData.directionText(23));
    for (var i = 0; i < 60; i += 1) {
        Test.assertEqual(i.format("%02d"), DataText.TWO_DIGITS[i]);
    }
    return true;
}

(:test)
function sleepAndWake(logger as Test.Logger) as Boolean {
    var data = new FaceData();
    var now = Time.now();
    var clock = Gregorian.info(now, Time.FORMAT_SHORT);
    data.update(now, true);
    Test.assertEqual((clock.min as Number).format("%02d"), data.minutes);
    Test.assertEqual("", data.solarDate);
    Test.assertEqual("", data.heartRate);
    data.update(now, false);
    Test.assert(data.solarDate.length() > 0);
    Test.assert(data.heartRate.length() > 0);
    Test.assertEqual(1, data.termTop.length());
    Test.assertEqual(1, data.termBottom.length());
    Test.assertEqual(4, data.pillars.size());
    return true;
}

(:test)
function settingsAndRendering(logger as Test.Logger) as Boolean {
    var view = new NewWatchFaceView();
    var theme = FaceSettings.theme;
    var seconds = FaceSettings.seconds;
    var alwaysOn = FaceSettings.alwaysOn;
    var bitmap = Graphics.createBufferedBitmap({:width => 390, :height => 390});
    var dc = (bitmap.get() as Graphics.BufferedBitmap).getDc();
    try {
        var app = Application.getApp() as NewWatchFaceApp;
        var settings = app.getSettingsView() as [WatchUi.Views, WatchUi.InputDelegates];
        var menu = settings[0] as WatchUi.Menu2;
        var delegate = settings[1] as FaceSettingsDelegate;
        var themeItem = menu.getItem(0) as WatchUi.MenuItem;
        for (var i = 1; i <= 3; i += 1) {
            delegate.onSelect(themeItem);
            Test.assertEqual((theme + i) % 3, FaceSettings.theme);
            view.onUpdate(dc);
        }
        var toggle = menu.getItem(1) as WatchUi.ToggleMenuItem;
        toggle.setEnabled(!seconds);
        delegate.onSelect(toggle);
        Test.assertEqual(!seconds, FaceSettings.seconds);
        view.onUpdate(dc);
        view.onEnterSleep();
        Application.Properties.setValue("AlwaysOn", false);
        app.onSettingsChanged();
        Test.assert(!FaceSettings.alwaysOn);
        view.onUpdate(dc);
        Application.Properties.setValue("AlwaysOn", true);
        app.onSettingsChanged();
        Test.assert(FaceSettings.alwaysOn);
        view.onUpdate(dc);
        view.onExitSleep();
        view.onUpdate(dc);
    } finally {
        Application.Properties.setValue("Theme", theme);
        Application.Properties.setValue("Seconds", seconds);
        Application.Properties.setValue("AlwaysOn", alwaysOn);
        FaceSettings.reload();
    }
    return true;
}

// Gregorian.moment interprets input as UTC. Convert the civil fixture to the
// simulator's zone rather than assuming tests run on a UTC+8 development Mac.
(:test)
module Fixtures {
    function local(year as Number, month as Number, day as Number, hour as Number) as Time.Moment {
        var utc = Gregorian.moment({:year=>year, :month=>month, :day=>day, :hour=>hour, :minute=>0, :second=>0});
        var local = Gregorian.info(utc, Time.FORMAT_SHORT);
        var shifted = Gregorian.moment({:year=>local.year, :month=>local.month as Number, :day=>local.day,
            :hour=>local.hour, :minute=>local.min, :second=>local.sec});
        return new Time.Moment(utc.value() - (shifted.value() - utc.value()));
    }
}

(:test)
function newYearPillars(logger as Test.Logger) as Boolean {
    var data = new FaceData();
    var midnight = Fixtures.local(2027, 1, 1, 0).value();
    data.update(new Time.Moment(midnight - 1), false);
    Test.assertEqual("己卯", data.pillars[2]);
    Test.assertEqual("丙子", data.pillars[3]);
    data.update(new Time.Moment(midnight), true);
    Test.assertEqual("00", data.hours);
    Test.assertEqual("己卯", data.pillars[2]); // sleeping: defer calendar until wake
    data.update(new Time.Moment(midnight + 1), false);
    Test.assertEqual("2027年01月01日 周五", data.solarDate);
    Test.assertEqual("冬月廿四", data.lunarDate);
    Test.assertEqual("丙午", data.pillars[0]);
    Test.assertEqual("庚子", data.pillars[1]);
    Test.assertEqual("庚辰", data.pillars[2]);
    Test.assertEqual("丙子", data.pillars[3]);
    data.update(Fixtures.local(2027, 1, 1, 22), false);
    Test.assertEqual("丁亥", data.pillars[3]);
    data.update(Fixtures.local(2027, 1, 1, 23), false);
    Test.assertEqual("庚辰", data.pillars[2]);
    Test.assertEqual("戊子", data.pillars[3]);
    data.update(Fixtures.local(2027, 1, 2, 23), false); // same clock, different date
    Test.assertEqual("辛巳", data.pillars[2]);
    return true;
}

(:test)
function solarTransitions(logger as Test.Logger) as Boolean {
    var data = new FaceData();
    // 小寒 at 14:09:39.38 UTC: cross within a minute, then turn the clock back.
    data.update(new Time.Moment(1799158179), false);
    Test.assertEqual("冬至", data.termTop + data.termBottom);
    Test.assertEqual("庚子", data.pillars[1]);
    data.update(new Time.Moment(1799158180), false);
    Test.assertEqual("小寒", data.termTop + data.termBottom);
    Test.assertEqual("辛丑", data.pillars[1]);
    data.update(new Time.Moment(1799158179), false);
    Test.assertEqual("冬至", data.termTop + data.termBottom);
    data.update(new Time.Moment(1801705559), false);
    Test.assertEqual("丙午", data.pillars[0]);
    data.update(new Time.Moment(1801705560), false);
    Test.assertEqual("丁未", data.pillars[0]);
    Test.assertEqual("壬寅", data.pillars[1]);
    Test.assertEqual("立春", data.termTop + data.termBottom);
    return true;
}

(:test)
function lunarAndDateBounds(logger as Test.Logger) as Boolean {
    var data = new FaceData();
    data.update(new Time.Moment(1680657173 - 86400), false);
    Test.assertEqual("寒食", data.lunarDate); // leap second lunar month in 2023
    data.update(new Time.Moment(1680657173), false);
    Test.assertEqual("清明", data.lunarDate);
    data.update(Fixtures.local(2027, 2, 5, 12), false);
    Test.assertEqual("除夕", data.lunarDate);
    data.update(Fixtures.local(2027, 2, 6, 12), false);
    Test.assertEqual("新春", data.lunarDate);
    Test.assertEqual(0, BaziData.civilDayNumber(2000, 1, 1));
    Test.assertEqual(60, BaziData.civilDayNumber(2000, 3, 1));
    Test.assertEqual(36524, BaziData.civilDayNumber(2099, 12, 31));
    Test.assertEqual(1, SolarTermData.nextIndex(2038, 1, 0x7FFFFFFF) % 24);
    Test.assertEqual(1, SolarTermData.nextIndex(2038, 1, 0x80000000) % 24);
    Test.assertEqual(2400, SolarTermData.nextIndex(2099, 12, SolarTermData.EVENTS[2399]));
    data.update(Fixtures.local(1998, 12, 31, 8), false);
    Test.assertEqual("", data.lunarDate);
    Test.assertEqual("", data.pillars[2]);
    data.update(Fixtures.local(2027, 1, 1, 8), false);
    Test.assertEqual("庚辰", data.pillars[2]);
    return true;
}

(:test)
function refreshCadence(logger as Test.Logger) as Boolean {
    var data = new FaceData();
    var start = Fixtures.local(2027, 1, 1, 10).value();
    data.update(new Time.Moment(start), false);
    data.heartRate = "cached";
    data.temperature = "cached";
    for (var i = 1; i < 60; i += 1) {
        data.update(new Time.Moment(start + i), false);
        Test.assertEqual(i, data.second);
        Test.assertEqual("cached", data.heartRate);
    }
    data.update(new Time.Moment(start + 60), true);
    Test.assert(!data.evenMinute);
    Test.assertEqual("cached", data.heartRate);
    data.update(new Time.Moment(start + 62), false);
    Test.assertNotEqual("cached", data.heartRate);
    Test.assertEqual("cached", data.temperature);
    data.update(new Time.Moment(start + 600), false);
    Test.assertNotEqual("cached", data.temperature);
    return true;
}
