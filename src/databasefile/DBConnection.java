package databasefile;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.SQLException;
import java.util.ResourceBundle;

/**
 * Database Connection class for Online Admission System
 * Provides connections to both onlineadm and admin databases
 */
public class DBConnection {

    // Database connection parameters
    private static String jdbcDriver;
    private static String onlineAdmDbUrl;
    private static String onlineAdmDbUser;
    private static String onlineAdmDbPassword;
    private static String adminDbUrl;
    private static String adminDbUser;
    private static String adminDbPassword;

    // Static block to load properties
    static {
        try {
            ResourceBundle bundle = ResourceBundle.getBundle("global");
            jdbcDriver = bundle.getString("jdbc_driver");
            onlineAdmDbUrl = bundle.getString("onlineadm_db_url");
            onlineAdmDbUser = bundle.getString("onlineadm_db_user");
            onlineAdmDbPassword = bundle.getString("onlineadm_db_password");
            adminDbUrl = bundle.getString("admin_db_url");
            adminDbUser = bundle.getString("admin_db_user");
            adminDbPassword = bundle.getString("admin_db_password");
        } catch (Exception e) {
            System.err.println("Error loading database properties: " + e.getMessage());
        }
    }

    /**
     * Get connection to the Online Admission database (onlineadm)
     * Used for student registration, general info, educational details
     * @return Connection object to onlineadm database
     */
    public static Connection getOnlineAdmConnection() {
        Connection con = null;
        try {
            ResourceBundle bundle = ResourceBundle.getBundle("global");
            String driver = bundle.getString("jdbc_driver");
            String url = bundle.getString("onlineadm_db_url");
            String username = bundle.getString("onlineadm_db_user");
            String password = bundle.getString("onlineadm_db_password");

            // Register the JDBC driver
            Class.forName(driver);

            // Get the connection
            con = DriverManager.getConnection(url, username, password);

        } catch (ClassNotFoundException e) {
            System.err.println("JDBC Driver not found: " + e.getMessage());
            e.printStackTrace();
        } catch (SQLException e) {
            System.err.println("Database connection error: " + e.getMessage());
            e.printStackTrace();
        } catch (Exception e) {
            System.err.println("Error connecting to database: " + e.getMessage());
            e.printStackTrace();
        }
        return con;
    }

    /**
     * Get connection to the Admin database
     * Used for institute types, institute master, streams, URLs
     * @return Connection object to admin database
     */
    public static Connection getAdminConnection() {
        Connection con = null;
        try {
            ResourceBundle bundle = ResourceBundle.getBundle("global");
            String driver = bundle.getString("jdbc_driver");
            String url = bundle.getString("admin_db_url");
            String username = bundle.getString("admin_db_user");
            String password = bundle.getString("admin_db_password");

            // Register the JDBC driver
            Class.forName(driver);

            // Get the connection
            con = DriverManager.getConnection(url, username, password);

        } catch (ClassNotFoundException e) {
            System.err.println("JDBC Driver not found: " + e.getMessage());
            e.printStackTrace();
        } catch (SQLException e) {
            System.err.println("Database connection error: " + e.getMessage());
            e.printStackTrace();
        } catch (Exception e) {
            System.err.println("Error connecting to admin database: " + e.getMessage());
            e.printStackTrace();
        }
        return con;
    }

    /**
     * Close database connection safely
     * @param con Connection to close
     */
    public static void closeConnection(Connection con) {
        if (con != null) {
            try {
                con.close();
            } catch (SQLException e) {
                System.err.println("Error closing connection: " + e.getMessage());
            }
        }
    }
}
