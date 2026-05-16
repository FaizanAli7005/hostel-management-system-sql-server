<%@ Page Title="Signup" Language="C#" MasterPageFile="~/Site.master" AutoEventWireup="true" CodeFile="Signup.aspx.cs" Inherits="HostelManagement.Signup" %>
<asp:Content ID="MainContent" ContentPlaceHolderID="MainContent" runat="server">
    <main class="auth-shell">
        <section class="auth-card wide">
            <h1>Signup</h1>
            <p class="muted">Create a hostel management account. Admin can later activate/deactivate users.</p>
            <asp:ValidationSummary ID="vsSignup" runat="server" CssClass="error-box" />
            <asp:Label ID="lblMessage" runat="server" CssClass="message" />
            <div class="form-grid">
                <div>
                    <label>Full name</label>
                    <asp:TextBox ID="txtFullName" runat="server" CssClass="input" />
                    <asp:RequiredFieldValidator runat="server" ControlToValidate="txtFullName" ErrorMessage="Full name is required." CssClass="field-error" Display="Dynamic" />
                </div>
                <div>
                    <label>Username</label>
                    <asp:TextBox ID="txtUsername" runat="server" CssClass="input" />
                    <asp:RequiredFieldValidator runat="server" ControlToValidate="txtUsername" ErrorMessage="Username is required." CssClass="field-error" Display="Dynamic" />
                </div>
                <div>
                    <label>Email</label>
                    <asp:TextBox ID="txtEmail" runat="server" TextMode="Email" CssClass="input" />
                    <asp:RequiredFieldValidator runat="server" ControlToValidate="txtEmail" ErrorMessage="Email is required." CssClass="field-error" Display="Dynamic" />
                    <asp:RegularExpressionValidator runat="server" ControlToValidate="txtEmail" ErrorMessage="Enter a valid email." CssClass="field-error" Display="Dynamic" ValidationExpression="^[^@\s]+@[^@\s]+\.[^@\s]+$" />
                </div>
                <div class="student-code-field">
                    <label>Student code</label>
                    <asp:TextBox ID="txtStudentCode" runat="server" CssClass="input" />
                </div>
                <div>
                    <label>Password</label>
                    <asp:TextBox ID="txtPassword" runat="server" TextMode="Password" CssClass="input" />
                    <asp:RequiredFieldValidator runat="server" ControlToValidate="txtPassword" ErrorMessage="Password is required." CssClass="field-error" Display="Dynamic" />
                    <asp:RegularExpressionValidator runat="server" ControlToValidate="txtPassword" ErrorMessage="Password must be at least 6 characters." CssClass="field-error" Display="Dynamic" ValidationExpression="^.{6,}$" />
                </div>
                <div>
                    <label>Role</label>
                    <asp:DropDownList ID="ddlRole" runat="server" CssClass="input student-role-select">
                        <asp:ListItem>Student</asp:ListItem>
                        <asp:ListItem>Admin</asp:ListItem>
                        <asp:ListItem>Warden</asp:ListItem>
                        <asp:ListItem>Payment Clerk</asp:ListItem>
                        <asp:ListItem>Mess Staff</asp:ListItem>
                    </asp:DropDownList>
                </div>
            </div>
            <asp:Button ID="btnSignup" runat="server" Text="Create account" CssClass="btn primary" OnClick="btnSignup_Click" />
            <a class="btn ghost" href="Login.aspx">Back to login</a>
        </section>
    </main>
</asp:Content>
