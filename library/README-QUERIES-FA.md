# تمرین‌های MySQL و MongoDB با داده‌های کتابخانه

این راهنما ترتیب اسلایدهای آموزش MongoDB را دنبال می‌کند. در هر تمرین ابتدا نیازمندی، سپس کوئری MySQL و خروجی مورد انتظار، و بعد دستور معادل در `mongosh` و خروجی آن آمده است.

## آماده‌سازی

برای راه‌اندازی MySQL 8.4 و MongoDB 8.0 از [Docker Compose مخزن](../docker-compose.yml) استفاده کنید. دستورها را در پایگاه `library` اجرا کنید. راهنمای اتصال، پنل‌های وب و داده‌گذاری اولیه در [راهنمای کتابخانه](README.md) آمده است.

```bash
docker compose up -d --wait
docker compose exec mysql mysql -u library -p library
docker compose exec mongodb mongosh -u library_admin --authenticationDatabase admin library
```

- کلید عددی `id` در بیشتر جدول‌ها، در MongoDB با نام `_id` ذخیره شده است. مجموعهٔ واسط `book_authors` کلیدهای `book_id` و `author_id` را دارد.
- تاریخ‌های MongoDB از نوع BSON Date و در UTC هستند. برای امانت معوق، تاریخ مرجع ثابت `2026-12-01` را به کار می‌بریم. `returned_on IS NULL` در MySQL و `$type: "null"` در MongoDB امانت باز را مشخص می‌کنند.
- خروجی‌ها مربوط به داده‌گذاری اولیه‌اند. وقتی فقط چند سطر اول نمایش داده شده، تعداد کل نتیجه هم نوشته شده است. صفرهای اعشاری پایانی و قالب نمایش تاریخ ممکن است بین ابزارها متفاوت باشند.

## خواندن داده با SELECT و find

### 1. همهٔ فیلدهای گروه‌های آموزشی را بدون شرط بخوانید.

**MySQL**

```sql
SELECT * FROM departments ORDER BY id;
```

**خروجی مورد انتظار MySQL**

```text
id | name
1 | مهندسی کامپیوتر
2 | ریاضی
3 | فیزیک
4 | مدیریت
5 | ادبیات
6 | معماری
```

**MongoDB**

```javascript
db.departments.find({}).sort({ _id: 1 }).toArray();
```

**خروجی مورد انتظار MongoDB**

```javascript
[
  { _id: 1, name: "مهندسی کامپیوتر" },
  { _id: 2, name: "ریاضی" },
  { _id: 3, name: "فیزیک" },
  { _id: 4, name: "مدیریت" },
  { _id: 5, name: "ادبیات" },
  { _id: 6, name: "معماری" }
]
```

### 2. موضوع کتاب با شناسهٔ ۱ را پیدا کنید.

**MySQL**

```sql
SELECT * FROM categories WHERE id = 1;
```

**خروجی مورد انتظار MySQL**

```text
id | name
1 | پایگاه داده
```

**MongoDB**

```javascript
db.categories.find({ _id: 1 }).toArray();
```

**خروجی مورد انتظار MongoDB**

```javascript
[
  { _id: 1, name: "پایگاه داده" }
]
```

### 3. کتاب‌های منتشرشده از ۲۰۲۲ تا پیش از ۲۰۲۵ را پیدا کنید.

**MySQL**

```sql
SELECT id, title, publication_year
FROM books
WHERE publication_year >= 2022 AND publication_year < 2025
ORDER BY id;
```

**خروجی مورد انتظار MySQL** (13 نتیجه، 3 مورد اول)

```text
id | title | publication_year
7 | Introduction to Physics | 2023
13 | مبانی پایگاه داده | 2024
22 | Foundations of Literature | 2023
```

**MongoDB**

```javascript
db.books.find(
  { publication_year: { $gte: 2022, $lt: 2025 } },
  { title: 1, publication_year: 1 }
).sort({ _id: 1 }).toArray();
```

**خروجی مورد انتظار MongoDB** (13 نتیجه، 3 مورد اول)

```javascript
[
  { _id: 7, title: "Introduction to Physics", publication_year: 2023 },
  { _id: 13, title: "مبانی پایگاه داده", publication_year: 2024 },
  { _id: 22, title: "Foundations of Literature", publication_year: 2023 }
]
```

### 4. کتاب‌های فارسیِ موضوع ۱ را با دو شرط هم‌زمان پیدا کنید.

**MySQL**

```sql
SELECT id, title, language
FROM books
WHERE category_id = 1 AND language = 'fa'
ORDER BY id;
```

**خروجی مورد انتظار MySQL** (9 نتیجه، 3 مورد اول)

```text
id | title | language
1 | آشنایی با پایگاه داده | fa
13 | مبانی پایگاه داده | fa
37 | روش‌های پژوهش در پایگاه داده | fa
```

**MongoDB**

```javascript
db.books.find(
  { category_id: 1, language: "fa" },
  { title: 1, language: 1 }
).sort({ _id: 1 }).toArray();
```

**خروجی مورد انتظار MongoDB** (9 نتیجه، 3 مورد اول)

```javascript
[
  { _id: 1, title: "آشنایی با پایگاه داده", language: "fa" },
  { _id: 13, title: "مبانی پایگاه داده", language: "fa" },
  { _id: 37, title: "روش‌های پژوهش در پایگاه داده", language: "fa" }
]
```

