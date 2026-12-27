
<%@ Page Language="C#" AutoEventWireup="true"
    CodeBehind="Basket.aspx.cs"
    Inherits="CandleHerbShop.Basket" %>

<!DOCTYPE html>
<html>
<head runat="server">
    <title>Impepho & Light | Basket</title>

    <link href="Content.css" rel="stylesheet" />

    <style>
        .basket-page {
            max-width: 1100px;
            margin: 50px auto;
            padding: 20px;
            color: #263d31;
        }

        .basket-item {
            display: grid;
            grid-template-columns: 100px 1fr 100px 130px 100px;
            gap: 20px;
            align-items: center;
            padding: 20px;
            margin-bottom: 15px;
            background: white;
            border: 1px solid #e8e6df;
            border-radius: 12px;
        }

        .basket-image {
            width: 100px;
            height: 100px;
            object-fit: contain;
            background: #f5f4ef;
            border-radius: 8px;
        }

        .quantity-input {
            width: 65px;
            padding: 8px;
            border: 1px solid #ddd;
            border-radius: 6px;
        }

        .basket-button {
            padding: 9px 14px;
            border: none;
            border-radius: 6px;
            background: #31563d;
            color: white;
            cursor: pointer;
        }

        .remove-button {
            background: #8b3d35;
        }

        .basket-summary {
            max-width: 350px;
            margin-left: auto;
            padding: 25px;
            background: white;
            border: 1px solid #e8e6df;
            border-radius: 12px;
        }

        .basket-total {
            font-size: 24px;
            font-weight: bold;
            margin: 15px 0;
        }

        .basket-message {
            color: #8b3d35;
            margin-bottom: 15px;
        }

        @media (max-width: 750px) {
            .basket-item {
                grid-template-columns: 75px 1fr;
            }

            .basket-image {
                width: 75px;
                height: 75px;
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

            <a href="Account/Login.aspx?ReturnUrl=~/Basket.aspx">Log in</a>
            <a href="Account/Register.aspx">Register</a>

        <% } %>

        <% if (Context.User != null &&
               Context.User.Identity.IsAuthenticated &&
               Context.User.IsInRole("Admin")) { %>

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


    <main class="basket-page">

        <p class="section-label">YOUR SELECTION</p>
        <h1>Your Basket</h1>

        <asp:Label ID="lblMessage"
            runat="server"
            CssClass="basket-message" />

        <asp:Panel ID="pnlEmpty"
            runat="server"
            Visible="false">

            <h3>Your basket is empty</h3>
            <p>Browse our catalogue and add something you love.</p>

            <a href="Products.aspx"
               class="basket-button">
                Continue Shopping
            </a>

        </asp:Panel>

        <asp:Panel ID="pnlBasket"
            runat="server"
            Visible="false">

            <asp:Repeater ID="rptBasket"
                runat="server"
                OnItemCommand="rptBasket_ItemCommand">

                <ItemTemplate>

                    <div class="basket-item">

                        <img src='<%# ResolveUrl(Eval("ImageUrl").ToString()) %>'
                             alt='<%# Eval("ProductName") %>'
                             class="basket-image" />

                        <div>
                            <h3><%# Eval("ProductName") %></h3>

                            <p>
                                R <%# Eval("Price", "{0:N2}") %>
                                each
                            </p>

                            <small>
                                Available:
                                <%# Eval("StockQuantity") %>
                            </small>
                        </div>

                        <div>
                            <label>Quantity</label><br />

                            <asp:TextBox ID="txtQuantity"
                                runat="server"
                                Text='<%# Eval("Quantity") %>'
                                TextMode="Number"
                                CssClass="quantity-input" />
                        </div>

                        <div>
                            <strong>
                                R <%# Eval("LineTotal", "{0:N2}") %>
                            </strong>

                            <br />

                            <asp:Button ID="btnUpdate"
                                runat="server"
                                Text="Update"
                                CssClass="basket-button"
                                CommandName="Update"
                                CommandArgument='<%# Eval("ProductID") %>' />
                        </div>

                        <div>
                            <asp:Button ID="btnRemove"
                                runat="server"
                                Text="Remove"
                                CssClass="basket-button remove-button"
                                CommandName="Remove"
                                CommandArgument='<%# Eval("ProductID") %>' />
                        </div>

                    </div>

                </ItemTemplate>

            </asp:Repeater>

            <div class="basket-summary">

                <h3>Order Summary</h3>

                <div class="basket-total">
                    Total:
                    R <asp:Label ID="lblTotal"
                        runat="server"
                        Text="0.00" />
                </div>

                <a href="Products.aspx"
                   class="basket-button">
                    Continue Shopping
                </a>

                <p>
                    <asp:Button ID="btnCheckout"
                        runat="server"
                        Text="Proceed to Checkout"
                        CssClass="basket-button"
                        OnClick="btnCheckout_Click" />
                </p>

            </div>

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
