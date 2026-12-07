"""Generate both Docker initialization scripts from the same SQLite dataset."""

import argparse
import json
from pathlib import Path
import sqlite3

SOURCE = Path(__file__).resolve().parent
TABLES = (
    "departments",
    "students",
    "categories",
    "authors",
    "books",
    "book_authors",
    "book_copies",
    "loans",
)
DATE_FIELDS = {"registered_on", "borrowed_on", "due_on", "returned_on"}


def mysql_value(value):
    if value is None:
        return "NULL"
    if isinstance(value, int):
        return str(value)
    return "CONVERT(X'" + value.encode("utf-8").hex() + "' USING utf8mb4)"


def write_mysql(path, dataset):
    schema = (SOURCE / "mysql_schema.sql").read_text(encoding="utf-8")
    with path.open("w", encoding="utf-8") as script:
        script.write(schema + "\nSTART TRANSACTION;\n")
        for table, rows in dataset.items():
            columns = ", ".join(f"`{key}`" for key in rows[0])
            script.write(f"\nINSERT INTO `{table}` ({columns}) VALUES\n")
            script.write(",\n".join(
                "    (" + ", ".join(map(mysql_value, row.values())) + ")" for row in rows
            ))
            script.write(";\n")
        script.write("\nCOMMIT;\n")


def write_mongo(path, dataset):
    with path.open("w", encoding="utf-8") as script:
        script.write('const library = db.getSiblingDB("library");\n')
        for table, rows in dataset.items():
            script.write(f"\nlibrary.{table}.insertMany([\n")
            documents = []
            for row in rows:
                document = {}
                for key, value in row.items():
                    if key == "id":
                        document["_id"] = value
                    elif key in DATE_FIELDS and value is not None:
                        document[key] = {"$date": value + "T00:00:00Z"}
                    else:
                        document[key] = value
                documents.append("    " + json.dumps(document, ensure_ascii=False))
            script.write(",\n".join(documents))
            script.write('\n].map(doc => EJSON.deserialize(doc)));\n')

        script.write("""
library.departments.createIndex({name: 1}, {unique: true});
library.students.createIndex({student_number: 1}, {unique: true});
library.students.createIndex({username: 1}, {unique: true});
library.categories.createIndex({name: 1}, {unique: true});
library.books.createIndex({catalog_code: 1}, {unique: true});
library.books.createIndex({category_id: 1});
library.book_authors.createIndex({book_id: 1, author_id: 1}, {unique: true});
library.book_authors.createIndex({book_id: 1, author_order: 1}, {unique: true});
library.book_authors.createIndex({author_id: 1});
library.book_copies.createIndex({barcode: 1}, {unique: true});
library.book_copies.createIndex({book_id: 1});
library.loans.createIndex({student_id: 1, borrowed_on: 1});
library.loans.createIndex({copy_id: 1, borrowed_on: 1});
library.loans.createIndex(
    {copy_id: 1},
    {unique: true, partialFilterExpression: {returned_on: {$type: "null"}}}
);

library.createView("available_copies", "book_copies", [
    {$match: {inventory_status: "circulating"}},
    {$lookup: {
        from: "loans",
        localField: "_id",
        foreignField: "copy_id",
        pipeline: [{$match: {returned_on: {$type: "null"}}}],
        as: "open_loans"
    }},
    {$match: {"open_loans.0": {$exists: false}}},
    {$project: {_id: 0, copy_id: "$_id", book_id: 1, barcode: 1}}
]);
""")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("mysql_dir", type=Path)
    parser.add_argument("mongo_dir", type=Path)
    args = parser.parse_args()
    args.mysql_dir.mkdir(parents=True, exist_ok=True)
    args.mongo_dir.mkdir(parents=True, exist_ok=True)

    db = sqlite3.connect(":memory:")
    try:
        db.row_factory = sqlite3.Row
        db.executescript((SOURCE / "build.sql").read_text(encoding="utf-8"))
        dataset = {}
        for table in TABLES:
            order_by = "book_id, author_order" if table == "book_authors" else "id"
            dataset[table] = [
                dict(row) for row in db.execute(f"SELECT * FROM {table} ORDER BY {order_by}")
            ]
    finally:
        db.close()

    write_mysql(args.mysql_dir / "01-library.sql", dataset)
    write_mongo(args.mongo_dir / "01-library.js", dataset)


if __name__ == "__main__":
    main()
