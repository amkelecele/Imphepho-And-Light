using Microsoft.AspNet.Identity;
using Microsoft.AspNet.Identity.Owin;
using Owin;
using System;
using System.Web;
using System.Web.UI;
using WebApplication8.Models;

namespace WebApplication8.Account
{
    public partial class Login : Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            RegisterHyperLink.NavigateUrl = "Register";
            // Enable this once you have account confirmation enabled for password reset functionality
            //ForgotPasswordHyperLink.NavigateUrl = "Forgot";
            var returnUrl = HttpUtility.UrlEncode(Request.QueryString["ReturnUrl"]);
            if (!String.IsNullOrEmpty(returnUrl))
            {
                RegisterHyperLink.NavigateUrl += "?ReturnUrl=" + returnUrl;
            }
        }

        protected void LogIn(object sender, EventArgs e)
        {
            if (IsValid)
            {
                // Validate the user password
                var manager = Context.GetOwinContext().GetUserManager<ApplicationUserManager>();
                var signinManager = Context.GetOwinContext().GetUserManager<ApplicationSignInManager>();

                // This doen't count login failures towards account lockout
                // To enable password failures to trigger lockout, change to shouldLockout: true
                var result = signinManager.PasswordSignIn(Email.Text, Password.Text, RememberMe.Checked, shouldLockout: false);

                switch (result)
                {
                    case SignInStatus.Success:
                        {

                            string returnUrl = Request.QueryString["ReturnUrl"];

                            // Administrators go to the admin dashboard by default.
                            if (Context.User.IsInRole("Admin"))
                            {
                                if (!string.IsNullOrEmpty(returnUrl) &&
                                    returnUrl.StartsWith("~/") &&
                                    !returnUrl.StartsWith("~//") &&
                                    !returnUrl.StartsWith("~/Account/"))
                                {
                                    Response.Redirect(returnUrl);
                                }
                                else
                                {
                                    Response.Redirect("~/AdminDashboard.aspx");
                                }
                            }
                            else
                            {
                                // Customers retain the normal ReturnUrl behaviour.
                                if (!string.IsNullOrEmpty(returnUrl) &&
                                    returnUrl.StartsWith("~/") &&
                                    !returnUrl.StartsWith("~//"))
                                {
                                    Response.Redirect(returnUrl);
                                }
                                else
                                {
                                    Response.Redirect("~/Products.aspx");
                                }
                            }


                            break;
                        }
                    case SignInStatus.LockedOut:
                        Response.Redirect("/Account/Lockout");
                        break;
                    case SignInStatus.RequiresVerification:
                        Response.Redirect(String.Format("/Account/TwoFactorAuthenticationSignIn?ReturnUrl={0}&RememberMe={1}", 
                                                        Request.QueryString["ReturnUrl"],
                                                        RememberMe.Checked),
                                          true);
                        break;
                    case SignInStatus.Failure:
                    default:
                        FailureText.Text = "Invalid login attempt";
                        ErrorMessage.Visible = true;
                        break;
                }
            }
        }
    }
}