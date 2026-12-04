# แดชบอร์ดยอดขายค้าปลีก 2024–2026 (Retail Sales Dashboard)

เว็บแดชบอร์ดวิเคราะห์ยอดขายค้าปลีก 4,890 ออเดอร์ (ม.ค. 2024 – พ.ย. 2026) พร้อม pipeline เตรียมข้อมูลที่รันซ้ำได้ด้วย Jupyter Notebook

## ลิงก์ระบบและบัญชีทดสอบ

| รายการ | ค่า |
|---|---|
| URL ระบบ | `https://toyota12123.github.io/retail-sales-dashboard/` |
| GitHub | `https://github.com/toyota12123/retail-sales-dashboard` |
| ชื่อผู้ใช้ | `judge` |
| รหัสผ่าน | `12345678` |
| สิทธิ์ | ดูข้อมูลทุกหน้า + ส่งออก CSV ได้ · แก้ไขข้อมูลไม่ได้ (เว็บไม่มีฟังก์ชันเขียนข้อมูลกลับ) |

> หมายเหตุด้านความปลอดภัย: ระบบโฮสต์บน GitHub Pages (static) การล็อกอินจึงตรวจในเบราว์เซอร์ด้วย SHA-256 ของรหัสผ่าน (ไม่เก็บรหัสผ่านเป็นข้อความในโค้ด) เหมาะกับการคัดกรองผู้ใช้สำหรับการประกวด ข้อมูลทั้งหมดเป็นข้อมูลจำลองและลบข้อมูลส่วนบุคคลแล้ว

## 3 ขั้นดูคำตอบหลัก

1. **ภาพรวม** — KPI ยอดขายรวม 16.09 ล้านบาท, โต +11.4% ในปี 2025, กราฟแนวโน้มรายเดือน และผลเทียบเป้ารายจังหวัด
2. **สำรวจข้อมูล** — ใช้ตัวกรอง (ปี ภาค ช่องทาง หมวด กลุ่มลูกค้า สถานะ) ดูหมวดสินค้า (Electronics 49.2%) และอัตรายกเลิก/คืนตามช่องทาง (Mobile App 11.1%)
3. **คุณภาพข้อมูล / ตารางรายการขาย** — ดูการแก้ข้อมูล ก่อน → หลัง, การกระทบยอด และส่งออก CSV ตามตัวกรอง

## โครงสร้าง repo

```
retail-sales-dashboard/
├─ index.html                         เว็บแดชบอร์ด (HTML/CSS/JS ล้วน ไม่มีไลบรารีภายนอก)
├─ data/                              JSON ที่เว็บโหลด + data/csv/ สำหรับดาวน์โหลด (สร้างจาก notebook)
├─ notebooks/01_data_prep_eda.ipynb   pipeline: โหลด → ทำความสะอาด/ลบ PII → ตรวจคุณภาพ → กระทบยอด → ส่งออก → EDA
├─ data_raw/                          Excel ต้นทาง (ฉบับลบข้อมูลส่วนบุคคล)
├─ outputs/
│  ├─ clean/*.csv                     ข้อมูลสะอาด 4 ตาราง + correction log + แถวซ้ำที่ลบ
│  ├─ quality_report.csv              ผลตรวจกฎคุณภาพ 22 ข้อ (ผ่านทั้งหมด)
│  ├─ quality_before_after.csv        จำนวนแถว/ปัญหา ก่อน → หลัง
│  ├─ issue_summary.csv               ปัญหาที่แก้ แยกตามตาราง คอลัมน์ ประเภท
│  ├─ reconciliation.csv              กระทบยอด 14 รายการ (ผ่านทั้งหมด)
│  ├─ eda_summary_stats.csv           สถิติเชิงพรรณนา
│  ├─ target_2025_by_region.csv       ยอดขาย 2025 เทียบเป้ารายจังหวัด
│  ├─ key_metrics.csv                 ตัวเลขหลักที่ใช้ในสไลด์
│  ├─ data_dictionary.csv / .xlsx     พจนานุกรมข้อมูลภาษาไทย
│  └─ figures/fig01…fig07.png         กราฟ EDA
├─ docs/dictionary_spec.csv           นิยามฟิลด์ (ข้อความภาษาไทย) ที่ notebook ใช้สร้างพจนานุกรม
├─ docs/extract.ps1                   (ทางเลือก) ดึงข้อมูลจากโมเดล Power BI Desktop ผ่าน ADOMD
├─ requirements.txt
└─ .nojekyll                          ให้ GitHub Pages เสิร์ฟไฟล์ตามจริง
```

