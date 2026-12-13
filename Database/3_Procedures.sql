/*
TO-DO LIST DATABASE - 10 STORED PROCEDURES
Run after 1_Schema.sql.
*/
USE ToDoDB;
GO

CREATE OR ALTER PROCEDURE dbo.sp_AddTask
 @task_id INT,@list_id INT,@title VARCHAR(100),@due_date DATE,
 @priority VARCHAR(10),@status VARCHAR(20)
AS
BEGIN
 SET NOCOUNT ON;
 IF NOT EXISTS(SELECT 1 FROM dbo.TaskList WHERE list_id=@list_id)
  THROW 50001,'TaskList does not exist.',1;
 IF EXISTS(SELECT 1 FROM dbo.Task WHERE task_id=@task_id)
  THROW 50002,'Task ID already exists.',1;
 IF NULLIF(LTRIM(RTRIM(@title)),'') IS NULL
  THROW 50003,'Task title is required.',1;
 IF @due_date IS NOT NULL AND @due_date<CAST(GETDATE() AS DATE)
  THROW 50004,'Due date cannot be in the past.',1;
 IF @priority IS NULL OR @priority NOT IN('Low','Medium','High')
  THROW 50005,'Invalid priority.',1;
 IF @status IS NULL OR @status NOT IN('Pending','Completed','In Progress')
  THROW 50006,'Invalid status.',1;
 INSERT INTO dbo.Task(task_id,list_id,title,due_date,priority,status)
 VALUES(@task_id,@list_id,@title,@due_date,@priority,@status);
 PRINT 'Task added successfully.';
END;
GO

CREATE OR ALTER PROCEDURE dbo.sp_UpdateTaskStatus
 @task_id INT,@new_status VARCHAR(20)
AS
BEGIN
 SET NOCOUNT ON;
 IF NOT EXISTS(SELECT 1 FROM dbo.Task WHERE task_id=@task_id)
  THROW 50007,'Task not found.',1;
 IF @new_status IS NULL OR @new_status NOT IN('Pending','Completed','In Progress')
  THROW 50008,'Invalid task status.',1;
 UPDATE dbo.Task SET status=@new_status WHERE task_id=@task_id;
 PRINT 'Task status updated successfully.';
END;
GO

CREATE OR ALTER PROCEDURE dbo.sp_DeleteTask @task_id INT
AS
BEGIN
 SET NOCOUNT ON;
 IF NOT EXISTS(SELECT 1 FROM dbo.Task WHERE task_id=@task_id)
  THROW 50009,'Task not found.',1;
 BEGIN TRY
  BEGIN TRANSACTION;
  DELETE dbo.Task_Category WHERE task_id=@task_id;
  DELETE dbo.Reminder WHERE task_id=@task_id;
  DELETE dbo.Comment WHERE task_id=@task_id;
  DELETE dbo.Task WHERE task_id=@task_id;
  COMMIT TRANSACTION;
  PRINT 'Task and related records deleted.';
 END TRY
 BEGIN CATCH
  IF @@TRANCOUNT>0 ROLLBACK TRANSACTION;
  THROW;
 END CATCH;
END;
GO

CREATE OR ALTER PROCEDURE dbo.sp_GetTasksByUser @user_id INT
AS
BEGIN
 SET NOCOUNT ON;
 IF NOT EXISTS(SELECT 1 FROM dbo.Users WHERE user_id=@user_id)
  THROW 50010,'User not found.',1;
 SELECT T.task_id,T.title,T.due_date,T.priority,T.status,TL.list_name
 FROM dbo.Task T JOIN dbo.TaskList TL ON T.list_id=TL.list_id
 WHERE TL.user_id=@user_id;
END;
GO

CREATE OR ALTER PROCEDURE dbo.sp_AddComment
 @comment_id INT,@task_id INT,@user_id INT,@comment_text VARCHAR(200)
AS
BEGIN
 SET NOCOUNT ON;
 IF NOT EXISTS(SELECT 1 FROM dbo.Task WHERE task_id=@task_id)
  THROW 50011,'Task not found.',1;
 IF NOT EXISTS(SELECT 1 FROM dbo.Users WHERE user_id=@user_id)
  THROW 50012,'User not found.',1;
 IF EXISTS(SELECT 1 FROM dbo.Comment WHERE comment_id=@comment_id)
  THROW 50013,'Comment ID already exists.',1;
 IF NULLIF(LTRIM(RTRIM(@comment_text)),'') IS NULL
  THROW 50014,'Comment cannot be empty.',1;
 INSERT INTO dbo.Comment(comment_id,task_id,user_id,comment_text)
 VALUES(@comment_id,@task_id,@user_id,@comment_text);
 PRINT 'Comment added successfully.';
