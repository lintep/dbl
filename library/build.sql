PRAGMA foreign_keys = ON;
BEGIN;

CREATE TABLE departments (
    id INTEGER PRIMARY KEY,
    name TEXT NOT NULL UNIQUE
);

CREATE TABLE students (
    id INTEGER PRIMARY KEY,
    student_number TEXT NOT NULL UNIQUE,
    full_name TEXT NOT NULL,
    username TEXT NOT NULL UNIQUE,
    department_id INTEGER NOT NULL REFERENCES departments(id),
    registered_on TEXT NOT NULL,
    status TEXT NOT NULL CHECK (status IN ('active', 'inactive'))
);

CREATE TABLE categories (
    id INTEGER PRIMARY KEY,
    name TEXT NOT NULL UNIQUE
);

CREATE TABLE authors (
    id INTEGER PRIMARY KEY,
    full_name TEXT NOT NULL
);

CREATE TABLE books (
    id INTEGER PRIMARY KEY,
    catalog_code TEXT NOT NULL UNIQUE,
    title TEXT NOT NULL,
    category_id INTEGER NOT NULL REFERENCES categories(id),
    publication_year INTEGER NOT NULL CHECK (publication_year BETWEEN 1900 AND 2026),
    language TEXT NOT NULL CHECK (language IN ('fa', 'en'))
);

CREATE TABLE book_authors (
    book_id INTEGER NOT NULL REFERENCES books(id),
    author_id INTEGER NOT NULL REFERENCES authors(id),
    author_order INTEGER NOT NULL CHECK (author_order >= 1),
    PRIMARY KEY (book_id, author_id),
    UNIQUE (book_id, author_order)
);

CREATE TABLE book_copies (
    id INTEGER PRIMARY KEY,
    book_id INTEGER NOT NULL REFERENCES books(id),
    barcode TEXT NOT NULL UNIQUE,
    inventory_status TEXT NOT NULL
        CHECK (inventory_status IN ('circulating', 'repair', 'withdrawn'))
);

CREATE TABLE loans (
    id INTEGER PRIMARY KEY,
    copy_id INTEGER NOT NULL REFERENCES book_copies(id),
    student_id INTEGER NOT NULL REFERENCES students(id),
    borrowed_on TEXT NOT NULL,
    due_on TEXT NOT NULL CHECK (due_on > borrowed_on),
    returned_on TEXT CHECK (returned_on >= borrowed_on)
);

CREATE UNIQUE INDEX one_open_loan_per_copy
    ON loans(copy_id) WHERE returned_on IS NULL;
CREATE INDEX loans_by_student ON loans(student_id, borrowed_on);
CREATE INDEX loans_by_copy ON loans(copy_id, borrowed_on);
CREATE INDEX copies_by_book ON book_copies(book_id);
CREATE INDEX book_authors_by_author ON book_authors(author_id);
CREATE INDEX books_by_category ON books(category_id);

CREATE VIEW available_copies AS
SELECT c.id AS copy_id, c.book_id, c.barcode
FROM book_copies AS c
WHERE c.inventory_status = 'circulating'
  AND NOT EXISTS (
      SELECT 1 FROM loans AS l WHERE l.copy_id = c.id AND l.returned_on IS NULL
  );

INSERT INTO departments (id, name) VALUES
    (1, 'مهندسی کامپیوتر'), (2, 'ریاضی'), (3, 'فیزیک'),
    (4, 'مدیریت'), (5, 'ادبیات'), (6, 'معماری');

INSERT INTO categories (id, name) VALUES
    (1, 'پایگاه داده'), (2, 'برنامه‌نویسی'), (3, 'شبکه'), (4, 'هوش مصنوعی'),
    (5, 'ریاضیات'), (6, 'آمار'), (7, 'فیزیک'), (8, 'مدیریت'),
    (9, 'تاریخ'), (10, 'ادبیات'), (11, 'معماری'), (12, 'علوم محیطی');

-- Tables used only to generate reproducible synthetic records.
CREATE TEMP TABLE seed_numbers (n INTEGER PRIMARY KEY);
WITH RECURSIVE numbers(n) AS (
    VALUES (1)
    UNION ALL SELECT n + 1 FROM numbers WHERE n < 240
)
INSERT INTO seed_numbers SELECT n FROM numbers;

CREATE TEMP TABLE seed_first_names (id INTEGER PRIMARY KEY, name TEXT NOT NULL);
INSERT INTO seed_first_names VALUES
    (1, 'آوا'), (2, 'علی'), (3, 'نگار'), (4, 'رضا'),
    (5, 'ترانه'), (6, 'سامان'), (7, 'مریم'), (8, 'آرمان'),
    (9, 'سارا'), (10, 'کیان'), (11, 'نرگس'), (12, 'نوید'),
    (13, 'رها'), (14, 'امیر'), (15, 'مینا'), (16, 'پارسا');

CREATE TEMP TABLE seed_last_names (id INTEGER PRIMARY KEY, name TEXT NOT NULL);
INSERT INTO seed_last_names VALUES
    (1, 'احمدی'), (2, 'رضایی'), (3, 'کریمی'), (4, 'محمدی'),
    (5, 'موسوی'), (6, 'حسینی'), (7, 'جعفری'), (8, 'صادقی'),
    (9, 'مرادی'), (10, 'یزدانی'), (11, 'امینی'), (12, 'کاظمی'),
    (13, 'سلیمانی'), (14, 'نوری'), (15, 'رحیمی');

