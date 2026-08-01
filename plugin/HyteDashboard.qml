import QtQuick
import QtQuick.Effects
import QtQuick.Layouts
import Quickshell
import Quickshell.Services.Mpris
import Quickshell.Widgets
import qs.Common
import qs.Modules.Plugins
import qs.Services
import qs.Widgets

DesktopPluginComponent {
    id: root

    minWidth: 240
    minHeight: 480

    // Escalado proporcional al ancho del panel (1100 px en el HYTE)
    property real u: width / 1000
    property real cardRadius: 30 * u
    property real pad: 40 * u
    property real cardOpacity: 0.8

    property real fClock: 190 * u
    property real fBig: 110 * u
    property real fTitle: 54 * u
    property real fSub: 42 * u
    property real fSmall: 34 * u

    readonly property var player: MprisController.activePlayer
    readonly property color accent: MediaAccentService.hasAccent ? MediaAccentService.accent : Theme.primary
    readonly property color onAccent: MediaAccentService.hasAccent ? MediaAccentService.onAccent : Theme.onPrimary
    readonly property bool playing: root.player && root.player.playbackState === 1

    function fmtTime(s) {
        if (!s || s < 0 || !isFinite(s))
            return "0:00";
        const m = Math.floor(s / 60);
        const sec = Math.floor(s % 60);
        return m + ":" + (sec < 10 ? "0" : "") + sec;
    }

    SystemClock {
        id: clock
        precision: SystemClock.Seconds
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: root.pad
        spacing: root.pad * 0.65

        // ═══════════════ Reloj ═══════════════
        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: root.height * 0.1
            radius: root.cardRadius
            color: Theme.surfaceContainer
            opacity: root.cardOpacity
            border.width: 1
            border.color: Qt.rgba(1, 1, 1, 0.07)

            Column {
                anchors.centerIn: parent
                spacing: 2 * u

                StyledText {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: Qt.formatDateTime(clock.date, "HH:mm")
                    font.pixelSize: root.fClock
                    font.weight: Font.Light
                    color: Theme.surfaceText
                }
                StyledText {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: {
                        const d = clock.date.toLocaleDateString(Qt.locale("es_ES"), "dddd d 'de' MMMM");
                        return d.charAt(0).toUpperCase() + d.slice(1);
                    }
                    font.pixelSize: root.fSub
                    color: Theme.surfaceVariantText
                }
            }
        }

        // ═══════════════ Clima ═══════════════
        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: root.height * 0.145
            radius: root.cardRadius
            color: Theme.surfaceContainer
            opacity: root.cardOpacity
            border.width: 1
            border.color: Qt.rgba(1, 1, 1, 0.07)

            Row {
                anchors.centerIn: parent
                spacing: root.pad * 1.2

                DankIcon {
                    anchors.verticalCenter: parent.verticalCenter
                    name: WeatherService.weather && WeatherService.weather.available ? WeatherService.getWeatherIcon(WeatherService.weather.wCode) : "cloud_off"
                    size: root.fBig * 1.35
                    color: Theme.primary
                }

                Column {
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 4 * u

                    StyledText {
                        text: WeatherService.weather && WeatherService.weather.available ? WeatherService.weather.temp + "°" : "--"
                        font.pixelSize: root.fBig
                        font.weight: Font.Light
                        color: Theme.surfaceText
                    }
                    StyledText {
                        text: (WeatherService.weather && WeatherService.weather.city) || "Sin ubicacion"
                        font.pixelSize: root.fSub
                        color: Theme.surfaceVariantText
                    }
                    StyledText {
                        visible: WeatherService.weather && WeatherService.weather.available
                        text: "Humedad " + (WeatherService.weather ? WeatherService.weather.humidity : 0) + "%   ·   Sensacion " + (WeatherService.weather ? WeatherService.weather.feelsLike : 0) + "°"
                        font.pixelSize: root.fSmall
                        color: Theme.surfaceVariantText
                    }
                }
            }
        }

        // ═══════════════ Musica ═══════════════
        Rectangle {
            id: musicCard
            Layout.fillWidth: true
            Layout.fillHeight: true
            radius: root.cardRadius
            color: Theme.surfaceContainer
            opacity: root.cardOpacity
            border.width: 1
            border.color: Qt.rgba(1, 1, 1, 0.07)
            clip: true

            // ─── Fondo: caratula desenfocada ───
            ClippingRectangle {
                anchors.fill: parent
                radius: musicCard.radius
                color: "transparent"
                antialiasing: true
                opacity: bgImg.status === Image.Ready ? 0.55 : 0
                Behavior on opacity {
                    NumberAnimation { duration: 400; easing.type: Easing.InOutQuad }
                }

                Image {
                    id: bgImg
                    anchors.centerIn: parent
                    width: Math.max(parent.width, parent.height) * 1.1
                    height: width
                    source: root.player && root.player.trackArtUrl ? root.player.trackArtUrl : ""
                    fillMode: Image.PreserveAspectCrop
                    asynchronous: true
                    cache: true
                    visible: false
                }

                MultiEffect {
                    anchors.centerIn: parent
                    width: bgImg.width
                    height: bgImg.height
                    source: bgImg
                    blurEnabled: true
                    blurMax: 64
                    blur: 0.85
                    saturation: -0.15
                    brightness: -0.3
                }
            }

            // ─── Contenido ───
            Column {
                anchors.centerIn: parent
                width: musicCard.width - root.pad * 2
                spacing: root.pad * 0.55

                // Caratula: cuadrada con esquinas redondeadas
                ClippingRectangle {
                    anchors.horizontalCenter: parent.horizontalCenter
                    width: Math.min(parent.width * 0.82, musicCard.height * 0.34)
                    height: width
                    radius: root.cardRadius * 1.1
                    color: Theme.surfaceVariant
                    antialiasing: true

                    Image {
                        id: art
                        anchors.fill: parent
                        source: root.player && root.player.trackArtUrl ? root.player.trackArtUrl : ""
                        fillMode: Image.PreserveAspectCrop
                        asynchronous: true
                        cache: true
                        visible: status === Image.Ready
                    }

                    DankIcon {
                        anchors.centerIn: parent
                        visible: !art.visible
                        name: root.player ? "album" : "music_off"
                        size: parent.width * 0.36
                        color: Theme.surfaceVariantText
                    }
                }

                // Titulo / artista / album
                StyledText {
                    width: parent.width
                    horizontalAlignment: Text.AlignHCenter
                    elide: Text.ElideRight
                    text: MprisController.stableTitle || "Nada sonando"
                    font.pixelSize: root.fTitle
                    font.weight: Font.Medium
                    color: Theme.surfaceText
                }
                StyledText {
                    width: parent.width
                    horizontalAlignment: Text.AlignHCenter
                    elide: Text.ElideRight
                    visible: text.length > 0
                    text: MprisController.stableArtist || ""
                    font.pixelSize: root.fSub
                    color: Theme.surfaceVariantText
                }
                StyledText {
                    width: parent.width
                    horizontalAlignment: Text.AlignHCenter
                    elide: Text.ElideRight
                    visible: text.length > 0
                    text: (root.player && root.player.trackAlbum) || ""
                    font.pixelSize: root.fSmall
                    color: Theme.surfaceVariantText
                    opacity: 0.75
                }

                // ─── Progreso con onda ───
                Item {
                    width: parent.width
                    height: root.fSmall * 3
                    visible: root.player !== null && (root.player.length || 0) > 0

                    M3WaveProgress {
                        id: wave
                        anchors.top: parent.top
                        width: parent.width
                        height: root.fSmall * 1.6
                        value: root.player && root.player.length ? Math.max(0, Math.min(1, root.player.position / root.player.length)) : 0
                        isPlaying: root.playing
                        lineWidth: 4 * u
                        wavelength: 46 * u
                        amp: 5 * u
                        fillColor: root.accent
                        playheadColor: root.accent
                        trackColor: Theme.withAlpha(Theme.surfaceVariant, 0.45)
                    }

                    MouseArea {
                        anchors.top: parent.top
                        width: parent.width
                        height: root.fSmall * 2
                        enabled: root.player && root.player.canSeek
                        onClicked: mouse => {
                            if (root.player && root.player.length)
                                root.player.position = (mouse.x / width) * root.player.length;
                        }
                    }

                    StyledText {
                        anchors.left: parent.left
                        anchors.bottom: parent.bottom
                        text: root.fmtTime(root.player ? root.player.position : 0)
                        font.pixelSize: root.fSmall * 0.9
                        color: Theme.surfaceVariantText
                    }
                    StyledText {
                        anchors.right: parent.right
                        anchors.bottom: parent.bottom
                        text: root.fmtTime(root.player ? root.player.length : 0)
                        font.pixelSize: root.fSmall * 0.9
                        color: Theme.surfaceVariantText
                    }
                }

                // ─── Controles: aleatorio, anterior, play, siguiente, repetir ───
                Row {
                    anchors.horizontalCenter: parent.horizontalCenter
                    spacing: root.pad * 0.75
                    visible: root.player !== null

                    // Aleatorio
                    Rectangle {
                        anchors.verticalCenter: parent.verticalCenter
                        width: root.fBig * 0.9
                        height: width
                        radius: width / 2
                        color: shufArea.pressed ? Theme.withAlpha(root.accent, 0.3) : "transparent"
                        opacity: (root.player && root.player.shuffleSupported) ? 1 : 0.3

                        DankIcon {
                            anchors.centerIn: parent
                            name: "shuffle"
                            size: parent.width * 0.55
                            color: (root.player && root.player.shuffle) ? root.accent : Theme.surfaceText
                        }
                        MouseArea {
                            id: shufArea
                            anchors.fill: parent
                            onClicked: {
                                if (root.player && root.player.canControl && root.player.shuffleSupported)
                                    root.player.shuffle = !root.player.shuffle;
                            }
                        }
                    }

                    // Anterior
                    Rectangle {
                        anchors.verticalCenter: parent.verticalCenter
                        width: root.fBig * 1.1
                        height: width
                        radius: width / 2
                        color: prevArea.pressed ? root.accent : Theme.surfaceVariant
                        opacity: (root.player && root.player.canGoPrevious) ? 1 : 0.35
                        Behavior on color {
                            ColorAnimation { duration: 120 }
                        }

                        DankIcon {
                            anchors.centerIn: parent
                            name: "skip_previous"
                            size: parent.width * 0.52
                            color: Theme.surfaceText
                        }
                        MouseArea {
                            id: prevArea
                            anchors.fill: parent
                            onClicked: {
                                if (root.player && root.player.canGoPrevious)
                                    root.player.previous();
                            }
                        }
                    }

                    // Reproducir / pausar
                    Rectangle {
                        anchors.verticalCenter: parent.verticalCenter
                        width: root.fBig * 1.55
                        height: width
                        radius: width / 2
                        color: root.accent
                        scale: playArea.pressed ? 0.93 : 1
                        Behavior on scale {
                            NumberAnimation { duration: 120; easing.type: Easing.OutBack }
                        }
                        Behavior on color {
                            ColorAnimation { duration: 300 }
                        }

                        DankIcon {
                            anchors.centerIn: parent
                            name: root.playing ? "pause" : "play_arrow"
                            size: parent.width * 0.5
                            color: root.onAccent
                        }
                        MouseArea {
                            id: playArea
                            anchors.fill: parent
                            onClicked: {
                                if (root.player)
                                    root.player.togglePlaying();
                            }
                        }
                    }

                    // Siguiente
                    Rectangle {
                        anchors.verticalCenter: parent.verticalCenter
                        width: root.fBig * 1.1
                        height: width
                        radius: width / 2
                        color: nextArea.pressed ? root.accent : Theme.surfaceVariant
                        opacity: (root.player && root.player.canGoNext) ? 1 : 0.35
                        Behavior on color {
                            ColorAnimation { duration: 120 }
                        }

                        DankIcon {
                            anchors.centerIn: parent
                            name: "skip_next"
                            size: parent.width * 0.52
                            color: Theme.surfaceText
                        }
                        MouseArea {
                            id: nextArea
                            anchors.fill: parent
                            onClicked: {
                                if (root.player && root.player.canGoNext)
                                    root.player.next();
                            }
                        }
                    }

                    // Repetir
                    Rectangle {
                        anchors.verticalCenter: parent.verticalCenter
                        width: root.fBig * 0.9
                        height: width
                        radius: width / 2
                        color: repArea.pressed ? Theme.withAlpha(root.accent, 0.3) : "transparent"
                        opacity: (root.player && root.player.loopSupported) ? 1 : 0.3

                        DankIcon {
                            anchors.centerIn: parent
                            name: (root.player && root.player.loopState === MprisLoopState.Track) ? "repeat_one" : "repeat"
                            size: parent.width * 0.55
                            color: (root.player && root.player.loopState !== MprisLoopState.None) ? root.accent : Theme.surfaceText
                        }
                        MouseArea {
                            id: repArea
                            anchors.fill: parent
                            onClicked: {
                                if (!root.player || !root.player.canControl || !root.player.loopSupported)
                                    return;
                                switch (root.player.loopState) {
                                case MprisLoopState.None:
                                    root.player.loopState = MprisLoopState.Playlist;
                                    break;
                                case MprisLoopState.Playlist:
                                    root.player.loopState = MprisLoopState.Track;
                                    break;
                                default:
                                    root.player.loopState = MprisLoopState.None;
                                    break;
                                }
                            }
                        }
                    }
                }

                // ─── Volumen ───
                Item {
                    width: parent.width
                    height: root.fBig * 0.85
                    visible: root.player !== null && root.player.volumeSupported

                    Row {
                        anchors.fill: parent
                        spacing: root.pad * 0.6

                        DankIcon {
                            anchors.verticalCenter: parent.verticalCenter
                            name: {
                                const v = root.player ? root.player.volume : 0;
                                if (v <= 0.001)
                                    return "volume_off";
                                if (v < 0.5)
                                    return "volume_down";
                                return "volume_up";
                            }
                            size: root.fSub * 1.2
                            color: Theme.surfaceVariantText

                            MouseArea {
                                anchors.fill: parent
                                anchors.margins: -root.fSmall * 0.5
                                onClicked: {
                                    if (root.player)
                                        root.player.volume = root.player.volume > 0.001 ? 0 : 0.5;
                                }
                            }
                        }

                        Item {
                            anchors.verticalCenter: parent.verticalCenter
                            width: parent.width - root.fSub * 1.2 - root.fSmall * 3.2 - root.pad * 1.2
                            height: root.fBig * 0.85

                            Rectangle {
                                id: volTrack
                                anchors.verticalCenter: parent.verticalCenter
                                width: parent.width
                                height: root.fSmall * 0.45
                                radius: height / 2
                                color: Theme.surfaceVariant

                                Rectangle {
                                    id: volFill
                                    width: parent.width * Math.max(0, Math.min(1, root.player ? root.player.volume : 0))
                                    height: parent.height
                                    radius: parent.radius
                                    color: root.accent
                                }

                                Rectangle {
                                    anchors.verticalCenter: parent.verticalCenter
                                    x: volFill.width - width / 2
                                    width: root.fSub * 0.8
                                    height: width
                                    radius: width / 2
                                    color: root.accent
                                    border.width: 2
                                    border.color: Qt.rgba(1, 1, 1, 0.25)
                                }
                            }

                            MouseArea {
                                anchors.fill: parent
                                function setVol(mx) {
                                    if (root.player)
                                        root.player.volume = Math.max(0, Math.min(1, mx / volTrack.width));
                                }
                                onPressed: mouse => setVol(mouse.x)
                                onPositionChanged: mouse => {
                                    if (pressed)
                                        setVol(mouse.x);
                                }
                            }
                        }

                        StyledText {
                            anchors.verticalCenter: parent.verticalCenter
                            width: root.fSmall * 3
                            horizontalAlignment: Text.AlignRight
                            text: Math.round((root.player ? root.player.volume : 0) * 100) + "%"
                            font.pixelSize: root.fSmall
                            color: Theme.surfaceVariantText
                        }
                    }
                }
            }
        }

        // ═══════════════ Recursos ═══════════════
        Rectangle {
            id: resCard
            Layout.fillWidth: true
            Layout.preferredHeight: root.height * 0.21
            radius: root.cardRadius
            color: Theme.surfaceContainer
            opacity: root.cardOpacity
            border.width: 1
            border.color: Qt.rgba(1, 1, 1, 0.07)

            Column {
                anchors.fill: parent
                anchors.margins: root.pad
                spacing: root.pad * 0.45

                StyledText {
                    text: "Recursos"
                    font.pixelSize: root.fTitle
                    font.weight: Font.Medium
                    color: Theme.surfaceText
                }

                Repeater {
                    model: [
                        {
                            "label": "CPU",
                            "value": DgopService.cpuUsage || 0,
                            "detail": Math.round(DgopService.cpuUsage || 0) + "%",
                            "col": Theme.primary
                        },
                        {
                            "label": "Memoria",
                            "value": DgopService.memoryUsage || 0,
                            "detail": ((DgopService.usedMemoryMB || 0) / 1024).toFixed(1) + " / " + ((DgopService.totalMemoryMB || 0) / 1024).toFixed(1) + " GB",
                            "col": Theme.secondary
                        },
                        {
                            "label": "Temperatura",
                            "value": Math.min(100, DgopService.cpuTemperature || 0),
                            "detail": Math.round(DgopService.cpuTemperature || 0) + "°C",
                            "col": (DgopService.cpuTemperature || 0) > 80 ? Theme.error : Theme.tertiary
                        }
                    ]

                    delegate: Item {
                        required property var modelData
                        width: resCard.width - root.pad * 2
                        height: root.fSub * 2.4

                        Column {
                            anchors.fill: parent
                            spacing: root.fSmall * 0.3

                            Item {
                                width: parent.width
                                height: root.fSub * 1.2
                                StyledText {
                                    anchors.left: parent.left
                                    anchors.verticalCenter: parent.verticalCenter
                                    text: modelData.label
                                    font.pixelSize: root.fSub
                                    color: Theme.surfaceText
                                }
                                StyledText {
                                    anchors.right: parent.right
                                    anchors.verticalCenter: parent.verticalCenter
                                    text: modelData.detail
                                    font.pixelSize: root.fSmall
                                    color: Theme.surfaceVariantText
                                }
                            }

                            Rectangle {
                                width: parent.width
                                height: root.fSmall * 0.5
                                radius: height / 2
                                color: Theme.surfaceVariant

                                Rectangle {
                                    width: parent.width * Math.max(0, Math.min(1, modelData.value / 100))
                                    height: parent.height
                                    radius: parent.radius
                                    color: modelData.col
                                    Behavior on width {
                                        NumberAnimation {
                                            duration: 400
                                            easing.type: Easing.OutCubic
                                        }
                                    }
                                }
                            }
                        }
                    }
                }

                StyledText {
                    width: resCard.width - root.pad * 2
                    elide: Text.ElideRight
                    text: DgopService.cpuModel || ""
                    font.pixelSize: root.fSmall * 0.8
                    color: Theme.surfaceVariantText
                }
            }
        }
    }
}
