
<%@ Page Language="C#" AutoEventWireup="true"
    CodeBehind="AdminDashboard.aspx.cs"
    Inherits="WebApplication8.AdminDashboard" %>
<!DOCTYPE html>
<html lang="en">
<head runat="server">
    <meta charset="utf-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1" />
    <title>Admin Dashboard | Impepho & Light</title>

    <link href="Content.css" rel="stylesheet" />

    <style>
        body {
            margin: 0;
            background: #f8f7f2;
            color: #29392f;
            font-family: Arial, Helvetica, sans-serif;
        }

        .dashboard-container {
            max-width: 1250px;
            margin: 40px auto;
            padding: 0 25px;
        }

        .page-heading {
            margin-bottom: 30px;
        }

        .page-heading h1 {
            margin-bottom: 8px;
            color: #294d38;
        }

        .page-heading p {
            color: #777;
            margin: 0;
        }

        .summary-grid {
            display: grid;
            grid-template-columns: repeat(4, 1fr);
            gap: 20px;
            margin-bottom: 30px;
        }

        .summary-card,
        .dashboard-panel {
            background: white;
            border: 1px solid #e9e5db;
            border-radius: 10px;
            padding: 24px;
        }

        .summary-card h3 {
            color: #777;
            font-size: 14px;
            font-weight: normal;
            margin: 0 0 14px;
        }

        .summary-value {
            color: #294d38;
            font-size: 28px;
            font-weight: bold;
        }

        .dashboard-grid {
            display: grid;
            grid-template-columns: 1fr 1fr;
            gap: 20px;
        }

        .dashboard-panel h2 {
            font-size: 18px;
            color: #294d38;
            margin: 0 0 22px;
        }

        .full-width {
            grid-column: 1 / -1;
        }

        .chart-row {
            margin-bottom: 18px;
        }

        .chart-label {
            display: flex;
            justify-content: space-between;
            gap: 15px;
            font-size: 13px;
            margin-bottom: 7px;
        }

        .chart-track {
            background: #edf0e9;
            height: 12px;
            border-radius: 10px;
            overflow: hidden;
        }

        .chart-bar {
            height: 100%;
            background: #557b5d;
            border-radius: 10px;
        }

        .data-table {
            width: 100%;
            border-collapse: collapse;
            font-size: 14px;
        }

        .data-table th,
        .data-table td {
            padding: 13px 10px;
            border-bottom: 1px solid #eee;
            text-align: left;
        }

        .data-table th {
            color: #777;
            font-weight: 600;
        }

        .empty-message {
            color: #888;
            font-size: 14px;
        }

        .dashboard-links {
            display: flex;
            flex-wrap: wrap;
            gap: 12px;
            margin-top: 25px;
        }

        .dashboard-links a {
            background: #294d38;
            color: white;
            padding: 11px 18px;
            border-radius: 6px;
            text-decoration: none;
            font-size: 14px;
        }

        .dashboard-links a:hover {
            background: #3b6548;
        }        
.navbar {
    height: 76px;
    padding: 0 7%;
    background: #ffffff;
    display: flex;
    align-items: center;
    justify-content: space-between;
    border-bottom: 1px solid #e9e5db;
    position: relative;
    z-index: 100;
}

.brand {
    font-size: 22px;
    font-weight: bold;
    color: #294d38;
    white-space: nowrap;
    text-decoration: none;
}

.brand-icon {
    color: #c49a53;
}

.nav-links {
    display: flex;
    align-items: center;
    gap: 25px;
}

.nav-links a {
    font-size: 14px;
    color: #626960;
    text-decoration: none;
}

.nav-links a:hover,
.nav-links a.active {
    color: #31583d;
}

.nav-links a.active {
    font-weight: bold;
}

.menu-toggle {
    display: none;
    background: none;
    border: none;
    font-size: 25px;
    color: #294d38;
    cursor: pointer;
}

