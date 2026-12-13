/* ToDo List - SQL Server Express database setup
   Run this complete script once in SQL Server Management Studio (SSMS).
   Passwords are stored as PBKDF2 hashes by the C# application.
*/
IF DB_ID(N'ToDoDB_Fixed') IS NULL CREATE DATABASE ToDoDB_Fixed;
GO
USE ToDoDB_Fixed;
GO

IF OBJECT_ID('dbo.Comment','U') IS NULL
CREATE TABLE dbo.Comment (
 comment_id INT IDENTITY(1,1) PRIMARY KEY,
 task_id INT NOT NULL,
 user_id INT NOT NULL,
 comment_text VARCHAR(200) NOT NULL,
 created_at DATETIME2 NOT NULL CONSTRAINT DF_Comment_Created DEFAULT SYSDATETIME()
);
GO
IF OBJECT_ID('dbo.Reminder','U') IS NULL
CREATE TABLE dbo.Reminder (
 reminder_id INT IDENTITY(1,1) PRIMARY KEY,
 task_id INT NOT NULL,
 method VARCHAR(20) NOT NULL,
 reminder_date DATETIME2 NULL,
 is_sent BIT NOT NULL CONSTRAINT DF_Reminder_IsSent DEFAULT 0
);
GO
IF OBJECT_ID('dbo.Task_Category','U') IS NULL
CREATE TABLE dbo.Task_Category (
 task_id INT NOT NULL,
 category_id INT NOT NULL,
 CONSTRAINT PK_Task_Category PRIMARY KEY(task_id,category_id)
);
GO
IF OBJECT_ID('dbo.Task','U') IS NULL
CREATE TABLE dbo.Task (
 task_id INT IDENTITY(1,1) PRIMARY KEY,
 list_id INT NOT NULL,
 title VARCHAR(100) NOT NULL,
 due_date DATE NULL,
 priority VARCHAR(10) NOT NULL CONSTRAINT DF_Task_Priority DEFAULT 'Medium',
 status VARCHAR(20) NOT NULL CONSTRAINT DF_Task_Status DEFAULT 'Pending',
 created_at DATETIME2 NOT NULL CONSTRAINT DF_Task_Created DEFAULT SYSDATETIME(),
 CONSTRAINT CK_Task_Priority CHECK(priority IN ('Low','Medium','High')),
 CONSTRAINT CK_Task_Status CHECK(status IN ('Pending','In Progress','Completed'))
);
GO
IF OBJECT_ID('dbo.Category','U') IS NULL
CREATE TABLE dbo.Category (
 category_id INT IDENTITY(1,1) PRIMARY KEY,
 category_name VARCHAR(50) NOT NULL UNIQUE
);
GO
IF OBJECT_ID('dbo.TaskList','U') IS NULL
CREATE TABLE dbo.TaskList (
 list_id INT IDENTITY(1,1) PRIMARY KEY,
 user_id INT NOT NULL,
 list_name VARCHAR(100) NOT NULL,
 description VARCHAR(200) NULL,
 created_at DATETIME2 NOT NULL CONSTRAINT DF_TaskList_Created DEFAULT SYSDATETIME(),
 CONSTRAINT UQ_TaskList_User_Name UNIQUE(user_id,list_name)
);
GO
IF OBJECT_ID('dbo.Users','U') IS NULL
CREATE TABLE dbo.Users (
 user_id INT IDENTITY(1,1) PRIMARY KEY,
 full_name VARCHAR(100) NOT NULL,
 email VARCHAR(100) NOT NULL UNIQUE,
 [password] VARCHAR(300) NOT NULL,
 created_at DATETIME2 NOT NULL CONSTRAINT DF_Users_Created DEFAULT SYSDATETIME()
);
GO

/* Foreign keys are added after all tables exist. */
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE name='FK_TaskList_Users')
 ALTER TABLE dbo.TaskList ADD CONSTRAINT FK_TaskList_Users FOREIGN KEY(user_id) REFERENCES dbo.Users(user_id) ON DELETE CASCADE;
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE name='FK_Task_TaskList')
 ALTER TABLE dbo.Task ADD CONSTRAINT FK_Task_TaskList FOREIGN KEY(list_id) REFERENCES dbo.TaskList(list_id) ON DELETE CASCADE;
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE name='FK_TaskCategory_Task')
 ALTER TABLE dbo.Task_Category ADD CONSTRAINT FK_TaskCategory_Task FOREIGN KEY(task_id) REFERENCES dbo.Task(task_id) ON DELETE CASCADE;
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE name='FK_TaskCategory_Category')
 ALTER TABLE dbo.Task_Category ADD CONSTRAINT FK_TaskCategory_Category FOREIGN KEY(category_id) REFERENCES dbo.Category(category_id) ON DELETE CASCADE;
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE name='FK_Reminder_Task')
 ALTER TABLE dbo.Reminder ADD CONSTRAINT FK_Reminder_Task FOREIGN KEY(task_id) REFERENCES dbo.Task(task_id) ON DELETE CASCADE;
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE name='FK_Comment_Task')
 ALTER TABLE dbo.Comment ADD CONSTRAINT FK_Comment_Task FOREIGN KEY(task_id) REFERENCES dbo.Task(task_id) ON DELETE CASCADE;
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE name='FK_Comment_User')
 ALTER TABLE dbo.Comment ADD CONSTRAINT FK_Comment_User FOREIGN KEY(user_id) REFERENCES dbo.Users(user_id) ON DELETE NO ACTION;
