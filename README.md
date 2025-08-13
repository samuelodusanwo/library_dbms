# 📚 Library Management System (MySQL)

## 📌 Project Title
Library Management System – SQL Database Design

## 📖 Description
This project is a **relational database** for managing a library’s core operations, including:
- Tracking books, authors, and publishers
- Managing library members and their library cards
- Recording book loans and returns
- Managing library staff

The system is designed with **proper constraints** (Primary Keys, Foreign Keys, NOT NULL, UNIQUE) and relationships (One-to-One, One-to-Many, Many-to-Many).

## 🛠 Features
- Store book details with author and publisher information
- Manage library members with unique library cards
- Track borrowing and returning of books
- Maintain staff records
- Enforce data integrity through SQL constraints

## 📂 Database Entities
- `books`
- `authors`
- `publishers`
- `members`
- `library_cards`
- `staff`
- `loans`

## 🗂 Relationships
- **One-to-Many**: Publisher → Books
- **Many-to-Many**: Books ↔ Authors
- **One-to-One**: Member → Library Card
- **One-to-Many**: Member → Loans

## 🚀 How to Run / Setup
1. Install **MySQL** on your machine.
2. Open your MySQL client (phpMyAdmin, MySQL Workbench, or terminal).
3. Create a new database:
   ```sql
   CREATE DATABASE library_db;
   USE library_db;
SOURCE path_to_your_file/library_management_system.sql;

Verify tables
```sql
SHOW TABLES;

## 📜 License
This project is licensed under the MIT License.