using ToDoList_WinForms.Forms;
using ToDoList_WinForms.Services;

namespace ToDoList_WinForms;

internal static class Program
{
    [STAThread]
    static void Main()
    {
        ApplicationConfiguration.Initialize();
        try
        {
            Db.Initialize();
            Application.Run(new LoginForm());
        }
        catch (Exception ex)
        {
            MessageBox.Show("Application could not start. Check Database/appsettings.json and SQL Server.\n\n" + ex.Message,
                "ToDo List - Startup Error", MessageBoxButtons.OK, MessageBoxIcon.Error);
        }
    }
}