### 5. کتاب‌های انگلیسی‌ای را بیابید که از ۲۰۲۰ به بعد منتشر شده‌اند یا در موضوع ۲ هستند.

**MySQL**

```sql
SELECT id, title, category_id, publication_year
FROM books
WHERE language = 'en' AND (publication_year >= 2020 OR category_id = 2)
ORDER BY id;
```

**خروجی مورد انتظار MySQL** (7 نتیجه، 3 مورد اول)

```text
id | title | category_id | publication_year
7 | Introduction to Physics | 7 | 2023
14 | Foundations of Programming | 2 | 1999
22 | Foundations of Literature | 10 | 2023
```

**MongoDB**

```javascript
db.books.find(
  { language: "en", $or: [{ publication_year: { $gte: 2020 } }, { category_id: 2 }] },
  { title: 1, category_id: 1, publication_year: 1 }
).sort({ _id: 1 }).toArray();
```

**خروجی مورد انتظار MongoDB** (7 نتیجه، 3 مورد اول)

```javascript
[
  { _id: 7, title: "Introduction to Physics", category_id: 7, publication_year: 2023 },
  { _id: 14, title: "Foundations of Programming", category_id: 2, publication_year: 1999 },
  { _id: 22, title: "Foundations of Literature", category_id: 10, publication_year: 2023 }
]
```

### 6. از موضوع‌های ۱ و ۲، کتاب‌هایی با الگوی آغازین «آشنایی» پیدا کنید.

**MySQL**

```sql
SELECT id, title
FROM books
WHERE category_id IN (1, 2) AND title LIKE 'آشنایی%'
ORDER BY id;
```

**خروجی مورد انتظار MySQL**

```text
id | title
1 | آشنایی با پایگاه داده
2 | آشنایی با برنامه‌نویسی
```

**MongoDB**

```javascript
db.books.find(
  { category_id: { $in: [1, 2] }, title: /^آشنایی/ },
  { title: 1 }
).sort({ _id: 1 }).toArray();
```

**خروجی مورد انتظار MongoDB**

```javascript
[
  { _id: 1, title: "آشنایی با پایگاه داده" },
  { _id: 2, title: "آشنایی با برنامه‌نویسی" }
]
```

### 7. از دانشجویان گروه ۱ فقط شمارهٔ دانشجویی و نام را نمایش دهید.

**MySQL**

```sql
SELECT student_number, full_name
FROM students
WHERE department_id = 1
ORDER BY id;
```

**خروجی مورد انتظار MySQL** (43 نتیجه، 3 مورد اول)

```text
student_number | full_name
ST0006 | سامان احمدی
ST0011 | نرگس احمدی
ST0017 | آوا رضایی
```

**MongoDB**

```javascript
db.students.find(
  { department_id: 1 },
  { _id: 0, student_number: 1, full_name: 1 }
).sort({ _id: 1 }).toArray();
```

**خروجی مورد انتظار MongoDB** (43 نتیجه، 3 مورد اول)

```javascript
[
  { student_number: "ST0006", full_name: "سامان احمدی" },
  { student_number: "ST0011", full_name: "نرگس احمدی" },
  { student_number: "ST0017", full_name: "آوا رضایی" }
]
```

### 8. کتاب‌ها را از جدید به قدیم مرتب کنید و صفحهٔ دومِ سه‌تایی را بدهید.

**MySQL**

```sql
SELECT catalog_code, title, publication_year
FROM books
ORDER BY publication_year DESC, id
LIMIT 3 OFFSET 3;
```

**خروجی مورد انتظار MySQL**

```text
catalog_code | title | publication_year
BK0115 | کاربردهای فیزیک | 2026
BK0130 | چشم‌اندازهای ادبیات | 2026
BK0049 | مطالعهٔ موردی در پایگاه داده | 2025
```

**MongoDB**

```javascript
db.books.find({}, { _id: 0, catalog_code: 1, title: 1, publication_year: 1 })
  .sort({ publication_year: -1, _id: 1 }).skip(3).limit(3).toArray();
```

**خروجی مورد انتظار MongoDB**

```javascript
[
  { catalog_code: "BK0115", title: "کاربردهای فیزیک", publication_year: 2026 },
  { catalog_code: "BK0130", title: "چشم‌اندازهای ادبیات", publication_year: 2026 },
  { catalog_code: "BK0049", title: "مطالعهٔ موردی در پایگاه داده", publication_year: 2025 }
]
```

شناسهٔ یکتا ترتیب رکوردهای دارای سال انتشار یکسان را مشخص می‌کند.

### 9. مدت امانت را برای امانت‌های بازگشته بر حسب روز محاسبه کنید.

**MySQL**

```sql
SELECT id AS loan_id, DATEDIFF(returned_on, borrowed_on) AS held_days
FROM loans
WHERE returned_on IS NOT NULL
ORDER BY id;
```

**خروجی مورد انتظار MySQL** (1680 نتیجه، 3 مورد اول)

```text
loan_id | held_days
1 | 8
2 | 4
3 | 16
```

**MongoDB**

