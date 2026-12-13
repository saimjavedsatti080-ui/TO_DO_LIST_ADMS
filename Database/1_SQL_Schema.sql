/*
TO-DO LIST DATABASE - SQL SCHEMA AND SAMPLE DATA
Run this file first, once, in SSMS.
*/
IF DB_ID(N'ToDoDB') IS NULL EXEC(N'CREATE DATABASE ToDoDB');
GO
USE ToDoDB;
GO

CREATE TABLE dbo.Users (
 user_id INT PRIMARY KEY, full_name VARCHAR(100),
 email VARCHAR(100) UNIQUE, password VARCHAR(100)
);
GO
CREATE TABLE dbo.TaskList (
 list_id INT PRIMARY KEY,
 user_id INT FOREIGN KEY REFERENCES dbo.Users(user_id),
 list_name VARCHAR(100), description VARCHAR(200)
);
GO
CREATE TABLE dbo.Task (
 task_id INT PRIMARY KEY,
 list_id INT FOREIGN KEY REFERENCES dbo.TaskList(list_id),
 title VARCHAR(100), due_date DATE, priority VARCHAR(10), status VARCHAR(20)
);
GO
CREATE TABLE dbo.Category (
 category_id INT PRIMARY KEY, category_name VARCHAR(50)
);
GO
CREATE TABLE dbo.Task_Category (
 task_id INT FOREIGN KEY REFERENCES dbo.Task(task_id),
 category_id INT FOREIGN KEY REFERENCES dbo.Category(category_id),
 PRIMARY KEY(task_id, category_id)
);
GO
CREATE TABLE dbo.Reminder (
 reminder_id INT PRIMARY KEY,
 task_id INT FOREIGN KEY REFERENCES dbo.Task(task_id),
 method VARCHAR(20)
);
GO
CREATE TABLE dbo.Comment (
 comment_id INT PRIMARY KEY,
 task_id INT FOREIGN KEY REFERENCES dbo.Task(task_id),
 user_id INT FOREIGN KEY REFERENCES dbo.Users(user_id),
 comment_text VARCHAR(200)
);
GO

INSERT INTO dbo.Users(user_id,full_name,email,password) VALUES
(1,'Ali Khan','ali.khan@gmail.com','Ali@123'),
(2,'Ahmed Raza','ahmed.raza@gmail.com','Ahmed@123'),
(3,'Sara Ahmed','sara.ahmed@gmail.com','Sara@123'),
(4,'Fatima Noor','fatima.noor@gmail.com','Fatima@123'),
(5,'Usman Malik','usman.malik@gmail.com','Usman@123'),
(6,'Ayesha Tariq','ayesha.tariq@gmail.com','Ayesha@123'),
(7,'Hamza Sheikh','hamza.sheikh@gmail.com','Hamza@123'),
(8,'Zainab Ali','zainab.ali@gmail.com','Zainab@123'),
(9,'Bilal Ahmed','bilal.ahmed@gmail.com','Bilal@123'),
(10,'Hira Shah','hira.shah@gmail.com','Hira@123');
GO

INSERT INTO dbo.TaskList(list_id,user_id,list_name,description) VALUES
(1,1,'Work','Work related tasks'),(2,1,'Personal','Personal activities'),
(3,2,'University','University assignments and projects'),(4,2,'Shopping','Shopping items'),
(5,3,'Study','Study related tasks'),(6,3,'Fitness','Exercise and fitness activities'),
(7,4,'Home','Household tasks'),(8,4,'Projects','Personal projects'),
(9,5,'Office','Office related activities'),(10,5,'Travel','Travel planning'),
(11,6,'Work','Professional tasks'),(12,6,'Health','Health related activities'),
(13,7,'Learning','Learning new skills'),(14,7,'Finance','Financial tasks'),
(15,8,'Daily','Daily activities'),(16,8,'College','College tasks'),
(17,9,'Business','Business activities'),(18,9,'Shopping','Shopping plans'),
(19,10,'Personal','Personal goals'),(20,10,'Study','Study plans');
GO

