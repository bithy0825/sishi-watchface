import Toybox.Lang;
import Toybox.Math;

//! Consistent text formatting; missing values always become --.
module DataText {
    function temperature(value as Numeric?) as String {
        return integer(value) + "°";
    }

    function highLow(high as Numeric?, low as Numeric?) as String {
        return temperature(high) + " / " + temperature(low);
    }

    function windSpeed(value as Float?) as String {
        return value == null ? "-- m/s" : value.format("%.1f") + " m/s";
    }

    function integer(value as Numeric?) as String {
        return value == null ? "--" : Math.round(value).toNumber().toString();
    }

    function percent(value as Numeric?) as String {
        return value == null ? "--" : integer(value) + "%";
    }

    function calories(value as Numeric?) as String {
        return integer(value) + " kcal";
    }
}
