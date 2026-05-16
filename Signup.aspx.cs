using System;
using System.Text.RegularExpressions;

namespace HostelManagement
{
    public partial class Signup : System.Web.UI.Page
    {
        private readonly DAL _dal = new DAL();

        protected void btnSignup_Click(object sender, EventArgs e)
        {
            if (!Page.IsValid)
            {
                return;
            }

            try
            {
                string roleName = ValidateRole(ddlRole.SelectedValue);
                string studentCode = roleName == "Student" ? RequiredCode(txtStudentCode.Text, "Student code", 20) : null;
                _dal.SignupUser(RequiredName(txtFullName.Text, "Full name"), RequiredCode(txtUsername.Text, "Username", 50), RequiredPassword(txtPassword.Text), roleName, Email(txtEmail.Text), studentCode);
                lblMessage.CssClass = "message success";
                lblMessage.Text = "Signup successful. You can login now.";
            }
            catch (Exception ex)
            {
                lblMessage.CssClass = "message error";
                lblMessage.Text = ex.Message;
            }
        }

        private static string RequiredName(string value, string label)
        {
            string result = Required(value, label, 100);
            if (!Regex.IsMatch(result, @"^[\p{L}\p{M} .'-]+$"))
            {
                throw new ApplicationException(label + " contains invalid characters.");
            }
            return result;
        }

        private static string RequiredCode(string value, string label, int maxLength)
        {
            string result = Required(value, label, maxLength);
            if (!Regex.IsMatch(result, @"^[A-Za-z0-9][A-Za-z0-9 _.-]*$"))
            {
                throw new ApplicationException(label + " contains invalid characters.");
            }
            return result;
        }

        private static string RequiredPassword(string value)
        {
            string result = Required(value, "Password", 255);
            if (result.Length < 6)
            {
                throw new ApplicationException("Password must be at least 6 characters.");
            }
            return result;
        }

        private static string Email(string value)
        {
            string result = Required(value, "Email", 120);
            if (!Regex.IsMatch(result, @"^[^@\s]+@[^@\s]+\.[^@\s]+$"))
            {
                throw new ApplicationException("Enter a valid email.");
            }
            return result;
        }

        private static string ValidateRole(string value)
        {
            string role = Required(value, "Role", 30);
            switch (role)
            {
                case "Student":
                case "Admin":
                case "Warden":
                case "Payment Clerk":
                case "Mess Staff":
                    return role;
                default:
                    throw new ApplicationException("Invalid role selected.");
            }
        }

        private static string Required(string value, string label, int maxLength)
        {
            if (string.IsNullOrWhiteSpace(value))
            {
                throw new ApplicationException(label + " is required.");
            }
            string result = value.Trim();
            if (result.Length > maxLength)
            {
                throw new ApplicationException(label + " cannot exceed " + maxLength + " characters.");
            }
            return result;
        }
    }
}
