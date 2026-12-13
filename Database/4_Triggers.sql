/*
TO-DO LIST DATABASE - 4 TRIGGERS
Run after 1_Schema.sql.
*/
USE ToDoDB;
GO

-- Validate task title, priority and status
CREATE OR ALTER TRIGGER dbo.trg_ValidateTask
ON dbo.Task
AFTER INSERT,UPDATE
AS
BEGIN
 SET NOCOUNT ON;
 IF EXISTS(
  SELECT 1 FROM inserted
  WHERE title IS NULL OR LTRIM(RTRIM(title))=''
   OR priority IS NULL OR priority NOT IN('Low','Medium','High')
   OR status IS NULL OR status NOT IN('Pending','Completed','In Progress')
 )
 BEGIN
  ROLLBACK TRANSACTION;
  THROW 50030,'Invalid task title, priority or status.',1;
 END;
END;
GO

-- Audit task INSERT, UPDATE and DELETE
CREATE OR ALTER TRIGGER dbo.trg_TaskAudit
ON dbo.Task
AFTER INSERT,UPDATE,DELETE
AS
BEGIN
 SET NOCOUNT ON;
 INSERT INTO dbo.TaskAudit(task_id,action_type,old_title,new_title,old_status,new_status)
 SELECT COALESCE(I.task_id,D.task_id),
  CASE WHEN D.task_id IS NULL THEN 'INSERT'
       WHEN I.task_id IS NULL THEN 'DELETE'
       ELSE 'UPDATE' END,
  D.title,I.title,D.status,I.status
 FROM inserted I
 FULL OUTER JOIN deleted D ON I.task_id=D.task_id;
END;
GO

-- Validate reminder method
CREATE OR ALTER TRIGGER dbo.trg_ValidateReminder
ON dbo.Reminder
AFTER INSERT,UPDATE
AS
BEGIN
 SET NOCOUNT ON;
 IF EXISTS(SELECT 1 FROM inserted
           WHERE method IS NULL OR method NOT IN('Email','SMS','Notification'))
 BEGIN
  ROLLBACK TRANSACTION;
  THROW 50031,'Invalid reminder method.',1;
 END;
END;
GO

-- Prevent empty comments
CREATE OR ALTER TRIGGER dbo.trg_ValidateComment
ON dbo.Comment
AFTER INSERT,UPDATE
AS
BEGIN
 SET NOCOUNT ON;
 IF EXISTS(SELECT 1 FROM inserted
           WHERE comment_text IS NULL OR LTRIM(RTRIM(comment_text))='')
 BEGIN
  ROLLBACK TRANSACTION;
  THROW 50032,'Comment cannot be empty.',1;
 END;
END;
GO

-- Trigger tests (uncomment and use unused IDs)
-- INSERT INTO dbo.Task(task_id,list_id,title,due_date,priority,status)
-- VALUES(9002,1,'Trigger Test Task','2027-01-20','High','Pending');
-- UPDATE dbo.Task SET status='Completed' WHERE task_id=9002;
SELECT * FROM dbo.TaskAudit ORDER BY audit_id DESC;
-- Invalid examples: uncomment one at a time to test errors
-- UPDATE dbo.Task SET status='WrongStatus' WHERE task_id=1;
-- INSERT INTO dbo.Reminder(reminder_id,task_id,method) VALUES(9901,1,'WrongMethod');
-- INSERT INTO dbo.Comment(comment_id,task_id,user_id,comment_text) VALUES(9901,1,1,'');
GO

-- Verify triggers
SELECT name AS TriggerName,OBJECT_NAME(parent_id) AS TableName
FROM sys.triggers WHERE parent_class=1 ORDER BY name;
GO
