using Microsoft.Data.SqlClient;
using System.Data;
using ToDoList_WinForms.Services;

namespace ToDoList_WinForms.Forms;

public class MainForm : Form
{
    private readonly int _userId;
    private readonly DataGridView tasks = new() { Dock = DockStyle.Fill, MultiSelect = false, AutoGenerateColumns = true };
    private readonly DataGridView lists = new() { Dock = DockStyle.Fill, MultiSelect = false, AutoGenerateColumns = true };
    private readonly DataGridView categories = new() { Dock = DockStyle.Fill, MultiSelect = false, AutoGenerateColumns = true };
    private readonly TextBox search = new() { Width = 230, PlaceholderText = "Search tasks..." };
    private readonly ComboBox statusFilter = new() { DropDownStyle = ComboBoxStyle.DropDownList, Width = 145 };
    private readonly Label summary = new() { AutoSize = true, Font = new Font("Segoe UI", 10, FontStyle.Bold), ForeColor = Ui.Navy };

    public MainForm(int userId)
    {
        _userId = userId; Text = "ToDo List | Dashboard"; WindowState = FormWindowState.Maximized; MinimumSize = new Size(1000, 650); BackColor = Ui.Canvas;
        var root = new TableLayoutPanel { Dock = DockStyle.Fill, RowCount = 3, ColumnCount = 1, Padding = new Padding(18) }; root.RowStyles.Add(new RowStyle(SizeType.Absolute, 72)); root.RowStyles.Add(new RowStyle(SizeType.Absolute, 65)); root.RowStyles.Add(new RowStyle(SizeType.Percent, 100)); Controls.Add(root);
        var header = new Panel { Dock = DockStyle.Fill };
        header.Controls.Add(new Label { Text = "My ToDo Workspace", Font = new Font("Segoe UI", 22, FontStyle.Bold), ForeColor = Ui.Navy, AutoSize = true, Location = new Point(0, 8) });
        var logout = Ui.Button("Sign out"); logout.Anchor = AnchorStyles.Top | AnchorStyles.Right; logout.Location = new Point(Width - 180, 12); header.Controls.Add(summary); summary.Location = new Point(0, 48); header.Controls.Add(logout); logout.Click += (_, _) => Close(); root.Controls.Add(header, 0, 0);
        var tools = new FlowLayoutPanel { Dock = DockStyle.Fill, WrapContents = false, AutoScroll = true, Padding = new Padding(0, 10, 0, 0) };
        statusFilter.Items.AddRange(new object[] { "All statuses", "Pending", "In Progress", "Completed" }); statusFilter.SelectedIndex = 0;
        var refresh = Ui.Button("Refresh"); var add = Ui.Button("+ New Task", true); var edit = Ui.Button("Edit"); var delete = Ui.Button("Delete"); var done = Ui.Button("Mark Completed"); var comment = Ui.Button("Add Comment"); var reminder = Ui.Button("Add Reminder");
        tools.Controls.Add(search); tools.Controls.Add(statusFilter); tools.Controls.Add(refresh); tools.Controls.Add(add); tools.Controls.Add(edit); tools.Controls.Add(delete); tools.Controls.Add(done); tools.Controls.Add(comment); tools.Controls.Add(reminder); root.Controls.Add(tools, 0, 1);
        var tabs = new TabControl { Dock = DockStyle.Fill };
        var taskTab = new TabPage("Tasks") { BackColor = Color.White }; var listTab = new TabPage("My Lists") { BackColor = Color.White }; var categoryTab = new TabPage("Categories") { BackColor = Color.White };
        taskTab.Controls.Add(tasks);
        var listPanel = new Panel { Dock = DockStyle.Fill, Padding = new Padding(8) }; var listBar = new FlowLayoutPanel { Dock = DockStyle.Top, Height = 48 };
        var addList = Ui.Button("+ Add List", true); var deleteList = Ui.Button("Delete Selected List"); listBar.Controls.Add(addList); listBar.Controls.Add(deleteList); listPanel.Controls.Add(lists); listPanel.Controls.Add(listBar); listTab.Controls.Add(listPanel);
        var categoryPanel = new Panel { Dock = DockStyle.Fill, Padding = new Padding(8) }; var categoryBar = new FlowLayoutPanel { Dock = DockStyle.Top, Height = 48 };
        var addCategory = Ui.Button("+ Add Category", true); categoryBar.Controls.Add(addCategory); categoryPanel.Controls.Add(categories); categoryPanel.Controls.Add(categoryBar); categoryTab.Controls.Add(categoryPanel);
        tabs.TabPages.AddRange(new[] { taskTab, listTab, categoryTab }); root.Controls.Add(tabs, 0, 2);
        addList.Click += (_, _) => AddList(); deleteList.Click += (_, _) => DeleteList(); addCategory.Click += (_, _) => AddCategory();
        Ui.StyleGrid(tasks); Ui.StyleGrid(lists); Ui.StyleGrid(categories);
        search.TextChanged += (_, _) => LoadTasks(); statusFilter.SelectedIndexChanged += (_, _) => LoadTasks(); refresh.Click += (_, _) => LoadAll();
        add.Click += (_, _) => EditTask(null); edit.Click += (_, _) => { if (SelectedTaskId() is int id) EditTask(id); else MessageBox.Show("Select a task first."); };
        delete.Click += (_, _) => DeleteTask(); done.Click += (_, _) => SetCompleted(); comment.Click += (_, _) => AddChildRecord("Comment"); reminder.Click += (_, _) => AddChildRecord("Reminder");
        LoadAll();
    }

