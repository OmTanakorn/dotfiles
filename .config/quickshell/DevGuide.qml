import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

Item {
    id: guide
    required property var theme
    property string searchQuery: ""

    readonly property var sections: [
        {
            title: "1 · เริ่มทำงานในโปรเจกต์",
            description: "เปิด terminal ด้วย Super+Return แล้วเข้าโฟลเดอร์ repo ของคุณก่อน คำสั่งด้านล่างใช้ในโปรเจกต์ที่มี mise.toml และ task dev แล้ว; mise install ติดตั้ง tools ตาม config",
            commands: "wsw\ncd ชื่อโปรเจกต์\nmise install\nmise tasks\nmise run dev",
            note: "ถ้า mise แจ้งว่า config ยังไม่ trusted ให้อ่าน mise.toml ก่อน แล้วรัน mise trust เฉพาะ repo ที่ไว้ใจ • Ctrl+C หยุด dev server"
        },
        {
            title: "2 · เข้าโฟลเดอร์และค้นหาคำสั่งเก่า",
            description: "ws = Workspace • wsw = งานบริษัท • wsp = งานส่วนตัว • wsn = notes • wss = skills ใช้ z ตามด้วยชื่อบางส่วนเพื่อกลับเข้าโฟลเดอร์ที่เคยไป",
            commands: "ws\nwsw\nwsp\nz ชื่อโปรเจกต์\nyy",
            note: "yy เปิด Yazi และเปลี่ยนโฟลเดอร์ตามเมื่อออก • Ctrl+R ค้นหา history ด้วย Atuin • ถ้าไม่เห็นประวัติเก่า ใช้ atuin import auto ครั้งเดียว"
        },
        {
            title: "3 · เลือก Node / Python ด้วย mise",
            description: "mise use เขียนเวอร์ชันลง mise.toml ของ repo ปัจจุบัน พร้อมติดตั้ง tool ส่วน --global เป็นค่าเริ่มต้นของเครื่อง โปรเจกต์ที่กำหนดเวอร์ชันเองจะใช้ค่าของโปรเจกต์",
            commands: "mise use --pin node@24\nmise use --pin python@3.13 uv\nmise ls\nnode --version\nuv --version",
            note: "เครื่องนี้ใช้ Node 24.19.0 ผ่าน mise โดยเชื่อม installation เดิมของ fnm ไว้ ต้องเก็บโฟลเดอร์ installation ต้นทางไว้ • เครื่องใหม่ตั้ง default ด้วย mise use --global node@24"
        },
        {
            title: "4 · เริ่ม config สำหรับ Python + Node",
            description: "สำหรับ repo ที่ยังไม่มี mise.toml ให้คัดลอก template ด้านล่างจาก dotfiles แล้วแก้ tasks ให้ตรงกับโปรเจกต์ Template เริ่มจาก Django, pytest, Ruff และ npm; dependencies เหล่านี้ต้องอยู่ในโปรเจกต์ด้วย",
            commands: "cp -n ~/dotfiles/templates/mise.python-node.toml.example ./mise.toml\nmise use --pin python@3.13 node@24 uv\nmise tasks",
            note: "สร้าง .env.local ก่อนใช้ template และเพิ่มชื่อนี้ใน .gitignore ของโปรเจกต์ เก็บค่าจริงไว้ในไฟล์นี้ • cp -n จะไม่เขียนทับ mise.toml ที่มีอยู่"
        },
        {
            title: "5 · รัน ตรวจ และจัดรูปแบบโค้ด",
            description: "ชื่อ task เป็นข้อตกลงของแต่ละ repo ตรวจรายการด้วย mise tasks ก่อน สำหรับ template Python + Node: dev รัน Django, frontend รัน npm, test รัน pytest, lint/format ใช้ Ruff",
            commands: "mise run dev\nmise run frontend\nmise run test\nmise run lint\nmise run format",
            note: "เปิด backend และ frontend คนละ terminal • ใน Zed เปิด task picker แล้วค้นหา mise: dev, mise: test หรือ mise: lint • format แก้ไฟล์ในโปรเจกต์"
        },
        {
            title: "6 · รัน tests เมื่อไฟล์เปลี่ยน",
            description: "ใช้ใน repo ที่มี task test และติดตั้ง watchexec แล้ว คำสั่งนี้เฝ้าดูไฟล์และเริ่ม tests ใหม่เมื่อมีการแก้ไข",
            commands: "watchexec --restart -- mise run test",
            note: "ใน Zed ใช้ task mise: watch tests ได้เช่นกัน • กด Ctrl+C เพื่อหยุด"
        },
        {
            title: "7 · ตรวจ dotfiles และโหลด shell ใหม่",
            description: "เปิด terminal ใหม่หลังแก้ config หรือใช้ exec zsh เพื่อแทน shell ปัจจุบันด้วย Zsh ส่วน bash และ fish เปิด shell นั้นโดยตรง; exit เพื่อกลับ shell ก่อนหน้า",
            commands: "exec zsh\ndotfiles-doctor\ncd ~/dotfiles\nmise run lint",
            note: "doctor ตรวจเครื่องมือ, symlink และ config • ค่าเฉพาะเครื่องใส่ ~/.zshrc.local, ~/.bashrc.local หรือ ~/.config/fish/local.fish ตาม shell ที่ใช้"
        }
    ]

    readonly property var filteredSections: sections.filter(function(section) {
        const query = guide.searchQuery.toLowerCase().trim();
        return (section.title + " " + section.description + " " + section.commands + " " + section.note).toLowerCase().indexOf(query) !== -1;
    })

    ListView {
        id: cards
        anchors.fill: parent
        clip: true
        spacing: 10
        model: guide.filteredSections
        onModelChanged: positionViewAtBeginning()

        delegate: Rectangle {
            required property var modelData
            width: cards.width - 14
            implicitHeight: content.implicitHeight + 28
            radius: 10
            color: guide.theme.bgCard
            border.color: guide.theme.borderCard

            ColumnLayout {
                id: content
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.top: parent.top
                anchors.margins: 14
                spacing: 8

                Text {
                    Layout.fillWidth: true
                    text: modelData.title
                    textFormat: Text.PlainText
                    font.pixelSize: 16
                    font.bold: true
                    color: guide.theme.fgPrimary
                    wrapMode: Text.Wrap
                }
                Text {
                    Layout.fillWidth: true
                    text: modelData.description
                    textFormat: Text.PlainText
                    font.pixelSize: 13
                    color: guide.theme.fgSecondary
                    wrapMode: Text.Wrap
                }
                Rectangle {
                    Layout.fillWidth: true
                    implicitHeight: commands.implicitHeight + 20
                    radius: 6
                    color: guide.theme.bgInput

                    TextEdit {
                        id: commands
                        anchors.left: parent.left
                        anchors.right: parent.right
                        anchors.top: parent.top
                        anchors.margins: 10
                        text: modelData.commands
                        textFormat: TextEdit.PlainText
                        readOnly: true
                        selectByMouse: true
                        font.family: "monospace"
                        font.pixelSize: 13
                        color: guide.theme.fgPrimary
                        selectionColor: guide.theme.accentPurple
                        selectedTextColor: "#FFFFFF"
                        wrapMode: TextEdit.Wrap
                    }
                }
                Text {
                    Layout.fillWidth: true
                    text: modelData.note
                    textFormat: Text.PlainText
                    font.pixelSize: 12
                    color: guide.theme.fgMuted
                    wrapMode: Text.Wrap
                }
            }
        }

        ScrollBar.vertical: ScrollBar {}
    }

    Text {
        anchors.centerIn: parent
        visible: cards.count === 0
        text: "ไม่พบหัวข้อ ลองค้นหาด้วยคำอื่น หรือล้างช่องค้นหา"
        color: guide.theme.fgPrimary
        font.pixelSize: 14
    }
}
