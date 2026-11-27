
<%@ Page Language="C#" AutoEventWireup="true"
    CodeBehind="OrderConfirmation.aspx.cs"
    Inherits="WebApplication8.OrderConfirmation" %>

<!DOCTYPE html>
<html>
<head runat="server">
    <title>Impepho & Light | Order Confirmation</title>
    <link href="Content.css" rel="stylesheet" />

    <style>
        .confirmation-page {
            max-width: 900px;
            margin: 50px auto;
            padding: 20px;
            color: #263d31;
        }

        .confirmation-card {
            background: white;
            padding: 30px;
            border: 1px solid #e8e6df;
            border-radius: 12px;
        }

        .success-icon {
            font-size: 45px;
            color: #31563d;
        }

        .order-info {
            margin: 25px 0;
            padding: 20px;
            background: #f5f4ef;
            border-radius: 8px;
        }

        .order-table {
            width: 100%;
            border-collapse: collapse;
            margin-top: 25px;
        }

        .order-table th,
        .order-table td {
            padding: 14px;
            border-bottom: 1px solid #e8e6df;
            text-align: left;
        }

        .order-table th {
            background: #f5f4ef;
        }

        .order-total {
            text-align: right;
            font-size: 24px;
            font-weight: bold;
            margin-top: 25px;
        }

        .confirmation-button {
            display: inline-block;
            padding: 12px 20px;
            background: #31563d;
            color: white;
            text-decoration: none;
            border-radius: 6px;
            margin-top: 25px;
        }

        .confirmation-message {
            color: #8b3d35;
            margin-bottom: 20px;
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
        </div>
    </nav>

    <main class="confirmation-page">

        <div class="confirmation-card">

            <div class="success-icon">✓</div>

            <h1>Thank you for your order!</h1>

            <p>
                Your order has been received successfully.
                Here is your order confirmation.
            </p>

            <asp:Label ID="lblMessage"
                runat="server"
                CssClass="confirmation-message" />

            <asp:Panel ID="pnlConfirmation"
                runat="server"
                Visible="false">

                <div class="order-info">
                    <p>
                        <strong>Order number:</strong>
                        #<asp:Label ID="lblOrderID"
                            runat="server" />
                    </p>

                    <p>
                        <strong>Customer:</strong>
                        <asp:Label ID="lblCustomerName"
                            runat="server" />
                    </p>

                    <p>
                        <strong>Order date:</strong>
                        <asp:Label ID="lblOrderDate"
                            runat="server" />
                    </p>

                    <p>
                        <strong>Status:</strong>
                        <asp:Label ID="lblOrderStatus"
                            runat="server" />
                    </p>

                    <p>
    <strong>Fulfillment method:</strong>
    <asp:Label ID="lblFulfillmentMethod"
        runat="server" />
</p>

<asp:Panel ID="pnlDeliveryAddress"
    runat="server">

    <p>
        <strong>Delivery address:</strong>
        <asp:Label ID="lblDeliveryAddress"
            runat="server" />
    </p>

</asp:Panel>

<asp:Panel ID="pnlCollection"
    runat="server"
    Visible="false">

    <p>
        <strong>Collection:</strong>
        Please collect your order from the shop.
    </p>

</asp:Panel>
                </div>

                <asp:GridView ID="gvOrderItems"
                    runat="server"
                    AutoGenerateColumns="false"
                    CssClass="order-table"
                    GridLines="None">

                    <Columns>
                        <asp:BoundField
                            DataField="ProductName"
                            HeaderText="Product" />

                        <asp:BoundField
                            DataField="Quantity"
                            HeaderText="Quantity" />

                        <asp:BoundField
                            DataField="UnitPrice"
                            HeaderText="Unit Price"
                            DataFormatString="R {0:N2}" />

                        <asp:BoundField
                            DataField="LineTotal"
                            HeaderText="Subtotal"
                            DataFormatString="R {0:N2}" />
                    </Columns>

                </asp:GridView>

                <div class="order-total">
                    Total:
                    R <asp:Label ID="lblTotal"
                        runat="server" />
                </div>

            </asp:Panel>

            <a href="Products.aspx"
               class="confirmation-button">
                Continue Shopping
            </a>

        </div>

    </main>

</form>
</body>
</html>

