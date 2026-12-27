
using System;
using System.Collections.Generic;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;
using System.Web.UI;
using Microsoft.AspNet.Identity;

namespace WebApplication8
{
    public partial class MyOrders : Page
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
            // Customers must be logged in to view their orders.
            if (Context.User == null ||
                !Context.User.Identity.IsAuthenticated)
            {
                Response.Redirect(
                    "~/Account/Login.aspx?ReturnUrl=~/MyOrders.aspx",
                    true);

                return;
            }

            UpdateBasketCount();

            if (!IsPostBack)
            {
                LoadOrders();
            }
        }

        private void UpdateBasketCount()
        {
            Dictionary<int, int> basket =
                Session["Basket"] as Dictionary<int, int>;

            int count = 0;

            if (basket != null)
            {
                foreach (int quantity in basket.Values)
                {
                    count += quantity;
                }
            }

            lblBasketCount.Text = count.ToString();
        }

        private void LoadOrders()
        {
            // Get the ID of the currently logged-in customer.
            string userID = Context.User.Identity.GetUserId();

            DataTable orders = new DataTable();

            string query = @"
                SELECT
                    OrderID,
                    OrderDate,
                    FulfillmentMethod,
                    OrderStatus,
                    TotalAmount
                FROM Orders
                WHERE UserID = @UserID
                ORDER BY OrderDate DESC, OrderID DESC;";

            using (SqlConnection connection =
                new SqlConnection(ConnectionString))
            {
                using (SqlCommand command =
                    new SqlCommand(query, connection))
                {
                    command.Parameters.Add(
                        "@UserID",
                        SqlDbType.NVarChar,
                        128).Value = userID;

                    using (SqlDataAdapter adapter =
                        new SqlDataAdapter(command))
                    {
                        adapter.Fill(orders);
                    }
                }
            }

            // Display the customer's orders.
            rptOrders.DataSource = orders;
            rptOrders.DataBind();

            // Show the appropriate panel.
            bool hasOrders = orders.Rows.Count > 0;

            pnlOrders.Visible = hasOrders;
            pnlEmpty.Visible = !hasOrders;
        }
    }
}
