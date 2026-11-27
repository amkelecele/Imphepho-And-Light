
using System;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;
using System.Web.UI;
using System.Web.UI.WebControls;

namespace WebApplication8
{
    public partial class AdminOrders : Page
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
            if (!Context.User.Identity.IsAuthenticated)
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
                LoadOrders();
            }
        }

        private void LoadOrders()
        {
            string query = @"
                SELECT OrderID,
                       CustomerName,
                       OrderDate,
                       FulfillmentMethod,
                       TotalAmount,
                       OrderStatus
                FROM Orders
                ORDER BY OrderDate DESC;";

            using (SqlConnection connection =
                new SqlConnection(ConnectionString))
            using (SqlDataAdapter adapter =
                new SqlDataAdapter(query, connection))
            {
                DataTable orders = new DataTable();
                adapter.Fill(orders);

                gvOrders.DataSource = orders;
                gvOrders.DataBind();
            }
        }

        protected void gvOrders_RowDataBound(
            object sender, GridViewRowEventArgs e)
        {
            if (e.Row.RowType == DataControlRowType.DataRow)
            {
                string status =
                    DataBinder.Eval(e.Row.DataItem, "OrderStatus")
                    .ToString();

                DropDownList ddlStatus =
                    (DropDownList)e.Row.FindControl("ddlStatus");

                if (ddlStatus != null &&
                    ddlStatus.Items.FindByValue(status) != null)
                {
                    ddlStatus.SelectedValue = status;
                }
            }
        }

        protected void gvOrders_RowCommand(
            object sender, GridViewCommandEventArgs e)
        {
            if (e.CommandName != "UpdateStatus")
                return;

            int orderID;

            if (!int.TryParse(e.CommandArgument.ToString(), out orderID))
            {
                lblMessage.Text = "Invalid order number.";
                return;
            }

            // Find the row containing the clicked button.
            Button button = (Button)e.CommandSource;
            GridViewRow row = (GridViewRow)button.NamingContainer;

            DropDownList ddlStatus =
                (DropDownList)row.FindControl("ddlStatus");

            string newStatus = ddlStatus.SelectedValue;

            string[] allowedStatuses =
            {
                "Pending",
                "Processing",
                "Ready for Collection",
                "Completed",
                "Cancelled"
            };

            if (Array.IndexOf(allowedStatuses, newStatus) < 0)
            {
                lblMessage.Text = "Invalid order status.";
                return;
            }

            string query = @"
                UPDATE Orders
                SET OrderStatus = @OrderStatus
                WHERE OrderID = @OrderID;";

            using (SqlConnection connection =
                new SqlConnection(ConnectionString))
            using (SqlCommand command =
                new SqlCommand(query, connection))
            {
                command.Parameters.AddWithValue(
                    "@OrderStatus", newStatus);

                command.Parameters.AddWithValue(
                    "@OrderID", orderID);

                connection.Open();

                int rowsAffected = command.ExecuteNonQuery();

                if (rowsAffected > 0)
                {
                    lblMessage.Text =
                        "Order #" + orderID +
                        " status updated successfully.";
                }
                else
                {
                    lblMessage.Text = "Order could not be found.";
                }
            }

            LoadOrders();
        }
    }
}
