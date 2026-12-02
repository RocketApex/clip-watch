import Clutter from 'gi://Clutter';
import GLib from 'gi://GLib';
import Meta from 'gi://Meta';
import St from 'gi://St';
import {Extension} from 'resource:///org/gnome/shell/extensions/extension.js';
import * as Main from 'resource:///org/gnome/shell/ui/main.js';
import * as PanelMenu from 'resource:///org/gnome/shell/ui/panelMenu.js';
import * as PopupMenu from 'resource:///org/gnome/shell/ui/popupMenu.js';

function formatAge(seconds) {
    if (seconds < 60)
        return `${seconds}s`;
    if (seconds < 3600)
        return `${Math.floor(seconds / 60)}m`;
    if (seconds < 86400)
        return `${Math.floor(seconds / 3600)}h`;
    return `${Math.floor(seconds / 86400)}d`;
}

export default class ClipWatch extends Extension {
    enable() {
        this._button = new PanelMenu.Button(0, 'Clip Watch');
        this._icon = new St.Icon({icon_name: 'edit-paste-symbolic', style_class: 'system-status-icon'});
        const box = new St.BoxLayout({style_class: 'panel-status-menu-box'});
        this._age = new St.Label({y_align: Clutter.ActorAlign.CENTER});
        box.add_child(this._icon);
        box.add_child(this._age);
        this._button.add_child(box);
        this._item = new PopupMenu.PopupMenuItem('', {reactive: false});
        this._button.menu.addMenuItem(this._item);
        this._status = 'Waiting for a clipboard change';
        this._button.menu.connect('open-state-changed', (_menu, open) => {
            this._item.label.text = open ? this._status : '';
        });
        Main.panel.addToStatusArea(this.uuid, this._button);
        this._selection = global.display.get_selection();
        this._handler = this._selection.connect('owner-changed', (_selection, type, owner) => {
            if (type !== Meta.SelectionType.SELECTION_CLIPBOARD)
                return;

            const request = {};
            this._request = request;
            this._resetIndicator();
            this._setStatus(owner ? 'Reading clipboard…' : 'Clipboard empty');
            if (!owner)
                return;

            St.Clipboard.get_default().get_text(St.ClipboardType.CLIPBOARD, (_clipboard, text) => {
                if (this._request !== request)
                    return;
                if (!text) {
                    this._setStatus('No readable text');
                    return;
                }
                const preview = text.slice(0, 80).replace(/\s+/gu, ' ');
                this._setStatus(preview + (text.length > 80 ? '…' : ''));
                this._icon.icon_name = 'emblem-ok-symbolic';
                const readyAt = GLib.get_monotonic_time();
                this._age.text = '0s';
                this._timer = GLib.timeout_add(GLib.PRIORITY_DEFAULT, 1000, () => {
                    const seconds = Math.floor((GLib.get_monotonic_time() - readyAt) / 1_000_000);
                    this._age.text = formatAge(seconds);
                    if (seconds >= 2)
                        this._icon.icon_name = 'edit-paste-symbolic';
                    return GLib.SOURCE_CONTINUE;
                });
            });
        });
    }

    _setStatus(status) {
        this._status = status;
        if (this._button.menu.isOpen)
            this._item.label.text = status;
    }

    _resetIndicator() {
        if (this._timer) {
            GLib.Source.remove(this._timer);
            this._timer = 0;
        }
        this._age.text = '';
        this._icon.icon_name = 'edit-paste-symbolic';
    }

    disable() {
        this._selection.disconnect(this._handler);
        this._request = null;
        this._resetIndicator();
        this._button.destroy();
        this._button = this._item = this._icon = this._age = this._selection = null;
        this._status = '';
    }
}