```javascript
db.loans.aggregate([
  { $match: { returned_on: { $type: "date" } } },
  { $sort: { _id: 1 } },
  { $project: {
    _id: 0, loan_id: "$_id",
    held_days: { $dateDiff: { startDate: "$borrowed_on", endDate: "$returned_on", unit: "day" } }
  } }
]).toArray();
```

**خروجی مورد انتظار MongoDB** (1680 نتیجه، 3 مورد اول)

```javascript
[
  { loan_id: 1, held_days: 8 },
  { loan_id: 2, held_days: 4 },
  { loan_id: 3, held_days: 16 }
]
```

## گروه‌بندی و توابع تجمیعی

### 10. تعداد امانت‌های باز و وضعیت‌های متمایز موجودی را گزارش کنید.

**MySQL**

```sql
SELECT COUNT(*) AS open_loans FROM loans WHERE returned_on IS NULL;

SELECT DISTINCT inventory_status
FROM book_copies
ORDER BY inventory_status;
```

**خروجی مورد انتظار MySQL**

```text
open_loans
74

inventory_status
circulating
repair
withdrawn
```

**MongoDB**

```javascript
db.loans.countDocuments({ returned_on: { $type: "null" } });

db.book_copies.distinct("inventory_status").sort();
```

**خروجی مورد انتظار MongoDB**

```text
74
["circulating", "repair", "withdrawn"]
```

### 11. برای هر موضوع، تعداد کتاب و میانگین سال انتشار را محاسبه کنید.

**MySQL**

```sql
SELECT category_id, COUNT(*) AS book_count,
       ROUND(AVG(publication_year), 2) AS avg_year
FROM books
GROUP BY category_id
ORDER BY category_id;
```

**خروجی مورد انتظار MySQL** (12 نتیجه، 3 مورد اول)

```text
category_id | book_count | avg_year
1 | 12 | 2012.17
2 | 12 | 2011.17
3 | 12 | 2007.5
```

**MongoDB**

```javascript
db.books.aggregate([
  { $group: { _id: "$category_id", book_count: { $sum: 1 }, avg_year: { $avg: "$publication_year" } } },
  { $sort: { _id: 1 } },
  { $project: { _id: 0, category_id: "$_id", book_count: 1, avg_year: { $round: ["$avg_year", 2] } } }
]).toArray();
```

**خروجی مورد انتظار MongoDB** (12 نتیجه، 3 مورد اول)

```javascript
[
  { category_id: 1, book_count: 12, avg_year: 2012.17 },
  { category_id: 2, book_count: 12, avg_year: 2011.17 },
  { category_id: 3, book_count: 12, avg_year: 2007.5 }
]
```

### 12. موضوع‌هایی را بیابید که میانگین سال انتشار کتاب‌های فارسی‌شان بیشتر از ۲۰۱۱ است.

**MySQL**

```sql
SELECT category_id, ROUND(AVG(publication_year), 2) AS avg_year
FROM books
WHERE language = 'fa'
GROUP BY category_id
HAVING AVG(publication_year) > 2011
ORDER BY avg_year DESC, category_id;
```

**خروجی مورد انتظار MySQL** (5 نتیجه، 3 مورد اول)

```text
category_id | avg_year
1 | 2014.78
4 | 2014.33
7 | 2014.33
```

**MongoDB**

```javascript
db.books.aggregate([
  { $match: { language: "fa" } },
  { $group: { _id: "$category_id", avg_year: { $avg: "$publication_year" } } },
  { $match: { avg_year: { $gt: 2011 } } },
  { $project: { _id: 0, category_id: "$_id", avg_year: { $round: ["$avg_year", 2] } } },
  { $sort: { avg_year: -1, category_id: 1 } }
]).toArray();
```

**خروجی مورد انتظار MongoDB** (5 نتیجه، 3 مورد اول)

```javascript
[
  { category_id: 1, avg_year: 2014.78 },
  { category_id: 4, avg_year: 2014.33 },
  { category_id: 7, avg_year: 2014.33 }
]
```

فیلتر `WHERE` قبل از گروه‌بندی و `HAVING` بعد از آن اعمال می‌شود.

### 13. برای هر جفت موضوع و زبان، قدیمی‌ترین و جدیدترین سال انتشار را پیدا کنید.

**MySQL**

```sql
SELECT category_id, language,
       MIN(publication_year) AS first_year, MAX(publication_year) AS last_year
FROM books
GROUP BY category_id, language
ORDER BY category_id, language;
```

**خروجی مورد انتظار MySQL** (24 نتیجه، 3 مورد اول)

```text
category_id | language | first_year | last_year
1 | en | 1995 | 2015
1 | fa | 2004 | 2026
2 | en | 1999 | 2023
```

**MongoDB**

```javascript
db.books.aggregate([
  { $group: {
    _id: { category_id: "$category_id", language: "$language" },
    first_year: { $min: "$publication_year" }, last_year: { $max: "$publication_year" }
  } },
  { $project: { _id: 0, category_id: "$_id.category_id", language: "$_id.language",
                first_year: 1, last_year: 1 } },
  { $sort: { category_id: 1, language: 1 } }
]).toArray();
```

**خروجی مورد انتظار MongoDB** (24 نتیجه، 3 مورد اول)

