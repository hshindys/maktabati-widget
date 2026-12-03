import QtQuick
import Ryoku.PluginKit
import Ryoku.PluginKit.Singletons

// Maktabati desktop tile: a read-only summary of the local library database.
Item {
    id: root

    property var pluginApi
    property var screen
    property bool active: true
    property string density: "compact"
    property real s: 1
    property real widthBudget: 320

    readonly property var service: pluginApi ? pluginApi.mainInstance : null

    implicitWidth: widthBudget > 0 ? widthBudget : 320 * s
    implicitHeight: card.implicitHeight

    Card {
        id: card
        s: root.s
        width: root.implicitWidth
        border.color: "#3d484d"

        Column {
            width: parent.width
            spacing: 9 * root.s

            // Header: title and status indicator
            Row {
                width: parent.width
                spacing: 6 * root.s
                Text {
                    text: "مكتبتي  ·  MAKTABATI"
                    color: Theme.bright
                    font.family: Theme.font
                    font.pixelSize: 12 * root.s
                    font.weight: Font.DemiBold
                    verticalAlignment: Text.AlignVCenter
                }
                Text {
                    text: service && service.errorText !== "" ? "offline" : "local"
                    color: service && service.errorText !== "" ? Theme.verm : Theme.dim
                    font.family: Theme.font
                    font.pixelSize: 9 * root.s
                    horizontalAlignment: Text.AlignRight
                    verticalAlignment: Text.AlignVCenter
                }
            }

            // Stats grid (2x2)
            Grid {
                width: parent.width
                columns: 2
                spacing: 6 * root.s
                Repeater {
                    model: [
                        { label: "الكتب Books", value: service ? service.total : 0 },
                        { label: "أقرأ الآن Reading", value: service ? service.reading : 0 },
                        { label: "منتهية Finished", value: service ? service.finished : 0 },
                        { label: "صفحات Pages", value: service ? service.pages : 0 }
                    ]
                    delegate: Rectangle {
                        width: (parent.width - 26 * root.s - 6 * root.s) / 2
                        height: 44 * root.s
                        radius: 8 * root.s
                        color: Theme.panelTop
                        border.width: 1
                        border.color: "#3d484d"
                        // label
                        Text {
                            anchors.left: parent.left
                            anchors.top: parent.top
                            anchors.leftMargin: 9 * root.s
                            anchors.topMargin: 5 * root.s
                            text: modelData.label
                            color: Theme.dim
                            font.family: Theme.font
                            font.pixelSize: 9 * root.s
                        }
                        // value
                        Text {
                            anchors.right: parent.right
                            anchors.bottom: parent.bottom
                            anchors.leftMargin: 9 * root.s
                            anchors.bottomMargin: 4 * root.s
                            text: modelData.value
                            color: Theme.bright
                            font.family: Theme.font
                            font.pixelSize: 17 * root.s
                            font.weight: Font.Bold
                        }
                    }
                }
            }

            // Streak row
            Grid {
                width: parent.width
                columns: 2
                spacing: 6 * root.s
                Text {
                    text: "سلسلة القراءة · streak"
                    color: Theme.dim
                    font.family: Theme.font
                    font.pixelSize: 10 * root.s
                }
                Text {
                    text: service ? service.streak + " days" : "0 days"
                    color: Theme.accent
                    font.family: Theme.font
                    font.pixelSize: 11 * root.s
                    font.weight: Font.DemiBold
                }
            }

            // Error message
            Text {
                width: parent.width
                text: service && service.errorText !== "" ? service.errorText
                    : (service && service.ready && service.total === 0
                        ? "Library empty — add a book in Maktabati" : "")
                visible: text !== ""
                color: Theme.dim
                font.family: Theme.font
                font.pixelSize: 10 * root.s
                wrapMode: Text.Wrap
                maximumLineCount: 2
            }

            // Arabic quotes of the moment: a window of three, rotates every 4 hours
            Rectangle {
                id: quoteCard
                width: parent.width
                height: quoteCol.implicitHeight + 14 * root.s
                radius: 6 * root.s
                color: Theme.tileBg
                border.width: 1
                border.color: "#3d484d"
                visible: service && service.quoteWindow.length > 0

                Column {
                    id: quoteCol
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.top: parent.top
                    anchors.margins: 7 * root.s
                    spacing: 7 * root.s

                    Repeater {
                        model: service ? service.quoteWindow : []
                        delegate: Column {
                            width: quoteCol.width
                            spacing: 3 * root.s

                            Text {
                                width: parent.width
                                text: modelData.text
                                color: Theme.bright
                                font.family: Theme.font
                                font.pixelSize: 11 * root.s
                                font.weight: Font.DemiBold
                                horizontalAlignment: Text.AlignRight
                                wrapMode: Text.Wrap
                                maximumLineCount: 3
                                elide: Text.ElideRight
                            }

                            Text {
                                width: parent.width
                                text: modelData.source
                                color: Theme.dim
                                font.family: Theme.font
                                font.pixelSize: 8.5 * root.s
                                horizontalAlignment: Text.AlignRight
                                elide: Text.ElideRight
                            }
                        }
                    }

                    Text {
                        width: parent.width
                        text: service
                            ? (service.curQuoteIndex >= 0
                                ? "‹ " + (service.curQuoteIndex + 1) + "–"
                                    + (service.quoteWindow.length > 0
                                        ? ((service.curQuoteIndex + service.quoteWindow.length - 1) % service.quotes.length + 1)
                                        : (service.curQuoteIndex + 1))
                                    + " / " + service.quotes.length + " ›"
                                : "")
                            : ""
                        color: Theme.dim
                        font.family: Theme.font
                        font.pixelSize: 9 * root.s
                        horizontalAlignment: Text.AlignRight
                    }
                }
            }
        }
    }
}
