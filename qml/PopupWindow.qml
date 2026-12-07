import QtQuick
import QtQuick.Layouts
import QtQuick.Effects
import ClaudeUsage

// Frameless, translucent, rounded popup that closes when it loses focus unless
// pinned. Children are laid out in a padded column; drag empty space to move it.
Window {
    id: root

    default property alias content: body.data
    property int panelWidth: 300
    property int padding: 16
    property bool pinned: false
    readonly property int shadowMargin: 14

    // The size always follows the content. The min/max hints tell the window
    // manager it is fixed, and if it is resized anyway (e.g. mutter squeezing
    // windows onto a placeholder screen while monitors sleep) it is restored.
    readonly property int wantedWidth: panelWidth + 2 * shadowMargin
    readonly property int wantedHeight: panel.implicitHeight + 2 * shadowMargin

    width: wantedWidth
    height: wantedHeight
    minimumWidth: wantedWidth
    maximumWidth: wantedWidth
    minimumHeight: wantedHeight
    maximumHeight: wantedHeight

    function restoreSize() {
        if (width !== wantedWidth)
            width = Qt.binding(() => wantedWidth)
        if (height !== wantedHeight)
            height = Qt.binding(() => wantedHeight)
    }
    onHeightChanged: if (height !== wantedHeight) Qt.callLater(restoreSize)

    // Grow and shrink towards the left so the popup stays against the tray corner.
    property int previousWidth: width
    onWidthChanged: {
        if (visible)
            x += previousWidth - width
        previousWidth = width
        if (width !== wantedWidth)
            Qt.callLater(restoreSize)
    }
    flags: Qt.Tool | Qt.FramelessWindowHint | Qt.WindowStaysOnTopHint | Qt.NoDropShadowWindowHint
    color: "transparent"
    title: "Claude Usage"
    visible: false

    onActiveChanged: if (!active && visible && !pinned) hide()

    MultiEffect {
        source: panel
        anchors.fill: panel
        shadowEnabled: true
        shadowColor: "#000000"
        shadowOpacity: Theme.dark ? 0.55 : 0.22
        shadowBlur: 0.8
        shadowVerticalOffset: 3
    }

    Rectangle {
        id: panel

        x: root.shadowMargin
        y: root.shadowMargin
        width: root.panelWidth
        implicitHeight: body.implicitHeight + 2 * root.padding
        height: implicitHeight
        radius: 16
        color: Theme.surface
        border.color: Theme.border
        border.width: 1

        focus: true
        Keys.onEscapePressed: root.hide()

        DragHandler {
            target: null
            onActiveChanged: if (active) root.startSystemMove()
        }

        ColumnLayout {
            id: body
            anchors.fill: parent
            anchors.margins: root.padding
            spacing: 12
        }
    }
}