```javascript
[
  { category_id: 1, language: "en", first_year: 1995, last_year: 2015 },
  { category_id: 1, language: "fa", first_year: 2004, last_year: 2026 },
  { category_id: 2, language: "en", first_year: 1999, last_year: 2023 }
]
```

## اتصال و زیرپرس‌وجو

### 14. برای دانشجویان ۱۹۸ تا ۲۰۲، آخرین شناسهٔ امانت را همراه دانشجویان بدون امانت نمایش دهید.

**MySQL**

```sql
SELECT s.id AS student_id, s.full_name, MAX(l.id) AS last_loan_id
FROM students AS s
LEFT JOIN loans AS l ON l.student_id = s.id
WHERE s.id BETWEEN 198 AND 202
GROUP BY s.id, s.full_name
ORDER BY s.id;
```

**خروجی مورد انتظار MySQL**

```text
student_id | full_name | last_loan_id
198 | سامان سلیمانی | 1681
199 | مریم سلیمانی | 1700
200 | آرمان سلیمانی | 1168
201 | سارا سلیمانی | NULL
202 | کیان سلیمانی | NULL
```

**MongoDB**

```javascript
db.students.aggregate([
  { $match: { _id: { $gte: 198, $lte: 202 } } },
  { $lookup: { from: "loans", localField: "_id", foreignField: "student_id", as: "loans" } },
  { $unwind: { path: "$loans", preserveNullAndEmptyArrays: true } },
  { $group: { _id: "$_id", full_name: { $first: "$full_name" }, last_loan_id: { $max: "$loans._id" } } },
  { $sort: { _id: 1 } },
  { $project: { _id: 0, student_id: "$_id", full_name: 1, last_loan_id: 1 } }
]).toArray();
```

**خروجی مورد انتظار MongoDB**

```javascript
[
  { student_id: 198, full_name: "سامان سلیمانی", last_loan_id: 1681 },
  { student_id: 199, full_name: "مریم سلیمانی", last_loan_id: 1700 },
  { student_id: 200, full_name: "آرمان سلیمانی", last_loan_id: 1168 },
  { student_id: 201, full_name: "سارا سلیمانی", last_loan_id: null },
  { student_id: 202, full_name: "کیان سلیمانی", last_loan_id: null }
]
```

شناسه‌های امانت در دادهٔ پایه به ترتیب زمان تولید شده‌اند. نگه‌داشتن آرایهٔ خالی هنگام `$unwind` نتیجهٔ معادل `LEFT JOIN` را ممکن می‌کند.

### 15. عنوان کتاب و نام موضوعش را با اتصال داخلی نمایش دهید.

**MySQL**

```sql
SELECT b.id AS book_id, b.title, c.name AS category
FROM books AS b
JOIN categories AS c ON c.id = b.category_id
ORDER BY b.id;
```

**خروجی مورد انتظار MySQL** (144 نتیجه، 3 مورد اول)

```text
book_id | title | category
1 | آشنایی با پایگاه داده | پایگاه داده
2 | آشنایی با برنامه‌نویسی | برنامه‌نویسی
3 | Introduction to Networks | شبکه
```

**MongoDB**

```javascript
db.books.aggregate([
  { $lookup: { from: "categories", localField: "category_id", foreignField: "_id", as: "category" } },
  { $unwind: "$category" },
  { $sort: { _id: 1 } },
  { $project: { _id: 0, book_id: "$_id", title: 1, category: "$category.name" } }
]).toArray();
```

**خروجی مورد انتظار MongoDB** (144 نتیجه، 3 مورد اول)

```javascript
[
  { book_id: 1, title: "آشنایی با پایگاه داده", category: "پایگاه داده" },
  { book_id: 2, title: "آشنایی با برنامه‌نویسی", category: "برنامه‌نویسی" },
  { book_id: 3, title: "Introduction to Networks", category: "شبکه" }
]
```

### 16. شماره و نام دانشجویان دارای امانت باز را با زیرپرس‌وجوی IN به دست آورید.

**MySQL**

```sql
SELECT student_number, full_name
FROM students
WHERE id IN (SELECT student_id FROM loans WHERE returned_on IS NULL)
ORDER BY id;
```

**خروجی مورد انتظار MySQL** (73 نتیجه، 3 مورد اول)

```text
student_number | full_name
ST0002 | علی احمدی
ST0003 | نگار احمدی
ST0005 | ترانه احمدی
```

**MongoDB**

```javascript
const borrowers = db.loans.distinct("student_id", { returned_on: { $type: "null" } });
db.students.find(
  { _id: { $in: borrowers } },
  { _id: 0, student_number: 1, full_name: 1 }
).sort({ _id: 1 }).toArray();
```

**خروجی مورد انتظار MongoDB** (73 نتیجه، 3 مورد اول)

```javascript
[
  { student_number: "ST0002", full_name: "علی احمدی" },
  { student_number: "ST0003", full_name: "نگار احمدی" },
  { student_number: "ST0005", full_name: "ترانه احمدی" }
]
```

این معادل ساده دو درخواست به MongoDB می‌فرستد. تمرین بعد همین نوع مسئله را با یک خط لوله حل می‌کند.

### 17. دانشجویانی را پیدا کنید که دست‌کم یک امانت بازِ معوق دارند.

**MySQL**