INSERT INTO students
SELECT n, printf('ST%04d', n), f.name || ' ' || s.name, printf('student%03d', n),
       1 + (n * 7 + n / 11) % 6,
       date('2021-09-01', printf('+%d days', (n * 37) % 420)),
       CASE WHEN n > 220 THEN 'inactive' ELSE 'active' END
FROM seed_numbers
JOIN seed_first_names AS f ON f.id = 1 + (n - 1) % 16
JOIN seed_last_names AS s ON s.id = 1 + (n - 1) / 16;

INSERT INTO authors
SELECT n, f.name || ' ' || s.name
FROM seed_numbers
JOIN seed_first_names AS f ON f.id = 1 + (n * 7) % 16
JOIN seed_last_names AS s ON s.id = 1 + (n * 11) % 15
WHERE n <= 60;

WITH subjects(id, english_name) AS (
    VALUES (1, 'Databases'), (2, 'Programming'), (3, 'Networks'),
           (4, 'Artificial Intelligence'), (5, 'Mathematics'), (6, 'Statistics'),
           (7, 'Physics'), (8, 'Management'), (9, 'History'),
           (10, 'Literature'), (11, 'Architecture'), (12, 'Environmental Science')
),
title_prefixes(id, fa, en) AS (
    VALUES (1, 'آشنایی با ', 'Introduction to '),
           (2, 'مبانی ', 'Foundations of '),
           (3, 'راهنمای عملی ', 'A Practical Guide to '),
           (4, 'روش‌های پژوهش در ', 'Research Methods in '),
           (5, 'مطالعهٔ موردی در ', 'Case Studies in '),
           (6, 'مفاهیم پیشرفتهٔ ', 'Advanced Topics in '),
           (7, 'تاریخچهٔ ', 'A History of '),
           (8, 'درس‌نامهٔ ', 'Lectures on '),
           (9, 'تمرین‌های ', 'Exercises in '),
           (10, 'کاربردهای ', 'Applications of '),
           (11, 'چشم‌اندازهای ', 'Perspectives on '),
           (12, 'دستنامهٔ ', 'Handbook of ')
)
INSERT INTO books
SELECT (p.id - 1) * 12 + c.id,
       printf('BK%04d', (p.id - 1) * 12 + c.id),
       CASE WHEN (p.id + c.id) % 4 = 0 THEN p.en || s.english_name ELSE p.fa || c.name END,
       c.id, 1995 + (p.id * 11 + c.id * 7) % 32,
       CASE WHEN (p.id + c.id) % 4 = 0 THEN 'en' ELSE 'fa' END
FROM title_prefixes AS p
CROSS JOIN categories AS c
JOIN subjects AS s ON s.id = c.id
ORDER BY p.id, c.id;

INSERT INTO book_authors
SELECT id, 1 + (id * 17) % 60, 1 FROM books
UNION ALL
SELECT id, 1 + (id * 17 + 23) % 60, 2 FROM books WHERE id % 4 = 0
UNION ALL
SELECT id, 1 + (id * 17 + 41) % 60, 3 FROM books WHERE id % 12 = 0;

INSERT INTO book_copies
SELECT (b.id - 1) * 4 + n, b.id, printf('CP%05d', (b.id - 1) * 4 + n),
       CASE
           WHEN (b.id * 4 + n) % 23 = 0 THEN 'withdrawn'
           WHEN (b.id * 4 + n) % 17 = 0 THEN 'repair'
           ELSE 'circulating'
       END
FROM books AS b
JOIN seed_numbers ON n <= 1 + (b.id - 1) % 4;

-- Historical loans fall in distinct cycles, so a copy's loan periods cannot overlap.
WITH history AS (
    SELECT c.id AS copy_id,
           1 + (c.id * 37 + n * 53 + (c.id / 7) * n) % 200 AS student_id,
           date('2023-01-09', printf('+%d days', (n - 1) * 175 + (c.id * 19 + n * 7) % 60))
               AS borrowed_on,
           7 + (c.id + n) % 3 * 7 AS term_days,
           2 + (c.id * 13 + n * 11) % 28 AS held_days
    FROM book_copies AS c
    CROSS JOIN seed_numbers
    WHERE n <= 8 AND c.book_id <= 132 AND (c.id * 7 + n * 13) % 11 < 7
)
INSERT INTO loans (copy_id, student_id, borrowed_on, due_on, returned_on)
SELECT copy_id, student_id, borrowed_on,
       date(borrowed_on, printf('+%d days', term_days)),
       date(borrowed_on, printf('+%d days', held_days))
FROM history
ORDER BY borrowed_on, copy_id;

-- The fixed reference date is 2026-12-01. These loans include overdue and not-yet-due rows.
WITH current_loans AS (
    SELECT id AS copy_id, 1 + (id * 29 + id / 5) % 200 AS student_id,
           date('2026-11-03', printf('+%d days', id * 13 % 28)) AS borrowed_on,
           7 + id % 3 * 7 AS term_days
    FROM book_copies
    WHERE inventory_status = 'circulating' AND book_id <= 132 AND (id * 5) % 17 < 4
)
INSERT INTO loans (copy_id, student_id, borrowed_on, due_on)
SELECT copy_id, student_id, borrowed_on, date(borrowed_on, printf('+%d days', term_days))
FROM current_loans
ORDER BY borrowed_on, copy_id;

DROP TABLE seed_last_names;
DROP TABLE seed_first_names;
DROP TABLE seed_numbers;

COMMIT;
