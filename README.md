# Hostel Management System - SQL Server

Database-focused hostel management system built as BSCS coursework at FAST NUCES Lahore. This version uses ASP.NET WebForms with Microsoft SQL Server stored procedures, triggers, views, functions, constraints, transactions, and seed data.

This project is separate from the MongoDB hostel system. It was built to demonstrate relational database design and database-backed application workflows.

## Highlights

- Role-based login and signup for Admin, Warden, Student, Payment Clerk, and Mess Staff.
- ASP.NET WebForms UI with shared master page, dashboard navigation, validation, and role-specific views.
- SQL Server schema with tables, primary/foreign keys, constraints, UDFs, views, triggers, stored procedures, transactions, and seed data.
- Three-tier access pattern: WebForms pages call a C# DAL, and the DAL executes stored procedures.
- Modules for users, notices, rooms, students, allocations, complaints, payments, reports, mess menu, attendance, charges, and enrollment.

## Tech Stack

- ASP.NET WebForms
- C#
- Microsoft SQL Server / LocalDB
- ADO.NET
- HTML, CSS, JavaScript

## Repository Structure

```text
App_Code/
  DAL.cs                         Data access layer for stored procedure calls
Content/
  site.css                       Application styling
Database/
  HostelManagementDatabase.sql   Full SQL Server setup script
Scripts/
  site.js                        Small UI helpers
Dashboard.aspx                   Role-based dashboard
Login.aspx                       Login page
Signup.aspx                      Signup page
Site.master                      Shared layout
Web.config                       LocalDB connection string
```

## Database Setup

Open SQL Server Management Studio and run:

```sql
Database/HostelManagementDatabase.sql
```

The script creates and seeds the `HostelManagementDB` database.

Command-line alternative for the default LocalDB setup:

```powershell
sqlcmd -S "(localdb)\MSSQLLocalDB" -b -i "Database\HostelManagementDatabase.sql"
```

If SQL Server says the database is in use, run this first:

```sql
USE master;
ALTER DATABASE HostelManagementDB SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
ALTER DATABASE HostelManagementDB SET MULTI_USER;
```

## Application Setup

1. Open the folder as an ASP.NET Web Site in Visual Studio.
2. Confirm the `HostelDb` connection string in `Web.config`.
3. Run `Login.aspx`.

Default connection:

```xml
Data Source=(localdb)\MSSQLLocalDB;Initial Catalog=HostelManagementDB;Integrated Security=True;TrustServerCertificate=True
```

For SQL Server Express, change the data source to:

```text
.\SQLEXPRESS
```

## Demo Users

| Role | Username | Password |
| --- | --- | --- |
| Admin | `admin1` | `admin123` |
| Warden | `warden1` | `warden123` |
| Payment Clerk | `finance1` | `finance123` |
| Mess Staff | `mess1` | `mess123` |
| Student | `ali2025` | `student123` |

## Suggested Test Flow

1. Login as Warden and add a new student, for example `STU006`.
2. Login as Payment Clerk, add a payment for `STU006`, enter an available room such as `A-102` or `C-301`, and save.
3. Login as Warden and open Allocations. `STU006` should now have the room entered by the payment clerk.
4. Try invalid cases: empty student code, unknown room, full room, paid amount greater than amount, and future payment date.

## Author

Muhammad Faizan Ali, BSCS student at FAST NUCES Lahore.
