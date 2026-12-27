
<%@ Page Language="C#" AutoEventWireup="true"
    CodeBehind="AdminProducts.aspx.cs"
    Inherits="WebApplication8.AdminProducts" %>
<!DOCTYPE html>
<html lang="en">

<head runat="server">
    <meta charset="utf-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1" />

    <title>Impepho & Light | Manage Products</title>

    <link href="Content.css" rel="stylesheet" />

    <style>
        .admin-products-page {
            max-width: 1200px;
            margin: 45px auto;
            padding: 20px;
            color: #263d31;
        }

        .admin-header {
            display: flex;
            justify-content: space-between;
            align-items: center;
            gap: 20px;
            margin-bottom: 30px;
        }

        .admin-button {
            padding: 10px 16px;
            border: none;
            border-radius: 6px;
            background: #31563d;
            color: white;
            cursor: pointer;
            text-decoration: none;
        }

        .product-table {
            width: 100%;
            border-collapse: collapse;
            background: white;
        }

        .product-table th,
        .product-table td {
            padding: 14px;
            border-bottom: 1px solid #e8e6df;
            text-align: left;
        }

        .product-table th {
            background: #f5f4ef;
        }

        .admin-product-image {
            width: 65px;
            height: 65px;
            object-fit: contain;
            background: #f5f4ef;
            border-radius: 6px;
        }

        .status-active {
            color: #31563d;
            font-weight: bold;
        }

        .status-inactive {
            color: #8b3d35;
            font-weight: bold;
        }

        .message {
            display: block;
            margin-bottom: 20px;
            color: #31563d;
        }
        .product-form {
    background: white;
    border: 1px solid #e8e6df;
    border-radius: 12px;
    padding: 25px;
    margin-bottom: 30px;
    max-width: 650px;
}

.form-group {
    margin-bottom: 18px;
}

.form-group label {
    display: block;
    font-weight: 600;
    margin-bottom: 7px;
}

.form-input {
    width: 100%;
    box-sizing: border-box;
    padding: 11px;
    border: 1px solid #ddd;
    border-radius: 6px;
}

.form-actions {
    display: flex;
    gap: 10px;
    margin-top: 20px;
}

.cancel-button {
    padding: 10px 16px;
    border: none;
    border-radius: 6px;
    background: #777;
    color: white;
    cursor: pointer;
}

        @media (max-width: 750px) {
            .admin-header {
                align-items: flex-start;
                flex-direction: column;
            }

            .table-container {
                overflow-x: auto;
            }

            .product-table {
                min-width: 750px;
            }
        }
    </style>
</head>

<body>

<form id="form1" runat="server" enctype="multipart/form-data">

    <nav class="navbar">
        <div class="brand">
            <span class="brand-icon">✦</span>
            Impepho & Light
        </div>

        <div class="nav-links">
            <a href="Products.aspx">View Store</a>
            <a href="AdminOrders.aspx">Admin Orders</a>
            <a href="Logout.aspx">Log out</a>
        </div>
    </nav>

    <main class="admin-products-page">

        <div class="admin-header">
            <div>
                <p class="section-label">STORE MANAGEMENT</p>
                <h1>Manage Products</h1>
                <p>Add, edit and manage your store's products.</p>
            </div>

            <asp:Button ID="btnAddProduct"
                runat="server"
                Text="+ Add New Product"
                CssClass="admin-button"
                OnClick="btnAddProduct_Click" />
        </div>

        <asp:Label ID="lblMessage"
            runat="server"
            CssClass="message" />