GO

/* Starter categories */
IF NOT EXISTS (SELECT 1 FROM dbo.Category)
 INSERT dbo.Category(category_name) VALUES ('Work'),('Personal'),('Study'),('Health'),('Shopping'),('Finance'),('Travel'),('Home'),('Fitness'),('Urgent');
GO

CREATE OR ALTER PROCEDURE dbo.usp_User_Register @full_name VARCHAR(100), @email VARCHAR(100), @password_hash VARCHAR(300)
AS
BEGIN
 SET NOCOUNT ON;
 IF EXISTS(SELECT 1 FROM dbo.Users WHERE email=@email) THROW 50001,'This email is already registered.',1;
 INSERT dbo.Users(full_name,email,[password]) VALUES(@full_name,@email,@password_hash);
 DECLARE @uid INT=SCOPE_IDENTITY();
 INSERT dbo.TaskList(user_id,list_name,description) VALUES(@uid,'Personal','My personal tasks'),(@uid,'Work','Work and study tasks');
END;
GO
CREATE OR ALTER PROCEDURE dbo.usp_List_GetByUser @user_id INT AS
BEGIN SET NOCOUNT ON; SELECT list_id,list_name,description FROM dbo.TaskList WHERE user_id=@user_id ORDER BY list_name; END;
GO
CREATE OR ALTER PROCEDURE dbo.usp_Category_GetAll AS
BEGIN SET NOCOUNT ON; SELECT category_id,category_name FROM dbo.Category ORDER BY category_name; END;
GO
CREATE OR ALTER PROCEDURE dbo.usp_Task_GetByUser @user_id INT,@search VARCHAR(100)=NULL,@status VARCHAR(20)=NULL AS
BEGIN
 SET NOCOUNT ON;
 SELECT t.task_id,t.title,t.due_date,t.priority,t.status,l.list_name,
   STUFF((SELECT ', '+c.category_name FROM dbo.Task_Category tc JOIN dbo.Category c ON c.category_id=tc.category_id WHERE tc.task_id=t.task_id FOR XML PATH(''),TYPE).value('.','nvarchar(max)'),1,2,'') AS categories
 FROM dbo.Task t JOIN dbo.TaskList l ON l.list_id=t.list_id
 WHERE l.user_id=@user_id AND (@status IS NULL OR t.status=@status)
 AND (@search IS NULL OR t.title LIKE '%'+@search+'%' OR l.list_name LIKE '%'+@search+'%')
 ORDER BY CASE t.priority WHEN 'High' THEN 1 WHEN 'Medium' THEN 2 ELSE 3 END, t.due_date, t.task_id DESC;
END;
GO
CREATE OR ALTER PROCEDURE dbo.usp_Task_GetOne @task_id INT,@user_id INT AS
BEGIN SET NOCOUNT ON;
 SELECT t.task_id,t.list_id,t.title,t.due_date,t.priority,t.status FROM dbo.Task t JOIN dbo.TaskList l ON l.list_id=t.list_id WHERE t.task_id=@task_id AND l.user_id=@user_id;
END;
GO
CREATE OR ALTER PROCEDURE dbo.usp_Task_GetCategories @task_id INT AS
BEGIN SET NOCOUNT ON; SELECT category_id FROM dbo.Task_Category WHERE task_id=@task_id; END;
GO
CREATE OR ALTER PROCEDURE dbo.usp_Task_Save
 @task_id INT=NULL,@user_id INT,@list_id INT,@title VARCHAR(100),@due_date DATE=NULL,@priority VARCHAR(10),@status VARCHAR(20)
