import Toybox.Lang;
import Toybox.Weather;

//! Current weather snapshot and display-safe wind direction mapping.
module EnvironmentData {
    function snapshot() as Dictionary {
        var current = Weather.getCurrentConditions();
        if (current == null) {
            return {
                :condition => null,
                :temperatureC => null,
                :highTemperatureC => null,
                :lowTemperatureC => null,
                :windSpeedMps => null,
                :windDirectionDeg => null
            };
        }
        return {
            :condition => current.condition,
            :temperatureC => current.temperature,
            :highTemperatureC => current.highTemperature,
            :lowTemperatureC => current.lowTemperature,
            :windSpeedMps => current.windSpeed,
            :windDirectionDeg => current.windBearing
        };
    }

    function directionText(bearing as Number?) as String {
        if (bearing == null) { return "--"; }
        var names = ["北", "東北", "東", "東南", "南", "西南", "西", "西北"];
        var normalized = (bearing % 360 + 360) % 360;
        return names[((normalized + 22.5) / 45).toNumber() % 8];
    }

    function conditionIcon(condition as Number?) as String {
        if (condition == null) { return "云"; }
        switch (condition) {
            case Weather.CONDITION_CLEAR:
            case Weather.CONDITION_PARTLY_CLEAR:
            case Weather.CONDITION_MOSTLY_CLEAR:
            case Weather.CONDITION_FAIR:
            case Weather.CONDITION_THIN_CLOUDS:
                return "晴";
            case Weather.CONDITION_PARTLY_CLOUDY:
            case Weather.CONDITION_MOSTLY_CLOUDY:
                return "阳";
            case Weather.CONDITION_THUNDERSTORMS:
            case Weather.CONDITION_SCATTERED_THUNDERSTORMS:
            case Weather.CONDITION_CHANCE_OF_THUNDERSTORMS:
                return "雷";
            case Weather.CONDITION_WINDY:
            case Weather.CONDITION_TORNADO:
            case Weather.CONDITION_SQUALL:
            case Weather.CONDITION_HURRICANE:
            case Weather.CONDITION_TROPICAL_STORM:
                return "风";
            case Weather.CONDITION_FOG:
            case Weather.CONDITION_HAZY:
            case Weather.CONDITION_MIST:
            case Weather.CONDITION_DUST:
            case Weather.CONDITION_SMOKE:
            case Weather.CONDITION_SAND:
            case Weather.CONDITION_SANDSTORM:
            case Weather.CONDITION_VOLCANIC_ASH:
            case Weather.CONDITION_HAZE:
                return "雾";
            case Weather.CONDITION_SNOW:
            case Weather.CONDITION_WINTRY_MIX:
            case Weather.CONDITION_HAIL:
            case Weather.CONDITION_LIGHT_SNOW:
            case Weather.CONDITION_HEAVY_SNOW:
            case Weather.CONDITION_CHANCE_OF_SNOW:
            case Weather.CONDITION_FLURRIES:
            case Weather.CONDITION_FREEZING_RAIN:
            case Weather.CONDITION_SLEET:
            case Weather.CONDITION_ICE_SNOW:
            case Weather.CONDITION_ICE:
                return "雪";
            case Weather.CONDITION_CLOUDY:
                return "云";
            case Weather.CONDITION_RAIN:
            case Weather.CONDITION_SCATTERED_SHOWERS:
            case Weather.CONDITION_UNKNOWN_PRECIPITATION:
            case Weather.CONDITION_LIGHT_RAIN:
            case Weather.CONDITION_HEAVY_RAIN:
            case Weather.CONDITION_LIGHT_RAIN_SNOW:
            case Weather.CONDITION_HEAVY_RAIN_SNOW:
            case Weather.CONDITION_RAIN_SNOW:
            case Weather.CONDITION_LIGHT_SHOWERS:
            case Weather.CONDITION_SHOWERS:
            case Weather.CONDITION_HEAVY_SHOWERS:
            case Weather.CONDITION_CHANCE_OF_SHOWERS:
            case Weather.CONDITION_DRIZZLE:
            case Weather.CONDITION_CHANCE_OF_RAIN_SNOW:
            case Weather.CONDITION_CLOUDY_CHANCE_OF_RAIN:
            case Weather.CONDITION_CLOUDY_CHANCE_OF_RAIN_SNOW:
                return "雨";
            default:
                return "云";
        }
    }
}
