
using Microsoft.AspNet.Identity;
using Microsoft.AspNet.Identity.Owin;
using System;
using System.Collections.Generic;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;
using System.Web;
using System.Web.UI;
using WebApplication8.Models;

namespace WebApplication8
{
    public partial class Checkout : Page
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

        private class OrderItemData
        {
            public int ProductID { get; set; }
            public int Quantity { get; set; }
            public decimal Price { get; set; }
        }

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                pnlDeliveryAddress.Visible =
                    rblFulfillment.SelectedValue == "Delivery";

                if (Context.User != null &&
                    Context.User.Identity.IsAuthenticated)
                {
                    LoadCustomerProfile();
                }
            }
        }
        private void LoadCustomerProfile()
        {
            string userID = Context.User.Identity.GetUserId();

            // Load email and phone from ASP.NET Identity.
            var manager = Context.GetOwinContext()
                .GetUserManager<ApplicationUserManager>();

            var user = manager.FindById(userID);

            if (user != null)
            {
                txtEmail.Text = user.Email ?? "";
                txtPhone.Text = user.PhoneNumber ?? "";
            }

            // Load personal and delivery details.
            string query = @"
        SELECT FullName, DeliveryAddress, City, PostalCode
        FROM CustomerProfiles
        WHERE UserID = @UserID;";

            using (SqlConnection connection =
                new SqlConnection(ConnectionString))
            using (SqlCommand command =
                new SqlCommand(query, connection))
            {
                command.Parameters.Add("@UserID",
                    SqlDbType.NVarChar, 128).Value = userID;

                connection.Open();

                using (SqlDataReader reader = command.ExecuteReader())
                {
                    if (reader.Read())
                    {
                        txtCustomerName.Text =
                            Convert.ToString(reader["FullName"]);

                        txtAddress.Text =
                            Convert.ToString(reader["DeliveryAddress"]);

                        txtCity.Text =
                            Convert.ToString(reader["City"]);

                        txtPostalCode.Text =
                            Convert.ToString(reader["PostalCode"]);
                    }
                }
            }
        }
        protected void rblFulfillment_SelectedIndexChanged(
    object sender, EventArgs e)
        {
            pnlDeliveryAddress.Visible =
                rblFulfillment.SelectedValue == "Delivery";
        }
        protected void btnPlaceOrder_Click(object sender, EventArgs e)
        {
            lblMessage.Text = "";


            string name = txtCustomerName.Text.Trim();
            string email = txtEmail.Text.Trim();
            string phone = txtPhone.Text.Trim();

            string fulfillmentMethod = rblFulfillment.SelectedValue;
            string userID = Context.User.Identity.IsAuthenticated
    ? Context.User.Identity.GetUserId()
    : null;

            string address = txtAddress.Text.Trim();
            string city = txtCity.Text.Trim();
            string postalCode = txtPostalCode.Text.Trim();

            // Validate the selected fulfillment method.
            if (fulfillmentMethod != "Delivery"
                && fulfillmentMethod != "Collection")
            {
                lblMessage.Text =
                    "Please select delivery or collection.";
                return;
            }

            // Validate customer contact details.
            if (name == "" || email == "" || phone == "")
            {
                lblMessage.Text =
                    "Please complete your name, email and phone number.";
                return;
            }

            // Delivery requires an address.
            // Collection does not.
            if (fulfillmentMethod == "Delivery")
            {
                if (address == "" || city == "" || postalCode == "")
                {
                    lblMessage.Text =
                        "Please complete your delivery address.";
                    return;
                }
            }
            else
            {
                // These database columns currently do not allow NULL.
                // Store empty strings for collection orders.
                address = "";
                city = "";
                postalCode = "";
            }


            // Check that all customer details were supplied.
            // Required for both delivery and collection
            if (name == "" || email == "" || phone == "")
            {
                lblMessage.Text =
                    "Please complete your name, email and phone number.";
                return;
            }

            // Required only for delivery
            if (fulfillmentMethod == "Delivery")
            {
                if (address == "" || city == "" || postalCode == "")
                {
                    lblMessage.Text =
                        "Please complete all delivery details.";
                    return;
                }
            }
            else if (fulfillmentMethod == "Collection")
            {
                address = "";
                city = "";
                postalCode = "";
            }

            Dictionary<int, int> basket =
                Session["Basket"] as Dictionary<int, int>;

            if (basket == null || basket.Count == 0)
            {
                lblMessage.Text = "Your basket is empty.";
                return;
            }

            List<OrderItemData> orderItems =
                new List<OrderItemData>();

            decimal total = 0;

            using (SqlConnection connection =
                new SqlConnection(ConnectionString))
            {
                connection.Open();

                using (SqlTransaction transaction =
                    connection.BeginTransaction())
                {
                    try
                    {
                        // Validate products and stock.
                        foreach (KeyValuePair<int, int> item in basket)
                        {
                            string query = @"
                                SELECT Price, StockQuantity
                                FROM Products WITH (UPDLOCK, HOLDLOCK)
                                WHERE ProductID = @ProductID
                                  AND IsActive = 1;";

                            using (SqlCommand command =
                                new SqlCommand(query, connection, transaction))
                            {
                                command.Parameters.AddWithValue(
                                    "@ProductID", item.Key);

                                using (SqlDataReader reader =
                                    command.ExecuteReader())
                                {
                                    if (!reader.Read())
                                    {
                                        transaction.Rollback();

                                        lblMessage.Text =
                                            "One of the products is no longer available.";

                                        return;
                                    }

                                    decimal price =
                                        Convert.ToDecimal(reader["Price"]);

                                    int stock =
                                        Convert.ToInt32(
                                            reader["StockQuantity"]);

                                    if (item.Value < 1 || item.Value > stock)
                                    {
                                        transaction.Rollback();

                                        lblMessage.Text =
                                            "A product does not have enough stock.";

                                        return;
                                    }

                                    OrderItemData orderItem =
                                        new OrderItemData
                                        {
                                            ProductID = item.Key,
                                            Quantity = item.Value,
                                            Price = price
                                        };

                                    orderItems.Add(orderItem);

                                    total += price * item.Value;
                                }
                            }
                        }

                        // Save the main order.
                        string orderQuery = @"
                            
INSERT INTO Orders
(
    UserID,
    FulfillmentMethod,
    CustomerName,
    Email,
    Phone,
    DeliveryAddress,
    City,
    PostalCode,
    TotalAmount
)
OUTPUT INSERTED.OrderID
VALUES
(
    @UserID,
    @FulfillmentMethod,
    @CustomerName,
    @Email,
    @Phone,
    @DeliveryAddress,
    @City,
    @PostalCode,
    @TotalAmount
);";

                        int orderID;

                        using (SqlCommand command =
                            new SqlCommand(
                                orderQuery, connection, transaction))
                        {
                            command.Parameters.Add("@UserID", SqlDbType.NVarChar, 128).Value =
                                (object)userID ?? DBNull.Value;
                            command.Parameters.AddWithValue(
                                "@FulfillmentMethod", fulfillmentMethod);
                            command.Parameters.AddWithValue(
                                "@CustomerName", name);

                            command.Parameters.AddWithValue(
                                "@Email", email);

                            command.Parameters.AddWithValue(
                                "@Phone", phone);

                            command.Parameters.AddWithValue(
                                "@DeliveryAddress", address);

                            command.Parameters.AddWithValue(
                                "@City", city);

                            command.Parameters.AddWithValue(
                                "@PostalCode", postalCode);

                            command.Parameters.AddWithValue(
                                "@TotalAmount", total);

                            orderID = Convert.ToInt32(
                                command.ExecuteScalar());
                        }

                        // Save each product belonging to the order.
                        foreach (OrderItemData item in orderItems)
                        {
                            string itemQuery = @"
                                INSERT INTO OrderItems
                                (
                                    OrderID,
                                    ProductID,
                                    Quantity,
                                    UnitPrice
                                )
                                VALUES
                                (
                                    @OrderID,
                                    @ProductID,
                                    @Quantity,
                                    @UnitPrice
                                );";

                            using (SqlCommand command =
                                new SqlCommand(
                                    itemQuery, connection, transaction))
                            {
                                command.Parameters.AddWithValue(
                                    "@OrderID", orderID);

                                command.Parameters.AddWithValue(
                                    "@ProductID", item.ProductID);

                                command.Parameters.AddWithValue(
                                    "@Quantity", item.Quantity);

                                command.Parameters.AddWithValue(
                                    "@UnitPrice", item.Price);

                                command.ExecuteNonQuery();
                            }

                            // Reserve the ordered stock.
                            string stockQuery = @"
                                UPDATE Products
                                SET StockQuantity = StockQuantity - @Quantity
                                WHERE ProductID = @ProductID
                                  AND StockQuantity >= @Quantity;";

                            using (SqlCommand command =
                                new SqlCommand(
                                    stockQuery, connection, transaction))
                            {
                                command.Parameters.AddWithValue(
                                    "@Quantity", item.Quantity);

                                command.Parameters.AddWithValue(
                                    "@ProductID", item.ProductID);

                                int rows = command.ExecuteNonQuery();

                                if (rows != 1)
                                {
                                    throw new Exception(
                                        "Stock changed while placing your order.");
                                }
                            }
                        }

                        transaction.Commit();

                        // Clear the basket only after successful saving.
                        Session["Basket"] =
                            new Dictionary<int, int>();

                        // Send the customer to their order confirmation.
                        Response.Redirect(
                            "OrderConfirmation.aspx?orderID=" + orderID,
                            false);

                        Context.ApplicationInstance.CompleteRequest();
                        return;
                    }
                    catch (Exception)
                    {
                        transaction.Rollback();

                        lblMessage.Text =
                            "We could not place your order. Please try again.";
                    }
                }
            }
        }
    }
}
