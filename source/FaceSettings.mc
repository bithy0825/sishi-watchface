import Toybox.Application.Properties;
import Toybox.Lang;
import Toybox.WatchUi;

//! Shared by the on-device menu and Connect IQ app settings. No property reads per frame.
module FaceSettings {
    var theme as Number = 0;
    var seconds as Boolean = true;
    var alwaysOn as Boolean = true;
    var accent as Number = 0xD4B47A;
    var rule as Number = 0xA18555;
    var muted as Number = 0x54462F;

    function reload() as Void {
        var selected = Properties.getValue("Theme") as Number;
        theme = (selected == 1 || selected == 2) ? selected : 0;
        seconds = Properties.getValue("Seconds") as Boolean;
        alwaysOn = Properties.getValue("AlwaysOn") as Boolean;
        switch (theme) {
            case 1:
                accent = 0x99D5BB;
                rule = 0x679D88;
                muted = 0x355147;
                break;
            case 2:
                accent = 0xCDDBE7;
                rule = 0x889FB1;
                muted = 0x404F59;
                break;
            default:
                accent = 0xD4B47A;
                rule = 0xA18555;
                muted = 0x54462F;
        }
    }

    function themeName() as ResourceId {
        if (theme == 1) { return $.Rez.Strings.Jade; }
        if (theme == 2) { return $.Rez.Strings.Moon; }
        return $.Rez.Strings.Gold;
    }
}

class FaceSettingsDelegate extends WatchUi.Menu2InputDelegate {
    function initialize() {
        Menu2InputDelegate.initialize();
    }

    function onSelect(item as WatchUi.MenuItem) as Void {
        var id = item.getId();
        if (id == :theme) {
            Properties.setValue("Theme", (FaceSettings.theme + 1) % 3);
            FaceSettings.reload();
            item.setSubLabel(FaceSettings.themeName());
        } else if (item instanceof WatchUi.ToggleMenuItem) {
            Properties.setValue(id as String, item.isEnabled());
            FaceSettings.reload();
        }
        WatchUi.requestUpdate();
    }
}
