package com.qlttc.quanlydaotaotinchi;

import com.qlttc.quanlydaotaotinchi.util.DBConnection;
import java.sql.SQLException;

public class TestConnection {
    public static void main(String[] args) {
        String sql = """
                SELECT DB_NAME(), SERVERPROPERTY('ProductVersion'),
                       SERVERPROPERTY('IsIntegratedSecurityOnly'),
                       IS_SRVROLEMEMBER('sysadmin'), IS_MEMBER('db_owner'),
                       CASE WHEN HAS_PERMS_BY_NAME(DB_NAME(), 'DATABASE', 'VIEW DEFINITION') = 1
                            AND DATABASE_PRINCIPAL_ID('role_ung_dung') IS NOT NULL
                       THEN (SELECT COUNT(*) FROM sys.database_role_members
                             WHERE role_principal_id = DATABASE_PRINCIPAL_ID('role_ung_dung'))
                       END
                """;
        try (var connection = DBConnection.getConnection();
             var statement = connection.createStatement();
             var result = statement.executeQuery(sql)) {
            if (!result.next() || !DBConnection.BENCHMARK.equals(result.getString(1))) {
                throw new SQLException("Expected Benchmark");
            }
            System.out.printf("DB=%s version=%s WindowsOnly=%s sysadmin=%s db_owner=%s appMembers=%s%n",
                    result.getString(1), result.getString(2), result.getString(3),
                    result.getString(4), result.getString(5), result.getString(6));
        } catch (SQLException | RuntimeException ex) {
            System.err.println("Benchmark check failed. Check configuration, TLS and authentication.");
            System.exit(1);
        }
    }
}