    private static string? Ask(string title, string prompt)
    {
        using var f = new Form { Text = title, Width = 390, Height = 190, StartPosition = FormStartPosition.CenterParent, FormBorderStyle = FormBorderStyle.FixedDialog, MaximizeBox = false, MinimizeBox = false };
        var box = new TextBox { Left = 20, Top = 45, Width = 330 }; var label = new Label { Text = prompt, Left = 20, Top = 18, AutoSize = true };
        var ok = Ui.Button("Save", true); ok.Left = 190; ok.Top = 90; var cancel = Ui.Button("Cancel"); cancel.Left = 270; cancel.Top = 90;
        f.Controls.AddRange(new Control[] { label, box, ok, cancel }); ok.Click += (_, _) => { f.DialogResult = DialogResult.OK; f.Close(); }; cancel.Click += (_, _) => { f.DialogResult = DialogResult.Cancel; f.Close(); };
        return f.ShowDialog() == DialogResult.OK ? box.Text.Trim() : null;
    }
    private void AddList()
    {
        var name = Ask("New task list", "List name:"); if (string.IsNullOrWhiteSpace(name)) return;
        var description = Ask("New task list", "Description (optional):");
        try { Db.Execute("dbo.usp_List_Add", Db.P("@user_id", _userId), Db.P("@list_name", name), Db.P("@description", description)); LoadLists(); }
        catch (Exception ex) { MessageBox.Show(ex.Message, "Could not add list"); }
    }
    private void DeleteList()
    {
        if (lists.CurrentRow?.Cells["list_id"].Value is not object value) { MessageBox.Show("Select a list first."); return; }
        if (MessageBox.Show("Delete this list and all its tasks?", "Confirm", MessageBoxButtons.YesNo, MessageBoxIcon.Warning) != DialogResult.Yes) return;
        try { Db.Execute("dbo.usp_List_Delete", Db.P("@list_id", value), Db.P("@user_id", _userId)); LoadAll(); }
        catch (Exception ex) { MessageBox.Show(ex.Message, "Could not delete list"); }
    }
    private void AddCategory()
    {
        var name = Ask("New category", "Category name:"); if (string.IsNullOrWhiteSpace(name)) return;
        try { Db.Execute("dbo.usp_Category_Add", Db.P("@category_name", name)); LoadCategories(); }
        catch (Exception ex) { MessageBox.Show(ex.Message, "Could not add category"); }
    }
    private void LoadAll() { LoadTasks(); LoadLists(); LoadCategories(); }
    private void LoadTasks()
    {
        try
        {
            string filter = statusFilter.SelectedItem?.ToString() ?? "All statuses";
            tasks.DataSource = Db.Table("dbo.usp_Task_GetByUser", Db.P("@user_id", _userId), Db.P("@search", search.Text.Trim()), Db.P("@status", filter == "All statuses" ? null : filter));
            var stats = Db.Table("dbo.usp_Dashboard_Get", Db.P("@user_id", _userId));
            if (stats.Rows.Count > 0) { var r = stats.Rows[0]; summary.Text = $"Total: {r["TotalTasks"]}     Pending: {r["PendingTasks"]}     In progress: {r["InProgressTasks"]}     Completed: {r["CompletedTasks"]}"; }
            Text = "ToDo List | " + summary.Text;
        }
        catch (Exception ex) { MessageBox.Show(ex.Message, "Could not load tasks"); }
    }
    private void LoadLists() { try { lists.DataSource = Db.Table("dbo.usp_List_GetByUser", Db.P("@user_id", _userId)); } catch (Exception ex) { MessageBox.Show(ex.Message); } }
    private void LoadCategories() { try { categories.DataSource = Db.Table("dbo.usp_Category_GetAll"); } catch (Exception ex) { MessageBox.Show(ex.Message); } }
    private int? SelectedTaskId() => tasks.CurrentRow?.Cells["task_id"].Value is object v && int.TryParse(v.ToString(), out int id) ? id : null;