## วิธีรันซ้ำ (Reproducible pipeline)

```bash
pip install -r requirements.txt
jupyter nbconvert --to notebook --execute --inplace notebooks/01_data_prep_eda.ipynb
python -m http.server 8000      # แล้วเปิด http://localhost:8000
```

- Notebook อ่าน `data_raw/Retail_Sales_Mission01_deidentified.xlsx` (ถ้าวางไฟล์ต้นฉบับ `Retail_Sales_Cleaned_Mission01.xlsx` ไว้ในโฟลเดอร์เดียวกัน จะใช้ไฟล์ต้นฉบับและลบ PII ให้อัตโนมัติ)
- ทุกไฟล์ใน `outputs/` และ `data/` สร้างใหม่จาก notebook ทั้งหมด ไม่มีการแก้ด้วยมือ
- ตัวเลขในข้อความ What / So what / Now what คำนวณจากข้อมูลทุกครั้งที่รัน

## ขั้นตอนเตรียมข้อมูล (สรุป)

| ขั้น | รายละเอียด | ผล |
|---|---|---|
| ข้อมูลเข้า | Sales 5,000 · Customers 500 · Products 100 · Regions 20 แถว | – |
| ลบแถวซ้ำ | ลบตาม Answer Key: Sales 110, Customers 8 | Sales 4,890 · Customers 492 |
| แก้ค่า | 4,266 ช่อง 70 ประเภท (ค่าว่าง, รูปแบบวันที่/พ.ศ., รหัสผิดรูป, ราคา ×10, จำนวนติดลบ, ส่วนลดเกิน ฯลฯ) | บันทึกใน correction_log |
| ลบ PII | ชื่อ อีเมล เบอร์โทร ชื่อผู้จัดการภาค | ไม่เผยแพร่ |
| ตรวจคุณภาพ | PK/FK, ช่วงค่า, โดเมน, สูตร TotalSales, ค่าว่าง | 22/22 ผ่าน |
| กระทบยอด | จำนวนแถว, log ถูกนำไปใช้ 4,131/4,131 รายการ, ยอดรวม 16,090,558.35 บาทตรงทุกมิติ | 14/14 ผ่าน |

ข้อจำกัด: ค่า DateOfBirth ของลูกค้า Corporate ว่าง 60 แถวโดยตั้งใจ (ไม่เกี่ยวข้อง) · ข้อมูลปี 2026 มีถึง 30 พ.ย. การเทียบปีต่อปีใช้ ม.ค.–พ.ย. · ยอดขายนับทุกสถานะ (อัตรายกเลิก/คืนแสดงแยก)

## Deploy บน GitHub Pages

1. สร้าง repo สาธารณะชื่อ `retail-sales-dashboard` บน GitHub (ไม่ต้องติ๊กสร้าง README)
2. ในโฟลเดอร์นี้:
   ```bash
   git init -b main
   git add .
   git commit -m "Retail sales dashboard: notebook pipeline, outputs, web app"
   git remote add origin https://github.com/toyota12123/retail-sales-dashboard.git
   git push -u origin main
   ```
3. GitHub → Settings → Pages → Source: *Deploy from a branch* → Branch `main` / `(root)` → Save
4. รอ 1–2 นาที แล้วเปิด `https://toyota12123.github.io/retail-sales-dashboard/` ทดสอบจากมือถือ (ปิด Wi-Fi ใช้ 4G) และล็อกอินด้วยบัญชี judge

## เทคโนโลยีและการเข้าถึง

- HTML/CSS/JavaScript ล้วน กราฟวาดด้วย SVG ไม่มีไลบรารีภายนอก (ยกเว้นฟอนต์ Google Fonts)
- สถานะ กำลังโหลด / ไม่มีข้อมูล / เกิดข้อผิดพลาด ครบ พร้อมปุ่มลองใหม่และย้อนตัวกรอง
- รองรับมือถือ (ตารางแปลงเป็นการ์ด), โหมดมืด, คีย์บอร์ด, ป้ายกำกับสำหรับ screen reader
- รายงาน Power BI (4 หน้า) ทำคู่กันจากข้อมูลชุดเดียวกัน
