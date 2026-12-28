import Toybox.Application;
import Toybox.Lang;
import Toybox.WatchUi;

class NewWatchFaceApp extends Application.AppBase {
    function initialize() {
        AppBase.initialize();
    }

    function getInitialView() as [Views] or [Views, InputDelegates] {
        return [new NewWatchFaceView()];
    }

    function onSettingsChanged() as Void {
        FaceSettings.reload();
        WatchUi.requestUpdate();
    }

    function getSettingsView() as [Views] or [Views, InputDelegates] or Null {
        FaceSettings.reload();
        var menu = new WatchUi.Menu2({:title => $.Rez.Strings.appName});
        menu.addItem(new WatchUi.MenuItem($.Rez.Strings.ThemeTitle, FaceSettings.themeName(), :theme, null));
        menu.addItem(new WatchUi.ToggleMenuItem($.Rez.Strings.SecondsTitle, null, "Seconds", FaceSettings.seconds, null));
        menu.addItem(new WatchUi.ToggleMenuItem($.Rez.Strings.AlwaysOnTitle, null, "AlwaysOn", FaceSettings.alwaysOn, null));
        return [menu, new FaceSettingsDelegate()];
    }
}
