-- 1. Find Persian-language titles in the database category.
SELECT b.title, b.publication_year
FROM books AS b
JOIN categories AS c ON c.id = b.category_id
WHERE c.name = 'پایگاه داده' AND b.language = 'fa'
ORDER BY b.publication_year DESC, b.title;

-- 2. Open loans overdue on the dataset's reference date.
SELECT s.full_name, b.title, l.due_on,
       CAST(julianday('2026-12-01') - julianday(l.due_on) AS INTEGER) AS days_overdue
FROM loans AS l
JOIN students AS s ON s.id = l.student_id
JOIN book_copies AS c ON c.id = l.copy_id
JOIN books AS b ON b.id = c.book_id
WHERE l.returned_on IS NULL AND l.due_on < '2026-12-01'
ORDER BY days_overdue DESC, l.id;

-- 3. Loan volume by department, including only departments with at least 50 loans.
SELECT d.name, COUNT(l.id) AS loan_count, COUNT(DISTINCT s.id) AS borrowers
FROM departments AS d
JOIN students AS s ON s.department_id = d.id
JOIN loans AS l ON l.student_id = s.id
GROUP BY d.id, d.name
HAVING COUNT(l.id) >= 50
ORDER BY loan_count DESC, d.id;

-- 4. Students with no loan history.
SELECT s.student_number, s.full_name
FROM students AS s
LEFT JOIN loans AS l ON l.student_id = s.id
WHERE l.id IS NULL
ORDER BY s.student_number;

-- 5. Titles that have never been borrowed.
SELECT b.title
FROM books AS b
WHERE NOT EXISTS (
    SELECT 1
    FROM book_copies AS c
    JOIN loans AS l ON l.copy_id = c.id
    WHERE c.book_id = b.id
)
ORDER BY b.id;

-- 6. Available copies, including titles for which no copy is currently available.
SELECT b.title, COUNT(a.copy_id) AS available_count
FROM books AS b
LEFT JOIN available_copies AS a ON a.book_id = b.id
GROUP BY b.id, b.title
ORDER BY available_count, b.id;

-- 7. Titles with multiple authors.
SELECT b.title, COUNT(ba.author_id) AS author_count
FROM books AS b
JOIN book_authors AS ba ON ba.book_id = b.id
GROUP BY b.id, b.title
HAVING COUNT(ba.author_id) > 1
ORDER BY author_count DESC, b.id;

-- 8. Rank the most-borrowed books within each category.
WITH book_totals AS (
    SELECT b.id AS book_id, b.title, b.category_id, COUNT(l.id) AS loan_count
    FROM books AS b
    JOIN book_copies AS c ON c.book_id = b.id
    JOIN loans AS l ON l.copy_id = c.id
    GROUP BY b.id, b.title, b.category_id
), ranked AS (
    SELECT *, DENSE_RANK() OVER (
        PARTITION BY category_id ORDER BY loan_count DESC
    ) AS category_rank
    FROM book_totals
)
SELECT c.name, r.title, r.loan_count, r.category_rank
FROM ranked AS r
JOIN categories AS c ON c.id = r.category_id
WHERE r.category_rank <= 3
ORDER BY c.id, r.category_rank, r.book_id;
