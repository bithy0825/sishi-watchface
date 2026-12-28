import Toybox.ActivityMonitor;
import Toybox.Lang;
import Toybox.SensorHistory;

//! Latest body metrics and current-day activity totals.
module BodyData {
    function snapshot() as Dictionary {
        var activity = ActivityMonitor.getInfo();
        var heartRate = null as Number?;
        var iterator = ActivityMonitor.getHeartRateHistory(1, true);
        var sample = iterator.next();
        if (sample != null) {
            var rate = sample.heartRate;
            if (rate != ActivityMonitor.INVALID_HR_SAMPLE) { heartRate = rate; }
        }

        var bodyBattery = null as Number?;
        if ((Toybox has :SensorHistory) && (SensorHistory has :getBodyBatteryHistory)) {
            var bodyIterator = SensorHistory.getBodyBatteryHistory({
                :period => 1,
                :order => SensorHistory.ORDER_NEWEST_FIRST
            });
            var bodySample = bodyIterator.next();
            if (bodySample != null) {
                var value = bodySample.data;
                if (value != null) { bodyBattery = value.toNumber(); }
            }
        }

        return {
            :heartRateBpm => heartRate,
            :steps => activity.steps,
            :goal => activity.stepGoal,
            :caloriesKcal => activity.calories,
            :bodyBattery => bodyBattery
        };
    }
}
