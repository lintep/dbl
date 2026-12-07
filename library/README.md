<div dir="rtl">

# پایگاه دادهٔ کتابخانهٔ دانشگاهی

این مجموعه برای تمرین SQL در درس آزمایشگاه پایگاه داده آماده شده است. سناریو از پروژهٔ [کتابخانه در `lintep/ap`](https://github.com/lintep/ap/tree/main/ap/projects/finalproject) گرفته شده و ثبت دانشجو، فهرست کتاب‌ها، موجودی نسخه‌ها، امانت و بازگشت را پوشش می‌دهد. همهٔ داده‌ها ساختگی‌اند.

## شروع کار

- [دانلود فایل SQLite](library.sqlite?raw=true) و باز کردن آن در ابزار دلخواه.
- [نمونه‌کوئری‌ها](queries.sql) برای تمرین فیلتر، پیوند جدول‌ها، گروه‌بندی، زیرکوئری و رتبه‌بندی.
- [اسکریپت ساخت و داده‌گذاری](build.sql) برای بازسازی همین مجموعه در یک فایل SQLite تازه.

برای اجرای نمونه‌ها یا ساخت یک نسخهٔ تازه با ابزار خط فرمان SQLite از دستورهای زیر استفاده کنید.

</div>

```sh
sqlite3 -header -column library.sqlite < queries.sql
sqlite3 library-fresh.sqlite < build.sql
```

<div dir="rtl">

## ساختار و حجم داده

| جدول | محتوا | تعداد |
| --- | --- | ---: |
| `departments` | گروه‌های آموزشی | ۶ |
| `students` | دانشجویان و وضعیت عضویت | ۲۴۰ |
| `categories` | موضوع‌های کتاب | ۱۲ |
| `authors` | نویسندگان | ۶۰ |
| `books` | عنوان‌های کتاب | ۱۴۴ |
| `book_authors` | پیوند چندبه‌چند کتاب و نویسنده | ۱۹۲ |
| `book_copies` | نسخه‌های فیزیکی کتاب‌ها | ۳۶۰ |
| `loans` | امانت‌های جاری و گذشته | ۱٬۷۵۴ |

هر امانت به یک دانشجو و یک نسخهٔ فیزیکی مربوط است. مقدار `NULL` در ستون `returned_on` نشان‌دهندهٔ امانت باز است. نمای `available_copies` نسخه‌های قابل امانتی را نشان می‌دهد که امانت باز ندارند.

تاریخ مبنا برای تمرین‌های مربوط به دیرکرد `2026-12-01` است. در این تاریخ ۷۴ امانت باز وجود دارد که ۳۳ مورد معوق‌اند. مجموعه همچنین شامل امانت‌های برگشتی به‌موقع و با تأخیر، کتاب‌های هرگز امانت‌داده‌نشده و دانشجویان بدون سابقهٔ امانت است.

</div>

<div dir="rtl">

## راه‌اندازی MySQL و MongoDB

از ریشهٔ مخزن، Docker Compose را اجرا کنید. در اولین راه‌اندازی، سرویس `seed` اسکریپت‌های دو پایگاه داده را مستقیماً از [اسکریپت ساخت SQLite](build.sql) تولید می‌کند. سپس هر دو سرویس پایگاه `library` را به‌صورت خودکار داده‌گذاری می‌کنند.

</div>

```sh
docker compose up -d --wait
docker compose ps
```

<div dir="rtl">

| سرویس | نشانی محلی | نام کاربری | گذرواژهٔ پیش‌فرض |
| --- | --- | --- | --- |
| phpMyAdmin | [http://localhost:8080](http://localhost:8080) | `library` | `library-lab` |
| MySQL | `localhost:3306` | `library` | `library-lab` |
| mongo-express | [http://localhost:8081](http://localhost:8081) | `library` | `library-web-lab` |
| MongoDB | `localhost:27017` | `library_admin` | `mongo-root-lab` |

پایگاه احراز هویت کاربر MongoDB، پایگاه `admin` است. در صورت تداخل پورت‌ها، می‌توانید `MYSQL_PORT`، `MONGO_PORT`، `PHPMYADMIN_PORT` و `MONGO_EXPRESS_PORT` را در یک فایل محلی `.env` یا در محیط shell تغییر دهید. برای تغییر گذرواژه‌های آزمایشگاهی از `MYSQL_PASSWORD`، `MYSQL_ROOT_PASSWORD`، `MONGO_ROOT_PASSWORD` و `MONGO_EXPRESS_PASSWORD` استفاده کنید. برای `MONGO_ROOT_PASSWORD` از حروف، ارقام یا نویسه‌های `-`، `_` و `.` استفاده کنید، چون این مقدار در URI اتصال هم به کار می‌رود.

داده‌های پایگاه‌ها پس از توقف کانتینرها در volumeهای Docker باقی می‌مانند. داده‌گذاری خودکار هنگام ایجاد volume تازهٔ پایگاه اجرا می‌شود. برای داشتن یک نسخهٔ آزمایشی مستقل، از یک نام پروژهٔ تازه استفاده کنید. اگر هر دو نسخه هم‌زمان اجرا می‌شوند، برای نسخهٔ دوم پورت‌های دیگری تنظیم کنید.

در MySQL نام و کلیدهای جدول‌ها با SQLite یکسان‌اند و تاریخ‌ها از نوع `DATE` هستند. در MongoDB کالکشن‌ها نام همان جدول‌ها را دارند، شناسه‌های عددی در `_id` قرار می‌گیرند و تاریخ‌ها به‌صورت BSON Date در UTC ذخیره می‌شوند. هر سه نسخه نمای `available_copies` را دارند.

## مقایسهٔ نتیجهٔ یک تمرین

در هر دو نمونه تعداد امانت‌های معوق در تاریخ مبنا **۳۳** است. کوئری SQL زیر در SQLite نیز قابل اجرا است.

</div>

```sql
SELECT COUNT(*) AS overdue_loans
FROM loans
WHERE returned_on IS NULL AND due_on < '2026-12-01';
```

```javascript
db.getSiblingDB("library").loans.countDocuments({
  returned_on: { $type: "null" },
  due_on: { $lt: ISODate("2026-12-01T00:00:00Z") }
});
```
