USE library;
SET NAMES utf8mb4;

CREATE TABLE departments (
    id INT PRIMARY KEY,
    name VARCHAR(120) NOT NULL UNIQUE
);

CREATE TABLE students (
    id INT PRIMARY KEY,
    student_number VARCHAR(20) NOT NULL UNIQUE,
    full_name VARCHAR(120) NOT NULL,
    username VARCHAR(40) NOT NULL UNIQUE,
    department_id INT NOT NULL,
    registered_on DATE NOT NULL,
    status VARCHAR(16) NOT NULL CHECK (status IN ('active', 'inactive')),
    FOREIGN KEY (department_id) REFERENCES departments(id)
);

CREATE TABLE categories (
    id INT PRIMARY KEY,
    name VARCHAR(120) NOT NULL UNIQUE
);

CREATE TABLE authors (
    id INT PRIMARY KEY,
    full_name VARCHAR(120) NOT NULL
);

CREATE TABLE books (
    id INT PRIMARY KEY,
    catalog_code VARCHAR(20) NOT NULL UNIQUE,
    title VARCHAR(240) NOT NULL,
    category_id INT NOT NULL,
    publication_year SMALLINT NOT NULL CHECK (publication_year BETWEEN 1900 AND 2026),
    language CHAR(2) NOT NULL CHECK (language IN ('fa', 'en')),
    FOREIGN KEY (category_id) REFERENCES categories(id)
);

CREATE TABLE book_authors (
    book_id INT NOT NULL,
    author_id INT NOT NULL,
    author_order INT NOT NULL CHECK (author_order >= 1),
    PRIMARY KEY (book_id, author_id),
    UNIQUE (book_id, author_order),
    FOREIGN KEY (book_id) REFERENCES books(id),
    FOREIGN KEY (author_id) REFERENCES authors(id)
);

CREATE TABLE book_copies (
    id INT PRIMARY KEY,
    book_id INT NOT NULL,
    barcode VARCHAR(20) NOT NULL UNIQUE,
    inventory_status VARCHAR(16) NOT NULL
        CHECK (inventory_status IN ('circulating', 'repair', 'withdrawn')),
    FOREIGN KEY (book_id) REFERENCES books(id)
);

CREATE TABLE loans (
    id INT AUTO_INCREMENT PRIMARY KEY,
    copy_id INT NOT NULL,
    student_id INT NOT NULL,
    borrowed_on DATE NOT NULL,
    due_on DATE NOT NULL CHECK (due_on > borrowed_on),
    returned_on DATE CHECK (returned_on >= borrowed_on),
    open_copy_id INT GENERATED ALWAYS AS (
        CASE WHEN returned_on IS NULL THEN copy_id END
    ) STORED,
    UNIQUE (open_copy_id),
    INDEX loans_by_student (student_id, borrowed_on),
    INDEX loans_by_copy (copy_id, borrowed_on),
    FOREIGN KEY (copy_id) REFERENCES book_copies(id),
    FOREIGN KEY (student_id) REFERENCES students(id)
);

CREATE VIEW available_copies AS
SELECT c.id AS copy_id, c.book_id, c.barcode
FROM book_copies AS c
WHERE c.inventory_status = 'circulating'
  AND NOT EXISTS (
      SELECT 1 FROM loans AS l WHERE l.copy_id = c.id AND l.returned_on IS NULL
  );
