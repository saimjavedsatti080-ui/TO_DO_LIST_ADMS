/* OPTIONAL assignment sample data: register in the app first, then set @UserId below.
   This adds the 20 sample task lists and the 50 sample tasks from the supplied ToDo List SQL.
   It does not create demo accounts or store plain-text passwords. Run once per account. */
USE ToDoDB_Fixed;
GO
DECLARE @UserId INT = 1; -- CHANGE THIS to your registered user_id (see SELECT user_id,email FROM dbo.Users)
IF NOT EXISTS (SELECT 1 FROM dbo.Users WHERE user_id=@UserId) THROW 51000,'User ID not found. Register in the application first.',1;

DECLARE @Lists TABLE(list_name VARCHAR(100), description VARCHAR(200));
INSERT @Lists VALUES
('Work','Work related tasks'),('Personal','Personal activities'),('University','University assignments and projects'),('Shopping','Shopping items'),('Study','Study related tasks'),('Fitness','Exercise and fitness activities'),('Home','Household tasks'),('Projects','Personal projects'),('Office','Office related activities'),('Travel','Travel planning'),('Health','Health related activities'),('Learning','Learning new skills'),('Finance','Financial tasks'),('Daily','Daily activities'),('College','College tasks'),('Business','Business activities');
INSERT dbo.TaskList(user_id,list_name,description)
SELECT @UserId,s.list_name,s.description FROM @Lists s
WHERE NOT EXISTS(SELECT 1 FROM dbo.TaskList x WHERE x.user_id=@UserId AND x.list_name=s.list_name);

DECLARE @Seed TABLE(list_name VARCHAR(100),title VARCHAR(100),due_date DATE,priority VARCHAR(10),status VARCHAR(20),category_name VARCHAR(50));
INSERT @Seed VALUES
('Work','Complete monthly report','2026-10-01','High','Pending','Work'),
('Work','Attend team meeting','2026-09-28','Medium','Pending','Work'),
('Personal','Buy groceries','2026-09-27','Medium','Completed','Shopping'),
('Personal','Clean bedroom','2026-09-29','Low','Pending','Home'),
('University','Submit database assignment','2026-10-02','High','Pending','Study'),
('University','Prepare presentation','2026-10-04','High','In Progress','Study'),
('Shopping','Buy new headphones','2026-10-05','Low','Pending','Shopping'),
('Shopping','Purchase notebooks','2026-09-30','Medium','Completed','Shopping'),
('Study','Study SQL queries','2026-09-28','High','In Progress','Study'),
('Study','Read programming chapter','2026-10-01','Medium','Pending','Study'),
('Fitness','Go for morning walk','2026-09-27','Medium','Completed','Fitness'),
('Fitness','Gym workout','2026-09-29','High','Pending','Fitness'),
('Home','Clean kitchen','2026-09-28','Low','Pending','Home'),
('Home','Fix leaking tap','2026-10-01','High','Pending','Home'),
('Projects','Design portfolio website','2026-10-06','High','In Progress','Work'),
('Projects','Update project documentation','2026-10-03','Medium','Pending','Work'),
('Office','Prepare office presentation','2026-09-30','High','In Progress','Work'),
('Office','Reply to emails','2026-09-27','Medium','Completed','Work'),
('Travel','Book hotel','2026-10-07','High','Pending','Travel'),
('Travel','Plan travel itinerary','2026-10-08','Medium','Pending','Travel'),
('Work','Complete client proposal','2026-10-02','High','Pending','Work'),
('Work','Schedule client meeting','2026-09-29','Medium','Completed','Work'),
('Health','Visit doctor','2026-10-05','High','Pending','Health'),
('Health','Buy medicines','2026-09-28','High','Completed','Health'),
('Learning','Learn Python basics','2026-10-10','Medium','In Progress','Study'),
('Learning','Practice coding','2026-10-03','High','Pending','Study'),
('Finance','Pay electricity bill','2026-09-30','High','Pending','Finance'),
('Finance','Check bank statement','2026-10-01','Low','Completed','Finance'),
('Daily','Morning exercise','2026-09-27','Medium','Completed','Fitness'),
('Daily','Prepare breakfast','2026-09-27','Low','Completed','Personal'),
('College','Complete college assignment','2026-10-02','High','Pending','Study'),
('College','Attend college lecture','2026-09-29','Medium','Pending','Study'),
('Business','Prepare business plan','2026-10-10','High','In Progress','Work'),
('Business','Contact business partner','2026-10-01','High','Pending','Work'),
('Shopping','Buy office supplies','2026-09-30','Medium','Completed','Shopping'),
('Shopping','Buy new shoes','2026-10-05','Low','Pending','Shopping'),
('Personal','Read a book','2026-10-01','Low','In Progress','Personal'),
('Personal','Call family','2026-09-28','Medium','Completed','Personal'),
('Study','Prepare for exam','2026-10-06','High','In Progress','Study'),
('Study','Review lecture notes','2026-10-03','Medium','Pending','Study'),
('Work','Update work schedule','2026-10-02','Medium','Pending','Work'),
('Personal','Pay internet bill','2026-09-29','High','Pending','Finance'),
('University','Complete project research','2026-10-05','High','In Progress','Study'),
('Study','Practice database design','2026-10-07','High','Pending','Study'),
('Fitness','Evening jogging','2026-09-30','Medium','Pending','Fitness'),
('Projects','Test website functionality','2026-10-08','High','Pending','Work'),
('Office','Organize office files','2026-10-01','Low','Completed','Work'),
('Learning','Watch programming tutorial','2026-09-30','Medium','Completed','Study'),
('Business','Analyze sales data','2026-10-04','High','In Progress','Finance'),
('Study','Prepare exam timetable','2026-10-02','High','Pending','Study');

INSERT dbo.Task(list_id,title,due_date,priority,status)
SELECT l.list_id,s.title,s.due_date,s.priority,s.status
FROM @Seed s JOIN dbo.TaskList l ON l.user_id=@UserId AND l.list_name=s.list_name;
INSERT dbo.Task_Category(task_id,category_id)
SELECT t.task_id,c.category_id
FROM @Seed s
JOIN dbo.TaskList l ON l.user_id=@UserId AND l.list_name=s.list_name
JOIN dbo.Task t ON t.list_id=l.list_id AND t.title=s.title
JOIN dbo.Category c ON c.category_name=s.category_name;
SELECT COUNT(*) AS SampleTasksAdded FROM @Seed;
GO
