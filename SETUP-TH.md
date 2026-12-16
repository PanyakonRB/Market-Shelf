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
