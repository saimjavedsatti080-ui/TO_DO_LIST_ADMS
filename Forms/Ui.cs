using System.Drawing;
using System.Windows.Forms;

namespace ToDoList_WinForms.Forms;

internal static class Ui
{
    public static readonly Color Navy = Color.FromArgb(24, 35, 56);
    public static readonly Color Blue = Color.FromArgb(54, 104, 190);
    public static readonly Color Canvas = Color.FromArgb(245, 247, 251);
    public static Button Button(string text, bool primary = false)
    {
        var b = new Button { Text = text, AutoSize = true, FlatStyle = FlatStyle.Flat, Padding = new Padding(12, 7, 12, 7),
            BackColor = primary ? Blue : Color.White, ForeColor = primary ? Color.White : Navy, Font = new Font("Segoe UI", 9F, FontStyle.Bold), Cursor = Cursors.Hand };
        b.FlatAppearance.BorderColor = primary ? Blue : Color.FromArgb(220, 225, 233); return b;
    }
    public static Label Label(string text) => new() { Text = text, AutoSize = true, Font = new Font("Segoe UI", 9F, FontStyle.Bold), ForeColor = Navy, Margin = new Padding(3, 8, 3, 3) };
    public static void StyleGrid(DataGridView grid)
    {
        grid.BackgroundColor = Color.White; grid.BorderStyle = BorderStyle.None; grid.RowHeadersVisible = false;
        grid.AllowUserToAddRows = false; grid.AllowUserToDeleteRows = false; grid.ReadOnly = true;
        grid.SelectionMode = DataGridViewSelectionMode.FullRowSelect; grid.AutoSizeColumnsMode = DataGridViewAutoSizeColumnsMode.Fill;
        grid.EnableHeadersVisualStyles = false; grid.ColumnHeadersDefaultCellStyle.BackColor = Navy; grid.ColumnHeadersDefaultCellStyle.ForeColor = Color.White;
        grid.ColumnHeadersDefaultCellStyle.Font = new Font("Segoe UI", 9F, FontStyle.Bold); grid.DefaultCellStyle.Font = new Font("Segoe UI", 9F);
        grid.DefaultCellStyle.SelectionBackColor = Color.FromArgb(220, 233, 252); grid.DefaultCellStyle.SelectionForeColor = Navy;
        grid.RowTemplate.Height = 32; grid.AlternatingRowsDefaultCellStyle.BackColor = Color.FromArgb(248, 250, 253);
    }
}
