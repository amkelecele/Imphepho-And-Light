
<%@ Page Language="C#" AutoEventWireup="true"
    CodeBehind="OrderDetails.aspx.cs"
    Inherits="WebApplication8.OrderDetails" %>
<!DOCTYPE html>
<html lang="en">
<head runat="server">
    <meta charset="utf-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1" />

    <title>Order Details | Impepho & Light</title>

    <link href="Content.css" rel="stylesheet" />

    <style>
        body {
            margin: 0;
            background: #f8f7f2;
            color: #29392f;
            font-family: Arial, Helvetica, sans-serif;
        }

        * {
            box-sizing: border-box;
        }

        .details-container {
            width: 90%;
            max-width: 1100px;
            margin: 45px auto;
        }

        .page-heading {
            margin-bottom: 25px;
        }

        .page-heading h1 {
            color: #294d38;
            margin-bottom: 8px;
        }

        .page-heading p {
            color: #777;
        }

        .details-card {
            background: white;
            border: 1px solid #e9e5db;
            border-radius: 10px;
            padding: 25px;
            margin-bottom: 22px;
        }

        .details-card h2 {
            color: #294d38;
            font-size: 20px;
            margin-top: 0;
            margin-bottom: 20px;
        }

        .order-summary {
            display: grid;
            grid-template-columns: repeat(2, 1fr);
            gap: 20px;
        }

        .summary-item p {
            color: #777;
            font-size: 13px;
            margin: 0 0 6px;
        }

        .summary-item strong {
            color: #29392f;
        }

        .status {
            display: inline-block;
            padding: 7px 12px;
            background: #f1f3ed;
            border-radius: 6px;
            color: #31583d;
            font-size: 13px;
        }

        .product-item {
            display: grid;
            grid-template-columns: 90px 1fr auto;
            align-items: center;
            gap: 18px;
            padding: 18px 0;
            border-bottom: 1px solid #eee;
        }

        .product-item:last-child {
            border-bottom: none;
        }

        .product-image {
            width: 90px;
            height: 90px;
            object-fit: cover;
            border-radius: 8px;
            background: #f1f3ed;
        }

        .product-info h3 {
            margin: 0 0 8px;
            color: #294d38;
            font-size: 16px;
        }

        .product-info p {
            margin: 5px 0;
            font-size: 14px;
            color: #777;
        }

        .product-subtotal {
            font-weight: bold;
            color: #294d38;
            white-space: nowrap;
        }

        .total-row {
            display: flex;
            justify-content: space-between;
            align-items: center;
            border-top: 2px solid #e9e5db;
            padding-top: 20px;
            margin-top: 15px;
            font-size: 20px;
            font-weight: bold;
            color: #294d38;
        }

        .back-button {
            display: inline-block;
            padding: 12px 20px;
            background: #294d38;
            color: white;
            text-decoration: none;
            border-radius: 7px;
            margin-top: 10px;
        }

        .error-message {
            background: white;
            border: 1px solid #e9e5db;
            border-radius: 10px;
            padding: 30px;
            text-align: center;
        }

        @media (max-width: 600px) {
            .details-container {
                width: 92%;
                margin: 30px auto;
            }

            .order-summary {
                grid-template-columns: 1fr;
            }

            .product-item {
                grid-template-columns: 70px 1fr;
                gap: 12px;
            }

            .product-image {
                width: 70px;
                height: 70px;
            }

            .product-subtotal {
                grid-column: 2;
            }

            .total-row {
                font-size: 17px;
            }
        }
    </style>
</head>