INSERT INTO dbo.Category(category_id,category_name) VALUES
(1,'Work'),(2,'Personal'),(3,'Study'),(4,'Health'),(5,'Shopping'),
(6,'Finance'),(7,'Travel'),(8,'Home'),(9,'Fitness'),(10,'Urgent');
GO

INSERT INTO dbo.Task(task_id,list_id,title,due_date,priority,status) VALUES
(1,1,'Complete monthly report','2026-10-01','High','Pending'),
(2,1,'Attend team meeting','2026-09-28','Medium','Pending'),
(3,2,'Buy groceries','2026-09-27','Medium','Completed'),
(4,2,'Clean bedroom','2026-09-29','Low','Pending'),
(5,3,'Submit database assignment','2026-10-02','High','Pending'),
(6,3,'Prepare presentation','2026-10-04','High','In Progress'),
(7,4,'Buy new headphones','2026-10-05','Low','Pending'),
(8,4,'Purchase notebooks','2026-09-30','Medium','Completed'),
(9,5,'Study SQL queries','2026-09-28','High','In Progress'),
(10,5,'Read programming chapter','2026-10-01','Medium','Pending'),
(11,6,'Go for morning walk','2026-09-27','Medium','Completed'),
(12,6,'Gym workout','2026-09-29','High','Pending'),
(13,7,'Clean kitchen','2026-09-28','Low','Pending'),
(14,7,'Fix leaking tap','2026-10-01','High','Pending'),
(15,8,'Design portfolio website','2026-10-06','High','In Progress'),
(16,8,'Update project documentation','2026-10-03','Medium','Pending'),
(17,9,'Prepare office presentation','2026-09-30','High','In Progress'),
(18,9,'Reply to emails','2026-09-27','Medium','Completed'),
(19,10,'Book hotel','2026-10-07','High','Pending'),
(20,10,'Plan travel itinerary','2026-10-08','Medium','Pending'),
(21,11,'Complete client proposal','2026-10-02','High','Pending'),
(22,11,'Schedule client meeting','2026-09-29','Medium','Completed'),
(23,12,'Visit doctor','2026-10-05','High','Pending'),
(24,12,'Buy medicines','2026-09-28','High','Completed'),
(25,13,'Learn Python basics','2026-10-10','Medium','In Progress'),
(26,13,'Practice coding','2026-10-03','High','Pending'),
(27,14,'Pay electricity bill','2026-09-30','High','Pending'),
(28,14,'Check bank statement','2026-10-01','Low','Completed'),
(29,15,'Morning exercise','2026-09-27','Medium','Completed'),
(30,15,'Prepare breakfast','2026-09-27','Low','Completed'),
(31,16,'Complete college assignment','2026-10-02','High','Pending'),
(32,16,'Attend college lecture','2026-09-29','Medium','Pending'),
(33,17,'Prepare business plan','2026-10-10','High','In Progress'),
(34,17,'Contact business partner','2026-10-01','High','Pending'),
(35,18,'Buy office supplies','2026-09-30','Medium','Completed'),
(36,18,'Buy new shoes','2026-10-05','Low','Pending'),
(37,19,'Read a book','2026-10-01','Low','In Progress'),
(38,19,'Call family','2026-09-28','Medium','Completed'),
(39,20,'Prepare for exam','2026-10-06','High','In Progress'),
(40,20,'Review lecture notes','2026-10-03','Medium','Pending'),
(41,1,'Update work schedule','2026-10-02','Medium','Pending'),
(42,2,'Pay internet bill','2026-09-29','High','Pending'),
(43,3,'Complete project research','2026-10-05','High','In Progress'),
(44,5,'Practice database design','2026-10-07','High','Pending'),
(45,6,'Evening jogging','2026-09-30','Medium','Pending'),
(46,8,'Test website functionality','2026-10-08','High','Pending'),
(47,9,'Organize office files','2026-10-01','Low','Completed'),
(48,13,'Watch programming tutorial','2026-09-30','Medium','Completed'),
(49,17,'Analyze sales data','2026-10-04','High','In Progress'),
(50,20,'Prepare exam timetable','2026-10-02','High','Pending');
GO

