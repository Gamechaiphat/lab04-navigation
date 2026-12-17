# Lab L4 · answers.md (TH)

ชื่อ-สกุล: ไชยภัทร อ่อนวันนา
รหัสนักศึกษา: 67103150
ลิงก์ repo: https://github.com/Gamechaiphat/lab04-navigation

## ตาราง story → หน้าจอ → route

| Story | หน้าจอ | route (ข้อมูลบนลูกศร) | โค้ด |
|---|---|---|---|
| S1 See my task list | `HomeScreen` (หน้าแรก) | `MaterialApp(home: HomeScreen())` | `main.dart` |
| S2 Add a task | `AddScreen` | Home → Add: `push` (ไม่ส่งข้อมูลเข้า) · Add → Home: `pop(Task)` | `home_screen.dart` `_openAdd()` · `add_screen.dart` บรรทัด 23 |
| S3 Open a task, mark it done | `DetailScreen` | Home → Detail: `push(DetailScreen(task: t))` · Detail → Home: `pop(true)` | `home_screen.dart` `_openDetail()` · `detail_screen.dart` บรรทัด 32 |
| S4 Going back never loses my list | ทุกหน้าจอ | ลูกศร back = `pop(null)` ลิสต์ของ Home คงเดิม | `if (!mounted \|\| task == null) return;` และ `done != true` |

แผนผัง navigation: ภาพ S4

## Q1 · Story สู่โค้ด
แต่ละหน้าจอและลูกศรสอดคล้องกับ user story ดังนี้

* **HomeScreen**: แสดงรายการงานทั้งหมด เป็นหน้าแรกและหน้าหลักของแอป (S1 See my task list)
* **AddScreen** และลูกศร Home ↔ Add: เพิ่มงานใหม่ (S2 Add a task)
* **DetailScreen** และลูกศร Home ↔ Detail: เปิดดูงานแต่ละรายการและกด Mark done (S3 Open a task, mark it done)
* **ลูกศร back (เส้นประ)** ของทั้งสองหน้า: กลับมาโดยลิสต์ไม่หายและไม่เปลี่ยน (S4 Going back never loses my list)

ตัวอย่างลูกศรในภาพ S4 คือ Home → Add → Home ในโค้ดใช้

* `Navigator.push(...)` ใน `home_screen.dart` บรรทัด 21 เพื่อเปิดหน้า Add
* เมื่อพิมพ์ชื่องานแล้วกด Enter ใช้ `Navigator.pop(context, Task(t))` ใน `add_screen.dart` บรรทัด 23 เพื่อกลับมายังหน้า Home พร้อมส่ง Task กลับมา

ดังนั้นลูกศรบนแผนภาพจึงตรงกับการทำงานของ push และ pop ในโค้ด

## Q2 · การไหลของข้อมูล
หน้า Detail รับ Task ผ่าน constructor เพราะหน้าดังกล่าวมีหน้าที่เพียงแสดงงานที่ถูกเลือกและแจ้งว่าผู้ใช้กด Mark done หรือไม่ ไม่ควรเข้าถึงหรือแก้ไขรายการทั้งหมดของหน้า Home โดยตรง การส่งข้อมูลผ่าน constructor และส่งผลกลับด้วย `pop` ทำให้แต่ละหน้ามีหน้าที่ชัดเจน ลดการผูกกันของโค้ด และดูแลรักษาได้ง่าย เพราะลิสต์ถูกแก้ที่เดียวคือใน `setState` ของ Home

หน้า Home ต้องใช้ `await` กับ `Navigator.push()` เพราะต้องรอผลลัพธ์จากหน้าถัดไป คือ Task ใหม่จากหน้า Add หรือค่า `true` จากหน้า Detail ก่อนจะอัปเดตรายการบนหน้าหลัก

หากผู้ใช้กดปุ่ม back จะได้ค่า `null` กลับมา โค้ดจึงตรวจด้วย

```dart
if (!mounted || task == null) return;   // _openAdd
if (!mounted || done != true) return;   // _openDetail
```

โดย

* `task == null` หรือ `done != true` หมายถึงไม่มีผลลัพธ์ใหม่ จึงไม่อัปเดตรายการ (ทดสอบแล้ว: กด back จากหน้า Add ลิสต์ยังเหมือนเดิม และกด back จากหน้า Detail งานยังเป็น Open)
* `!mounted` ใช้ป้องกันการเรียก `setState()` หลังจาก Home ถูกทำลายไปแล้วระหว่างที่รอ ซึ่งช่วยป้องกัน error

## Q3 · Lifecycle
จากการทดสอบ (แตะแถว “Lab report” → กดปุ่ม Home ของเครื่อง → เปิดแอปกลับมา → กด back) ได้ log จริงจาก `adb logcat` ดังนี้

```
12-17 20:34:05.925  9337  9337 I flutter : Detail: initState
12-17 20:34:11.950  9337  9337 I flutter : App: paused
12-17 20:34:19.958  9337  9337 I flutter : Detail: dispose
```

ความหมายของแต่ละขั้นคือ

1. `Detail: initState` ถูกเรียกครั้งเดียวเมื่อเปิดหน้า Detail และสร้าง State ครั้งแรก
2. `App: paused` มาจาก `AppLifecycleListener` (`onPause`) เกิดเมื่อแอปถูกย้ายไปพื้นหลังจากการกดปุ่ม Home ขณะที่หน้า Detail ยังเปิดอยู่ ตอนนั้นหน้า Detail ไม่ถูกทำลาย และเมื่อกลับมาแอปก็ยังอยู่ที่หน้า Detail
3. `Detail: dispose` ถูกเรียกเมื่อกด back ออกจากหน้า Detail (pop) และ State ถูกทำลาย ใน `dispose()` จะเรียก `_app.dispose()` เพื่อคืนทรัพยากรของ listener ด้วย

ในแอปจริง `onPause` ควรใช้บันทึกข้อมูลสำคัญก่อนที่แอปจะถูกพัก เพราะระบบอาจปิดแอปทิ้งตอนอยู่ในพื้นหลังโดยไม่เรียก `dispose` เช่น

* บันทึกข้อมูลที่ผู้ใช้กรอกไว้ (เช่นรายการงานและสถานะ Done)
* บันทึกสถานะของหน้าปัจจุบัน
* บันทึกงานที่ยังไม่ได้ส่ง
* หยุด timer หรือการทำงานเบื้องหลัง
* ปิดหรือพักการเชื่อมต่อที่ไม่จำเป็น

การบันทึกข้อมูลในช่วง `onPause` ช่วยให้เมื่อผู้ใช้กลับมาใช้งาน แอปสามารถกู้คืนสถานะเดิมได้ และลดความเสี่ยงที่ข้อมูลจะสูญหาย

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
คำตอบ Q1–Q3 ผู้เรียนเขียนเอง แล้วให้ AI ตรวจ AI ช่วยแก้เฉพาะจุดที่ไม่ตรงกับโค้ดจริง (หน้า Detail ไม่ได้แก้ไขข้อมูล แค่ Mark done, การรับมือ back จาก Detail ด้วย done != true) เติมรหัส story S1–S4 และวาง log จริงพร้อมเวลา
