
using System;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;
using System.Web.UI;

namespace WebApplication8
{
    public partial class AdminDashboard : Page
    {
        private string ConnectionString
        {
            get
            {
                return ConfigurationManager
                    .ConnectionStrings["StoreConnection"]
                    .ConnectionString;
            }
        }

        protected void Page_Load(object sender, EventArgs e)
        {
            if (Context.User == null ||
                !Context.User.Identity.IsAuthenticated)
            {
                Response.Redirect("~/Account/Login.aspx");
                return;
            }

            if (!Context.User.IsInRole("Admin"))
            {
                Response.StatusCode = 403;
                Response.End();
                return;
            }

            if (!IsPostBack)
            {
                LoadSummary();
                LoadRevenue();
                LoadOrderStatuses();
                LoadBestSellers();
                LoadLowStock();
                LoadRecentOrders();
            }
        }

        private void LoadSummary()
        {
            string query = @"
                SELECT
                    COUNT(*) AS TotalOrders,

                    ISNULL(SUM(
                        CASE
                            WHEN OrderStatus <> 'Cancelled'
                            THEN TotalAmount
                            ELSE 0
                        END
                    ), 0) AS TotalRevenue,

                    SUM(
                        CASE
                            WHEN OrderStatus = 'Pending'
                            THEN 1 ELSE 0
                        END
                    ) AS PendingOrders,

                    SUM(
                        CASE
                            WHEN OrderStatus = 'Completed'
                            THEN 1 ELSE 0
                        END
                    ) AS CompletedOrders

                FROM Orders;";

            using (SqlConnection connection =
                new SqlConnection(ConnectionString))
            using (SqlCommand command =
                new SqlCommand(query, connection))
            {
                connection.Open();

                using (SqlDataReader reader = command.ExecuteReader())
                {
                    if (reader.Read())
                    {
                        lblTotalOrders.Text =
                            Convert.ToInt32(reader["TotalOrders"]).ToString();

                        lblTotalRevenue.Text =
                            "R" + Convert.ToDecimal(
                                reader["TotalRevenue"]).ToString("N2");

                        lblPendingOrders.Text =
                            Convert.ToInt32(
                                reader["PendingOrders"]).ToString();

                        lblCompletedOrders.Text =
                            Convert.ToInt32(
                                reader["CompletedOrders"]).ToString();
                    }
                }
            }
        }

        private void LoadRevenue()
        {
            string query = @"
                SELECT
                    CAST(OrderDate AS DATE) AS RevenueDate,
                    SUM(TotalAmount) AS DailyRevenue
                FROM Orders
                WHERE OrderDate >= DATEADD(DAY, -29, CAST(GETDATE() AS DATE))
                  AND OrderDate < DATEADD(DAY, 1, CAST(GETDATE() AS DATE))
                  AND OrderStatus <> 'Cancelled'
                GROUP BY CAST(OrderDate AS DATE)
                ORDER BY RevenueDate;";

            DataTable revenue = new DataTable();

            using (SqlConnection connection =
                new SqlConnection(ConnectionString))
            using (SqlDataAdapter adapter =
                new SqlDataAdapter(query, connection))
            {
                adapter.Fill(revenue);
            }

            decimal maximumRevenue = 0;

            foreach (DataRow row in revenue.Rows)
            {
                decimal amount = Convert.ToDecimal(row["DailyRevenue"]);

                if (amount > maximumRevenue)
                    maximumRevenue = amount;
            }

            revenue.Columns.Add("DisplayDate", typeof(string));
            revenue.Columns.Add("DisplayRevenue", typeof(string));
            revenue.Columns.Add("BarWidth", typeof(int));

            foreach (DataRow row in revenue.Rows)
            {
                decimal amount = Convert.ToDecimal(row["DailyRevenue"]);

                row["DisplayDate"] =
                    Convert.ToDateTime(row["RevenueDate"])
                    .ToString("dd MMM");

                row["DisplayRevenue"] = "R" + amount.ToString("N2");

                int width = maximumRevenue > 0
                    ? (int)Math.Round((amount / maximumRevenue) * 100)
                    : 0;

                row["BarWidth"] = width;
            }

            rptRevenue.DataSource = revenue;
            rptRevenue.DataBind();

            lblNoRevenue.Visible = revenue.Rows.Count == 0;
        }

        private void LoadOrderStatuses()
        {
            string query = @"
                SELECT
                    OrderStatus,
                    COUNT(*) AS OrderCount
                FROM Orders
                GROUP BY OrderStatus
                ORDER BY OrderCount DESC;";

            DataTable statuses = new DataTable();

            using (SqlConnection connection =
                new SqlConnection(ConnectionString))
            using (SqlDataAdapter adapter =
                new SqlDataAdapter(query, connection))
            {
                adapter.Fill(statuses);
            }

            int maximumCount = 0;

            foreach (DataRow row in statuses.Rows)
            {
                int count = Convert.ToInt32(row["OrderCount"]);

                if (count > maximumCount)
                    maximumCount = count;
            }

            statuses.Columns.Add("BarWidth", typeof(int));

            foreach (DataRow row in statuses.Rows)
            {
                int count = Convert.ToInt32(row["OrderCount"]);

                int width = maximumCount > 0
                    ? (int)Math.Round(
                        ((double)count / maximumCount) * 100)
                    : 0;

                row["BarWidth"] = width;
            }

            rptStatuses.DataSource = statuses;
            rptStatuses.DataBind();
        }

        private void LoadBestSellers()
        {
            string query = @"
                SELECT TOP 5
                    p.ProductName,
                    SUM(oi.Quantity) AS UnitsSold
                FROM OrderItems oi
                INNER JOIN Orders o
                    ON oi.OrderID = o.OrderID
                INNER JOIN Products p
                    ON oi.ProductID = p.ProductID
                WHERE o.OrderStatus <> 'Cancelled'
                GROUP BY p.ProductID, p.ProductName
                ORDER BY UnitsSold DESC;";

            LoadGrid(gvBestSellers, query);
        }

        private void LoadLowStock()
        {
            string query = @"
                SELECT
                    ProductName,
                    StockQuantity
                FROM Products
                WHERE IsActive = 1
                  AND StockQuantity <= 5
                ORDER BY StockQuantity ASC, ProductName;";

            LoadGrid(gvLowStock, query);
        }

        private void LoadRecentOrders()
        {
            string query = @"
                SELECT TOP 5
                    OrderID,
                    CustomerName,
                    OrderDate,
                    OrderStatus,
                    TotalAmount
                FROM Orders
                ORDER BY OrderDate DESC, OrderID DESC;";

            LoadGrid(gvRecentOrders, query);
        }

        private void LoadGrid(
            System.Web.UI.WebControls.GridView grid,
            string query)
        {
            DataTable data = new DataTable();

            using (SqlConnection connection =
                new SqlConnection(ConnectionString))
            using (SqlDataAdapter adapter =
                new SqlDataAdapter(query, connection))
            {
                adapter.Fill(data);
            }

            grid.DataSource = data;
            grid.DataBind();
        }
    }
}
