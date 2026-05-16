<%@ Page Title="Login" Language="C#" MasterPageFile="~/Site.master" AutoEventWireup="true" CodeFile="Login.aspx.cs" Inherits="HostelManagement.Login" %>
<asp:Content ID="HeadContent" ContentPlaceHolderID="HeadContent" runat="server"></asp:Content>
<asp:Content ID="MainContent" ContentPlaceHolderID="MainContent" runat="server">
    <main class="auth-shell">
        <section class="auth-card">
            <h1>Login</h1>
            <p class="muted">Enter your hostel system credentials.</p>
            <asp:ValidationSummary ID="vsLogin" runat="server" CssClass="error-box" />
            <asp:Label ID="lblMessage" runat="server" CssClass="message error" />
            <label>Username</label>
            <asp:TextBox ID="txtUsername" runat="server" CssClass="input" />
            <asp:RequiredFieldValidator runat="server" ControlToValidate="txtUsername" ErrorMessage="Username is required." CssClass="field-error" Display="Dynamic" />
            <label>Password</label>
            <asp:TextBox ID="txtPassword" runat="server" TextMode="Password" CssClass="input" />
            <asp:RequiredFieldValidator runat="server" ControlToValidate="txtPassword" ErrorMessage="Password is required." CssClass="field-error" Display="Dynamic" />
            <label>Role</label>
            <asp:DropDownList ID="ddlRole" runat="server" CssClass="input">
                <asp:ListItem>Admin</asp:ListItem>
                <asp:ListItem>Warden</asp:ListItem>
                <asp:ListItem>Student</asp:ListItem>
                <asp:ListItem>Payment Clerk</asp:ListItem>
                <asp:ListItem>Mess Staff</asp:ListItem>
            </asp:DropDownList>
            <asp:Button ID="btnLogin" runat="server" Text="Login" CssClass="btn primary full" OnClick="btnLogin_Click" />
            <p class="auth-link">New user? <a href="Signup.aspx">Create account</a></p>
        </section>
    </main>
</asp:Content>
