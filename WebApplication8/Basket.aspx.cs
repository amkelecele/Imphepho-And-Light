
using System;
using System.Collections.Generic;
using System.Configuration;
using System.Data.SqlClient;
using System.Linq;
using System.Web.UI;
using System.Web.UI.WebControls;

namespace CandleHerbShop
{
    public partial class Basket : Page
    {
        public class BasketLine
        {
            public int ProductID { get; set; }
            public string ProductName { get; set; }
            public string ImageUrl { get; set; }
            public decimal Price { get; set; }
            public int StockQuantity { get; set; }
            public int Quantity { get; set; }

            public decimal LineTotal
            {
                get { return Price * Quantity; }
            }
        }

        private string ConnectionString
        {
            get
            {
                return ConfigurationManager
                    .ConnectionStrings["StoreConnection"]
                    .ConnectionString;
            }
        }

        protected void Page_Init(object sender, EventArgs e)
        {
            BindBasket();
        }

        private void BindBasket()
        {
            Dictionary<int, int> basket =
                Session["Basket"] as Dictionary<int, int>;

            List<BasketLine> lines = new List<BasketLine>();

            decimal total = 0;

            if (basket != null && basket.Count > 0)
            {
                using (SqlConnection connection =
                    new SqlConnection(ConnectionString))
                {
                    connection.Open();

                    foreach (KeyValuePair<int, int> item in basket)
                    {
                        string query = @"
                            SELECT ProductID,
                                   ProductName,
                                   ImageUrl,
                                   Price,
                                   StockQuantity
                            FROM Products
                            WHERE ProductID = @ProductID
                              AND IsActive = 1;";

                        using (SqlCommand command =
                            new SqlCommand(query, connection))
                        {
                            command.Parameters.AddWithValue(
                                "@ProductID", item.Key);

                            using (SqlDataReader reader =
                                command.ExecuteReader())
                            {
                                if (reader.Read())
                                {
                                    BasketLine line = new BasketLine
                                    {
                                        ProductID =
                                            Convert.ToInt32(
                                                reader["ProductID"]),

                                        ProductName =
                                            reader["ProductName"]
                                                .ToString(),

                                        ImageUrl =
                                            reader["ImageUrl"]
                                                == DBNull.Value
                                            ? ""
                                            : reader["ImageUrl"]
                                                .ToString(),

                                        Price =
                                            Convert.ToDecimal(
                                                reader["Price"]),

                                        StockQuantity =
                                            Convert.ToInt32(
                                                reader["StockQuantity"]),

                                        Quantity = item.Value
                                    };

                                    lines.Add(line);
                                    total += line.LineTotal;
                                }
                            }
                        }
                    }
                }
            }

            rptBasket.DataSource = lines;
            rptBasket.DataBind();

            lblTotal.Text = total.ToString("N2");

            int itemCount = basket == null
                ? 0
                : basket.Values.Sum();

            lblBasketCount.Text = itemCount.ToString();

            pnlEmpty.Visible = lines.Count == 0;
            pnlBasket.Visible = lines.Count > 0;
        }

        protected void rptBasket_ItemCommand(
            object source,
            RepeaterCommandEventArgs e)
        {
            Dictionary<int, int> basket =
                Session["Basket"] as Dictionary<int, int>;

            if (basket == null)
                return;

            int productID =
                Convert.ToInt32(e.CommandArgument);

            if (e.CommandName == "Remove")
            {
                basket.Remove(productID);

                Session["Basket"] = basket;

                lblMessage.Text = "Product removed from basket.";

                BindBasket();
                return;
            }

            if (e.CommandName == "Update")
            {
                TextBox txtQuantity =
                    (TextBox)e.Item.FindControl("txtQuantity");

                int quantity;

                if (!int.TryParse(
                    txtQuantity.Text, out quantity)
                    || quantity < 1)
                {
                    lblMessage.Text =
                        "Please enter a quantity of at least 1.";

                    return;
                }

                int stock = GetStockQuantity(productID);

                if (stock < 0)
                {
                    basket.Remove(productID);
                    Session["Basket"] = basket;

                    lblMessage.Text =
                        "This product is no longer available.";

                    BindBasket();
                    return;
                }

                if (quantity > stock)
                {
                    lblMessage.Text =
                        "Only " + stock +
                        " item(s) are currently available.";

                    return;
                }

                basket[productID] = quantity;

                Session["Basket"] = basket;

                lblMessage.Text = "Basket updated.";

                BindBasket();
            }
        }

        private int GetStockQuantity(int productID)
        {
            string query = @"
                SELECT StockQuantity
                FROM Products
                WHERE ProductID = @ProductID
                  AND IsActive = 1;";

            using (SqlConnection connection =
                new SqlConnection(ConnectionString))
            using (SqlCommand command =
                new SqlCommand(query, connection))
            {
                command.Parameters.AddWithValue(
                    "@ProductID", productID);

                connection.Open();

                object result = command.ExecuteScalar();

                if (result == null || result == DBNull.Value)
                    return -1;

                return Convert.ToInt32(result);
            }
        }

        protected void btnCheckout_Click(object sender, EventArgs e)
        {
            Response.Redirect("Checkout.aspx");
        }
    }
}
