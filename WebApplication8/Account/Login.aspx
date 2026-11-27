<%@ Page Title="Log in" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="Login.aspx.cs" Inherits="WebApplication8.Account.Login" Async="true" %>

<%@ Register Src="~/Account/OpenAuthProviders.ascx" TagPrefix="uc" TagName="OpenAuthProviders" %>


<asp:Content runat="server" ID="BodyContent" ContentPlaceHolderID="MainContent">

    <style>
        .login-page {
            max-width: 440px;
            margin: 40px auto;
            padding: 30px 24px;
            background: #fffaf3;
            border: 1px solid #eadcc8;
            border-radius: 16px;
            box-shadow: 0 8px 24px rgba(50, 30, 10, 0.08);
        }

        .login-heading {
            text-align: center;
            margin-bottom: 28px;
        }

        .login-heading h2 {
            color: #4b3024;
            font-size: 28px;
            margin-bottom: 8px;
        }

        .login-heading p {
            color: #806b5c;
            font-size: 15px;
        }

        .login-field {
            margin-bottom: 18px;
        }

        .login-field label {
            display: block;
            color: #4b3024;
            font-weight: 600;
            margin-bottom: 8px;
        }

        .login-input {
            width: 100%;
            box-sizing: border-box;
            padding: 13px 14px;
            border: 1px solid #d8c6b2;
            border-radius: 9px;
            font-size: 16px;
            background: white;
        }

        .login-input:focus {
            outline: 2px solid #a87948;
            border-color: #a87948;
        }

        .login-remember {
            margin: 8px 0 22px;
            color: #6d5747;
        }

        .login-button {
            width: 100%;
            padding: 14px;
            border: none;
            border-radius: 9px;
            background: #5b3928;
            color: white;
            font-size: 16px;
            font-weight: 600;
            cursor: pointer;
        }

        .login-button:hover {
            background: #744b35;
        }

        .login-links {
            text-align: center;
            margin-top: 22px;
            color: #806b5c;
        }

        .login-links a {
            color: #70462e;
            font-weight: 600;
        }

        .login-error {
            display: block;
            color: #a12b2b;
            margin-bottom: 16px;
        }

        @media (max-width: 600px) {
            .login-page {
                margin: 20px 12px;
                padding: 24px 18px;
            }

            .login-heading h2 {
                font-size: 25px;
            }
        }
    </style>

    <div class="login-page">

        <div class="login-heading">
            <h2>Welcome back</h2>
            <p>Log in to Impepho &amp; Light</p>
        </div>

        <asp:PlaceHolder runat="server" ID="ErrorMessage" Visible="false">
            <asp:Literal runat="server" ID="FailureText" />
        </asp:PlaceHolder>

        <div class="login-field">
            <asp:Label runat="server"
                AssociatedControlID="Email">Email address</asp:Label>

            <asp:TextBox runat="server"
                ID="Email"
                TextMode="Email"
                CssClass="login-input"
                placeholder="you@example.com" />

            <asp:RequiredFieldValidator runat="server"
                ControlToValidate="Email"
                CssClass="login-error"
                ErrorMessage="Please enter your email address." />
        </div>

        <div class="login-field">
            <asp:Label runat="server"
                AssociatedControlID="Password">Password</asp:Label>

            <asp:TextBox runat="server"
                ID="Password"
                TextMode="Password"
                CssClass="login-input"
                placeholder="Enter your password" />

            <asp:RequiredFieldValidator runat="server"
                ControlToValidate="Password"
                CssClass="login-error"
                ErrorMessage="Please enter your password." />
        </div>

        <div class="login-remember">
            <asp:CheckBox runat="server" ID="RememberMe" />
            <asp:Label runat="server"
                AssociatedControlID="RememberMe">Remember me</asp:Label>
        </div>

        <asp:Button runat="server"
            OnClick="LogIn"
            Text="Log in"
            CssClass="login-button" />

        <div class="login-links">
            <p>Don't have an account?</p>
            <asp:HyperLink runat="server"
                ID="RegisterHyperLink"
                ViewStateMode="Disabled">Create an account</asp:HyperLink>

            <p style="margin-top: 18px;">
                <a href="../Products.aspx">← Back to catalogue</a>
            </p>
        </div>

    </div>

</asp:Content>
