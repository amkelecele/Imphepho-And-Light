
using System;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;
using System.Web.UI;

namespace WebApplication8
{
    public partial class OrderConfirmation : Page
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
            if (!IsPostBack)
            {
                LoadOrder();
            }
        }

        private void LoadOrder()
        {
            int orderID;

            if (!int.TryParse(
                Request.QueryString["orderID"], out orderID)
                || orderID < 1)
            {
                ShowError("Invalid order number.");
                return;
            }

            using (SqlConnection connection =
                new SqlConnection(ConnectionString))
            {
                connection.Open();

                // Retrieve the main order.
                string orderQuery = @"
                    SELECT OrderID,
       CustomerName,
       OrderDate,
       OrderStatus,
       FulfillmentMethod,
       DeliveryAddress,
       City,
       PostalCode,
       TotalAmount
FROM Orders
WHERE OrderID = @OrderID;";

                using (SqlCommand command =
                    new SqlCommand(orderQuery, connection))
                {
                    command.Parameters.AddWithValue(
                        "@OrderID", orderID);

                    using (SqlDataReader reader =
                        command.ExecuteReader())
                    {
                        if (!reader.Read())
                        {
                            ShowError("Order could not be found.");
                            return;
                        }

                        lblOrderID.Text =
                            reader["OrderID"].ToString();

                        lblCustomerName.Text =
                            Server.HtmlEncode(
                                reader["CustomerName"].ToString());

                        lblOrderDate.Text =
                            Convert.ToDateTime(
                                reader["OrderDate"])
                            .ToString("dd MMMM yyyy, HH:mm");

                        lblOrderStatus.Text =
                            Server.HtmlEncode(
                                reader["OrderStatus"].ToString());

                        string fulfillmentMethod =
    reader["FulfillmentMethod"].ToString();

                        lblFulfillmentMethod.Text =
                            fulfillmentMethod == "Collection"
                                ? "Collection / Pickup"
                                : "Delivery";

                        pnlDeliveryAddress.Visible =
                            fulfillmentMethod == "Delivery";

                        pnlCollection.Visible =
                            fulfillmentMethod == "Collection";
                        lblTotal.Text =
                            Convert.ToDecimal(reader["TotalAmount"])
                            .ToString("N2");

                        if (fulfillmentMethod == "Delivery")
                        {
                            string address =
                                reader["DeliveryAddress"].ToString()
                                + ", "
                                + reader["City"].ToString()
                                + ", "
                                + reader["PostalCode"].ToString();

                            lblDeliveryAddress.Text =
                                Server.HtmlEncode(address);
                        }
                    }
                }

                // Retrieve the products belonging to the order.
                string itemsQuery = @"
                    SELECT
                        P.ProductName,
                        OI.Quantity,
                        OI.UnitPrice,
                        OI.Quantity * OI.UnitPrice AS LineTotal
                    FROM OrderItems OI
                    INNER JOIN Products P
                        ON OI.ProductID = P.ProductID
                    WHERE OI.OrderID = @OrderID;";

                using (SqlCommand command =
                    new SqlCommand(itemsQuery, connection))
                {
                    command.Parameters.AddWithValue(
                        "@OrderID", orderID);

                    using (SqlDataAdapter adapter =
                        new SqlDataAdapter(command))
                    {
                        DataTable items = new DataTable();
                        adapter.Fill(items);

                        gvOrderItems.DataSource = items;
                        gvOrderItems.DataBind();
                    }
                }
            }

            pnlConfirmation.Visible = true;
        }

        private void ShowError(string message)
        {
            pnlConfirmation.Visible = false;
            lblMessage.Text = Server.HtmlEncode(message);
        }
    }
}
