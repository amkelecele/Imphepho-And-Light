
<%@ Page Language="C#" AutoEventWireup="true"
    CodeBehind="AdminOrders.aspx.cs"
    Inherits="WebApplication8.AdminOrders" %>

<!DOCTYPE html>
<html>
<head runat="server">
    <title>Impepho & Light | Admin Orders</title>
    <link href="Content.css" rel="stylesheet" />

    <style>
        .admin-page {
            max-width: 1100px;
            margin: 40px auto;
            padding: 20px;
            color: #263d31;
        }

        .orders-table {
            width: 100%;
            border-collapse: collapse;
            background: white;
            margin-top: 25px;
        }

        .orders-table th,
        .orders-table td {
            padding: 14px;
            border-bottom: 1px solid #e8e6df;
            text-align: left;
        }

        .orders-table th {
            background: #f5f4ef;
        }

        .status-dropdown {
            padding: 8px;
            border: 1px solid #ddd;
            border-radius: 6px;
            max-width: 100%;
        }

        .admin-button {
            padding: 9px 14px;
            border: none;
            border-radius: 6px;
            background: #31563d;
            color: white;
            cursor: pointer;
        }

        .admin-message {
            color: #31563d;
            margin-top: 15px;
        }

        .table-container {
            overflow-x: auto;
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
            <a href="Products.aspx">View Store</a>
        </div>
    </nav>

    <main class="admin-page">

        <p class="section-label">STORE MANAGEMENT</p>
        <h1>Customer Orders</h1>

        <asp:Label ID="lblMessage"
            runat="server"
            CssClass="admin-message" />

        <div class="table-container">

            <asp:GridView ID="gvOrders"
                runat="server"
                AutoGenerateColumns="False"
                CssClass="orders-table"
                GridLines="None"
                OnRowDataBound="gvOrders_RowDataBound"
                OnRowCommand="gvOrders_RowCommand"
                EmptyDataText="No orders have been placed yet.">

                <Columns>

                    <asp:BoundField
                        DataField="OrderID"
                        HeaderText="Order #" />

                    <asp:BoundField
                        DataField="CustomerName"
                        HeaderText="Customer" />

                    <asp:BoundField
                        DataField="OrderDate"
                        HeaderText="Date"
                        DataFormatString="{0:dd MMM yyyy, HH:mm}" />

                    <asp:BoundField
                        DataField="FulfillmentMethod"
                        HeaderText="Delivery / Pickup" />

                    <asp:BoundField
                        DataField="TotalAmount"
                        HeaderText="Total"
                        DataFormatString="R {0:N2}" />

                    <asp:TemplateField HeaderText="Status">
                        <ItemTemplate>

                            <asp:DropDownList
                                ID="ddlStatus"
                                runat="server"
                                CssClass="status-dropdown">

                                <asp:ListItem Text="Pending" Value="Pending" />
                                <asp:ListItem Text="Processing" Value="Processing" />
                                <asp:ListItem Text="Ready for Collection" Value="Ready for Collection" />
                                <asp:ListItem Text="Completed" Value="Completed" />
                                <asp:ListItem Text="Cancelled" Value="Cancelled" />

                            </asp:DropDownList>

                        </ItemTemplate>
                    </asp:TemplateField>

                    <asp:TemplateField HeaderText="Action">
                        <ItemTemplate>

                            <asp:Button
                                ID="btnUpdateStatus"
                                runat="server"
                                Text="Update"
                                CssClass="admin-button"
                                CommandName="UpdateStatus"
                                CommandArgument='<%# Eval("OrderID") %>' />

                        </ItemTemplate>
                    </asp:TemplateField>

                </Columns>

            </asp:GridView>

        </div>

    </main>

</form>
</body>
</html>
