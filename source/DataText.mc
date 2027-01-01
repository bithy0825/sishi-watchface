import Toybox.Lang;
import Toybox.Math;

//! Consistent text formatting; missing values always become --.
module DataText {
    // Shared by clock, seconds and calendar; no per-frame format allocation.
    const TWO_DIGITS as Array<String> = [
        "00", "01", "02", "03", "04", "05", "06", "07", "08", "09",
        "10", "11", "12", "13", "14", "15", "16", "17", "18", "19",
        "20", "21", "22", "23", "24", "25", "26", "27", "28", "29",
        "30", "31", "32", "33", "34", "35", "36", "37", "38", "39",
        "40", "41", "42", "43", "44", "45", "46", "47", "48", "49",
        "50", "51", "52", "53", "54", "55", "56", "57", "58", "59"
    ];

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