```sql
SELECT student_number, full_name
FROM students AS s
WHERE EXISTS (
  SELECT 1 FROM loans AS l
  WHERE l.student_id = s.id AND l.returned_on IS NULL AND l.due_on < '2026-12-01'
)
ORDER BY s.id;
```

**خروجی مورد انتظار MySQL** (33 نتیجه، 3 مورد اول)

```text
student_number | full_name
ST0002 | علی احمدی
ST0003 | نگار احمدی
ST0005 | ترانه احمدی
```

**MongoDB**

```javascript
db.students.aggregate([
  { $lookup: {
    from: "loans", localField: "_id", foreignField: "student_id", as: "matches",
    pipeline: [
      { $match: { returned_on: { $type: "null" }, due_on: { $lt: ISODate("2026-12-01T00:00:00Z") } } },
      { $limit: 1 }
    ]
  } },
  { $match: { "matches.0": { $exists: true } } },
  { $sort: { _id: 1 } },
  { $project: { _id: 0, student_number: 1, full_name: 1 } }
]).toArray();
```

**خروجی مورد انتظار MongoDB** (33 نتیجه، 3 مورد اول)

```javascript
[
  { student_number: "ST0002", full_name: "علی احمدی" },
  { student_number: "ST0003", full_name: "نگار احمدی" },
  { student_number: "ST0005", full_name: "ترانه احمدی" }
]
```

### 18. کتاب‌هایی را پیدا کنید که سال انتشارشان بالاتر از میانگین کل است.

**MySQL**

```sql
SELECT id, title, publication_year
FROM books
WHERE publication_year > (SELECT AVG(publication_year) FROM books)
ORDER BY id;
```

**خروجی مورد انتظار MySQL** (72 نتیجه، 3 مورد اول)

```text
id | title | publication_year
1 | آشنایی با پایگاه داده | 2013
2 | آشنایی با برنامه‌نویسی | 2020
6 | آشنایی با آمار | 2016
```

**MongoDB**

```javascript
db.books.aggregate([
  { $setWindowFields: { output: {
    avg_year: { $avg: "$publication_year", window: { documents: ["unbounded", "unbounded"] } }
  } } },
  { $match: { $expr: { $gt: ["$publication_year", "$avg_year"] } } },
  { $sort: { _id: 1 } },
  { $project: { title: 1, publication_year: 1 } }
]).toArray();
```

**خروجی مورد انتظار MongoDB** (72 نتیجه، 3 مورد اول)

```javascript
[
  { _id: 1, title: "آشنایی با پایگاه داده", publication_year: 2013 },
  { _id: 2, title: "آشنایی با برنامه‌نویسی", publication_year: 2020 },
  { _id: 6, title: "آشنایی با آمار", publication_year: 2016 }
]
```

## آرایه‌ها، گزارش‌گیری و تحلیل پیشرفته

### 19. عنوان کتاب‌هایی را بیابید که نویسندهٔ شمارهٔ ۱۸ در فهرست نویسندگانشان هست.

**MySQL**

```sql
SELECT b.id AS book_id, b.title
FROM books AS b
WHERE EXISTS (SELECT 1 FROM book_authors AS a WHERE a.book_id = b.id AND a.author_id = 18)
ORDER BY b.id;
```

**خروجی مورد انتظار MySQL** (5 نتیجه، 3 مورد اول)

```text
book_id | title
1 | آشنایی با پایگاه داده
48 | Research Methods in Environmental Science
61 | مفاهیم پیشرفتهٔ پایگاه داده
```

**MongoDB**

```javascript
db.books.aggregate([
  { $lookup: { from: "book_authors", localField: "_id", foreignField: "book_id", as: "authors" } },
  { $match: { "authors.author_id": 18 } },
  { $sort: { _id: 1 } },
  { $project: { _id: 0, book_id: "$_id", title: 1 } }
]).toArray();
```

**خروجی مورد انتظار MongoDB** (5 نتیجه، 3 مورد اول)

```javascript
[
  { book_id: 1, title: "آشنایی با پایگاه داده" },
  { book_id: 48, title: "Research Methods in Environmental Science" },
  { book_id: 61, title: "مفاهیم پیشرفتهٔ پایگاه داده" }
]
```

در مجموعهٔ پایهٔ `books` فیلد `authors` وجود ندارد. `$lookup` آن را برای این پرس‌وجو به شکل آرایه می‌سازد.

### 20. کتاب‌هایی را بیابید که نویسندهٔ ۱۸ دقیقاً نویسندهٔ اولشان است.

**MySQL**

```sql
SELECT b.id AS book_id, b.title
FROM books AS b
WHERE EXISTS (
  SELECT 1 FROM book_authors AS a
  WHERE a.book_id = b.id AND a.author_id = 18 AND a.author_order = 1
)
ORDER BY b.id;
```

**خروجی مورد انتظار MySQL**

```text
book_id | title
1 | آشنایی با پایگاه داده
61 | مفاهیم پیشرفتهٔ پایگاه داده
121 | Perspectives on Databases
```

**MongoDB**

```javascript
db.books.aggregate([
  { $lookup: { from: "book_authors", localField: "_id", foreignField: "book_id", as: "authors" } },
  { $match: { authors: { $elemMatch: { author_id: 18, author_order: 1 } } } },
  { $sort: { _id: 1 } },
  { $project: { _id: 0, book_id: "$_id", title: 1 } }
]).toArray();
```

