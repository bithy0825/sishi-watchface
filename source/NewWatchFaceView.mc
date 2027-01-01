import Toybox.Graphics;
import Toybox.Lang;
import Toybox.Time;
import Toybox.WatchUi;

//! Venu 4 41 mm: all positions and glyphs are authored at 390 x 390.
class NewWatchFaceView extends WatchUi.WatchFace {
    private const PAPER = 0xF2E8CF;
    private const IVORY = 0xFFF3DC;
    private const CENTER = Graphics.TEXT_JUSTIFY_CENTER;
    private var _data as FaceData;
    private var _sleeping as Boolean = false;
    private var _clock as FontResource;
    private var _calendar as FontResource;
    private var _seal as FontResource;
    private var _metrics as FontResource;
    private var _fine as FontResource;
    private var _temperature as FontResource;
    private var _art as FontResource;
    private var _stamp as BitmapResource;

    function initialize() {
        WatchFace.initialize();
        _data = new FaceData();
        _clock = WatchUi.loadResource($.Rez.Fonts.Clock) as FontResource;
        _calendar = WatchUi.loadResource($.Rez.Fonts.Calendar) as FontResource;
        _seal = WatchUi.loadResource($.Rez.Fonts.Seal) as FontResource;
        _metrics = WatchUi.loadResource($.Rez.Fonts.Metrics) as FontResource;
        _fine = WatchUi.loadResource($.Rez.Fonts.Fine) as FontResource;
        _temperature = WatchUi.loadResource($.Rez.Fonts.Temperature) as FontResource;
        _art = WatchUi.loadResource($.Rez.Fonts.Ornaments) as FontResource;
        _stamp = WatchUi.loadResource($.Rez.Drawables.Stamp) as BitmapResource;
        FaceSettings.reload();
    }

    function onEnterSleep() as Void {
        _sleeping = true;
    }

    function onExitSleep() as Void {
        _sleeping = false;
        _data.invalidateClock();
    }

    function onShow() as Void {
        _data.invalidateClock();
    }

    function onUpdate(dc as Graphics.Dc) as Void {
        dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_BLACK);
        dc.clear();
        if (_sleeping && !FaceSettings.alwaysOn) { return; }
        var now = Time.now();
        _data.update(now, _sleeping);
        if (_sleeping) {
            // Non-overlapping 74 px bands: no continuously illuminated pixels.
            drawClock(dc, _data.evenMinute ? 152 : 238, 0x716B60, 0x716B60);
            return;
        }
        drawHeader(dc);
        drawClock(dc, 194, IVORY, FaceSettings.accent);
        drawStampAndPeriod(dc, _data.second);
        drawActivity(dc);
    }

    private function drawClock(dc as Graphics.Dc, y as Number, ink as Number, dots as Number) as Void {
        dc.setColor(ink, Graphics.COLOR_TRANSPARENT);
        dc.drawText(136, y - 37, _clock, _data.hours, CENTER);
        dc.drawText(256, y - 37, _clock, _data.minutes, CENTER);
        dc.setColor(dots, Graphics.COLOR_TRANSPARENT);
        dc.drawText(196, y - 20, _art, ":", CENTER);
    }

    private function drawHeader(dc as Graphics.Dc) as Void {
        dc.setColor(FaceSettings.accent, Graphics.COLOR_TRANSPARENT);
        dc.drawText(102, 30, _art, "电", CENTER);
        dc.drawText(143, 41, _art, _data.weatherIcon, CENTER);
        dc.drawText(297, 114, _calendar, _data.lunarDate, CENTER);
        dc.setColor(PAPER, Graphics.COLOR_TRANSPARENT);
        dc.drawText(102, 61, _metrics, _data.battery, CENTER);
        dc.drawText(195, 45, _temperature, _data.temperature, CENTER);
        dc.drawText(270, 42, _fine, _data.rangeText, CENTER);
        dc.drawText(270, 64, _fine, _data.wind, CENTER);
        dc.drawText(135, 114, _calendar, _data.solarDate, CENTER);
        dc.setColor(FaceSettings.rule, Graphics.COLOR_TRANSPARENT);
        dc.drawText(195, 76, _art, "线", CENTER);
        dc.drawLine(238, 118, 238, 132);
        dc.setColor(0xC9563E, Graphics.COLOR_TRANSPARENT);
        dc.drawText(195, 76, _art, "点", CENTER);
    }

    private function drawStampAndPeriod(dc as Graphics.Dc, second as Number) as Void {
        dc.drawBitmap(27, 150, _stamp);
        dc.setColor(IVORY, Graphics.COLOR_TRANSPARENT);
        dc.drawText(51, 161, _seal, _data.termTop, CENTER);
        dc.drawText(51, 196, _seal, _data.termBottom, CENTER);
        dc.setColor(FaceSettings.accent, Graphics.COLOR_TRANSPARENT);
        dc.drawText(342, FaceSettings.seconds ? 162 : 179, _seal, _data.period, CENTER);
        if (FaceSettings.seconds) {
            dc.setColor(FaceSettings.rule, Graphics.COLOR_TRANSPARENT);
            dc.drawLine(327, 196, 357, 196);
            dc.setColor(PAPER, Graphics.COLOR_TRANSPARENT);
            dc.drawText(342, 203, _metrics, DataText.TWO_DIGITS[second], CENTER);
        }
    }

    private function drawActivity(dc as Graphics.Dc) as Void {
        dc.setColor(FaceSettings.rule, Graphics.COLOR_TRANSPARENT);
        dc.fillCircle(122, 264, 1);
        dc.fillCircle(195, 264, 1);
        dc.fillCircle(268, 264, 1);
        if (_data.progress < 188) {
            dc.setColor(FaceSettings.muted, Graphics.COLOR_TRANSPARENT);
            dc.drawText(88, 284, _art, "回", Graphics.TEXT_JUSTIFY_LEFT);
        }
        dc.setColor(FaceSettings.accent, Graphics.COLOR_TRANSPARENT);
        if (_data.progress == 188) {
            dc.drawText(88, 284, _art, "回", Graphics.TEXT_JUSTIFY_LEFT);
        } else if (_data.progress > 0) {
            dc.setClip(88, 296, _data.progress, 16);
            dc.drawText(88, 284, _art, "回", Graphics.TEXT_JUSTIFY_LEFT);
            dc.clearClip();
        }
        dc.drawText(85, 249, _seal, _data.pillars[0], CENTER);
        dc.drawText(158, 249, _seal, _data.pillars[1], CENTER);
        dc.drawText(305, 249, _seal, _data.pillars[3], CENTER);
        dc.drawText(68, 284, _art, "步", CENTER);
        dc.drawText(92, 316, _art, "心", CENTER);
        dc.drawText(157, 316, _art, "火", CENTER);
        dc.drawText(266, 316, _art, "气", CENTER);
        dc.setColor(PAPER, Graphics.COLOR_TRANSPARENT);
        // 年 · 月 · 日 · 时 — distinguish the day from the solar year.
        dc.drawText(232, 249, _seal, _data.pillars[2], CENTER);
        dc.drawText(310, _data.compactSteps ? 295 : 292,
            _data.compactSteps ? _fine : _metrics, _data.steps, CENTER);
        dc.drawText(122, 324, _metrics, _data.heartRate, CENTER);
        dc.drawText(210, _data.compactCalories ? 327 : 324,
            _data.compactCalories ? _fine : _metrics, _data.calories, CENTER);
        dc.drawText(295, 324, _metrics, _data.energy, CENTER);
    }
}
