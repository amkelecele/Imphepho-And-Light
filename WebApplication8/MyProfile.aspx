
<%@ Page Language="C#" AutoEventWireup="true"
    CodeBehind="MyProfile.aspx.cs"
    Inherits="WebApplication8.MyProfile" %>
<!DOCTYPE html>
<html lang="en">
<head runat="server">
    <meta charset="utf-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1" />
    <title>My Profile | Impepho & Light</title>

    <link href="Content.css" rel="stylesheet" />

    <style>
        body {
            margin: 0;
            background: #f8f7f2;
            color: #29392f;
            font-family: Arial, Helvetica, sans-serif;
        }

        .profile-container {
            max-width: 850px;
            margin: 40px auto;
            padding: 0 20px;
        }

        .profile-heading {
            margin-bottom: 25px;
        }

        .profile-heading h1 {
            color: #294d38;
            margin-bottom: 8px;
        }

        .profile-heading p {
            color: #777;
            margin: 0;
        }

        .profile-card {
            background: white;
            border: 1px solid #e9e5db;
            border-radius: 10px;
            padding: 30px;
            margin-bottom: 22px;
        }

        .profile-card h2 {
            color: #294d38;
            font-size: 19px;
            margin: 0 0 22px;
        }

        .form-group {
            margin-bottom: 18px;
        }

        .form-group label {
            display: block;
            font-size: 14px;
            font-weight: bold;
            margin-bottom: 8px;
            color: #46564b;
        }

        .form-control {
            width: 100%;
            box-sizing: border-box;
            padding: 12px;
            border: 1px solid #dcded7;
            border-radius: 6px;
            font-size: 14px;
            outline: none;
        }

        .form-control:focus {
            border-color: #557b5d;
        }

        .form-note {
            color: #888;
            font-size: 12px;
            margin-top: 6px;
        }

        .profile-button {
            background: #31563d;
            color: white;
            border: none;
            border-radius: 6px;
            padding: 13px 24px;
            font-size: 14px;
            cursor: pointer;
        }

        .profile-button:hover {
            background: #3b6548;
        }

        .profile-message {
            display: block;
            margin-bottom: 18px;
            font-size: 14px;
        }

        .success-message {
            color: #315f3c;
        }

        .error-message {
            color: #b42318;
        }

        @media (max-width: 600px) {
            .profile-container {
                margin: 25px auto;
                padding: 0 15px;
            }

            .profile-card {
                padding: 20px;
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
            <a href="Products.aspx">Shop</a>
            <a href="MyOrders.aspx">My Orders</a>
            <a href="MyProfile.aspx" class="active">My Profile</a>
            <a href="Basket.aspx">Basket</a>
            <a href="Logout.aspx">Log out</a>
        </div>
    </nav>
    <main class="profile-container">

        <div class="profile-heading">
            <h1>My Profile</h1>
            <p>Manage your personal information and delivery details.</p>
        </div>
        <asp:Label ID="lblMessage"
            runat="server"
            CssClass="profile-message"
            EnableViewState="false" />
        <!-- Account information -->
        <section class="profile-card">
            <h2>Account Information</h2>

            <div class="form-group">
                <label>Email Address</label>
                <asp:TextBox ID="txtEmail"
                    runat="server"
                    TextMode="Email"
                    CssClass="form-control"
                    MaxLength="256" />
            </div>
            <div class="form-group">
                <label>Phone Number</label>
                <asp:TextBox ID="txtPhone"
                    runat="server"
                    TextMode="Phone"
                    CssClass="form-control"
                    MaxLength="20" />
            </div>
        </section>
        <!-- Personal information -->
        <section class="profile-card">
            <h2>Personal Information</h2>
            <div class="form-group">
                <label>Full Name</label>
                <asp:TextBox ID="txtFullName"
                    runat="server"
                    CssClass="form-control"
                    MaxLength="150" />
            </div>
        </section>
        <!-- Delivery information -->
        <section class="profile-card">
            <h2>Saved Delivery Address</h2>

            <div class="form-group">
                <label>Street Address</label>
                <asp:TextBox ID="txtAddress"
                    runat="server"
                    CssClass="form-control"
                    MaxLength="300" />
            </div>

            <div class="form-group">
                <label>City</label>
                <asp:TextBox ID="txtCity"
                    runat="server"
                    CssClass="form-control"
                    MaxLength="100" />
            </div>

            <div class="form-group">
                <label>Postal Code</label>
                <asp:TextBox ID="txtPostalCode"
                    runat="server"
                    CssClass="form-control"
                    MaxLength="10" />
            </div>

            <p class="form-note">
                Your saved delivery address can be used to speed up future checkouts.
            </p>
        </section>
        <asp:Button ID="btnSaveProfile"
            runat="server"
            Text="Save Changes"
            CssClass="profile-button"
            OnClick="btnSaveProfile_Click" />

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