@media (max-width: 768px) {
    .navbar {
        padding: 0 20px;
        gap: 12px;
    }

    .menu-toggle {
        display: block;
        margin-left: auto;
    }

    .nav-links {
        display: none;
        position: absolute;
        top: 76px;
        left: 0;
        right: 0;
        background: white;
        padding: 20px;
        flex-direction: column;
        align-items: stretch;
        gap: 20px;
        border-bottom: 1px solid #e9e5db;
        box-shadow: 0 8px 15px rgba(0,0,0,.06);
    }

    .nav-links.open {
        display: flex;
    }
}


        @media (max-width: 850px) {
            .summary-grid {
                grid-template-columns: repeat(2, 1fr);
            }
        }

        @media (max-width: 600px) {
            .dashboard-container {
                margin: 25px auto;
                padding: 0 15px;
            }

            .summary-grid,
            .dashboard-grid {
                grid-template-columns: 1fr;
            }

            .full-width {
                grid-column: auto;
            }

            .summary-card,
            .dashboard-panel {
                padding: 18px;
            }

            .data-table {
                font-size: 12px;
            }

            .data-table th,
            .data-table td {
                padding: 10px 6px;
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
        <a href="AdminDashboard.aspx" class="active">Dashboard</a>
        <a href="AdminOrders.aspx">Manage Orders</a>
        <a href="AdminProducts.aspx">Manage Products</a>
        <a href="Products.aspx">View Store</a>
        <a href="Logout.aspx">Log out</a>
    </div>
</nav>

    <div class="dashboard-container">

        <div class="page-heading">
            <h1>Admin Dashboard</h1>
            <p>An overview of your store's performance.</p>
        </div>

        <!-- Summary cards -->
        <div class="summary-grid">

            <div class="summary-card">
                <h3>Total Orders</h3>
                <div class="summary-value">
                    <asp:Label ID="lblTotalOrders" runat="server" Text="0" />
                </div>
            </div>

            <div class="summary-card">
                <h3>Total Revenue</h3>
                <div class="summary-value">
                    <asp:Label ID="lblTotalRevenue" runat="server" Text="R0.00" />
                </div>
            </div>

            <div class="summary-card">
                <h3>Pending Orders</h3>
                <div class="summary-value">
                    <asp:Label ID="lblPendingOrders" runat="server" Text="0" />
                </div>
            </div>

            <div class="summary-card">
                <h3>Completed Orders</h3>
                <div class="summary-value">
                    <asp:Label ID="lblCompletedOrders" runat="server" Text="0" />
                </div>
            </div>

        </div>

        <!-- Charts and statistics -->
        <div class="dashboard-grid">

            <div class="dashboard-panel">
                <h2>Revenue — Last 30 Days</h2>

                <asp:Repeater ID="rptRevenue" runat="server">
                    <ItemTemplate>
                        <div class="chart-row">
                            <div class="chart-label">
                                <span><%#: Eval("DisplayDate") %></span>
                                <strong><%#: Eval("DisplayRevenue") %></strong>
                            </div>

                            <div class="chart-track">
                                <div class="chart-bar"
                                    style='width: <%# Eval("BarWidth") %>%'>
                                </div>
                            </div>
                        </div>
                    </ItemTemplate>
                </asp:Repeater>

                <asp:Label ID="lblNoRevenue" runat="server"
                    CssClass="empty-message"
                    Text="No revenue recorded during this period."
                    Visible="false" />
            </div>

            <div class="dashboard-panel">
                <h2>Order Status Breakdown</h2>

                <asp:Repeater ID="rptStatuses" runat="server">
                    <ItemTemplate>
                        <div class="chart-row">
                            <div class="chart-label">
                                <span><%#: Eval("OrderStatus") %></span>
                                <strong><%#: Eval("OrderCount") %></strong>
                            </div>

                            <div class="chart-track">
                                <div class="chart-bar"
                                    style='width: <%# Eval("BarWidth") %>%'>
                                </div>
                            </div>
                        </div>
                    </ItemTemplate>
                </asp:Repeater>
            </div>

            <div class="dashboard-panel">
                <h2>Best-Selling Products</h2>

                <asp:GridView ID="gvBestSellers" runat="server"
                    AutoGenerateColumns="False"
                    CssClass="data-table"
                    GridLines="None"
                    EmptyDataText="No sales recorded yet.">
                    <Columns>
                        <asp:BoundField DataField="ProductName"
                            HeaderText="Product" />
                        <asp:BoundField DataField="UnitsSold"
                            HeaderText="Units Sold" />
                    </Columns>
                </asp:GridView>
            </div>

            <div class="dashboard-panel">
                <h2>Low Stock Products</h2>

                <asp:GridView ID="gvLowStock" runat="server"
                    AutoGenerateColumns="False"
                    CssClass="data-table"
                    GridLines="None"
                    EmptyDataText="No low-stock products.">
                    <Columns>
                        <asp:BoundField DataField="ProductName"
                            HeaderText="Product" />
                        <asp:BoundField DataField="StockQuantity"
                            HeaderText="Remaining Stock" />
                    </Columns>
                </asp:GridView>
            </div>

            <div class="dashboard-panel full-width">
                <h2>Recent Orders</h2>

                <asp:GridView ID="gvRecentOrders" runat="server"
                    AutoGenerateColumns="False"
                    CssClass="data-table"
                    GridLines="None"
                    EmptyDataText="No orders found.">
                    <Columns>
                        <asp:BoundField DataField="OrderID"
                            HeaderText="Order #" />
                        <asp:BoundField DataField="CustomerName"
                            HeaderText="Customer" />
                        <asp:BoundField DataField="OrderDate"
                            HeaderText="Date"
                            DataFormatString="{0:dd MMM yyyy}" />
                        <asp:BoundField DataField="OrderStatus"
                            HeaderText="Status" />
                        <asp:BoundField DataField="TotalAmount"
                            HeaderText="Total"
                            DataFormatString="{0:C}" />
                    </Columns>
                </asp:GridView>
            </div>

        </div>

        <div class="dashboard-links">
            <a href="AdminOrders.aspx">Manage Orders</a>
            <a href="AdminProducts.aspx">Manage Products</a>
            <a href="Products.aspx">View Store</a>
        </div>

    </div>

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
