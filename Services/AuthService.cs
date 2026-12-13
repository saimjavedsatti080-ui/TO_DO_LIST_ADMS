using System.Security.Cryptography;
using Microsoft.Data.SqlClient;

namespace ToDoList_WinForms.Services;

public static class AuthService
{
    public static int? Login(string email, string password)
    {
        using var con = Db.Open(); using var cmd = new SqlCommand("SELECT user_id, password FROM dbo.Users WHERE email=@email", con);
        cmd.Parameters.AddWithValue("@email", email.Trim()); using var r = cmd.ExecuteReader();
        if (!r.Read()) return null;
        int id = r.GetInt32(0); string stored = r.GetString(1);
        return Verify(password, stored) ? id : null;
    }
    public static void Register(string name, string email, string password)
    {
        using var con = Db.Open(); using var cmd = new SqlCommand("dbo.usp_User_Register", con) { CommandType = System.Data.CommandType.StoredProcedure };
        cmd.Parameters.AddWithValue("@full_name", name.Trim()); cmd.Parameters.AddWithValue("@email", email.Trim());
        cmd.Parameters.AddWithValue("@password_hash", Hash(password)); cmd.ExecuteNonQuery();
    }
    private static string Hash(string password)
    {
        byte[] salt = RandomNumberGenerator.GetBytes(16);
        byte[] hash = Rfc2898DeriveBytes.Pbkdf2(password, salt, 150000, HashAlgorithmName.SHA256, 32);
        return $"PBKDF2${Convert.ToBase64String(salt)}${Convert.ToBase64String(hash)}";
    }
    private static bool Verify(string password, string stored)
    {
        try
        {
            var parts = stored.Split('$'); if (parts.Length != 3 || parts[0] != "PBKDF2") return false;
            byte[] salt = Convert.FromBase64String(parts[1]); byte[] expected = Convert.FromBase64String(parts[2]);
            byte[] actual = Rfc2898DeriveBytes.Pbkdf2(password, salt, 150000, HashAlgorithmName.SHA256, expected.Length);
            return CryptographicOperations.FixedTimeEquals(actual, expected);
        }
        catch { return false; }
    }
}
