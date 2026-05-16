using System;

namespace HostelManagement
{
    public partial class SiteMaster : System.Web.UI.MasterPage
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                object username = Session["Username"];
                object role = Session["RoleName"];
                lblUser.Text = username == null ? "Guest" : username + " - " + role;
                btnLogout.Visible = username != null;
            }
        }

        protected void btnLogout_Click(object sender, EventArgs e)
        {
            Session.Clear();
            Response.Redirect("Login.aspx");
        }
    }
}