INSERT INTO dbo.Task_Category(task_id,category_id) VALUES
(1,1),(2,1),(3,5),(4,8),(5,3),(6,3),(7,5),(8,5),(9,3),(10,3),
(11,9),(12,9),(13,8),(14,8),(15,1),(16,1),(17,1),(18,1),(19,7),(20,7),
(21,1),(22,1),(23,4),(24,4),(25,3),(26,3),(27,6),(28,6),(29,9),(30,2),
(31,3),(32,3),(33,1),(34,1),(35,5),(36,5),(37,2),(38,2),(39,3),(40,3),
(41,1),(42,6),(43,3),(44,3),(45,9),(46,1),(47,1),(48,3),(49,6),(50,3);
GO

INSERT INTO dbo.Reminder(reminder_id,task_id,method) VALUES
(1,1,'Email'),(2,2,'Notification'),(3,5,'Email'),(4,6,'Notification'),
(5,9,'Email'),(6,12,'Notification'),(7,14,'SMS'),(8,15,'Email'),
(9,17,'Notification'),(10,19,'Email'),(11,20,'Notification'),(12,21,'Email'),
(13,23,'SMS'),(14,25,'Notification'),(15,27,'Email'),(16,31,'Notification'),
(17,33,'Email'),(18,34,'SMS'),(19,39,'Notification'),(20,41,'Email'),
(21,42,'SMS'),(22,43,'Notification'),(23,44,'Email'),(24,46,'Notification'),
(25,49,'Email');
GO

INSERT INTO dbo.Comment(comment_id,task_id,user_id,comment_text) VALUES
(1,1,1,'Report is almost complete.'),(2,2,1,'Meeting starts at 10 AM.'),
(3,3,1,'Groceries have been purchased.'),(4,5,2,'Assignment needs final review.'),
(5,6,2,'Presentation slides are ready.'),(6,9,3,'Need more practice with joins.'),
(7,10,3,'Chapter reading is pending.'),(8,11,3,'Morning walk completed.'),
(9,12,3,'Gym session planned for evening.'),(10,14,4,'Plumber needs to be contacted.'),
(11,15,4,'Website design is progressing.'),(12,17,5,'Presentation requires some changes.'),
(13,18,5,'All important emails answered.'),(14,19,5,'Hotel options have been shortlisted.'),
(15,20,5,'Travel itinerary needs final changes.'),
(16,21,6,'Client proposal is being prepared.'),(17,23,6,'Doctor appointment confirmed.'),
(18,24,6,'Medicine purchased from pharmacy.'),(19,25,7,'Python lessons are going well.'),
(20,26,7,'More coding practice is required.'),(21,27,7,'Bill payment is due soon.'),
(22,28,7,'Bank statement checked.'),(23,29,8,'Exercise completed successfully.'),
(24,31,8,'College assignment is in progress.'),
(25,33,9,'Business plan needs additional research.'),
(26,34,9,'Partner has been contacted.'),(27,35,9,'Office supplies purchased.'),
(28,37,10,'Book reading is halfway complete.'),
(29,39,10,'Exam preparation has started.'),
(30,40,10,'Lecture notes need another review.'),
(31,43,2,'Research sources have been collected.'),
(32,44,3,'Database design practice is important.'),
(33,45,3,'Jogging planned for evening.'),
(34,46,4,'Website testing is pending.'),
(35,47,5,'Files have been organized.'),(36,48,7,'Tutorial was useful.'),
(37,49,9,'Sales data analysis is underway.'),
(38,50,10,'Exam timetable needs final review.');
GO

-- Audit table used by the audit trigger
CREATE TABLE dbo.TaskAudit (
 audit_id INT IDENTITY(1,1) PRIMARY KEY,
 task_id INT NOT NULL, action_type VARCHAR(20) NOT NULL,
 old_title VARCHAR(100) NULL, new_title VARCHAR(100) NULL,
 old_status VARCHAR(20) NULL, new_status VARCHAR(20) NULL,
 changed_at DATETIME NOT NULL CONSTRAINT DF_TaskAudit_changed_at DEFAULT GETDATE()
);
GO
