import Meta from 'gi://Meta';
import Shell from 'gi://Shell';

import {Extension} from 'resource:///org/gnome/shell/extensions/extension.js';
import * as Main from 'resource:///org/gnome/shell/ui/main.js';

// To add a launcher, add a line here, a key with the same name in
// /usr/share/glib-2.0/schemas/io.github.birdietx.bluebird.launchers.gschema.xml, and a row in
// /usr/share/gnome-control-center/keybindings/50-bluebird-launchers.xml.
const LAUNCHERS = {
    'launch-ghostty': 'com.mitchellh.ghostty.desktop',
};

export default class BluebirdLaunchers extends Extension {
    enable() {
        this._settings = this.getSettings();
        for (const [key, id] of Object.entries(LAUNCHERS)) {
            Main.wm.addKeybinding(key, this._settings,
                Meta.KeyBindingFlags.IGNORE_AUTOREPEAT,
                Shell.ActionMode.NORMAL | Shell.ActionMode.OVERVIEW,
                () => {
                    const app = Shell.AppSystem.get_default().lookup_app(id);
                    if (!app) {
                        Main.notifyError('Application not found', id);
                        return;
                    }
                    Main.overview.hide();
                    app.open_new_window(-1);
                });
        }
    }

    disable() {
        for (const key of Object.keys(LAUNCHERS))
            Main.wm.removeKeybinding(key);
        this._settings = null;
    }
}
