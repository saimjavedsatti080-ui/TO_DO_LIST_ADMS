/*
TO-DO LIST DATABASE - 10 USER-DEFINED FUNCTIONS
Run after 1_Schema.sql.
*/
USE ToDoDB;
GO

-- 4 Scalar Functions
CREATE OR ALTER FUNCTION dbo.fn_CountTasksByUser(@user_id INT)
RETURNS INT
AS
BEGIN
 DECLARE @cnt INT;
 SELECT @cnt=COUNT(*) FROM dbo.Task T
 JOIN dbo.TaskList TL ON T.list_id=TL.list_id
 WHERE TL.user_id=@user_id;
 RETURN ISNULL(@cnt,0);
END;
GO

CREATE OR ALTER FUNCTION dbo.fn_PendingTasksInList(@list_id INT)
RETURNS INT
AS
BEGIN
 DECLARE @cnt INT;
 SELECT @cnt=COUNT(*) FROM dbo.Task
 WHERE list_id=@list_id AND status='Pending';
 RETURN ISNULL(@cnt,0);
END;
GO

CREATE OR ALTER FUNCTION dbo.fn_GetUserName(@user_id INT)
RETURNS VARCHAR(100)
AS
BEGIN
 DECLARE @name VARCHAR(100);
 SELECT @name=full_name FROM dbo.Users WHERE user_id=@user_id;
 RETURN ISNULL(@name,'User Not Found');
END;
GO

CREATE OR ALTER FUNCTION dbo.fn_DaysLeft(@task_id INT)
RETURNS INT
AS
BEGIN
 DECLARE @days INT;
 SELECT @days=DATEDIFF(DAY,CAST(GETDATE() AS DATE),due_date)
 FROM dbo.Task WHERE task_id=@task_id;
 RETURN ISNULL(@days,-999);
END;
GO

-- 3 Inline Table-Valued Functions
CREATE OR ALTER FUNCTION dbo.fn_TasksByStatus(@status VARCHAR(20))
RETURNS TABLE
AS RETURN (SELECT * FROM dbo.Task WHERE status=@status);
GO

CREATE OR ALTER FUNCTION dbo.fn_TasksByPriority(@priority VARCHAR(10))
RETURNS TABLE
AS RETURN (SELECT * FROM dbo.Task WHERE priority=@priority);
GO

CREATE OR ALTER FUNCTION dbo.fn_TasksByCategory(@category_id INT)
RETURNS TABLE
AS RETURN
(
 SELECT T.* FROM dbo.Task T
 JOIN dbo.Task_Category TC ON T.task_id=TC.task_id
 WHERE TC.category_id=@category_id
);
GO

-- 3 Multi-Statement Table-Valued Functions
CREATE OR ALTER FUNCTION dbo.fn_UserDashboard(@user_id INT)
RETURNS @result TABLE
(
 task_id INT, title VARCHAR(100), status VARCHAR(20),
 due_date DATE, list_name VARCHAR(100)
)
AS
BEGIN
 INSERT INTO @result
 SELECT T.task_id,T.title,T.status,T.due_date,TL.list_name
 FROM dbo.Task T JOIN dbo.TaskList TL ON T.list_id=TL.list_id
 WHERE TL.user_id=@user_id;
 RETURN;
END;
GO

CREATE OR ALTER FUNCTION dbo.fn_OverdueWithDetails()
RETURNS @result TABLE
(
 task_id INT, title VARCHAR(100), due_date DATE, user_name VARCHAR(100)
)
AS
BEGIN
 INSERT INTO @result
 SELECT T.task_id,T.title,T.due_date,U.full_name
 FROM dbo.Task T
 JOIN dbo.TaskList TL ON T.list_id=TL.list_id
 JOIN dbo.Users U ON TL.user_id=U.user_id
 WHERE T.due_date<CAST(GETDATE() AS DATE) AND T.status<>'Completed';
 RETURN;
END;
GO

CREATE OR ALTER FUNCTION dbo.fn_TaskFullDetails(@task_id INT)
RETURNS @result TABLE
(
 task_id INT, title VARCHAR(100), category_name VARCHAR(50), comment_count INT
)
AS
BEGIN
 INSERT INTO @result
 SELECT T.task_id,T.title,C.category_name,
        (SELECT COUNT(*) FROM dbo.Comment CM WHERE CM.task_id=T.task_id)
 FROM dbo.Task T
 LEFT JOIN dbo.Task_Category TC ON T.task_id=TC.task_id
 LEFT JOIN dbo.Category C ON TC.category_id=C.category_id
 WHERE T.task_id=@task_id;
 RETURN;
END;
GO

-- Function tests
SELECT dbo.fn_CountTasksByUser(1) AS TotalTasks;
SELECT dbo.fn_PendingTasksInList(1) AS PendingTasks;
SELECT dbo.fn_GetUserName(3) AS UserName;
SELECT dbo.fn_DaysLeft(1) AS DaysLeft;
SELECT * FROM dbo.fn_TasksByStatus('Pending');
SELECT * FROM dbo.fn_TasksByPriority('High');
SELECT * FROM dbo.fn_TasksByCategory(3);
SELECT * FROM dbo.fn_UserDashboard(1);
SELECT * FROM dbo.fn_OverdueWithDetails();
SELECT * FROM dbo.fn_TaskFullDetails(1);
GO
