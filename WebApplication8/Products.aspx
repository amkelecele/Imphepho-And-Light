
<%@ Page Language="C#" AutoEventWireup="true"
    CodeBehind="Products.aspx.cs"
    Inherits="CandleHerbShop.Products" %>

<!DOCTYPE html>
<html>
<head runat="server">
    <title>Impepho & Light | Catalogue</title>

    <link href="Content.css"
          rel="stylesheet" />
</head>

<body>

<form id="form1" runat="server">

<!-- NAVIGATION -->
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


    <!-- HERO SECTION -->
    <section class="hero">

        <div class="hero-content">

            <p class="hero-label">OUR COLLECTION</p>

            <h1>Light, tradition &<br />
                <span>natural essentials.</span>
            </h1>

            <p class="hero-description">
                Explore our collection of candles and herbs,
                thoughtfully brought together for your home
                and personal traditions.
            </p>

            <a href="#catalogue" class="hero-button">
                Explore Catalogue ↓
            </a>

        </div>

    </section>


    <!-- CATALOGUE -->
    <section class="catalogue-section" id="catalogue">

        <div class="section-heading">

            <div>
                <p class="section-label">SHOP OUR COLLECTION</p>
                <h2>Our Catalogue</h2>
                <p class="section-description">
                    Browse our collection of candles and herbs.
                </p>
            </div>

        </div>


        <!-- SEARCH -->
        <div class="search-container">

            <asp:TextBox ID="txtSearch"
                runat="server"
                CssClass="search-input"
                placeholder="Search candles, herbs or products..." />

            <asp:Button ID="btnSearch"
                runat="server"
                Text="Search"
                CssClass="search-button"
                OnClick="btnSearch_Click" />

        </div>


        <!-- CATEGORY FILTERS -->

<!-- CATEGORY FILTERS -->
<div class="category-filters">

    <asp:Button ID="btnAll"
        runat="server"
        Text="All Products"
        CssClass="category-button"
        CommandArgument="All"
        OnClick="Category_Click" />

    <asp:Repeater ID="rptCategories"
        runat="server">

        <ItemTemplate>

            <asp:Button ID="btnCategory"
                runat="server"
                Text='<%# Eval("CategoryName") %>'
                CssClass="category-button"
                CommandArgument='<%# Eval("CategoryName") %>'
                OnClick="Category_Click" />

        </ItemTemplate>

    </asp:Repeater>

</div>



        <!-- RESULTS -->
        <div class="results-header">

            <asp:Label ID="lblResults"
                runat="server"
                Text="Our Products"
                CssClass="results-title" />

            <asp:Label ID="lblProductCount"
                runat="server"
                CssClass="product-count" />

        </div>


        <!-- PRODUCT CARDS -->
        <div class="product-grid">

            <asp:Repeater ID="rptProducts"
                runat="server">

                <ItemTemplate>

                    <div class="product-card">

                        <div class="product-image-container">

                            <span class="product-category">
                                <%# Eval("Category") %>
                            </span>

                            <img src='<%# ResolveUrl(Eval("ImageUrl").ToString()) %>'
                                alt='<%# Eval("ProductName") %>'
                                class="product-image" />

                        </div>


                        <div class="product-info">

                            <p class="product-category-text">
                                <%# Eval("Category") %>
                            </p>

                            <h3 class="product-name">
                                <%# Eval("ProductName") %>
                            </h3>

                            <p class="product-description">
                                <%# Eval("Description") %>
                            </p>


                            
            <div class="product-bottom">

                <div class="price">
                    R <%# Eval("Price", "{0:N2}") %>
                </div>

                <asp:Button ID="btnAddToBasket"
                        runat="server"
                        Text="Add to Basket"
                        CssClass="view-button"
                        CommandArgument='<%# Eval("ProductID") %>'
                        OnClick="AddToBasket_Click" />

            </div>


                        </div>

                    </div>

                </ItemTemplate>

            </asp:Repeater>

        </div>


        <asp:Panel ID="pnlNoProducts"
            runat="server"
            Visible="false"
            CssClass="no-products">

            <h3>No products found</h3>

            <p>Try a different search term or category.</p>

        </asp:Panel>

        <asp:SqlDataSource ID="SqlDataSource1" runat="server" ConnectionString="<%$ ConnectionStrings:ImpephoAndLightConnectionString %>" OnSelecting="SqlDataSource1_Selecting" ProviderName="<%$ ConnectionStrings:ImpephoAndLightConnectionString.ProviderName %>" SelectCommand="SELECT * FROM [Categories]"></asp:SqlDataSource>

    </section>


    <!-- ABOUT -->
    <section class="about-section" id="about">

        <h2>Rooted in tradition.</h2>

        <p>
            A collection of products inspired by heritage,
            nature, and the importance of personal traditions.
        </p>

    </section>


    <!-- FOOTER -->
    <footer class="footer">

        <div class="brand">
            ✦ Impepho & Light
        </div>

        <p>Respectfully serving our community.</p>

        <p class="copyright">
            © 2026 Impepho & Light
        </p>

    </footer>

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
