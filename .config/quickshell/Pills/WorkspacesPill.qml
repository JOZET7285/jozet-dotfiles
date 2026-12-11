import QtQuick
import "../Components"
import "../Modules/Workspaces"

BasePill {
    id: workspacesPill

    popupId: "workspace"
    hoverScale: 1.0
    hoverOffsetY: 0

    WorkspaceDots {
        monitorName: workspacesPill.monitorName
    }
}