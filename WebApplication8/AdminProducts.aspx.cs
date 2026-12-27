
using System;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;
using System.Web.UI;
using System.Web.UI.WebControls;
using System.IO;
using System.Drawing;
using System.Drawing.Imaging;

namespace WebApplication8
{
    public partial class AdminProducts : Page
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
                LoadCategories();
                LoadProducts();
            }
        }

        private void LoadCategories()
        {
            string query = @"
        SELECT CategoryID, CategoryName
        FROM Categories
        ORDER BY CategoryName;";

            using (SqlConnection connection =
                new SqlConnection(ConnectionString))
            using (SqlDataAdapter adapter =
                new SqlDataAdapter(query, connection))
            {
                DataTable categories = new DataTable();
                adapter.Fill(categories);

                ddlCategory.DataSource = categories;
                ddlCategory.DataTextField = "CategoryName";
                ddlCategory.DataValueField = "CategoryID";
                ddlCategory.DataBind();
            }
        }


        private void LoadProducts()
        {
            string query = @"
                SELECT
                    p.ProductID,
                    p.ProductName,
                    c.CategoryName,
                    p.Price,
                    p.StockQuantity,
                    p.ImageUrl,
                    p.IsActive
                FROM Products p
                INNER JOIN Categories c
                    ON p.CategoryID = c.CategoryID
                ORDER BY p.ProductName;";

            using (SqlConnection connection =
                new SqlConnection(ConnectionString))
            using (SqlDataAdapter adapter =
                new SqlDataAdapter(query, connection))
            {
                DataTable products = new DataTable();

                adapter.Fill(products);

                gvProducts.DataSource = products;
                gvProducts.DataBind();
            }
        }


        protected void btnAddProduct_Click(object sender, EventArgs e)
        {
            ClearForm();

            lblFormTitle.Text = "Add New Product";
            pnlProductForm.Visible = true;
        }


        private void ClearForm()
        {
            hfProductID.Value = "";

            txtProductName.Text = "";
            txtDescription.Text = "";
            txtPrice.Text = "";
            txtStockQuantity.Text = "";

            if (ddlCategory.Items.Count > 0)
                ddlCategory.SelectedIndex = 0;

            chkIsActive.Checked = true;
        }

        protected void btnSaveProduct_Click(object sender, EventArgs e)
        {
            // Read and validate the form values.
            string productName = txtProductName.Text.Trim();
            string description = txtDescription.Text.Trim();

            decimal price;
            int stockQuantity;
            int categoryID;

            if (string.IsNullOrWhiteSpace(productName))
            {
                lblMessage.Text = "Please enter a product name.";
                return;
            }

            if (!decimal.TryParse(
                txtPrice.Text,
                System.Globalization.NumberStyles.AllowDecimalPoint,
                System.Globalization.CultureInfo.InvariantCulture,
                out price) || price <= 0 || decimal.Round(price, 2) != price)
            {
                lblMessage.Text = "Please enter a valid price with up to two decimal places.";
                return;
            }

            if (!int.TryParse(txtStockQuantity.Text, out stockQuantity)
                || stockQuantity < 0)
            {
                lblMessage.Text = "Please enter a valid stock quantity.";
                return;
            }

            if (!int.TryParse(ddlCategory.SelectedValue, out categoryID))
            {
                lblMessage.Text = "Please select a valid category.";
                return;
            }

            bool isActive = chkIsActive.Checked;

            bool isEditing = !string.IsNullOrWhiteSpace(hfProductID.Value);

            int productID = 0;

            if (isEditing && !int.TryParse(hfProductID.Value, out productID))
            {
                lblMessage.Text = "Invalid product ID.";
                return;
            }

            string imageUrl = null;

            // Preserve the existing image when editing without uploading a replacement.
            if (isEditing)
            {
                string imageQuery = @"
        SELECT ImageUrl
        FROM Products
        WHERE ProductID = @ProductID;";

                using (SqlConnection connection = new SqlConnection(ConnectionString))
                using (SqlCommand command = new SqlCommand(imageQuery, connection))
                {
                    command.Parameters.Add("@ProductID", SqlDbType.Int).Value = productID;

                    connection.Open();

                    object result = command.ExecuteScalar();

                    if (result == null)
                    {
                        lblMessage.Text = "Product not found.";
                        return;
                    }

                    imageUrl = result == DBNull.Value ? null : result.ToString();
                }
            }
            try
            {
                string uploadedImageUrl = SaveProductImage();

                // Only replace the existing path when a new image was uploaded.
                if (!string.IsNullOrWhiteSpace(uploadedImageUrl))
                {
                    imageUrl = uploadedImageUrl;
                }
            }
            catch (Exception ex)
            {
                lblMessage.Text = ex.Message;
                return;
            }
            string query;

            if (isEditing)
            {
                query = @"
    UPDATE Products
    SET ProductName = @ProductName,
        CategoryID = @CategoryID,
        Description = @Description,
        Price = @Price,
        StockQuantity = @StockQuantity,
        ImageUrl = @ImageUrl,
        IsActive = @IsActive
    WHERE ProductID = @ProductID;";
            }
            else
            {
                query = @"
    INSERT INTO Products
        (ProductName, CategoryID, Description,
         Price, StockQuantity, ImageUrl, IsActive)
    VALUES
        (@ProductName, @CategoryID, @Description,
         @Price, @StockQuantity, @ImageUrl, @IsActive);";
            }

            using (SqlConnection connection =
                new SqlConnection(ConnectionString))
            using (SqlCommand command =
                new SqlCommand(query, connection))
            {

                command.Parameters.Add(
                    "@ProductName", SqlDbType.NVarChar, 150)
                    .Value = productName;

                command.Parameters.Add(
                    "@CategoryID", SqlDbType.Int)
                    .Value = categoryID;

                command.Parameters.Add(
                    "@Description", SqlDbType.NVarChar, 500)
                    .Value = string.IsNullOrWhiteSpace(description)
                        ? (object)DBNull.Value
                        : description;

                SqlParameter priceParameter =
                    command.Parameters.Add("@Price", SqlDbType.Decimal);

                priceParameter.Precision = 18;
                priceParameter.Scale = 2;
                priceParameter.Value = price;

                command.Parameters.Add(
                    "@StockQuantity", SqlDbType.Int)
                    .Value = stockQuantity;
                command.Parameters.Add(
    "@ImageUrl", SqlDbType.NVarChar, 255)
    .Value = string.IsNullOrWhiteSpace(imageUrl)
        ? (object)DBNull.Value
        : imageUrl;

                command.Parameters.Add(
                    "@IsActive", SqlDbType.Bit)
                    .Value = isActive;

                if (isEditing)
                {
                    command.Parameters.Add(
                        "@ProductID", SqlDbType.Int)
                        .Value = productID;
                }

                connection.Open();

                int rowsAffected = command.ExecuteNonQuery();

                if (rowsAffected > 0)
                {
                    lblMessage.Text = isEditing
                        ? "Product updated successfully!"
                        : "Product added successfully!";

                    pnlProductForm.Visible = false;
                    ClearForm();
                    LoadProducts();
                }
                else
                {
                    lblMessage.Text = "No product was saved. Please try again.";
                }
            }
        }

        protected void btnCancel_Click(object sender, EventArgs e)
        {
            pnlProductForm.Visible = false;
            ClearForm();
            lblMessage.Text = "";
        }


        protected void gvProducts_RowCommand(
            object sender, GridViewCommandEventArgs e)
        {
            // Handle product activation/deactivation.
            if (e.CommandName == "ToggleStatus")
            {
                int productID;

                if (!int.TryParse(e.CommandArgument.ToString(), out productID))
                {
                    lblMessage.Text = "Invalid product ID.";
                    return;
                }

                string toggleQuery = @"
            UPDATE Products
            SET IsActive = CASE
                WHEN IsActive = 1 THEN 0
                ELSE 1
            END
            WHERE ProductID = @ProductID;";

                using (SqlConnection connection =
                    new SqlConnection(ConnectionString))
                using (SqlCommand command =
                    new SqlCommand(toggleQuery, connection))
                {
                    command.Parameters.Add(
                        "@ProductID", SqlDbType.Int).Value = productID;

                    connection.Open();

                    int rowsAffected = command.ExecuteNonQuery();

                    if (rowsAffected > 0)
                    {
                        lblMessage.Text = "Product status updated successfully.";
                    }
                    else
                    {
                        lblMessage.Text = "Could not update product status.";
                    }
                }

                LoadProducts();
                return;
            }

            // Ignore commands other than EditProduct.
            if (e.CommandName != "EditProduct")
                return;

            // Existing product editing functionality.
            int editProductID;

            if (!int.TryParse(
                e.CommandArgument.ToString(), out editProductID))
            {
                lblMessage.Text = "Invalid product ID.";
                return;
            }

            string query = @"
        SELECT ProductID, ProductName, CategoryID,
               Description, Price, StockQuantity, IsActive
        FROM Products
        WHERE ProductID = @ProductID;";

            using (SqlConnection connection =
                new SqlConnection(ConnectionString))
            using (SqlCommand command =
                new SqlCommand(query, connection))
            {
                command.Parameters.Add(
                    "@ProductID", SqlDbType.Int).Value = editProductID;

                connection.Open();

                using (SqlDataReader reader = command.ExecuteReader())
                {
                    if (reader.Read())
                    {
                        hfProductID.Value =
                            reader["ProductID"].ToString();

                        txtProductName.Text =
                            reader["ProductName"].ToString();

                        ddlCategory.SelectedValue =
                            reader["CategoryID"].ToString();

                        txtDescription.Text =
                            reader["Description"] == DBNull.Value
                            ? ""
                            : reader["Description"].ToString();

                        txtPrice.Text =
                            Convert.ToDecimal(reader["Price"])
                            .ToString("0.00",
                                System.Globalization.CultureInfo.InvariantCulture);

                        txtStockQuantity.Text =
                            reader["StockQuantity"].ToString();

                        chkIsActive.Checked =
                            Convert.ToBoolean(reader["IsActive"]);

                        lblFormTitle.Text = "Edit Product";
                        pnlProductForm.Visible = true;
                    }
                    else
                    {
                        lblMessage.Text = "Product not found.";
                    }
                }
            }
        }
        private bool IsValidImage(Stream imageStream)
        {
            try
            {
                using (System.Drawing.Image image = System.Drawing.Image.FromStream(imageStream))
                {
                    return image.RawFormat.Equals(System.Drawing.Imaging.ImageFormat.Jpeg)
                        || image.RawFormat.Equals(System.Drawing.Imaging.ImageFormat.Png);
                }
            }
            catch
            {
                return false;
            }
        }
        private string SaveProductImage()
        {
            if (!fuProductImage.HasFile)
            {
                return null;
            }

            // Limit uploads to 5 MB.
            if (fuProductImage.PostedFile.ContentLength > 5 * 1024 * 1024)
            {
                throw new Exception("The image must not exceed 5 MB.");
            }

            string extension = Path.GetExtension(fuProductImage.FileName).ToLowerInvariant();

            if (extension != ".jpg" && extension != ".jpeg" && extension != ".png")
            {
                throw new Exception("Only JPG, JPEG and PNG images are allowed.");
            }

            // Validate the actual image contents.
            if (!IsValidImage(fuProductImage.PostedFile.InputStream))
            {
                throw new Exception("The uploaded file is not a valid JPG or PNG image.");
            }

            // Reset the stream position before saving.
            fuProductImage.PostedFile.InputStream.Position = 0;

            // Determine the destination folder from the selected category.
            string categoryName = ddlCategory.SelectedItem.Text.ToLowerInvariant();

            string folderName;

            if (categoryName.Contains("candle"))
            {
                folderName = "candles";
            }
            else if (categoryName.Contains("herb"))
            {
                folderName = "herbs";
            }
            else
            {
                throw new Exception("Image uploads are currently supported for Candles and Herbs only.");
            }

            string folderPath = Server.MapPath("~/Images/" + folderName + "/");

            if (!Directory.Exists(folderPath))
            {
                Directory.CreateDirectory(folderPath);
            }

            // Generate a unique filename.
            string fileName = Guid.NewGuid().ToString("N") + extension;

            string fullPath = Path.Combine(folderPath, fileName);

            using (FileStream fileStream = new FileStream(fullPath, FileMode.Create))
            {
                fuProductImage.PostedFile.InputStream.CopyTo(fileStream);
            }

            return "~/Images/" + folderName + "/" + fileName;
        }

    }
}
