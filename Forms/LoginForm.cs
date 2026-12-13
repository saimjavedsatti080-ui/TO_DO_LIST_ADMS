using ToDoList_WinForms.Services;

namespace ToDoList_WinForms.Forms;

public class LoginForm : Form
{
    private readonly TextBox email = new() { Width = 280 };
    private readonly TextBox password = new() { Width = 280, UseSystemPasswordChar = true };
    public LoginForm()
    {
        Text = "ToDo List | Sign in"; Width = 460; Height = 440; StartPosition = FormStartPosition.CenterScreen;
        BackColor = Ui.Canvas; FormBorderStyle = FormBorderStyle.FixedDialog; MaximizeBox = false;
        var panel = new TableLayoutPanel { Dock = DockStyle.Fill, Padding = new Padding(48), ColumnCount = 1, RowCount = 8 };
        panel.Controls.Add(new Label { Text = "MY TASKS", Font = new Font("Segoe UI", 24, FontStyle.Bold), ForeColor = Ui.Navy, AutoSize = true, Margin = new Padding(0, 5, 0, 8) });
        panel.Controls.Add(new Label { Text = "Sign in to manage your day", AutoSize = true, ForeColor = Color.DimGray });
        panel.Controls.Add(Ui.Label("Email address")); panel.Controls.Add(email); panel.Controls.Add(Ui.Label("Password")); panel.Controls.Add(password);
        var buttons = new FlowLayoutPanel { AutoSize = true, FlowDirection = FlowDirection.LeftToRight };
        var signIn = Ui.Button("Sign In", true); var register = Ui.Button("Create Account"); buttons.Controls.Add(signIn); buttons.Controls.Add(register); panel.Controls.Add(buttons);
        Controls.Add(panel); AcceptButton = signIn;
        signIn.Click += (_, _) =>
        {
            try { var id = AuthService.Login(email.Text, password.Text); if (id is null) { MessageBox.Show("Email or password is incorrect."); return; }
                Hide(); using var main = new MainForm(id.Value); main.ShowDialog(); Close(); }
            catch (Exception ex) { MessageBox.Show(ex.Message, "Sign in failed"); }
        };
        register.Click += (_, _) => { using var f = new RegisterForm(); f.ShowDialog(this); };
    }
}

public class RegisterForm : Form
{
    public RegisterForm()
    {
        Text = "Create account"; Width = 420; Height = 390; StartPosition = FormStartPosition.CenterParent; BackColor = Ui.Canvas;
        var name = new TextBox { Width = 270 }; var email = new TextBox { Width = 270 }; var pass = new TextBox { Width = 270, UseSystemPasswordChar = true };
        var layout = new FlowLayoutPanel { Dock = DockStyle.Fill, Padding = new Padding(35), FlowDirection = FlowDirection.TopDown, WrapContents = false, AutoScroll = true };
        layout.Controls.Add(new Label { Text = "Create your account", Font = new Font("Segoe UI", 19, FontStyle.Bold), AutoSize = true, ForeColor = Ui.Navy });
        foreach (var (label, box) in new[] { ("Full name", name), ("Email", email), ("Password (8+ characters)", pass) }) { layout.Controls.Add(Ui.Label(label)); layout.Controls.Add(box); }
        var save = Ui.Button("Create Account", true); layout.Controls.Add(save); Controls.Add(layout);
        save.Click += (_, _) => { try { if (name.Text.Trim() == "" || !email.Text.Contains('@') || pass.Text.Length < 8) throw new Exception("Enter a name, valid email, and password with at least 8 characters."); AuthService.Register(name.Text, email.Text, pass.Text); MessageBox.Show("Account created. You can now sign in."); Close(); } catch (Exception ex) { MessageBox.Show(ex.Message, "Registration failed"); } };
    }
}
