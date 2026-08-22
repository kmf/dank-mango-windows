import QtQuick
import Quickshell
import qs.Common
import qs.Services

QtObject {
    id: root

    property var pluginService: null
    property string trigger: "!"

    signal itemsChanged

    Component.onCompleted: {
        if (pluginService)
            trigger = pluginService.loadPluginData("mangoWindows", "trigger", "!");
    }

    property Connections mangoConnections: Connections {
        target: MangoService

        function onWindowsChanged() {
            root.itemsChanged();
        }

        function onStateChanged() {
            root.itemsChanged();
        }
    }

    function getItems(query) {
        if (!CompositorService.isMango || !MangoService.available)
            return [];

        const windows = MangoService.windows || [];
        const lowerQuery = query ? query.toLowerCase().trim() : "";
        const items = [];

        for (const window of windows) {
            if (window.id === undefined || window.id === null)
                continue;

            const appId = window.appid || "";
            const title = window.title || "";
            if (!appId && !title)
                continue;

            const tags = Array.isArray(window.tags) ? window.tags.slice().sort((a, b) => a - b) : [];
            const tagLabel = formatTags(tags);
            const monitor = window.monitor || "";
            const stateLabel = formatState(window);
            const displayName = title || appId;
            const details = [];

            if (appId && title)
                details.push(appId);
            if (tagLabel)
                details.push(tagLabel);
            if (monitor)
                details.push(monitor);
            if (stateLabel)
                details.push(stateLabel);

            const searchText = `${appId} ${title} ${tagLabel} ${monitor} ${stateLabel}`.toLowerCase();
            if (lowerQuery && !searchText.includes(lowerQuery))
                continue;

            let icon = appId || "material:tab";
            if (appId) {
                const desktopEntry = DesktopEntries.heuristicLookup(appId);
                if (desktopEntry?.icon)
                    icon = desktopEntry.icon;
            }

            const output = MangoService.outputs?.[monitor];
            items.push({
                name: displayName,
                icon: icon,
                comment: details.join(" • "),
                action: `focus:${window.id}`,
                categories: ["Mango Windows"],
                _isFocused: !!window.is_focused,
                _monitorX: output?.x ?? 999999,
                _monitorY: output?.y ?? 999999,
                _tagIndex: tags.length > 0 ? tags[0] : 999,
                _windowId: window.id
            });
        }

        items.sort((a, b) => {
            if (a._isFocused !== b._isFocused)
                return a._isFocused ? -1 : 1;
            if (a._monitorX !== b._monitorX)
                return a._monitorX - b._monitorX;
            if (a._monitorY !== b._monitorY)
                return a._monitorY - b._monitorY;
            if (a._tagIndex !== b._tagIndex)
                return a._tagIndex - b._tagIndex;
            const byName = a.name.localeCompare(b.name);
            return byName !== 0 ? byName : a._windowId - b._windowId;
        });

        return items;
    }

    function formatTags(tags) {
        if (!tags || tags.length === 0)
            return "";
        return (tags.length === 1 ? "Tag " : "Tags ") + tags.join(", ");
    }

    function formatState(window) {
        const states = [];
        if (window.is_minimized)
            states.push("Minimized");
        else if (window.is_namedscratchpad || window.is_scratchpad)
            states.push("Scratchpad");
        if (window.is_urgent)
            states.push("Urgent");
        return states.join(", ");
    }

    function executeItem(item) {
        if (!item?.action)
            return;

        const separator = item.action.indexOf(":");
        if (separator < 0) {
            showToast("Unknown action: " + item.action, true);
            return;
        }

        const actionType = item.action.slice(0, separator);
        const actionData = item.action.slice(separator + 1);
        if (actionType === "focus") {
            focusWindow(Number(actionData));
            return;
        }
        showToast("Unknown action: " + actionType, true);
    }

    function focusWindow(windowId) {
        if (!CompositorService.isMango || !MangoService.available) {
            showToast("This plugin only works on MangoWC", true);
            return;
        }
        if (!Number.isInteger(windowId) || windowId < 1) {
            showToast("Invalid window ID", true);
            return;
        }

        const window = (MangoService.windows || []).find(candidate => candidate.id === windowId);
        if (!window) {
            showToast("Window not found", true);
            return;
        }

        MangoService.dispatch(`focusid client,${windowId}`, reply => {
            try {
                if (JSON.parse(reply).success === true)
                    return;
            } catch (error) {}
            root.showToast("Failed to focus window", true);
        });
    }

    function showToast(message, error) {
        if (typeof ToastService === "undefined")
            return;
        if (error)
            ToastService.showError("Mango Windows", message);
        else
            ToastService.showInfo("Mango Windows", message);
    }

    onTriggerChanged: {
        if (pluginService)
            pluginService.savePluginData("mangoWindows", "trigger", trigger);
    }
}