**خروجی مورد انتظار MongoDB**

```javascript
[
  { book_id: 1, title: "آشنایی با پایگاه داده" },
  { book_id: 61, title: "مفاهیم پیشرفتهٔ پایگاه داده" },
  { book_id: 121, title: "Perspectives on Databases" }
]
```

`$elemMatch` تضمین می‌کند شناسه و ترتیب به یک عضو آرایه مربوط باشند.

### 21. امانت‌ها را به چهار وضعیتِ باز، معوق، برگشتِ به‌موقع و برگشتِ با تأخیر دسته‌بندی کنید.

**MySQL**

```sql
WITH labeled AS (
  SELECT CASE
    WHEN returned_on IS NULL AND due_on < '2026-12-01' THEN 'overdue'
    WHEN returned_on IS NULL THEN 'open'
    WHEN returned_on > due_on THEN 'returned_late'
    ELSE 'returned_on_time'
  END AS loan_state
  FROM loans
)
SELECT loan_state, COUNT(*) AS loan_count
FROM labeled GROUP BY loan_state ORDER BY loan_state;
```

**خروجی مورد انتظار MySQL**

```text
loan_state | loan_count
open | 41
overdue | 33
returned_late | 891
returned_on_time | 789
```

**MongoDB**

```javascript
db.loans.aggregate([
  { $project: { loan_state: { $switch: {
    branches: [
      { case: { $and: [
        { $eq: ["$returned_on", null] },
        { $lt: ["$due_on", ISODate("2026-12-01T00:00:00Z")] }
      ] }, then: "overdue" },
      { case: { $eq: ["$returned_on", null] }, then: "open" },
      { case: { $gt: ["$returned_on", "$due_on"] }, then: "returned_late" }
    ],
    default: "returned_on_time"
  } } } },
  { $group: { _id: "$loan_state", loan_count: { $sum: 1 } } },
  { $sort: { _id: 1 } },
  { $project: { _id: 0, loan_state: "$_id", loan_count: 1 } }
]).toArray();
```

**خروجی مورد انتظار MongoDB**

```javascript
[
  { loan_state: "open", loan_count: 41 },
  { loan_state: "overdue", loan_count: 33 },
  { loan_state: "returned_late", loan_count: 891 },
  { loan_state: "returned_on_time", loan_count: 789 }
]
```

### 22. تعداد امانت‌های ثبت‌شده در هر ماه سال ۲۰۲۴ را گزارش کنید.

**MySQL**

```sql
SELECT DATE_FORMAT(borrowed_on, '%Y-%m') AS loan_month,
       COUNT(*) AS loan_count
FROM loans
WHERE borrowed_on >= '2024-01-01' AND borrowed_on < '2025-01-01'
GROUP BY loan_month
ORDER BY loan_month;
```

**خروجی مورد انتظار MySQL**

```text
loan_month | loan_count
2024-01 | 110
2024-02 | 72
2024-06 | 53
2024-07 | 110
2024-08 | 47
2024-12 | 83
```

**MongoDB**

```javascript
db.loans.aggregate([
  { $match: { borrowed_on: {
    $gte: ISODate("2024-01-01T00:00:00Z"), $lt: ISODate("2025-01-01T00:00:00Z")
  } } },
  { $group: { _id: { $dateTrunc: { date: "$borrowed_on", unit: "month", timezone: "UTC" } },
              loan_count: { $sum: 1 } } },
  { $sort: { _id: 1 } },
  { $project: { _id: 0, loan_month: { $dateToString: { date: "$_id", format: "%Y-%m", timezone: "UTC" } },
                loan_count: 1 } }
]).toArray();
```

**خروجی مورد انتظار MongoDB**

```javascript
[
  { loan_month: "2024-01", loan_count: 110 },
  { loan_month: "2024-02", loan_count: 72 },
  { loan_month: "2024-06", loan_count: 53 },
  { loan_month: "2024-07", loan_count: 110 },
  { loan_month: "2024-08", loan_count: 47 },
  { loan_month: "2024-12", loan_count: 83 }
]
```

### 23. کتاب‌ها را در هر موضوع بر اساس تازگی رتبه‌بندی کنید و رتبه‌های اول و دوم را بیاورید.

**MySQL**

```sql
WITH ranked AS (
  SELECT id AS book_id, title, category_id, publication_year,
         DENSE_RANK() OVER (PARTITION BY category_id ORDER BY publication_year DESC) AS publication_rank
  FROM books
)
SELECT book_id, title, category_id, publication_year, publication_rank
FROM ranked
WHERE publication_rank <= 2
ORDER BY category_id, publication_rank, book_id;
```

**خروجی مورد انتظار MySQL** (24 نتیجه، 3 مورد اول)

```text
book_id | title | category_id | publication_year | publication_rank
85 | درس‌نامهٔ پایگاه داده | 1 | 2026 | 1
49 | مطالعهٔ موردی در پایگاه داده | 1 | 2025 | 2
110 | Applications of Programming | 2 | 2023 | 1
```

**MongoDB**

