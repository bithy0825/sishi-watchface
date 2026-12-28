import Toybox.Application;
import Toybox.Graphics;
import Toybox.Lang;
import Toybox.System;
import Toybox.Test;
import Toybox.WatchUi;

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
    return true;
}

(:test)
function sleepAndWake(logger as Test.Logger) as Boolean {
    var data = new FaceData();
    var clock = System.getClockTime();
    data.update(clock, true);
    Test.assertEqual(clock.min.format("%02d"), data.minutes);
    Test.assertEqual("", data.solarDate);
    Test.assertEqual("", data.heartRate);
    data.invalidateClock();
    data.update(clock, false);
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
