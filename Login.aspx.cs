using System;
using System.Data;

namespace HostelManagement
{
    public partial class Login : System.Web.UI.Page
    {
        private readonly DAL _dal = new DAL();

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack && Session["UserId"] != null)
            {
                Response.Redirect("Dashboard.aspx");
            }
        }

        protected void btnLogin_Click(object sender, EventArgs e)
        {
            if (!Page.IsValid)
            {
                return;
            }

            try
            {
                string username = Required(txtUsername.Text, "Username");
                string password = Required(txtPassword.Text, "Password");
                string roleName = ValidateRole(ddlRole.SelectedValue);
                DataRow user = _dal.LoginUser(username, password, roleName);
                if (user == null)
                {
                    lblMessage.Text = "Invalid credentials or inactive account.";
                    return;
                }

                Session["UserId"] = user["UserId"].ToString();
                Session["FullName"] = user["FullName"].ToString();
                Session["Username"] = user["Username"].ToString();
                Session["RoleName"] = user["RoleName"].ToString();
                Session["StudentCode"] = user["StudentCode"] == DBNull.Value ? string.Empty : user["StudentCode"].ToString();
                Response.Redirect("Dashboard.aspx");
            }
            catch (Exception ex)
            {
                lblMessage.Text = ex.Message;
            }
        }

        private static string Required(string value, string label)
        {
            if (string.IsNullOrWhiteSpace(value))
            {
                throw new ApplicationException(label + " is required.");
            }
            return value.Trim();
        }

        private static string ValidateRole(string value)
        {
            string role = Required(value, "Role");
            switch (role)
            {
                case "Admin":
                case "Warden":
                case "Student":
                case "Payment Clerk":
                case "Mess Staff":
                    return role;
                default:
                    throw new ApplicationException("Invalid role selected.");
            }
        }
    }
}