```javascript
db.books.aggregate([
  { $setWindowFields: { partitionBy: "$category_id", sortBy: { publication_year: -1 },
                        output: { publication_rank: { $denseRank: {} } } } },
  { $match: { publication_rank: { $lte: 2 } } },
  { $sort: { category_id: 1, publication_rank: 1, _id: 1 } },
  { $project: { _id: 0, book_id: "$_id", title: 1, category_id: 1,
                publication_year: 1, publication_rank: 1 } }
]).toArray();
```

**خروجی مورد انتظار MongoDB** (24 نتیجه، 3 مورد اول)

```javascript
[
  { book_id: 85, title: "درس‌نامهٔ پایگاه داده", category_id: 1, publication_year: 2026, publication_rank: 1 },
  { book_id: 49, title: "مطالعهٔ موردی در پایگاه داده", category_id: 1, publication_year: 2025, publication_rank: 2 },
  { book_id: 110, title: "Applications of Programming", category_id: 2, publication_year: 2023, publication_rank: 1 }
]
```

### 24. در یک گزارش، تعداد کتاب‌ها به تفکیک زبان و دو عنوان جدید را به دست آورید.

**MySQL**

```sql
SELECT language, COUNT(*) AS book_count
FROM books
GROUP BY language
ORDER BY language;

SELECT catalog_code, title, publication_year
FROM books
ORDER BY publication_year DESC, id
LIMIT 2;
```

**خروجی مورد انتظار MySQL**

```text
language | book_count
en | 36
fa | 108

catalog_code | title | publication_year
BK0012 | آشنایی با علوم محیطی | 2026
BK0085 | درس‌نامهٔ پایگاه داده | 2026
```

**MongoDB**

```javascript
db.books.aggregate([
  { $facet: {
    by_language: [
      { $group: { _id: "$language", book_count: { $sum: 1 } } },
      { $sort: { _id: 1 } },
      { $project: { _id: 0, language: "$_id", book_count: 1 } }
    ],
    newest: [
      { $sort: { publication_year: -1, _id: 1 } },
      { $limit: 2 },
      { $project: { _id: 0, catalog_code: 1, title: 1, publication_year: 1 } }
    ]
  } }
]).toArray();
```

**خروجی مورد انتظار MongoDB**

```text
[
  {
    "by_language": [
      {
        "language": "en",
        "book_count": 36
      },
      {
        "language": "fa",
        "book_count": 108
      }
    ],
    "newest": [
      {
        "catalog_code": "BK0012",
        "title": "آشنایی با علوم محیطی",
        "publication_year": 2026
      },
      {
        "catalog_code": "BK0085",
        "title": "درس‌نامهٔ پایگاه داده",
        "publication_year": 2026
      }
    ]
  }
]
```

در MySQL دو مجموعهٔ نتیجه داریم. MongoDB دو آرایه را داخل یک سند برمی‌گرداند.

## تغییر داده، شاخص و اعتبارسنجی

تمرین‌های ۲۵ تا ۲۷ را به‌ترتیب اجرا کنید. این سه تمرین فقط کتاب آزمایشی `LAB999` را درج، اصلاح و حذف می‌کنند. برای تمرین‌های ۲۸ تا ۳۰ از محیط آزمایشی استفاده کنید.

### 25. یک کتاب آزمایشی با شناسهٔ ۹۹۹ درج کنید.

**MySQL**

```sql
INSERT INTO books (id, catalog_code, title, category_id, publication_year, language)
VALUES (999, 'LAB999', 'تمرین پایگاه داده', 1, 2025, 'fa');

SELECT catalog_code, title, publication_year FROM books WHERE id = 999;
```

**خروجی مورد انتظار MySQL**

```text
1 row affected

catalog_code | title | publication_year
LAB999 | تمرین پایگاه داده | 2025
```

**MongoDB**

```javascript
db.books.insertOne({
  _id: 999, catalog_code: "LAB999", title: "تمرین پایگاه داده",
  category_id: 1, publication_year: 2025, language: "fa"
});
db.books.find(
  { _id: 999 }, { _id: 0, catalog_code: 1, title: 1, publication_year: 1 }
).toArray();
```

**خروجی مورد انتظار MongoDB**

```text
{ acknowledged: true, insertedId: 999 }
[{ catalog_code: "LAB999", title: "تمرین پایگاه داده", publication_year: 2025 }]
```

### 26. سال انتشار همین کتاب آزمایشی را یک سال افزایش دهید.

**MySQL**

```sql
UPDATE books
SET publication_year = publication_year + 1
WHERE id = 999 AND catalog_code = 'LAB999';

SELECT catalog_code, publication_year FROM books WHERE id = 999 AND catalog_code = 'LAB999';
```

**خروجی مورد انتظار MySQL**

```text
1 row affected

catalog_code | publication_year
LAB999 | 2026
```

**MongoDB**

```javascript
db.books.updateOne({ _id: 999, catalog_code: "LAB999" }, { $inc: { publication_year: 1 } });
db.books.find({ _id: 999, catalog_code: "LAB999" }, { _id: 0, catalog_code: 1, publication_year: 1 }).toArray();
```

**خروجی مورد انتظار MongoDB**

```text
matchedCount: 1, modifiedCount: 1
[{ catalog_code: "LAB999", publication_year: 2026 }]
```