<asp:Panel ID="pnlProductForm"
    runat="server"
    Visible="false"
    CssClass="product-form">

    <h2>
        <asp:Label ID="lblFormTitle"
            runat="server"
            Text="Add Product" />
    </h2>

    <asp:HiddenField ID="hfProductID"
        runat="server" />

    <div class="form-group">
        <label>Product Name</label>
        <asp:TextBox ID="txtProductName"
            runat="server"
            CssClass="form-input"
            MaxLength="150" />
    </div>

    <div class="form-group">
        <label>Category</label>
        <asp:DropDownList ID="ddlCategory"
            runat="server"
            CssClass="form-input" />
    </div>

    <div class="form-group">
        <label>Description</label>
        <asp:TextBox ID="txtDescription"
            runat="server"
            CssClass="form-input"
            TextMode="MultiLine"
            Rows="4"
            MaxLength="500" />
    </div>

    <div class="form-group">
        <label>Price (R)</label>
        <asp:TextBox ID="txtPrice"
            runat="server"
            CssClass="form-input"
            TextMode="Number"
            step="0.01"
            min="0.01"
            placeholder="e.g. 49.99" />
    </div>

    <div class="form-group">
        <label>Stock Quantity</label>
        <asp:TextBox ID="txtStockQuantity"
            runat="server"
            CssClass="form-input"
            TextMode="Number"
            step="1"
            min="0"
            placeholder="e.g. 10" />
    </div>

    <div class="form-group">
        <label>Product Image</label>
        <div class="form-group">
    <label for="fuProductImage">Product Image</label>

    <asp:FileUpload ID="fuProductImage"
        runat="server"
        CssClass="form-input"
        accept=".jpg,.jpeg,.png,.webp" />

    <small>Accepted formats: JPG, JPEG, PNG and WebP. Maximum size: 5 MB.</small>
</div>
        <p>Leave empty when editing to keep the existing image.</p>
    </div>

    <asp:CheckBox ID="chkIsActive"
        runat="server"
        Text="Product is active" />

    <div class="form-actions">
        <asp:Button ID="btnSaveProduct"
            runat="server"
            Text="Save Product"
            CssClass="admin-button"
            OnClick="btnSaveProduct_Click" />

        <asp:Button ID="btnCancel"
            runat="server"
            Text="Cancel"
            CssClass="cancel-button"
            CausesValidation="false"
            OnClick="btnCancel_Click" />
    </div>

</asp:Panel>


        <div class="table-container">

            <asp:GridView ID="gvProducts"
                runat="server"
                AutoGenerateColumns="False"
                CssClass="product-table"
                DataKeyNames="ProductID"
                OnRowCommand="gvProducts_RowCommand"
                EmptyDataText="No products found.">

                <Columns>
<asp:TemplateField HeaderText="Action">
    <ItemTemplate>

        <asp:Button ID="btnEdit"
            runat="server"
            Text="Edit"
            CssClass="admin-button"
            CommandName="EditProduct"
            CommandArgument='<%# Eval("ProductID") %>' />

        <asp:Button ID="btnToggleStatus"
            runat="server"
            Text='<%# Convert.ToBoolean(Eval("IsActive")) ? "Deactivate" : "Activate" %>'
            CssClass="cancel-button"
            CommandName="ToggleStatus"
            CommandArgument='<%# Eval("ProductID") %>'
            CausesValidation="false"
            OnClientClick="return confirm('Change this product’s active status?');" />

    </ItemTemplate>
</asp:TemplateField>
                    <asp:BoundField
                        DataField="ProductName"
                        HeaderText="Product" />

                    <asp:BoundField
                        DataField="CategoryName"
                        HeaderText="Category" />

                    <asp:BoundField
                        DataField="Price"
                        HeaderText="Price"
                        DataFormatString="R {0:N2}" />

                    <asp:BoundField
                        DataField="StockQuantity"
                        HeaderText="Stock" />

                    <asp:TemplateField HeaderText="Status">
                        <ItemTemplate>

                            <span class='<%# Convert.ToBoolean(Eval("IsActive"))
                                ? "status-active"
                                : "status-inactive" %>'>

                                <%# Convert.ToBoolean(Eval("IsActive"))
                                    ? "Active"
                                    : "Inactive" %>

                            </span>

                        </ItemTemplate>
                    </asp:TemplateField>

                </Columns>

            </asp:GridView>

        </div>

    </main>

</form>

</body>
</html>
