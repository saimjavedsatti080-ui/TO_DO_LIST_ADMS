# ToDo List Management System (C# Windows Forms + SQL Server)

A complete starter project based on the supplied ToDo List database design. It uses **C# .NET 8 Windows Forms**, **SQL Server Express**, **ADO.NET / Microsoft.Data.SqlClient**, and SQL **stored procedures**.

## Included modules

- User registration and login (passwords are PBKDF2 salted hashes; the original plain-text sample passwords are not used)
- Personal dashboard with task totals
- Task CRUD: create, view, search, filter, edit, delete, and mark completed
- Task lists: view, add, and delete
- Categories: view and add; assign one or more categories to a task
- Comments and reminders: add to the selected task
- SQL Server foreign keys, constraints, and stored procedures
- Optional sample-data script for the 50 assignment tasks

## Requirements

1. Windows 10/11
2. Visual Studio 2022 with the **.NET desktop development** workload
3. .NET 8 SDK
4. SQL Server Express (or another SQL Server instance)
5. SQL Server Management Studio (SSMS)

## Step 1 — Create the database

**Important:** This regenerated version uses the separate database name `ToDoDB_Fixed`. Do not run the setup script against the old `ToDoDB` database. The new database script creates the primary keys as `IDENTITY`, so SQL Server generates `user_id` and `list_id` automatically during registration.

1. Open SSMS and connect to your SQL Server instance.
2. Open `Database/ToDoDB_Fixed.sql`.
3. Execute the complete script. It creates `ToDoDB_Fixed`, the seven tables, relationships, starter categories, and stored procedures.

The `Comment` to `Users` relationship uses `ON DELETE NO ACTION` to avoid SQL Server error 1785 (multiple cascade paths). Deleting a task still deletes its comments through the task relationship. If your first run stopped at that foreign-key error, simply execute the corrected `ToDoDB_Fixed.sql` script again; it will add the missing constraint and safely skip tables and categories that already exist.

The database keeps the same core entities from the submitted assignment: `Users`, `TaskList`, `Task`, `Category`, `Task_Category`, `Reminder`, and `Comment`. The IDs are generated automatically (IDENTITY), and `Users.password` stores a secure password hash.

## Step 2 — Configure SQL Server connection

Open `appsettings.json` and edit the connection string. The included value is for the common SQL Server Express instance:

```json
"ConnectionString": "Server=localhost\\SQLEXPRESS;Database=ToDoDB_Fixed;Trusted_Connection=True;TrustServerCertificate=True;Encrypt=True;"
```

Examples:
- SQL Server Express: `Server=localhost\\SQLEXPRESS;...`
- Default local SQL Server: `Server=localhost;...`
- LocalDB: `Server=(localdb)\\MSSQLLocalDB;...`

If you use SQL login instead of Windows authentication, replace `Trusted_Connection=True` with `User ID=...;Password=...` and keep the credentials private.

## Step 3 — Open and run

1. Open `ToDoList_WinForms.csproj` in Visual Studio 2022.
2. Allow NuGet restore to install `Microsoft.Data.SqlClient`.
3. Set the project as Startup Project.
4. Press **F5**.
5. Choose **Create Account**, register, then sign in.

Registration automatically creates two lists: `Personal` and `Work`.

## Step 4 — Load the 50 sample tasks (optional)

After registering, find your user ID by running this in SSMS:

```sql
USE ToDoDB_Fixed;
SELECT user_id, full_name, email FROM dbo.Users;
```

Open `Database/SampleData.sql`, change `@UserId = 1` to your actual user ID, and execute it once. It adds the 20 assignment-style lists and 50 tasks for that account. Do not run it repeatedly, or duplicate sample tasks will be inserted.

## Database tables

| Table | Purpose |
|---|---|
| Users | User accounts and password hashes |
| TaskList | Lists owned by each user |
| Task | Task title, due date, priority, and status |
| Category | Reusable task categories |
| Task_Category | Many-to-many task/category mapping |
| Reminder | Reminder method for a task |
| Comment | User comments on tasks |

## Notes / limitations

- The reminder feature stores the reminder method (Email, SMS, Notification, etc.); it does not send real emails or SMS messages. A delivery service/API would be needed for actual notifications.
- Comments and reminders can be added from the Tasks tab after selecting a task. Their tables are persisted in SQL Server.
- Categories are shared across accounts in this design, matching the supplied schema (Category has no user_id).
- The app uses stored procedures for its application data operations. Login checks the stored password hash using a parameterized query.
- If an existing `ToDoDB_Fixed` already has the original non-IDENTITY schema, back it up first. This setup script is designed for a fresh database; it does not migrate an existing schema.

## Project structure

```text
ToDoList_WinForms/
├── Database/
│   ├── ToDoDB_Fixed.sql
│   └── SampleData.sql
│   └── 1_SQL_Schema.sql
│   └── 2_Functions.sql
│   └── 3_Procedures.sql
│   └── 4_Triggers.sql
├── Forms/
│   ├── LoginForm.cs
│   ├── MainForm.cs
│   └── Ui.cs
├── Services/
│   ├── AuthService.cs
│   └── Db.cs
├── appsettings.json
├── Program.cs
└── ToDoList_WinForms.csproj
```