### 27. کتاب آزمایشی را پس از مشاهدهٔ رکورد حذف کنید.

**MySQL**

```sql
SELECT catalog_code FROM books WHERE id = 999 AND catalog_code = 'LAB999';

DELETE FROM books WHERE id = 999 AND catalog_code = 'LAB999';

SELECT COUNT(*) AS remaining FROM books WHERE id = 999 AND catalog_code = 'LAB999';
```

**خروجی مورد انتظار MySQL**

```text
catalog_code
LAB999

1 row affected

remaining
0
```

**MongoDB**

```javascript
db.books.find({ _id: 999, catalog_code: "LAB999" }, { _id: 0, catalog_code: 1 }).toArray();
db.books.deleteOne({ _id: 999, catalog_code: "LAB999" });
db.books.countDocuments({ _id: 999, catalog_code: "LAB999" });
```

**خروجی مورد انتظار MongoDB**

```text
[{ catalog_code: "LAB999" }]
{ acknowledged: true, deletedCount: 1 }
0
```

### 28. برای جست‌وجوی امانت با شناسهٔ دانشجو و بازهٔ سررسید، شاخص مرکب ایجاد کنید.

**MySQL**

```sql
CREATE INDEX ix_loans_student_due ON loans (student_id, due_on);

SHOW INDEX FROM loans WHERE Key_name = 'ix_loans_student_due';
```

**خروجی مورد انتظار MySQL**

```text
Key_name | Seq_in_index | Column_name
ix_loans_student_due | 1 | student_id
ix_loans_student_due | 2 | due_on
```

**MongoDB**

```javascript
db.loans.createIndex({ student_id: 1, due_on: 1 }, { name: "ix_loans_student_due" });
db.loans.getIndexes().filter(index => index.name === "ix_loans_student_due");
```

**خروجی مورد انتظار MongoDB**

```text
"ix_loans_student_due"
[{ name: "ix_loans_student_due", key: { student_id: 1, due_on: 1 } }]
```

خروجی فهرست شاخص‌ها به ستون‌ها و فیلدهای مرتبط خلاصه شده است. برای مقایسهٔ برنامهٔ اجرا، تمرین بعد را یک بار قبل و یک بار بعد از ساخت شاخص اجرا کنید.

### 29. برنامهٔ اجرای جست‌وجوی امانت‌های دانشجوی ۱ را بررسی کنید.

**MySQL**

```sql
EXPLAIN ANALYZE
SELECT id, due_on FROM loans WHERE student_id = 1 AND due_on >= '2023-01-01' ORDER BY due_on;
```

**خروجی مورد انتظار MySQL**

```text
actual rows: 1 در خروجی مرحلهٔ نهایی
مسیر ممکن: Index range scan
```

**MongoDB**

```javascript
db.loans.find(
  { student_id: 1, due_on: { $gte: ISODate("2023-01-01T00:00:00Z") } },
  { _id: 1, due_on: 1 }
).sort({ due_on: 1 }).explain("executionStats");
```

**خروجی مورد انتظار MongoDB**

```text
executionStats.nReturned: 1
مسیر ممکن: IXSCAN به‌همراه FETCH
```

این خروجی خلاصه است. مسیر اجرا و زمان‌ها به آمار داده و تصمیم بهینه‌ساز بستگی دارند.

### 30. در یک جدول و مجموعهٔ تمرینی، درج مدت امانت صفر را با اعتبارسنجی رد کنید.

**MySQL**

```sql
CREATE TEMPORARY TABLE lab_loan_validation (
  id INT PRIMARY KEY,
  loan_days INT NOT NULL,
  CONSTRAINT chk_lab_loan_days CHECK (loan_days BETWEEN 1 AND 30)
);

INSERT INTO lab_loan_validation (id, loan_days) VALUES (1, 0);
```

**خروجی مورد انتظار MySQL**

```text
ERROR 3819 (HY000): Check constraint 'chk_lab_loan_days' is violated.
```

**MongoDB**

```javascript
db.createCollection("lab_loan_validation", {
  validator: { $jsonSchema: {
    bsonType: "object",
    required: ["loan_days"],
    properties: {
      loan_days: { bsonType: ["int", "long"], minimum: 1, maximum: 30 }
    }
  } },
  validationLevel: "strict",
  validationAction: "error"
});
db.lab_loan_validation.insertOne({ _id: 1, loan_days: NumberInt(0) });
```

**خروجی مورد انتظار MongoDB**

```text
MongoServerError: Document failed validation (code 121)
```

جدول موقت MySQL با پایان نشست حذف می‌شود. در MongoDB می‌توانید پس از تمرین مجموعهٔ آزمایشی را با `db.lab_loan_validation.drop()` حذف کنید.

## منابع

- [نگاشت دستورهای SQL به MongoDB](https://www.mongodb.com/docs/manual/reference/sql-comparison/)
- [مرحلهٔ `$setWindowFields` در MongoDB](https://www.mongodb.com/docs/manual/reference/operator/aggregation/setwindowfields/)
- [عملگر `$elemMatch` در MongoDB](https://www.mongodb.com/docs/manual/reference/operator/query/elemmatch/)
- [دستور `EXPLAIN` در MySQL 8.4](https://dev.mysql.com/doc/refman/8.4/en/explain.html)
