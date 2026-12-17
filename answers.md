# Lab L4 · answers.md (TH)

ชื่อ-สกุล: ไชยภัทร อ่อนวันนา
รหัสนักศึกษา: 67103150
ลิงก์ repo: https://github.com/Gamechaiphat/lab04_navigation

## ตาราง story → หน้าจอ → route

| Story | หน้าจอ | route (ข้อมูลบนลูกศร) | โค้ด |
|---|---|---|---|
| S1 See my task list | `HomeScreen` (หน้าแรก) | `MaterialApp(home: HomeScreen())` | `main.dart` |
| S2 Add a task | `AddScreen` | Home → Add: `push` (ไม่ส่งข้อมูลเข้า) · Add → Home: `pop(Task)` | `home_screen.dart` `_openAdd()` · `add_screen.dart` บรรทัด 23 |
| S3 Open a task, mark it done | `DetailScreen` | Home → Detail: `push(DetailScreen(task: t))` · Detail → Home: `pop(true)` | `home_screen.dart` `_openDetail()` · `detail_screen.dart` บรรทัด 32 |
| S4 Going back never loses my list | ทุกหน้าจอ | ลูกศร back = `pop(null)` ลิสต์ของ Home คงเดิม | `if (!mounted \|\| task == null) return;` และ `done != true` |

แผนผัง navigation: ภาพ S4

## Q1 · Story สู่โค้ด
[เขียนเอง]

## Q2 · การไหลของข้อมูล
[เขียนเอง]

## Q3 · Lifecycle
[เขียนเอง]

## ตารางทดสอบ
ทดสอบบน Android emulator (Pixel, API 36) ทีละแถว และ `flutter test` ผ่านทั้งหมด (`00:01 +7: All tests passed!`)

| ประเภท | input หรือการกระทำ | ผลที่คาดหวัง | ผลจริง |
|---|---|---|---|
| Normal | + → พิมพ์ “Lab report” → Enter | แถวใหม่ “Lab report” สถานะ Open | กลับมาหน้า Home มีแถวใหม่ “Lab report” สถานะ Open (รวม 2 แถว) |
| Boundary | + → พิมพ์แต่ช่องว่าง → Enter | อยู่หน้า Add ไม่มีอะไรเพิ่ม | ยังอยู่หน้า “Add · 67103150” กด back แล้วลิสต์ยังมี 2 แถวเท่าเดิม |
| Failure | + → กดลูกศร back โดยไม่พิมพ์ | กลับ Home ลิสต์ไม่เปลี่ยน ไม่ crash | กลับ Home ลิสต์ยังเป็น 2 แถวเดิม ไม่ crash |
| Normal | แตะแถว → Mark done | แถวนั้นแสดง Done | แถว “Read T4 notes” เปลี่ยนเป็น Done ส่วน “Lab report” ยัง Open (ภาพ S1) |
| Lifecycle | เปิดแถว → ปุ่ม Home → เปิดแอปอีกครั้ง → back | initState → paused → dispose | ได้ `Detail: initState` → `App: paused` → `Detail: dispose` (log ด้านล่าง) |

### log lifecycle (จาก `adb logcat`)
เคส Normal “Mark done” (แตะแถว “Read T4 notes” → Mark done):
```
12-17 20:33:54.931  9337  9337 I flutter : Detail: initState
12-17 20:34:01.743  9337  9337 I flutter : Detail: dispose
```
เคส Lifecycle (แตะแถว “Lab report” → ปุ่ม Home → เปิดแอปอีกครั้ง → back):
```
12-17 20:34:05.925  9337  9337 I flutter : Detail: initState
12-17 20:34:11.950  9337  9337 I flutter : App: paused
12-17 20:34:19.958  9337  9337 I flutter : Detail: dispose
```

## การใช้ AI
ใช้ Claude (Claude Code) ช่วยเขียนโค้ดตามสไลด์ Lab T4 ขั้นที่ 2–8 (task.dart, main.dart, home_screen.dart, add_screen.dart, detail_screen.dart) ช่วยรัน flutter test ช่วยทดสอบ 5 กรณีบน emulator เพื่อเก็บผลจริงและ log lifecycle ช่วยแคปภาพ S1–S3 และช่วยวาดแผนผัง navigation (ภาพ S4)
AI เพิ่มข้อความ “Status: …” ในหน้า Detail และ label “Task title” ในหน้า Add เพื่อให้หน้าจออ่านง่ายขึ้น
