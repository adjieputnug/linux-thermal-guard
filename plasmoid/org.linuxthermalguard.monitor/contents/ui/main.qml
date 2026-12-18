import QtQuick
import QtQuick.Layouts
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.plasmoid
import org.kde.plasma.components as PlasmaComponents
import org.kde.kirigami as Kirigami

PlasmoidItem {
    id: root

    Plasmoid.backgroundHints: PlasmaCore.Types.NoBackground | PlasmaCore.Types.ConfigurableBackground

    property bool inPanel: Plasmoid.formFactor === PlasmaCore.Types.Horizontal || Plasmoid.formFactor === PlasmaCore.Types.Vertical
    property string statusUrl: "http://127.0.0.1:47321/status.json"
    property string logsUrl: "http://127.0.0.1:47321/logs"
    property string logsText: "Loading logs..."
    property double cpuTempValue: -1
    property string cpuTempText: "--°C"
    property string cpuPowerText: ""
    property bool hasCpuPower: false
    property string gpuTempText: ""
    property string nvmeTempText: ""
    property string fanRpmText: ""
    property string batteryText: ""
    property string chargerText: ""
    property string powerText: ""
    property bool hasGpu: false
    property bool hasNvme: false
    property bool hasFan: false
    property bool hasBattery: false
    property bool hasCharger: false
    property bool hasPower: false
    property bool hasEpp: false
    property string guardState: "UNKNOWN"
    property string powerProfile: "--"
    property string eppMode: ""
    property string boostText: "--"
    property string tctlLimitText: "--"

    toolTipMainText: "Linux Thermal Guard (" + guardState + ")"
    toolTipSubText: {
        var cpuPart = "CPU: " + cpuTempText + (hasCpuPower ? " (" + cpuPowerText + ")" : "") + " [Limit " + tctlLimitText + "]"
        var line1 = cpuPart
        if (hasGpu) line1 += " | GPU: " + gpuTempText
        if (hasNvme) line1 += " | NVMe: " + nvmeTempText
        if (hasFan) line1 += " | Fan: " + fanRpmText
        var line2 = "Boost: " + boostText + " | Profile: " + powerProfile
        if (hasEpp) line2 += " | EPP: " + eppMode
        if (hasBattery) line2 += "\nBattery: " + batteryText
        if (hasCharger) line2 += " | Charger: " + chargerText
        if (hasPower) line2 += (hasBattery ? " | " : "\n") + "Power: " + powerText
        return line1 + "\n" + line2
    }

    function statusColor() {
        if (guardState === "CRITICAL" || guardState === "COOLING" || cpuTempValue >= 85) {
            return "#ef4444"
        }
        if (cpuTempValue >= 75) {
            return "#f59e0b"
        }
        if (cpuTempValue >= 65) {
            return "#22c55e"
        }
        if (cpuTempValue >= 0) {
            return "#38bdf8"
        }
        return Kirigami.Theme.textColor
    }

    function readStatus() {
        var xhr = new XMLHttpRequest()
        xhr.open("GET", statusUrl)
        xhr.onreadystatechange = function() {
            if (xhr.readyState === XMLHttpRequest.DONE) {
                if (xhr.status === 200) {
                    try {
                        var data = JSON.parse(xhr.responseText)
                        if (data.cpu_temp_c !== null && data.cpu_temp_c !== undefined) {
                            cpuTempValue = Number(data.cpu_temp_c)
                            cpuTempText = Math.round(cpuTempValue) + "°C"
                        }
                        if (data.cpu_power_w !== null && data.cpu_power_w !== undefined) {
                            cpuPowerText = Number(data.cpu_power_w).toFixed(1) + "W"
                            hasCpuPower = true
                        } else {
                            hasCpuPower = false
                        }
                        if (data.gpu_temp_c !== null && data.gpu_temp_c !== undefined) {
                            var gpuStr = Math.round(Number(data.gpu_temp_c)) + "°C"
                            if (data.gpu_power_w !== null && data.gpu_power_w !== undefined) {
                                gpuStr += " (" + Number(data.gpu_power_w).toFixed(1) + "W)"
                            }
                            gpuTempText = gpuStr
                            hasGpu = true
                        } else {
                            hasGpu = false
                        }
                        if (data.nvme_temp_c !== null && data.nvme_temp_c !== undefined) {
                            nvmeTempText = Math.round(Number(data.nvme_temp_c)) + "°C"
                            hasNvme = true
                        } else {
                            hasNvme = false
                        }
                        if (data.fan_rpm !== null && data.fan_rpm !== undefined) {
                            fanRpmText = data.fan_rpm + " RPM"
                            hasFan = true
                        } else {
                            hasFan = false
                        }
                        if (data.battery_percent !== null && data.battery_percent !== undefined) {
                            var bStatus = data.battery_status ? String(data.battery_status) : "Unknown"
                            var bWatt = (data.battery_power_w !== null && data.battery_power_w !== undefined)
                                ? Number(data.battery_power_w).toFixed(1) + "W"
                                : ""
                            if (bStatus === "Discharging") {
                                batteryText = data.battery_percent + "% (" + (bWatt ? bWatt : bStatus) + ")"
                            } else {
                                batteryText = data.battery_percent + "% (" + bStatus + (bWatt ? ", " + bWatt : "") + ")"
                            }
                            hasBattery = true

                            var acOn = (data.ac_online === true) || (bStatus === "Charging")
                            if (acOn) {
                                if (bStatus === "Charging") {
                                    chargerText = bWatt ? ("Charging (+" + bWatt + ")") : "Charging"
                                } else {
                                    chargerText = bWatt ? ("Connected (" + bWatt + ")") : "Connected"
                                }
                                hasCharger = true
                            } else {
                                hasCharger = false
                            }
                        } else {
                            hasBattery = false
                            hasCharger = false
                        }
                        if (data.system_power_w !== null && data.system_power_w !== undefined) {
                            powerText = Number(data.system_power_w).toFixed(1) + "W"
                            hasPower = true
                        } else {
                            hasPower = false
                        }
                        if (data.state) {
                            guardState = String(data.state).toUpperCase()
                        }
                        if (data.power_profile) {
                            powerProfile = String(data.power_profile)
                        }
                        if (data.epp && String(data.epp) !== "unknown") {
                            eppMode = String(data.epp)
                            hasEpp = true
                        } else {
                            hasEpp = false
                        }
                        if (data.boost !== null && data.boost !== undefined) {
                            boostText = (Number(data.boost) === 1) ? "ON" : "OFF"
                        }
                        if (data.tctl_limit_c !== null && data.tctl_limit_c !== undefined) {
                            tctlLimitText = data.tctl_limit_c + "°C"
                        }
                    } catch (e) {
                        // ignore transient parse errors
                    }
                }
            }
        }
        xhr.send()
    }

    function readLogs() {
        var xhr = new XMLHttpRequest()
        xhr.open("GET", logsUrl)
        xhr.onreadystatechange = function() {
            if (xhr.readyState === XMLHttpRequest.DONE) {
                if (xhr.status === 200) {
                    logsText = xhr.responseText.trim() || "No logs yet."
                } else {
                    logsText = "Unable to fetch logs from daemon."
                }
            }
        }
        xhr.send()
    }

    onExpandedChanged: {
        if (expanded) {
            readLogs()
        }
    }

    Timer {
        interval: 2000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: root.readStatus()
    }

    compactRepresentation: MouseArea {
        id: compactMouse
        Layout.minimumWidth: compactBadge.implicitWidth + Kirigami.Units.smallSpacing
        Layout.preferredWidth: Layout.minimumWidth
        Layout.fillHeight: true
        hoverEnabled: true

        onClicked: root.expanded = !root.expanded

        Rectangle {
            id: compactBadge
            anchors.centerIn: parent
            implicitWidth: compactRow.implicitWidth + Kirigami.Units.smallSpacing * 2
            implicitHeight: compactRow.implicitHeight + Kirigami.Units.smallSpacing
            radius: height / 2
            color: Qt.alpha(root.statusColor(), 0.2)
            border.color: Qt.alpha(root.statusColor(), 0.7)
            border.width: 1

            RowLayout {
                id: compactRow
                anchors.centerIn: parent
                spacing: Kirigami.Units.smallSpacing / 2

                Kirigami.Icon {
                    source: Qt.resolvedUrl("thermometer.svg")
                    Layout.preferredWidth: Kirigami.Units.iconSizes.small
                    Layout.preferredHeight: Kirigami.Units.iconSizes.small
                    isMask: true
                    color: root.statusColor()
                }

                PlasmaComponents.Label {
                    text: root.cpuTempText
                    color: root.statusColor()
                    font.bold: true
                    verticalAlignment: Text.AlignVCenter
                }
            }
        }
    }

    fullRepresentation: Item {
        Layout.minimumWidth: Kirigami.Units.gridUnit * 20
        Layout.minimumHeight: Kirigami.Units.gridUnit * 16
        Layout.preferredWidth: Kirigami.Units.gridUnit * 24
        Layout.preferredHeight: Kirigami.Units.gridUnit * 20

        ColumnLayout {
            id: contentCol
            anchors.fill: parent
            anchors.margins: Kirigami.Units.largeSpacing
            spacing: Kirigami.Units.smallSpacing

            PlasmaComponents.Label {
                text: "Linux Thermal Guard"
                font.bold: true
                font.pointSize: Kirigami.Theme.defaultFont.pointSize * 1.15
            }

            Kirigami.Separator {
                Layout.fillWidth: true
            }

            GridLayout {
                columns: 2
                columnSpacing: Kirigami.Units.largeSpacing
                rowSpacing: Kirigami.Units.smallSpacing / 2
                Layout.fillWidth: true

                PlasmaComponents.Label { text: "CPU Temp:"; opacity: 0.75 }
                PlasmaComponents.Label {
                    text: root.cpuTempText + (root.hasCpuPower ? " (" + root.cpuPowerText + ")" : "") + " • Limit " + root.tctlLimitText
                    font.bold: true
                    color: root.statusColor()
                }

                PlasmaComponents.Label { text: "GPU Temp:"; opacity: 0.75; visible: root.hasGpu }
                PlasmaComponents.Label { text: root.gpuTempText; font.bold: true; visible: root.hasGpu }

                PlasmaComponents.Label { text: "NVMe Temp:"; opacity: 0.75; visible: root.hasNvme }
                PlasmaComponents.Label { text: root.nvmeTempText; visible: root.hasNvme }

                PlasmaComponents.Label { text: "Fan Speed:"; opacity: 0.75; visible: root.hasFan }
                PlasmaComponents.Label { text: root.fanRpmText; visible: root.hasFan }

                PlasmaComponents.Label { text: "Battery:"; opacity: 0.75; visible: root.hasBattery }
                PlasmaComponents.Label { text: root.batteryText; visible: root.hasBattery }

                PlasmaComponents.Label { text: "Charger:"; opacity: 0.75; visible: root.hasCharger }
                PlasmaComponents.Label { text: root.chargerText; visible: root.hasCharger }

                PlasmaComponents.Label { text: "Power:"; opacity: 0.75; visible: root.hasPower }
                PlasmaComponents.Label { text: root.powerText; font.bold: true; visible: root.hasPower }

                PlasmaComponents.Label { text: "Guard State:"; opacity: 0.75 }
                PlasmaComponents.Label {
                    text: root.guardState
                    font.bold: true
                    color: root.statusColor()
                }

                PlasmaComponents.Label { text: "Power Profile:"; opacity: 0.75 }
                PlasmaComponents.Label { text: root.powerProfile }

                PlasmaComponents.Label { text: "CPU Boost:"; opacity: 0.75 }
                PlasmaComponents.Label { text: root.boostText }

                PlasmaComponents.Label { text: "EPP:"; opacity: 0.75; visible: root.hasEpp }
                PlasmaComponents.Label { text: root.eppMode; visible: root.hasEpp }
            }

            Kirigami.Separator {
                Layout.fillWidth: true
                Layout.topMargin: Kirigami.Units.smallSpacing
                visible: root.inPanel
            }

            RowLayout {
                Layout.fillWidth: true
                visible: root.inPanel

                PlasmaComponents.Label {
                    text: "Daemon Logs"
                    font.bold: true
                    Layout.fillWidth: true
                }

                PlasmaComponents.Button {
                    text: "Refresh"
                    icon.name: "view-refresh"
                    onClicked: root.readLogs()
                }
            }

            PlasmaComponents.ScrollView {
                Layout.fillWidth: true
                Layout.fillHeight: true
                visible: root.inPanel

                PlasmaComponents.TextArea {
                    text: root.logsText
                    readOnly: true
                    wrapMode: TextEdit.Wrap
                    font.family: "monospace"
                    font.pointSize: Math.max(8, Kirigami.Theme.smallFont.pointSize)
                }
            }

            Item {
                Layout.fillHeight: true
                visible: !root.inPanel
            }
        }
    }
}