<body>
<form id="form1" runat="server">

    <nav class="navbar">

        <a href="Products.aspx" class="brand">
            <span class="brand-icon">✦</span>
            Impepho & Light
        </a>

        <button type="button"
            class="menu-toggle"
            aria-label="Toggle navigation"
            aria-expanded="false"
            aria-controls="navLinks">
            ☰
        </button>

        <div class="nav-links" id="navLinks">

            <% if (Context.User != null &&
                   Context.User.Identity.IsAuthenticated) { %>

                <span class="nav-greeting">
                    Hello, <%= Context.User.Identity.Name %>
                </span>

                <a href="MyOrders.aspx">My Orders</a>
<a href="MyProfile.aspx">My Profile</a>
<a href="Logout.aspx">Log out</a>

            <% } else { %>

                <a href="Account/Login.aspx?ReturnUrl=~/Products.aspx">Log in</a>
                <a href="Account/Register.aspx">Register</a>

            <% } %>

            <% if (Context.User != null &&
                   Context.User.Identity.IsAuthenticated &&
                   Context.User.IsInRole("Admin")) { %>

                <a href="AdminDashboard.aspx">Dashboard</a>
<a href="AdminOrders.aspx">Admin Orders</a>
<a href="AdminProducts.aspx">Manage Products</a>

            <% } %>

        </div>

        <a href="Basket.aspx" class="basket">
            🛒 Basket
            <asp:Label ID="lblBasketCount"
                runat="server"
                Text="0" />
        </a>

    </nav>

    <main class="details-container">

        <div class="page-heading">
            <h1>Order Details</h1>
            <p>Review the products and information associated with your purchase.</p>
        </div>

        <asp:Panel ID="pnlOrderDetails" runat="server" Visible="false">

            <div class="details-card">

                <h2>Order Summary</h2>

                <div class="order-summary">

                    <div class="summary-item">
                        <p>Order Number</p>
                        <strong>
                            #<asp:Label ID="lblOrderID" runat="server" />
                        </strong>
                    </div>

                    <div class="summary-item">
                        <p>Order Date</p>
                        <strong>
                            <asp:Label ID="lblOrderDate" runat="server" />
                        </strong>
                    </div>

                    <div class="summary-item">
                        <p>Order Status</p>
                        <strong class="status">
                            <asp:Label ID="lblOrderStatus" runat="server" />
                        </strong>
                    </div>

                    <div class="summary-item">
                        <p>Fulfillment Method</p>
                        <strong>
                            <asp:Label ID="lblFulfillment" runat="server" />
                        </strong>
                    </div>

                </div>

            </div>

            <div class="details-card">

                <h2>Customer Information</h2>

                <div class="summary-item">
                    <p>Customer Name</p>
                    <strong>
                        <asp:Label ID="lblCustomerName" runat="server" />
                    </strong>
                </div>

                <div class="summary-item" style="margin-top:15px;">
                    <p>Email Address</p>
                    <strong>
                        <asp:Label ID="lblEmail" runat="server" />
                    </strong>
                </div>

                <div class="summary-item" style="margin-top:15px;">
                    <p>Phone Number</p>
                    <strong>
                        <asp:Label ID="lblPhone" runat="server" />
                    </strong>
                </div>

                <asp:Panel ID="pnlDelivery" runat="server"
                    style="margin-top:15px;">

                    <div class="summary-item">
                        <p>Delivery Address</p>
                        <strong>
                            <asp:Label ID="lblAddress" runat="server" />
                        </strong>
                    </div>

                    <div class="summary-item" style="margin-top:15px;">
                        <p>City</p>
                        <strong>
                            <asp:Label ID="lblCity" runat="server" />
                        </strong>
                    </div>

                    <div class="summary-item" style="margin-top:15px;">
                        <p>Postal Code</p>
                        <strong>
                            <asp:Label ID="lblPostalCode" runat="server" />
                        </strong>
                    </div>

                </asp:Panel>

            </div>

            <div class="details-card">

                <h2>Products Ordered</h2>

                <asp:Repeater ID="rptOrderItems" runat="server">
                    <ItemTemplate>

                        <div class="product-item">

                            <img
                                src='<%# ResolveUrl(
                                    Eval("ImageUrl") == DBNull.Value ||
                                    String.IsNullOrEmpty(
                                        Convert.ToString(Eval("ImageUrl")))
                                    ? "~/Images/placeholder.png"
                                    : Convert.ToString(Eval("ImageUrl"))) %>'
                                alt='<%# Eval("ProductName") %>'
                                class="product-image" />

                            <div class="product-info">

                                <h3><%# Eval("ProductName") %></h3>

                                <p>
                                    Quantity:
                                    <%# Eval("Quantity") %>
                                </p>

                                <p>
                                    Unit Price:
                                    R<%# Eval("UnitPrice", "{0:N2}") %>
                                </p>

                            </div>

                            <div class="product-subtotal">
                                R<%# Eval("Subtotal", "{0:N2}") %>
                            </div>

                        </div>

                    </ItemTemplate>
                </asp:Repeater>

                <div class="total-row">
                    <span>Order Total</span>
                    <span>
                        R<asp:Label ID="lblTotalAmount" runat="server" />
                    </span>
                </div>

            </div>

        </asp:Panel>

        <asp:Panel ID="pnlError" runat="server"
            Visible="false" CssClass="error-message">

            <h2>Order not found</h2>

            <p>
                We couldn't find this order, or you don't have permission
                to view it.
            </p>

        </asp:Panel>

        <a href="MyOrders.aspx" class="back-button">
            Back to My Orders
        </a>

    </main>

</form>

<script>
    document.addEventListener("DOMContentLoaded", function () {
        const button = document.querySelector(".menu-toggle");
        const menu = document.getElementById("navLinks");

        button.addEventListener("click", function () {
            menu.classList.toggle("open");

            const isOpen = menu.classList.contains("open");

            button.setAttribute("aria-expanded", isOpen);
            button.textContent = isOpen ? "✕" : "☰";
        });
    });
</script>

</body>
</html>
