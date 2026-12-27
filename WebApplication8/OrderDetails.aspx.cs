
using System;
using System.Collections.Generic;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;
using System.Web.UI;
using Microsoft.AspNet.Identity;

namespace WebApplication8
{
    public partial class OrderDetails : Page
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
            // Only authenticated customers may view order details.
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
                LoadOrderDetails();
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

        private void LoadOrderDetails()
        {
            // Validate the order number supplied in the URL.
            int orderID;

            if (!int.TryParse(
                Request.QueryString["orderID"], out orderID) ||
                orderID <= 0)
            {
                ShowOrderError();
                return;
            }

            // Retrieve the currently logged-in customer's ID.
            string userID = Context.User.Identity.GetUserId();

            using (SqlConnection connection =
                new SqlConnection(ConnectionString))
            {
                connection.Open();

                // Retrieve the order only if it belongs to this customer.
                string orderQuery = @"
                    SELECT
                        OrderID,
                        OrderDate,
                        OrderStatus,
                        FulfillmentMethod,
                        CustomerName,
                        Email,
                        Phone,
                        DeliveryAddress,
                        City,
                        PostalCode,
                        TotalAmount
                    FROM Orders
                    WHERE OrderID = @OrderID
                      AND UserID = @UserID;";

                DataTable order = new DataTable();

                using (SqlCommand command =
                    new SqlCommand(orderQuery, connection))
                {
                    command.Parameters.Add(
                        "@OrderID", SqlDbType.Int).Value = orderID;

                    command.Parameters.Add(
                        "@UserID", SqlDbType.NVarChar, 128).Value =
                        userID;

                    using (SqlDataAdapter adapter =
                        new SqlDataAdapter(command))
                    {
                        adapter.Fill(order);
                    }
                }

                // If no matching order exists, deny access.
                if (order.Rows.Count == 0)
                {
                    ShowOrderError();
                    return;
                }

                DataRow orderData = order.Rows[0];

                // Populate the order summary.
                lblOrderID.Text =
                    Convert.ToString(orderData["OrderID"]);

                lblOrderDate.Text =
                    Convert.ToDateTime(orderData["OrderDate"])
                    .ToString("dd MMM yyyy HH:mm");

                lblOrderStatus.Text =
                    Convert.ToString(orderData["OrderStatus"]);

                lblFulfillment.Text =
                    Convert.ToString(orderData["FulfillmentMethod"]);

                lblCustomerName.Text =
                    Convert.ToString(orderData["CustomerName"]);

                lblEmail.Text =
                    Convert.ToString(orderData["Email"]);

                lblPhone.Text =
                    Convert.ToString(orderData["Phone"]);

                lblTotalAmount.Text =
                    Convert.ToDecimal(orderData["TotalAmount"])
                    .ToString("N2");

                // Show delivery address only for delivery orders.
                bool isDelivery =
                    Convert.ToString(orderData["FulfillmentMethod"])
                    == "Delivery";

                pnlDelivery.Visible = isDelivery;

                if (isDelivery)
                {
                    lblAddress.Text =
                        Convert.ToString(orderData["DeliveryAddress"]);

                    lblCity.Text =
                        Convert.ToString(orderData["City"]);

                    lblPostalCode.Text =
                        Convert.ToString(orderData["PostalCode"]);
                }

                // Retrieve the products belonging to this order.
                string itemsQuery = @"
                    SELECT
                        p.ProductName,
                        p.ImageUrl,
                        oi.Quantity,
                        oi.UnitPrice,
                        (oi.Quantity * oi.UnitPrice) AS Subtotal
                    FROM OrderItems oi
                    INNER JOIN Products p
                        ON oi.ProductID = p.ProductID
                    WHERE oi.OrderID = @OrderID;";

                DataTable items = new DataTable();

                using (SqlCommand command =
                    new SqlCommand(itemsQuery, connection))
                {
                    command.Parameters.Add(
                        "@OrderID", SqlDbType.Int).Value = orderID;

                    using (SqlDataAdapter adapter =
                        new SqlDataAdapter(command))
                    {
                        adapter.Fill(items);
                    }
                }

                rptOrderItems.DataSource = items;
                rptOrderItems.DataBind();

                pnlOrderDetails.Visible = true;
                pnlError.Visible = false;
            }
        }

        private void ShowOrderError()
        {
            pnlOrderDetails.Visible = false;
            pnlError.Visible = true;
        }
    }
}
