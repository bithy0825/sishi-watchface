import Toybox.ActivityMonitor;
import Toybox.Lang;
import Toybox.SensorHistory;

//! Only request the most recent sample; never scan the full history on wake.
module BodyData {
    function heartRate() as Number? {
        var sample = ActivityMonitor.getHeartRateHistory(1, true).next();
        if (sample == null || sample.heartRate == ActivityMonitor.INVALID_HR_SAMPLE) { return null; }
        return sample.heartRate;
    }

    function bodyBattery() as Number? {
        if (!(Toybox has :SensorHistory) || !(SensorHistory has :getBodyBatteryHistory)) { return null; }
        var sample = SensorHistory.getBodyBatteryHistory({
            :period => 1,
            :order => SensorHistory.ORDER_NEWEST_FIRST
        }).next();
        if (sample == null) { return null; }
        var value = sample.data;
        return value == null ? null : value.toNumber();
    }
}