END;
GO

CREATE OR ALTER PROCEDURE dbo.sp_AddReminder
 @reminder_id INT,@task_id INT,@method VARCHAR(20)
AS
BEGIN
 SET NOCOUNT ON;
 IF NOT EXISTS(SELECT 1 FROM dbo.Task WHERE task_id=@task_id)
  THROW 50015,'Task not found.',1;
 IF EXISTS(SELECT 1 FROM dbo.Reminder WHERE reminder_id=@reminder_id)
  THROW 50016,'Reminder ID already exists.',1;
 IF @method IS NULL OR @method NOT IN('Email','SMS','Notification')
  THROW 50017,'Invalid reminder method.',1;
 INSERT INTO dbo.Reminder(reminder_id,task_id,method)
 VALUES(@reminder_id,@task_id,@method);
 PRINT 'Reminder added successfully.';
END;
GO

CREATE OR ALTER PROCEDURE dbo.sp_GetOverdueTasks
AS
BEGIN
 SET NOCOUNT ON;
 SELECT * FROM dbo.Task
 WHERE due_date<CAST(GETDATE() AS DATE) AND status<>'Completed';
END;
GO

CREATE OR ALTER PROCEDURE dbo.sp_AssignCategory
 @task_id INT,@category_id INT
AS
BEGIN
 SET NOCOUNT ON;
 IF NOT EXISTS(SELECT 1 FROM dbo.Task WHERE task_id=@task_id)
  THROW 50018,'Task not found.',1;
 IF NOT EXISTS(SELECT 1 FROM dbo.Category WHERE category_id=@category_id)
  THROW 50019,'Category not found.',1;
 IF EXISTS(SELECT 1 FROM dbo.Task_Category
           WHERE task_id=@task_id AND category_id=@category_id)
  THROW 50020,'Category is already assigned.',1;
 INSERT INTO dbo.Task_Category(task_id,category_id)
 VALUES(@task_id,@category_id);
 PRINT 'Category assigned successfully.';
END;
GO

CREATE OR ALTER PROCEDURE dbo.sp_CreateTaskList
 @list_id INT,@user_id INT,@list_name VARCHAR(100),@description VARCHAR(200)
AS
BEGIN
 SET NOCOUNT ON;
 IF NOT EXISTS(SELECT 1 FROM dbo.Users WHERE user_id=@user_id)
  THROW 50021,'User not found.',1;
 IF EXISTS(SELECT 1 FROM dbo.TaskList WHERE list_id=@list_id)
  THROW 50022,'TaskList ID already exists.',1;
 IF NULLIF(LTRIM(RTRIM(@list_name)),'') IS NULL
  THROW 50023,'List name is required.',1;
 INSERT INTO dbo.TaskList(list_id,user_id,list_name,description)
 VALUES(@list_id,@user_id,@list_name,@description);
 PRINT 'Task list created successfully.';
END;
GO

CREATE OR ALTER PROCEDURE dbo.sp_SearchTasks @keyword VARCHAR(100)
AS
BEGIN
 SET NOCOUNT ON;
 SELECT * FROM dbo.Task WHERE title LIKE '%' + @keyword + '%';
END;
GO

-- Read-only procedure tests
EXEC dbo.sp_GetTasksByUser @user_id=1;
EXEC dbo.sp_GetOverdueTasks;
EXEC dbo.sp_SearchTasks @keyword='report';
GO

/*
Optional write tests. Use only unused IDs.
EXEC dbo.sp_AddTask 9001,1,'Stored Procedure Test Task','2027-01-15','High','Pending';
EXEC dbo.sp_UpdateTaskStatus 9001,'Completed';
EXEC dbo.sp_AddComment 9001,9001,1,'Testing stored procedure.';
EXEC dbo.sp_AddReminder 9001,9001,'Email';
EXEC dbo.sp_AssignCategory 9001,3;
EXEC dbo.sp_CreateTaskList 9001,1,'Test List','Testing task list procedure';
-- EXEC dbo.sp_DeleteTask 9001;
*/
