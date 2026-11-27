
<%@ Page Language="C#" AutoEventWireup="true"
    CodeBehind="Checkout.aspx.cs"
    Inherits="WebApplication8.Checkout" %>

<!DOCTYPE html>
<html>
<head runat="server">
    <title>Impepho & Light | Checkout</title>
    <link href="Content.css" rel="stylesheet" />

    <style>
        .checkout-page {
            max-width: 700px;
            margin: 50px auto;
            padding: 25px;
            color: #263d31;
        }

        .checkout-form {
            background: white;
            padding: 25px;
            border: 1px solid #e8e6df;
            border-radius: 12px;
        }

        .form-group {
            margin-bottom: 18px;
        }

        .form-group label {
            display: block;
            margin-bottom: 7px;
            font-weight: 600;
        }

        .form-input {
            width: 100%;
            box-sizing: border-box;
            padding: 11px;
            border: 1px solid #ddd;
            border-radius: 6px;
        }

        .checkout-button {
            padding: 12px 20px;
            border: none;
            border-radius: 6px;
            background: #31563d;
            color: white;
            cursor: pointer;
        }
    </style>
</head>

<body>
<form id="form1" runat="server">

    <nav class="navbar">
        <div class="brand">
            <span class="brand-icon">✦</span>
            Impepho & Light
        </div>

        <div class="nav-links">
            <a href="Products.aspx">Home</a>
            <a href="Products.aspx#catalogue">Catalogue</a>
            <a href="Basket.aspx">Basket</a>
        </div>
    </nav>

    <main class="checkout-page">

        <p class="section-label">ALMOST THERE</p>
        <h1>Checkout</h1>
        <p>Please choose whether you would like delivery or collection.</p>

<div class="form-group">
    <asp:RadioButtonList ID="rblFulfillment"
        runat="server"
        AutoPostBack="true"
        OnSelectedIndexChanged="rblFulfillment_SelectedIndexChanged">

        <asp:ListItem Text="Delivery" Value="Delivery" Selected="True" />
        <asp:ListItem Text="Collection / Pickup" Value="Collection" />

    </asp:RadioButtonList>
</div>

        <asp:Label ID="lblMessage"
            runat="server"
            ForeColor="#8b3d35" />

        <div class="checkout-form">

            <div class="form-group">
                <label>Full name</label>
                <asp:TextBox ID="txtCustomerName"
                    runat="server"
                    CssClass="form-input" />
            </div>

            <div class="form-group">
                <label>Email address</label>
                <asp:TextBox ID="txtEmail"
                    runat="server"
                    TextMode="Email"
                    CssClass="form-input" />
            </div>

            <div class="form-group">
                <label>Phone number</label>
                <asp:TextBox ID="txtPhone"
                    runat="server"
                    TextMode="Phone"
                    CssClass="form-input" />
            </div>
            <asp:Panel ID="pnlDeliveryAddress" runat="server">
            <div class="form-group">
                <label>Delivery address</label>
                <asp:TextBox ID="txtAddress"
                    runat="server"
                    CssClass="form-input" />
            </div>

            <div class="form-group">
                <label>City or town</label>
                <asp:TextBox ID="txtCity"
                    runat="server"
                    CssClass="form-input" />
            </div>

            <div class="form-group">
                <label>Postal code</label>
                <asp:TextBox ID="txtPostalCode"
                    runat="server"
                    CssClass="form-input" />
            </div>
            </asp:Panel>

            <asp:Button ID="btnPlaceOrder"
                runat="server"
                Text="Place Order"
                CssClass="checkout-button"
                OnClick="btnPlaceOrder_Click" />

        </div>

    </main>

</form>
</body>
</html>