    private void EditTask(int? taskId)
    {
        using var form = new TaskEditorForm(_userId, taskId); if (form.ShowDialog(this) == DialogResult.OK) LoadAll();
    }
    private void DeleteTask()
    {
        var id = SelectedTaskId(); if (id is null) { MessageBox.Show("Select a task first."); return; }
        if (MessageBox.Show("Delete this task and its comments/reminders/categories?", "Confirm", MessageBoxButtons.YesNo, MessageBoxIcon.Warning) != DialogResult.Yes) return;
        try { Db.Execute("dbo.usp_Task_Delete", Db.P("@task_id", id), Db.P("@user_id", _userId)); LoadAll(); } catch (Exception ex) { MessageBox.Show(ex.Message, "Delete failed"); }
    }
    private void SetCompleted()
    {
        var id = SelectedTaskId(); if (id is null) { MessageBox.Show("Select a task first."); return; }
        try { Db.Execute("dbo.usp_Task_SetStatus", Db.P("@task_id", id), Db.P("@user_id", _userId), Db.P("@status", "Completed")); LoadTasks(); } catch (Exception ex) { MessageBox.Show(ex.Message); }
    }
    private void AddChildRecord(string type)
    {
        var id = SelectedTaskId(); if (id is null) { MessageBox.Show("Select a task first."); return; }
        using var dialog = new ChildRecordForm(type); if (dialog.ShowDialog(this) != DialogResult.OK) return;
        try
        {
            if (type == "Comment") Db.Execute("dbo.usp_Comment_Add", Db.P("@task_id", id), Db.P("@user_id", _userId), Db.P("@comment_text", dialog.Value));
            else Db.Execute("dbo.usp_Reminder_Add", Db.P("@task_id", id), Db.P("@method", dialog.Value));
            MessageBox.Show(type + " saved successfully.");
        }
        catch (Exception ex) { MessageBox.Show(ex.Message, "Save failed"); }
    }
}