AS
BEGIN
 SET NOCOUNT ON;
 IF NOT EXISTS(SELECT 1 FROM dbo.TaskList WHERE list_id=@list_id AND user_id=@user_id) THROW 50002,'The selected list does not belong to this account.',1;
 IF @task_id IS NULL
 BEGIN INSERT dbo.Task(list_id,title,due_date,priority,status) VALUES(@list_id,@title,@due_date,@priority,@status); SELECT CONVERT(INT,SCOPE_IDENTITY()); END
 ELSE
 BEGIN
  UPDATE t SET list_id=@list_id,title=@title,due_date=@due_date,priority=@priority,status=@status
  FROM dbo.Task t JOIN dbo.TaskList l ON l.list_id=t.list_id WHERE t.task_id=@task_id AND l.user_id=@user_id;
  IF @@ROWCOUNT=0 THROW 50003,'Task was not found for this account.',1;
  SELECT @task_id;
 END
END;
GO
CREATE OR ALTER PROCEDURE dbo.usp_Task_SetCategories @task_id INT,@category_ids VARCHAR(MAX)='' AS
BEGIN
 SET NOCOUNT ON; DELETE FROM dbo.Task_Category WHERE task_id=@task_id;
 IF NULLIF(@category_ids,'') IS NOT NULL INSERT dbo.Task_Category(task_id,category_id) SELECT @task_id,TRY_CONVERT(INT,value) FROM STRING_SPLIT(@category_ids,',') WHERE TRY_CONVERT(INT,value) IS NOT NULL;
END;
GO
CREATE OR ALTER PROCEDURE dbo.usp_Task_Delete @task_id INT,@user_id INT AS
BEGIN SET NOCOUNT ON; DELETE t FROM dbo.Task t JOIN dbo.TaskList l ON l.list_id=t.list_id WHERE t.task_id=@task_id AND l.user_id=@user_id; END;
GO
CREATE OR ALTER PROCEDURE dbo.usp_Task_SetStatus @task_id INT,@user_id INT,@status VARCHAR(20) AS
BEGIN SET NOCOUNT ON; UPDATE t SET status=@status FROM dbo.Task t JOIN dbo.TaskList l ON l.list_id=t.list_id WHERE t.task_id=@task_id AND l.user_id=@user_id; END;
GO
CREATE OR ALTER PROCEDURE dbo.usp_Dashboard_Get @user_id INT AS
BEGIN SET NOCOUNT ON;
 SELECT COUNT(*) TotalTasks,
 SUM(CASE WHEN t.status='Pending' THEN 1 ELSE 0 END) PendingTasks,
 SUM(CASE WHEN t.status='In Progress' THEN 1 ELSE 0 END) InProgressTasks,
 SUM(CASE WHEN t.status='Completed' THEN 1 ELSE 0 END) CompletedTasks
 FROM dbo.Task t JOIN dbo.TaskList l ON l.list_id=t.list_id WHERE l.user_id=@user_id;
END;
GO
CREATE OR ALTER PROCEDURE dbo.usp_Comment_Add @task_id INT,@user_id INT,@comment_text VARCHAR(200) AS
BEGIN SET NOCOUNT ON;
 IF NOT EXISTS(SELECT 1 FROM dbo.Task t JOIN dbo.TaskList l ON l.list_id=t.list_id WHERE t.task_id=@task_id AND l.user_id=@user_id) THROW 50004,'Task not found.',1;
 INSERT dbo.Comment(task_id,user_id,comment_text) VALUES(@task_id,@user_id,@comment_text);
END;
GO
CREATE OR ALTER PROCEDURE dbo.usp_Reminder_Add @task_id INT,@method VARCHAR(20) AS
BEGIN SET NOCOUNT ON; INSERT dbo.Reminder(task_id,method) VALUES(@task_id,@method); END;
GO

/* Optional: add the 50 assignment sample tasks after registering users and creating lists.
   The original sample rows reference fixed user/list IDs; use them only in a fresh test database. */
CREATE OR ALTER PROCEDURE dbo.usp_List_Add @user_id INT,@list_name VARCHAR(100),@description VARCHAR(200)=NULL AS
BEGIN SET NOCOUNT ON; INSERT dbo.TaskList(user_id,list_name,description) VALUES(@user_id,@list_name,@description); END;
GO
CREATE OR ALTER PROCEDURE dbo.usp_List_Delete @list_id INT,@user_id INT AS
BEGIN SET NOCOUNT ON; DELETE l FROM dbo.TaskList l WHERE l.list_id=@list_id AND l.user_id=@user_id; END;
GO
CREATE OR ALTER PROCEDURE dbo.usp_Category_Add @category_name VARCHAR(50) AS
BEGIN SET NOCOUNT ON; INSERT dbo.Category(category_name) VALUES(@category_name); END;
GO
