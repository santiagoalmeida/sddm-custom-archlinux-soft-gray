/***********************************************************************/


import QtQuick 2.0
import QtGraphicalEffects 1.0
import SddmComponents 2.0
import QtQuick.Layouts 1.1


Rectangle {
    width: 640
    height: 480

    TextConstants { id: textConstants }

    Connections {
        target: sddm

        function onLoginSucceeded() {
            errorMessage.messageType = "success"
            errorMessage.text = textConstants.loginSucceeded
        }

        function onLoginFailed() {
            errorMessage.messageType = "error"
            errorMessage.text = textConstants.loginFailed
        }
    }

    Repeater {
        model: screenModel
        Background {
            x: geometry.x; y: geometry.y; width: geometry.width; height:geometry.height
            source: config.background
            fillMode: Image.Tile
            onStatusChanged: {
                if (status == Image.Error && source != config.defaultBackground) {
                    source = config.defaultBackground
                }
            }
        }
    }

    Rectangle {
        property variant geometry: screenModel.geometry(screenModel.primary)
        x: geometry.x; y: geometry.y; width: geometry.width; height: geometry.height
        color: "transparent"
        transformOrigin: Item.Top

        // Top Left: Logo and Computer Name
        Row {
            anchors.top: parent.top
            anchors.left: parent.left
            anchors.topMargin: 20
            anchors.leftMargin: 20
            spacing: 10
            z: 50

            Image {
                width: 40
                height: 40
                source: "archlinux.svg"
                fillMode: Image.PreserveAspectFit
            }

            Text {
                text: sddm.hostName || "Arch Linux"
                color: "#ffffff"
                font.pixelSize: 16
                font.bold: true
                anchors.verticalCenter: parent.verticalCenter
                style: Text.Outline
                styleColor: "#40000000"
            }
        }

        // Top Right: Restart and Power Buttons
        Row {
            anchors.top: parent.top
            anchors.right: parent.right
            anchors.topMargin: 20
            anchors.rightMargin: 20
            spacing: 15
            z: 50

            // Restart Button
            Rectangle {
                width: 60
                height: 60
                color: restartButtonMouse.containsMouse ? "#80808080" : "transparent"
                radius: 30
                z: 50
                Behavior on color { ColorAnimation { duration: 150 } }

                Image {
                    anchors.centerIn: parent
                    width: 24
                    height: 24
                    source: "rotate.svg"
                    fillMode: Image.PreserveAspectFit
                }

                MouseArea {
                    id: restartButtonMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    onClicked: sddm.reboot()
                }
            }

            // Power Button
            Rectangle {
                width: 60
                height: 60
                color: powerButtonMouse.containsMouse ? "#80808080" : "transparent"
                radius: 30
                z: 50
                Behavior on color { ColorAnimation { duration: 150 } }

                Image {
                    anchors.centerIn: parent
                    width: 24
                    height: 24
                    source: "power.svg"
                    fillMode: Image.PreserveAspectFit
                }

                MouseArea {
                    id: powerButtonMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    onClicked: sddm.powerOff()
                }
            }
        }

        // Time and Date Display at Top Center
        Column {
            id: timeColumn
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.top: parent.top
            anchors.topMargin: parent.height * 0.15
            spacing: 10
            z: 50

            Text {
                id: timeText
                text: ""
                color: "#ffffff"
                horizontalAlignment: Text.AlignHCenter
                font.pixelSize: 80
                font.bold: true
                style: Text.Outline
                styleColor: "#40000000"
                anchors.horizontalCenter: parent.horizontalCenter

                function updateTime() {
                    text = Qt.formatDateTime(new Date(), "hh:mm")
                }
            }

            Text {
                id: dateText
                text: ""
                color: "#E8F5E9"
                horizontalAlignment: Text.AlignHCenter
                font.pixelSize: 16
                style: Text.Outline
                styleColor: "#26000000"
                anchors.horizontalCenter: parent.horizontalCenter

                function updateDate() {
                    text = Qt.formatDateTime(new Date(), "dddd, d MMM")
                }
            }

            Timer {
                interval: 1000
                running: true
                repeat: true
                onTriggered: timeText.updateTime()
            }

            Timer {
                interval: 60000
                running: true
                repeat: true
                onTriggered: dateText.updateDate()
            }

            Component.onCompleted: {
                timeText.updateTime()
                dateText.updateDate()
            }
        }

        // Login Box - Centered
        Rectangle {
            id: loginBox
            anchors.centerIn: parent
            anchors.verticalCenterOffset: parent.height * 0.05
            width: 300
            height: 350
            color: "#2a2a2a"
            opacity: 0.9
            radius: 16
            border.color: "#444444"
            border.width: 1

            Column {
                id: loginColumn
                anchors.centerIn: parent
                width: parent.width * 0.85
                height: parent.height * 0.9
                spacing: 12

                // User Icon Circle
                Rectangle {
                    anchors.horizontalCenter: parent.horizontalCenter
                    width: 70
                    height: 70
                    radius: 35
                    color: "#3a3a3a"
                    border.color: "#666666"
                    border.width: 2

                    Image {
                        id: userIconLarge
                        anchors.centerIn: parent
                        width: 45
                        height: 45
                        source: "user.svg"
                        fillMode: Image.PreserveAspectFit
                        visible: false
                    }

                    ColorOverlay {
                        anchors.fill: userIconLarge
                        source: userIconLarge
                        color: "#ffffff"
                    }
                }

                // Username Field with Error Indicator
                Row {
                    anchors.horizontalCenter: parent.horizontalCenter
                    width: parent.width
                    spacing: 8
                    height: 40

                    Rectangle {
                        width: parent.width
                        height: 40
                        color: "#1a1a1a"
                        radius: 6
                        border.color: "#444444"
                        border.width: 1

                        Row {
                            anchors.fill: parent
                            anchors.margins: 8
                            spacing: 8
                            anchors.verticalCenter: parent.verticalCenter

                            Image {
                                id: userIconSmall
                                source: "user.svg"
                                width: 20
                                height: 20
                                anchors.verticalCenter: parent.verticalCenter
                                fillMode: Image.PreserveAspectFit
                                visible: false
                            }

                            ColorOverlay {
                                width: 20
                                height: 20
                                anchors.verticalCenter: parent.verticalCenter
                                source: userIconSmall
                                color: "#ffffff"
                            }

                            TextBox {
                                id: name
                                anchors.verticalCenter: parent.verticalCenter
                                width: parent.width - 40
                                text: userModel.lastUser
                                font.pixelSize: 13
                                color: "transparent"
                                textColor: "#E8F5E9"
                                borderColor: "transparent"
                                focusColor: "transparent"
                                hoverColor: "transparent"
                            }
                        }
                    }
                }

                // Password Field with Error Indicator
                Row {
                    anchors.horizontalCenter: parent.horizontalCenter
                    width: parent.width
                    spacing: 8
                    height: 40

                    Rectangle {
                        width: parent.width
                        height: 40
                        color: "#1a1a1a"
                        radius: 6
                        border.color: "#444444"
                        border.width: 1

                        Row {
                            anchors.fill: parent
                            anchors.margins: 8
                            spacing: 8
                            anchors.verticalCenter: parent.verticalCenter

                            Image {
                                id: lockIcon
                                source: "lock.svg"
                                width: 20
                                height: 20
                                anchors.verticalCenter: parent.verticalCenter
                                fillMode: Image.PreserveAspectFit
                                visible: false
                            }

                            ColorOverlay {
                                width: 20
                                height: 20
                                anchors.verticalCenter: parent.verticalCenter
                                source: lockIcon
                                color: "#ffffff"
                            }

                            PasswordBox {
                                id: password
                                anchors.verticalCenter: parent.verticalCenter
                                width: parent.width - 40
                                font.pixelSize: 13
                                color: "transparent"
                                textColor: "#E8F5E9"
                                borderColor: "transparent"
                                focusColor: "transparent"
                                hoverColor: "transparent"

                                Keys.onPressed: {
                                    if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter) {
                                        sddm.login(name.text, password.text, session.index)
                                        event.accepted = true
                                    }
                                }
                            }
                        }
                    }
                }

                // Error Message
                Rectangle {
                    anchors.horizontalCenter: parent.horizontalCenter
                    width: parent.width
                    height: errorMessage.implicitHeight + 8
                    color: errorMessage.messageType === "error" ? "#5a1a1a" : (errorMessage.messageType === "success" ? "#1a3a5a" : "transparent")
                    radius: 6
                    visible: errorMessage.text !== textConstants.prompt

                    Text {
                        id: errorMessage
                        property string messageType: "none"
                        anchors.centerIn: parent
                        text: textConstants.prompt
                        color: messageType === "error" ? "#ff6b6b" : "#6ba3ff"
                        font.pixelSize: 11
                        wrapMode: Text.WordWrap
                        width: parent.width - 10
                        horizontalAlignment: Text.AlignHCenter
                    }
                }

                // Login Button
                Rectangle {
                    anchors.horizontalCenter: parent.horizontalCenter
                    width: parent.width
                    height: 40
                    color: loginButtonMouse.containsMouse ? "#4aacdb" : "#3a99ca"
                    radius: 6
                    border.width: 0
                    Behavior on color { ColorAnimation { duration: 150 } }
                    Behavior on scale { NumberAnimation { duration: 100 } }

                    Text {
                        anchors.centerIn: parent
                        text: textConstants.login
                        color: "#ffffff"
                        font.pixelSize: 13
                        font.bold: true
                    }

                    MouseArea {
                        id: loginButtonMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        onClicked: sddm.login(name.text, password.text, session.currentIndex)
                        onEntered: parent.scale = 1.02
                        onExited: parent.scale = 1
                    }
                }

                Item { height: 5 }

                // Session Selector at Bottom
                Column {
                    anchors.horizontalCenter: parent.horizontalCenter
                    width: parent.width
                    spacing: 5

                    Rectangle {
                        id: sessionDropdownButton
                        anchors.horizontalCenter: parent.horizontalCenter
                        width: parent.width
                        height: 40
                        color: "#1a1a1a"
                        radius: 6
                        border.color: sessionDropdownMouse.containsMouse ? "#555555" : "#444444"
                        border.width: 1
                        Behavior on border.color { ColorAnimation { duration: 150 } }
                        z: 100

                        Row {
                            anchors.fill: parent
                            anchors.margins: 8
                            spacing: 8
                            anchors.verticalCenter: parent.verticalCenter

                            Text {
                                text: textConstants.session
                                color: "#999999"
                                font.pixelSize: 11
                                anchors.verticalCenter: parent.verticalCenter
                                width: 55
                            }

                            Text {
                                id: sessionText
                                text: session.selectedSessionName
                                color: "#E8F5E9"
                                font.pixelSize: 13
                                anchors.verticalCenter: parent.verticalCenter
                                width: parent.width - 95
                                elide: Text.ElideRight
                            }

                            Image {
                                source: "angle-down.png"
                                width: 12
                                height: 12
                                anchors.verticalCenter: parent.verticalCenter
                                fillMode: Image.PreserveAspectFit
                                visible: false
                            }

                            ColorOverlay {
                                width: 12
                                height: 12
                                anchors.verticalCenter: parent.verticalCenter
                                source: Image {
                                    source: "angle-down.png"
                                    fillMode: Image.PreserveAspectFit
                                }
                                color: "#999999"
                            }
                        }

                        MouseArea {
                            id: sessionDropdownMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            onClicked: sessionDropdown.visible = !sessionDropdown.visible
                        }
                    }

                    Rectangle {
                        id: sessionDropdown
                        anchors.horizontalCenter: parent.horizontalCenter
                        width: parent.width
                        height: Math.min(sessionModel.count * 30, 150)
                        color: "#2a2a2a"
                        radius: 6
                        border.color: "#444444"
                        border.width: 1
                        visible: false
                        z: 101
                        clip: true

                        ListView {
                            anchors.fill: parent
                            model: sessionModel
                            delegate: Rectangle {
                                width: parent.width
                                height: 30
                                color: session.currentIndex === index ? "#4a5a6a" : (delegateMouseArea.containsMouse ? "#3a4a5a" : "transparent")
                                Behavior on color { ColorAnimation { duration: 150 } }

                                Text {
                                    text: model.name
                                    color: session.currentIndex === index ? "#ffffff" : "#E8F5E9"
                                    font.pixelSize: 12
                                    font.bold: session.currentIndex === index
                                    anchors.left: parent.left
                                    anchors.leftMargin: 12
                                    anchors.verticalCenter: parent.verticalCenter
                                }

                                MouseArea {
                                    id: delegateMouseArea
                                    anchors.fill: parent
                                    hoverEnabled: true
                                    onClicked: {
                                        session.currentIndex = index
                                        session.selectedSessionName = model.name
                                        sessionDropdown.visible = false
                                    }
                                }
                            }
                        }
                    }
                }

                Item {
                    id: session
                    property int currentIndex: sessionModel.lastIndex
                    property string selectedSessionName: ""
                }
                
                Repeater {
                    model: sessionModel
                    Item {
                        Component.onCompleted: {
                            if (index === session.currentIndex) {
                                session.selectedSessionName = model.name
                            }
                        }
                    }
                }
            }
        }


        Component.onCompleted: {
            if (name.text == "")
                name.focus = true
            else
                password.focus = true
        }
    }
}
