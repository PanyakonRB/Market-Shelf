# ทำให้เว็บ Research & Market Information แก้ไขได้ (ใช้ Supabase ฟรี)

ทำครั้งเดียว ประมาณ 10 นาที

## 1. สมัคร Supabase และสร้างโปรเจกต์
1. เข้า https://supabase.com แล้วกด **Start your project** (สมัครด้วยบัญชี GitHub ได้เลย)
2. กด **New project** ตั้งชื่อ `market-shelf` ตั้งรหัสผ่านฐานข้อมูล (จดไว้) เลือก Region **Southeast Asia (Singapore)** แล้วกด **Create**
3. รอประมาณ 2 นาทีจนโปรเจกต์พร้อม

## 2. สร้างตารางข้อมูล
1. เมนูซ้ายกด **SQL Editor** แล้วกด **New query**
2. เปิดไฟล์ `setup.sql` ใน repo นี้ คัดลอกทั้งหมดไปวาง
3. บรรทัดสุดท้าย เปลี่ยน `your.email@example.com` เป็นอีเมลที่จะใช้ล็อกอินแก้ไข (เพิ่มเพื่อนร่วมทีมได้โดยเพิ่มบรรทัด)
4. กด **Run** ต้องขึ้นว่า Success

## 3. ตั้งค่าลิงก์ล็อกอิน
1. เมนูซ้ายกด **Authentication** › **URL Configuration**
2. ช่อง **Site URL** ใส่ `https://panyakonrb.github.io/Market-Shelf/`
3. ช่อง **Redirect URLs** กด Add แล้วใส่ `https://panyakonrb.github.io/Market-Shelf/**` แล้วกด Save

## 4. ใส่กุญแจเชื่อมเว็บ
1. เมนูซ้ายกด **Project Settings** › **API** (หรือ **Data API**)
2. คัดลอก **Project URL** และ **anon public** key
3. ใน GitHub เปิดไฟล์ `config.js` กดรูปดินสอ ✏️ วางค่าทั้งสองลงในเครื่องหมายคำพูด แล้วกด **Commit changes**
   (หรือส่งสองค่านี้ให้ Claude ใส่ให้ ค่าพวกนี้เปิดเผยได้ ปลอดภัย)

## 5. ใช้งาน
- เปิดเว็บ กด **Sign in to edit** มุมขวาบน ใส่อีเมล แล้วกดลิงก์ในอีเมล
- คนที่อีเมลอยู่ในรายชื่อ editors จะแก้บอร์ด หน้า Admin และอัปโหลดรูปได้ คนอื่นดูได้อย่างเดียว
- ทุกคนที่เปิดเว็บจะเห็นการแก้ไขทันทีโดยไม่ต้องรีเฟรช

## เพิ่มคนแก้ไขทีหลัง
Supabase › **Table Editor** › ตาราง `editors` › **Insert row** › ใส่อีเมล

## ปุ่มอัปเดตราคาหุ้น (หน้า Market overview)
ทำครั้งเดียว ประมาณ 1 นาที หลังจากรัน `setup.sql` และ `roles.sql` แล้ว

1. Supabase › **SQL Editor** › **New query**
2. เปิดไฟล์ `market.sql` คัดลอกทั้งหมดไปวาง แล้วกด **Run** ต้องขึ้นว่า Success
3. เปิดเว็บ เข้าสู่ระบบ ไปที่หน้า Market แล้วกด **Update share prices**

- ราคามาจาก Yahoo Finance หุ้นไทยช้ากว่าตลาดประมาณ 15 นาที
- กดแล้วทุกคนที่เปิดหน้านี้อยู่จะเห็นราคาใหม่พร้อมกัน
- คนที่ Admin อนุมัติแล้ว (Viewer ขึ้นไป) กดได้ คนที่ยังไม่ล็อกอินจะไม่เห็นปุ่ม
- ดึงราคาใหม่ได้นาทีละ 1 ครั้ง
- มูลค่าบริษัท (Market cap) คิดจากราคา × จำนวนหุ้น ถ้าบริษัทเพิ่มหรือลดจำนวนหุ้น ให้แก้ตัวเลขใน `market.sql` แล้วรันใหม่

## หน้าตรวจตลาดสำหรับพาร์ทไทม์ (`check/`)
ลิงก์ให้พาร์ทไทม์: `https://panyakonrb.github.io/Market-Shelf/check/` · ลิงก์ดูผลสำหรับหัวหน้า: `https://panyakonrb.github.io/Market-Shelf/check/?review`

1. Supabase › **SQL Editor** › **New query** › วางไฟล์ `fieldcheck.sql` ทั้งหมด › **Run** (ทำครั้งเดียว หลัง setup.sql, roles.sql, private.sql)
2. พาร์ทไทม์เข้าสู่ระบบด้วยอีเมลตัวเองที่หน้า “ส่งข้อมูล” ได้เลย ไม่ต้องรออนุมัติ ส่งได้เฉพาะงานของตัวเอง
3. หน้า `?review` เปิดดูได้เฉพาะ Editor / Admin มีปุ่มดาวน์โหลดเลขจดแจ้งเป็น CSV
4. ร้าน เวลา และ 10 สินค้า แก้ได้ที่ `BRIEF` ด้านบนของ `check/index.html`
5. รายการสินค้าที่ยังขาดเลขจดแจ้งสร้างจาก `data.json`: หลังอัปเดตข้อมูลให้รัน `python3 check/build_targets.py`

## เอกสารสมัครงานพาร์ทไทม์ (`check/join.html`)
ใบสมัคร + บัญชีรับเงิน + สำเนาบัตรประชาชน + รายละเอียดงาน/ข้อปฏิบัติ + NDA + ความยินยอม PDPA เซ็นด้วยนิ้วบนมือถือ บันทึกเป็น PDF ได้

1. แก้ `JOB` ด้านบนของ `check/join.html` ใส่ชื่อผู้ว่าจ้าง ที่อยู่ ผู้ประสานงาน ค่าจ้าง และกำหนดโอน (ช่องที่ว่างจะเป็นเส้นให้เขียนมือ)
2. Supabase › SQL Editor › วางไฟล์ `staff.sql` › Run (หลัง fieldcheck.sql) จะสร้างที่เก็บไฟล์แบบ **ส่วนตัว** `staff-docs`
3. ข้อมูลบัตรประชาชนและบัญชีเปิดดูได้เฉพาะเจ้าตัวและ **Admin** (Editor ไม่เห็น) ดูที่ `https://panyakonrb.github.io/Market-Shelf/check/join.html?review`
4. ข้อความสัญญาเป็นแบบร่าง ควรให้ฝ่ายกฎหมาย/HR ตรวจก่อนใช้จริง
