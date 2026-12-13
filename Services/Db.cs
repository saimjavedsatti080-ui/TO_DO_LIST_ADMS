using Microsoft.Data.SqlClient;
using System.Data;
using System.Text.Json;

namespace ToDoList_WinForms.Services;

public static class Db
{
    private static string _connectionString = "";
    public static void Initialize()
    {
        var path = Path.Combine(AppContext.BaseDirectory, "appsettings.json");
        if (!File.Exists(path)) path = Path.Combine(Environment.CurrentDirectory, "appsettings.json");
        using var doc = JsonDocument.Parse(File.ReadAllText(path));
        _connectionString = doc.RootElement.GetProperty("ConnectionString").GetString() ?? throw new Exception("ConnectionString is empty.");
        using var con = new SqlConnection(_connectionString);
        con.Open();
    }
    public static SqlConnection Open()
    {
        var con = new SqlConnection(_connectionString);
        con.Open();
        return con;
    }
    public static DataTable Table(string procedure, params SqlParameter[] parameters)
    {
        using var con = Open(); using var cmd = new SqlCommand(procedure, con) { CommandType = CommandType.StoredProcedure };
        cmd.Parameters.AddRange(parameters); using var da = new SqlDataAdapter(cmd); var dt = new DataTable(); da.Fill(dt); return dt;
    }
    public static int Execute(string procedure, params SqlParameter[] parameters)
    {
        using var con = Open(); using var cmd = new SqlCommand(procedure, con) { CommandType = CommandType.StoredProcedure };
        cmd.Parameters.AddRange(parameters); return cmd.ExecuteNonQuery();
    }
    public static object? Scalar(string procedure, params SqlParameter[] parameters)
    {
        using var con = Open(); using var cmd = new SqlCommand(procedure, con) { CommandType = CommandType.StoredProcedure };
        cmd.Parameters.AddRange(parameters); return cmd.ExecuteScalar();
    }
    public static SqlParameter P(string name, object? value) => new(name, value ?? DBNull.Value);
}