internal class TaskEditorForm : Form
{
    private readonly int _userId; private readonly int? _taskId;
    private readonly TextBox title = new() { Width = 300 }; private readonly DateTimePicker due = new() { Format = DateTimePickerFormat.Short, ShowCheckBox = true };
    private readonly ComboBox priority = new() { DropDownStyle = ComboBoxStyle.DropDownList, Width = 300 };
    private readonly ComboBox status = new() { DropDownStyle = ComboBoxStyle.DropDownList, Width = 300 };
    private readonly ComboBox list = new() { DropDownStyle = ComboBoxStyle.DropDownList, Width = 300 };
    private readonly CheckedListBox category = new() { Width = 300, Height = 105, CheckOnClick = true };
    public TaskEditorForm(int userId, int? taskId)
    {
        _userId = userId; _taskId = taskId; Text = taskId is null ? "Create Task" : "Edit Task"; Width = 470; Height = 610; StartPosition = FormStartPosition.CenterParent; BackColor = Ui.Canvas;
        priority.Items.AddRange(new object[] { "Low", "Medium", "High" }); status.Items.AddRange(new object[] { "Pending", "In Progress", "Completed" }); priority.SelectedIndex = 1; status.SelectedIndex = 0;
        var panel = new FlowLayoutPanel { Dock = DockStyle.Fill, Padding = new Padding(28), FlowDirection = FlowDirection.TopDown, WrapContents = false, AutoScroll = true };
        panel.Controls.Add(new Label { Text = "Task details", Font = new Font("Segoe UI", 18, FontStyle.Bold), ForeColor = Ui.Navy, AutoSize = true });
        AddField(panel, "Task title *", title); AddField(panel, "Task list *", list); AddField(panel, "Due date (untick for no date)", due); AddField(panel, "Priority", priority); AddField(panel, "Status", status); AddField(panel, "Categories (select one or more)", category);
        var save = Ui.Button("Save Task", true); var cancel = Ui.Button("Cancel"); panel.Controls.Add(new FlowLayoutPanel { AutoSize = true, Controls = { save, cancel } }); Controls.Add(panel);
        cancel.Click += (_, _) => { DialogResult = DialogResult.Cancel; Close(); }; save.Click += (_, _) => Save();
        LoadOptions(); if (_taskId.HasValue) LoadExisting();
    }
    private static void AddField(Control parent, string label, Control input) { parent.Controls.Add(Ui.Label(label)); parent.Controls.Add(input); }
    private void LoadOptions()
    {
        var dt = Db.Table("dbo.usp_List_GetByUser", Db.P("@user_id", _userId)); list.DisplayMember = "list_name"; list.ValueMember = "list_id"; list.DataSource = dt;
        var cats = Db.Table("dbo.usp_Category_GetAll"); foreach (DataRow row in cats.Rows) category.Items.Add(new CategoryChoice((int)row["category_id"], row["category_name"].ToString()!));
    }
    private void LoadExisting()
    {
        var dt = Db.Table("dbo.usp_Task_GetOne", Db.P("@task_id", _taskId), Db.P("@user_id", _userId)); if (dt.Rows.Count == 0) throw new Exception("Task not found.");
        var r = dt.Rows[0]; title.Text = r["title"].ToString(); list.SelectedValue = r["list_id"]; priority.SelectedItem = r["priority"].ToString(); status.SelectedItem = r["status"].ToString();
        if (r["due_date"] != DBNull.Value) { due.Checked = true; due.Value = Convert.ToDateTime(r["due_date"]); } else due.Checked = false;
        var selected = Db.Table("dbo.usp_Task_GetCategories", Db.P("@task_id", _taskId)); var ids = selected.AsEnumerable().Select(x => Convert.ToInt32(x["category_id"])).ToHashSet();
        for (int i = 0; i < category.Items.Count; i++) if (category.Items[i] is CategoryChoice c && ids.Contains(c.Id)) category.SetItemChecked(i, true);
    }
    private void Save()
    {
        if (string.IsNullOrWhiteSpace(title.Text) || list.SelectedValue is null) { MessageBox.Show("Enter a title and select a task list."); return; }
        try
        {
            var idObj = Db.Scalar("dbo.usp_Task_Save", Db.P("@task_id", _taskId), Db.P("@user_id", _userId), Db.P("@list_id", list.SelectedValue), Db.P("@title", title.Text.Trim()), Db.P("@due_date", due.Checked ? due.Value.Date : null), Db.P("@priority", priority.Text), Db.P("@status", status.Text));
            int id = Convert.ToInt32(idObj);
            var ids = category.CheckedItems.Cast<CategoryChoice>().Select(c => c.Id).ToArray();
            Db.Execute("dbo.usp_Task_SetCategories", Db.P("@task_id", id), Db.P("@category_ids", string.Join(',', ids)));
            DialogResult = DialogResult.OK; Close();
        }
        catch (Exception ex) { MessageBox.Show(ex.Message, "Could not save task"); }
    }
    private sealed record CategoryChoice(int Id, string Name) { public override string ToString() => Name; }
}

internal class ChildRecordForm : Form
{
    private readonly TextBox value = new() { Width = 300, Multiline = true, Height = 85 };
    public string Value => value.Text.Trim();
    public ChildRecordForm(string type)
    {
        Text = "Add " + type; Width = 400; Height = 260; StartPosition = FormStartPosition.CenterParent; BackColor = Ui.Canvas;
        var panel = new FlowLayoutPanel { Dock = DockStyle.Fill, Padding = new Padding(25), FlowDirection = FlowDirection.TopDown, WrapContents = false };
        panel.Controls.Add(Ui.Label(type == "Comment" ? "Comment" : "Reminder method"));
        if (type == "Reminder") { value.Multiline = false; value.Height = 28; value.Text = "Notification"; }
        panel.Controls.Add(value); var save = Ui.Button("Save", true); var cancel = Ui.Button("Cancel"); panel.Controls.Add(new FlowLayoutPanel { AutoSize = true, Controls = { save, cancel } }); Controls.Add(panel);
        save.Click += (_, _) => { if (Value == "") { MessageBox.Show("Value is required."); return; } DialogResult = DialogResult.OK; Close(); }; cancel.Click += (_, _) => { DialogResult = DialogResult.Cancel; Close(); };
    }
}
