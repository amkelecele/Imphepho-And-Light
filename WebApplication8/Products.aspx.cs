
using System;
using System.Collections.Generic;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;
using System.Linq;

namespace CandleHerbShop
{
    public partial class Products : System.Web.UI.Page
    {
        public class Product
        {
            public int ProductID { get; set; }
            public string ProductName { get; set; }
            public string Category { get; set; }
            public string Description { get; set; }
            public decimal Price { get; set; }
            public string ImageUrl { get; set; }
        }

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                LoadCategories();
                LoadProducts("", "All");
                UpdateBasketCount();
            }
        }

        private void LoadCategories()
        {
            DataTable categories = new DataTable();

            string connectionString =
                ConfigurationManager.ConnectionStrings[
                    "StoreConnection"].ConnectionString;

            string query = @"
        SELECT CategoryID, CategoryName
        FROM Categories
        ORDER BY CategoryName;";

            using (SqlConnection connection =
                new SqlConnection(connectionString))
            using (SqlCommand command =
                new SqlCommand(query, connection))
            using (SqlDataAdapter adapter =
                new SqlDataAdapter(command))
            {
                adapter.Fill(categories);
            }

            rptCategories.DataSource = categories;
            rptCategories.DataBind();
        }


        protected void AddToBasket_Click(object sender, EventArgs e)
        {
            System.Web.UI.WebControls.Button btn =
                (System.Web.UI.WebControls.Button)sender;

            int productID = Convert.ToInt32(
                btn.CommandArgument);

            Dictionary<int, int> basket =
                Session["Basket"] as Dictionary<int, int>;

            if (basket == null)
            {
                basket = new Dictionary<int, int>();
            }

            if (basket.ContainsKey(productID))
            {
                basket[productID]++;
            }
            else
            {
                basket.Add(productID, 1);
            }

            Session["Basket"] = basket;

            lblBasketCount.Text =
                basket.Values.Sum().ToString();

            Response.Redirect("Products.aspx");
        }
        private void UpdateBasketCount()
        {
            Dictionary<int, int> basket =
                Session["Basket"] as Dictionary<int, int>;

            int count = basket == null
                ? 0
                : basket.Values.Sum();

            lblBasketCount.Text = count.ToString();
        }
        private void LoadProducts(string search, string category)
        {
            List<Product> products = new List<Product>();

            string connectionString =
                ConfigurationManager.ConnectionStrings[
                    "StoreConnection"].ConnectionString;

            string query = @"
                SELECT
                    p.ProductID,
                    p.ProductName,
                    c.CategoryName,
                    p.Description,
                    p.Price,
                    p.ImageUrl
                FROM Products p
                INNER JOIN Categories c
                    ON p.CategoryID = c.CategoryID
                WHERE p.IsActive = 1
                  AND (@Category = 'All'
                       OR c.CategoryName = @Category)
                  AND (
                       @Search = ''
                       OR p.ProductName LIKE @SearchPattern
                       OR p.Description LIKE @SearchPattern
                       OR c.CategoryName LIKE @SearchPattern
                  )
                ORDER BY p.ProductID;";

            using (SqlConnection connection =
                new SqlConnection(connectionString))
            using (SqlCommand command =
                new SqlCommand(query, connection))
            {
                command.Parameters.Add(
                    "@Category", SqlDbType.NVarChar, 100)
                    .Value = category;

                command.Parameters.Add(
                    "@Search", SqlDbType.NVarChar, 150)
                    .Value = search;

                command.Parameters.Add(
                    "@SearchPattern", SqlDbType.NVarChar, 302)
                    .Value = "%" + search + "%";

                connection.Open();

                using (SqlDataReader reader =
                    command.ExecuteReader())
                {
                    while (reader.Read())
                    {
                        Product product = new Product
                        {
                            ProductID = Convert.ToInt32(
                                reader["ProductID"]),

                            ProductName = reader["ProductName"]
                                .ToString(),

                            Category = reader["CategoryName"]
                                .ToString(),

                            Description = reader["Description"]
                                == DBNull.Value
                                ? ""
                                : reader["Description"].ToString(),

                            Price = Convert.ToDecimal(
                                reader["Price"]),

                            ImageUrl = reader["ImageUrl"]
                                == DBNull.Value
                                ? ""
                                : reader["ImageUrl"].ToString()
                        };

                        products.Add(product);
                    }
                }
            }

            rptProducts.DataSource = products;
            rptProducts.DataBind();

            lblProductCount.Text =
                products.Count + " products";

            pnlNoProducts.Visible =
                products.Count == 0;

            rptProducts.Visible =
                products.Count > 0;
        }

        protected void btnSearch_Click(object sender, EventArgs e)
        {
            LoadProducts(txtSearch.Text.Trim(), "All");
        }

        protected void Category_Click(object sender, EventArgs e)
        {
            System.Web.UI.WebControls.Button btn =
                (System.Web.UI.WebControls.Button)sender;

            string category = btn.CommandArgument;

            LoadProducts(txtSearch.Text.Trim(), category);
        }

        protected void ViewProduct_Click(object sender, EventArgs e)
        {
            System.Web.UI.WebControls.Button btn =
                (System.Web.UI.WebControls.Button)sender;

            string productID = btn.CommandArgument;

            Response.Write(
                "You selected product ID: " + productID);
        }

        protected void SqlDataSource1_Selecting(object sender, System.Web.UI.WebControls.SqlDataSourceSelectingEventArgs e)
        {

        }
    }
}
