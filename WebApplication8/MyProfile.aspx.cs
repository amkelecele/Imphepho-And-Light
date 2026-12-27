
using Microsoft.AspNet.Identity;
using Microsoft.AspNet.Identity.Owin;
using System;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;
using System.Web;
using System.Web.UI;
using WebApplication8.Models;

namespace WebApplication8
{
    public partial class MyProfile : Page
    {
        private string ConnectionString
        {
            get
            {
                return ConfigurationManager
                    .ConnectionStrings["StoreConnection"]
                    .ConnectionString;
            }
        }

        protected void Page_Load(object sender, EventArgs e)
        {
            if (Context.User == null ||
                !Context.User.Identity.IsAuthenticated)
            {
                Response.Redirect(
                    "~/Account/Login.aspx?ReturnUrl=~/MyProfile.aspx",
                    true);
                return;
            }

            if (!IsPostBack)
            {
                LoadProfile();
            }
        }

        private void LoadProfile()
        {
            var manager =
                Context.GetOwinContext()
                    .GetUserManager<ApplicationUserManager>();

            var user = manager.FindById(
                Context.User.Identity.GetUserId());

            if (user == null)
                return;

            txtEmail.Text = user.Email;
            txtPhone.Text = user.PhoneNumber;

            string query = @"
                SELECT FullName, DeliveryAddress, City, PostalCode
                FROM CustomerProfiles
                WHERE UserID = @UserID;";

            using (SqlConnection connection =
                new SqlConnection(ConnectionString))
            using (SqlCommand command =
                new SqlCommand(query, connection))
            {
                command.Parameters.Add("@UserID",
                    SqlDbType.NVarChar, 128).Value = user.Id;

                connection.Open();

                using (SqlDataReader reader = command.ExecuteReader())
                {
                    if (reader.Read())
                    {
                        txtFullName.Text =
                            Convert.ToString(reader["FullName"]);

                        txtAddress.Text =
                            Convert.ToString(reader["DeliveryAddress"]);

                        txtCity.Text =
                            Convert.ToString(reader["City"]);

                        txtPostalCode.Text =
                            Convert.ToString(reader["PostalCode"]);
                    }
                }
            }
        }

        protected void btnSaveProfile_Click(object sender, EventArgs e)
        {
            string email = txtEmail.Text.Trim();
            string phone = txtPhone.Text.Trim();
            string fullName = txtFullName.Text.Trim();
            string address = txtAddress.Text.Trim();
            string city = txtCity.Text.Trim();
            string postalCode = txtPostalCode.Text.Trim();

            if (string.IsNullOrWhiteSpace(email))
            {
                ShowMessage("Email address is required.", false);
                return;
            }

            if (fullName.Length > 150 ||
                address.Length > 300 ||
                city.Length > 100 ||
                postalCode.Length > 10 ||
                phone.Length > 20)
            {
                ShowMessage("One or more fields exceed the allowed length.", false);
                return;
            }

            var manager =
                Context.GetOwinContext()
                    .GetUserManager<ApplicationUserManager>();

            string userID = Context.User.Identity.GetUserId();

            var user = manager.FindById(userID);

            if (user == null)
            {
                ShowMessage("Your account could not be found.", false);
                return;
            }

            // Check whether another account already uses this email.
            var existingUser = manager.FindByEmail(email);

            if (existingUser != null && existingUser.Id != userID)
            {
                ShowMessage("That email address is already in use.", false);
                return;
            }

            // Update Identity account information.
            user.Email = email;
            user.UserName = email;
            user.PhoneNumber = phone;

            var identityResult = manager.Update(user);

            if (!identityResult.Succeeded)
            {
                ShowMessage(
                    string.Join(" ", identityResult.Errors),
                    false);
                return;
            }

            // Insert or update the customer's profile.
            string profileQuery = @"
                IF EXISTS (
                    SELECT 1
                    FROM CustomerProfiles
                    WHERE UserID = @UserID
                )
                BEGIN
                    UPDATE CustomerProfiles
                    SET FullName = @FullName,
                        DeliveryAddress = @Address,
                        City = @City,
                        PostalCode = @PostalCode
                    WHERE UserID = @UserID;
                END
                ELSE
                BEGIN
                    INSERT INTO CustomerProfiles
                    (
                        UserID,
                        FullName,
                        DeliveryAddress,
                        City,
                        PostalCode
                    )
                    VALUES
                    (
                        @UserID,
                        @FullName,
                        @Address,
                        @City,
                        @PostalCode
                    );
                END;";

            using (SqlConnection connection =
                new SqlConnection(ConnectionString))
            using (SqlCommand command =
                new SqlCommand(profileQuery, connection))
            {
                command.Parameters.Add("@UserID",
                    SqlDbType.NVarChar, 128).Value = userID;

                command.Parameters.Add("@FullName",
                    SqlDbType.NVarChar, 150).Value =
                    (object)fullName ?? DBNull.Value;

                command.Parameters.Add("@Address",
                    SqlDbType.NVarChar, 300).Value =
                    (object)address ?? DBNull.Value;

                command.Parameters.Add("@City",
                    SqlDbType.NVarChar, 100).Value =
                    (object)city ?? DBNull.Value;

                command.Parameters.Add("@PostalCode",
                    SqlDbType.NVarChar, 10).Value =
                    (object)postalCode ?? DBNull.Value;

                connection.Open();
                command.ExecuteNonQuery();
            }

            ShowMessage("Your profile has been updated successfully.", true);
        }

        private void ShowMessage(string message, bool success)
        {
            lblMessage.Text = Server.HtmlEncode(message);
            lblMessage.CssClass = success
                ? "profile-message success-message"
                : "profile-message error-message";
        }
    }
}
