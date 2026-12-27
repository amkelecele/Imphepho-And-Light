
<%@ Page Language="C#" AutoEventWireup="true"
    CodeBehind="MyOrders.aspx.cs"
    Inherits="WebApplication8.MyOrders" %>
<!DOCTYPE html>
<html lang="en">
<head runat="server">
    <meta charset="utf-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1" />
    <title>My Orders | Impepho & Light</title>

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

        .orders-container {
            width: 90%;
            max-width: 1100px;
            margin: 45px auto;
        }

        .orders-heading {
            margin-bottom: 30px;
        }

        .orders-heading h1 {
            color: #294d38;
            margin-bottom: 8px;
        }

        .orders-heading p {
            color: #777;
            margin: 0;
        }

        .order-card {
            background: white;
            border: 1px solid #e9e5db;
            border-radius: 10px;
            padding: 24px;
            margin-bottom: 18px;
            display: flex;
            justify-content: space-between;
            align-items: center;
            gap: 20px;
        }

        .order-info h3 {
            margin: 0 0 10px;
            color: #294d38;
        }

        .order-info p {
            margin: 6px 0;
            color: #626960;
            font-size: 14px;
        }

        .order-total {
            font-weight: bold;
            font-size: 18px;
            color: #294d38;
            margin-top: 12px;
        }

        .order-status {
            display: inline-block;
            padding: 7px 12px;
            background: #f1f3ed;
            border-radius: 6px;
            color: #31583d;
            font-size: 13px;
            font-weight: bold;
        }

        .empty-orders {
            background: white;
            border: 1px solid #e9e5db;
            border-radius: 10px;
            padding: 40px 20px;
            text-align: center;
            color: #777;
        }

        .shop-button {
            display: inline-block;
            margin-top: 15px;
            padding: 12px 20px;
            background: #294d38;
            color: white;
            border-radius: 7px;
            text-decoration: none;
        }
        .order-actions {
    display: flex;
    flex-direction: column;
    align-items: flex-end;
    gap: 12px;
}

.order-actions .shop-button {
    margin-top: 0;
    font-size: 13px;
}

@media (max-width: 600px) {
    .order-actions {
        align-items: flex-start;
    }
}
        @media (max-width: 600px) {
            .orders-container {
                width: 92%;
                margin: 30px auto;
            }

            .order-card {
                align-items: flex-start;
                flex-direction: column;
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

    <main class="orders-container">

        <div class="orders-heading">
            <h1>My Orders</h1>
            <p>View your previous purchases and track their status.</p>
        </div>

        <asp:Panel ID="pnlOrders" runat="server">

            <asp:Repeater ID="rptOrders" runat="server">
                <ItemTemplate>

                    <div class="order-card">

                        <div class="order-info">

                            <h3>Order #<%# Eval("OrderID") %></h3>

                            <p>
                                Date:
                                <%# Eval("OrderDate", "{0:dd MMM yyyy}") %>
                            </p>

                            <p>
                                Fulfillment:
                                <%# Eval("FulfillmentMethod") %>
                            </p>

                            <p class="order-total">
                                R<%# Eval("TotalAmount", "{0:N2}") %>
                            </p>

                        </div>

                        <div class="order-actions">

    <span class="order-status">
        <%# Eval("OrderStatus") %>
    </span>

    <a class="shop-button"
       href='<%# "OrderDetails.aspx?orderID=" +
           Eval("OrderID") %>'>
        View Details
    </a>

</div>

                    </div>

                </ItemTemplate>
            </asp:Repeater>

        </asp:Panel>

        <asp:Panel ID="pnlEmpty" runat="server" Visible="false"
            CssClass="empty-orders">

            <h3>You haven't placed any orders yet.</h3>

            <p>Your purchases will appear here once you place an order.</p>

            <a href="Products.aspx" class="shop-button">
                Browse Products
            </a>

        </asp:Panel>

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
