pragma Singleton
import Quickshell

Singleton {
    readonly property var bottomPopups:
        ["clock", "event", "agenda", "clipboard", "notification", "wallpaper"]

    property var openBySlot: ({})

    function slotOf(id)       { return bottomPopups.indexOf(id) !== -1 ? "bottom" : "main" }
    function isOpen(id, mon)  { return openBySlot[mon + ":" + slotOf(id)] === id }
    function open(id, mon)    { setSlot(mon + ":" + slotOf(id), id) }
    function close(id, mon)   { if (isOpen(id, mon)) setSlot(mon + ":" + slotOf(id), "") }
    function toggle(id, mon)  { isOpen(id, mon) ? close(id, mon) : open(id, mon) }

    function setSlot(key, id) {
        const next = Object.assign({}, openBySlot)
        next[key] = id
        openBySlot = next
    }
}