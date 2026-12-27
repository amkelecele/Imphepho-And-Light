
<%@ Page Title="Register" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="Register.aspx.cs" Inherits="WebApplication8.Account.Register" %>

<asp:Content runat="server" ID="BodyContent" ContentPlaceHolderID="MainContent">

    <style>
        .register-page {
            max-width: 440px;
            margin: 40px auto;
            padding: 30px 24px;
            background: #fffaf3;
            border: 1px solid #eadcc8;
            border-radius: 16px;
            box-shadow: 0 8px 24px rgba(50, 30, 10, 0.08);
        }

        .register-heading {
            text-align: center;
            margin-bottom: 28px;
        }

        .register-heading h2 {
            color: #4b3024;
            font-size: 28px;
            margin-bottom: 8px;
        }

        .register-heading p {
            color: #806b5c;
            font-size: 15px;
        }

        .register-field {
            margin-bottom: 18px;
        }

        .register-field label {
            display: block;
            color: #4b3024;
            font-weight: 600;
            margin-bottom: 8px;
        }

        .register-input {
            width: 100%;
            box-sizing: border-box;
            padding: 13px 14px;
            border: 1px solid #d8c6b2;
            border-radius: 9px;
            font-size: 16px;
            background: white;
        }

        .register-input:focus {
            outline: 2px solid #a87948;
            border-color: #a87948;
        }

        .register-button {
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

        .register-button:hover {
            background: #744b35;
        }

        .register-error {
            display: block;
            color: #a12b2b;
            margin-top: 6px;
        }

        .register-message {
            color: #a12b2b;
            margin-bottom: 16px;
        }

        .register-links {
            text-align: center;
            margin-top: 22px;
            color: #806b5c;
        }

        .register-links a {
            color: #70462e;
            font-weight: 600;
        }

        @media (max-width: 600px) {
            .register-page {
                margin: 20px 12px;
                padding: 24px 18px;
            }

            .register-heading h2 {
                font-size: 25px;
            }
        }
    </style>

    <div class="register-page">

        <div class="register-heading">
            <h2>Create an account</h2>
            <p>Join Impepho &amp; Light</p>
        </div>

        <asp:Literal runat="server"
    ID="ErrorMessage" />

        <div class="register-field">

            <asp:Label runat="server"
                AssociatedControlID="Email">
                Email address
            </asp:Label>

            <asp:TextBox runat="server"
                ID="Email"
                TextMode="Email"
                CssClass="register-input"
                placeholder="you@example.com" />

            <asp:RequiredFieldValidator runat="server"
                ControlToValidate="Email"
                CssClass="register-error"
                Display="Dynamic"
                ErrorMessage="Please enter your email address." />

        </div>

        <div class="register-field">

            <asp:Label runat="server"
                AssociatedControlID="Password">
                Password
            </asp:Label>

            <asp:TextBox runat="server"
                ID="Password"
                TextMode="Password"
                CssClass="register-input"
                placeholder="Create a password" />

            <asp:RequiredFieldValidator runat="server"
                ControlToValidate="Password"
                CssClass="register-error"
                Display="Dynamic"
                ErrorMessage="Please enter a password." />

        </div>

        <div class="register-field">

            <asp:Label runat="server"
                AssociatedControlID="ConfirmPassword">
                Confirm password
            </asp:Label>

            <asp:TextBox runat="server"
                ID="ConfirmPassword"
                TextMode="Password"
                CssClass="register-input"
                placeholder="Enter your password again" />

            <asp:RequiredFieldValidator runat="server"
                ControlToValidate="ConfirmPassword"
                CssClass="register-error"
                Display="Dynamic"
                ErrorMessage="Please confirm your password." />

            <asp:CompareValidator runat="server"
                ControlToCompare="Password"
                ControlToValidate="ConfirmPassword"
                CssClass="register-error"
                Display="Dynamic"
                ErrorMessage="The passwords do not match." />

        </div>

        <asp:Button runat="server"
            OnClick="CreateUser_Click"
            Text="Create account"
            CssClass="register-button" />

        <div class="register-links">
            <p>Already have an account?</p>

            <a href="Login.aspx">Log in</a>

            <p style="margin-top: 18px;">
                <a href="../Products.aspx">← Back to catalogue</a>
            </p>
        </div>

    </div>

</asp:Content>
