# Flutter SQLite – Student Management App

This project demonstrates how to use a local SQLite database in Flutter with the `sqflite` package.

The application allows users to manage student records through a simple interface.

## Features

- **INSERT:** Add new students to the database.
- **SELECT:** Display all students in a DataTable.
- **UPDATE:** Edit existing student names.
- **DELETE:** Remove students from the database.
- **CLEAR:** Clear the input field.
- **LOADING:** Display a loading indicator while retrieving data.

## Technologies Used

- Flutter
- Dart
- SQLite
- sqflite
- path package

## Database Structure

Table: `students`

| Column | Type | Description |
|---|---|---|
| id | INTEGER | Primary key, auto-increment |
| name | TEXT | Student name |

Database file: `students_practice_v2.db`

## What I Learned

- How to create and open an SQLite database.
- How to create database tables.
- How to perform CRUD operations.
- How to use SQL queries in Flutter.
- How to update the UI after database changes.
- How to use `Future` and `async/await`.
- How to work with `TextEditingController` and `DataTable`.

## Learning Source

- Stepik – Flutter Course
- Practical exercises and additional practice with ChatGPT.

**Project Status:** Completed.
