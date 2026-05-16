<%@ Page Title="Dashboard" Language="C#" MasterPageFile="~/Site.master" AutoEventWireup="true" CodeFile="Dashboard.aspx.cs" Inherits="HostelManagement.Dashboard" %>
<asp:Content ID="MainContent" ContentPlaceHolderID="MainContent" runat="server">
    <div class="app-shell">
        <aside class="sidebar">
            <div class="role-box">
                <span>Logged in as</span>
                <strong><asp:Literal ID="litRole" runat="server" /></strong>
            </div>
            <asp:LinkButton ID="navProfile" runat="server" CssClass="nav-item" CommandArgument="profile" OnCommand="Navigate_Command" CausesValidation="false">Profile</asp:LinkButton>
            <asp:LinkButton ID="navNotices" runat="server" CssClass="nav-item" CommandArgument="notices" OnCommand="Navigate_Command" CausesValidation="false">Notices</asp:LinkButton>
            <asp:LinkButton ID="navUsers" runat="server" CssClass="nav-item" CommandArgument="users" OnCommand="Navigate_Command" CausesValidation="false">Manage Users</asp:LinkButton>
            <asp:LinkButton ID="navRooms" runat="server" CssClass="nav-item" CommandArgument="rooms" OnCommand="Navigate_Command" CausesValidation="false">Rooms</asp:LinkButton>
            <asp:LinkButton ID="navStudents" runat="server" CssClass="nav-item" CommandArgument="students" OnCommand="Navigate_Command" CausesValidation="false">Students</asp:LinkButton>
            <asp:LinkButton ID="navAllocations" runat="server" CssClass="nav-item" CommandArgument="allocations" OnCommand="Navigate_Command" CausesValidation="false">Allocations</asp:LinkButton>
            <asp:LinkButton ID="navComplaints" runat="server" CssClass="nav-item" CommandArgument="complaints" OnCommand="Navigate_Command" CausesValidation="false">Complaints</asp:LinkButton>
            <asp:LinkButton ID="navPayments" runat="server" CssClass="nav-item" CommandArgument="payments" OnCommand="Navigate_Command" CausesValidation="false">Payments</asp:LinkButton>
            <asp:LinkButton ID="navReports" runat="server" CssClass="nav-item" CommandArgument="reports" OnCommand="Navigate_Command" CausesValidation="false">Reports</asp:LinkButton>
            <asp:LinkButton ID="navMess" runat="server" CssClass="nav-item" CommandArgument="mess" OnCommand="Navigate_Command" CausesValidation="false">Mess</asp:LinkButton>
        </aside>

        <main class="main">
            <asp:Label ID="lblStatus" runat="server" CssClass="message" />
            <asp:MultiView ID="views" runat="server">
                <asp:View ID="viewProfile" runat="server">
                    <h1>Profile</h1>
                    <section class="section">
                        <div class="stat-grid">
                            <div class="stat"><span>Name</span><strong><asp:Literal ID="litName" runat="server" /></strong></div>
                            <div class="stat"><span>Username</span><strong><asp:Literal ID="litUsername" runat="server" /></strong></div>
                            <div class="stat"><span>Role</span><strong><asp:Literal ID="litProfileRole" runat="server" /></strong></div>
                            <div class="stat"><span>Student Code</span><strong><asp:Literal ID="litStudentCode" runat="server" /></strong></div>
                        </div>
                    </section>
                    <section class="section">
                        <h2>Welcome</h2>
                        <p class="muted">Use the navigation menu to access the hostel services available for your role.</p>
                    </section>
                </asp:View>

                <asp:View ID="viewNotices" runat="server">
                    <h1><asp:Literal ID="litNoticesTitle" runat="server" /></h1>
                    <section id="sectionNoticeForm" runat="server" class="section">
                        <h2>Post New Notice</h2>
                        <div class="form-grid">
                            <asp:TextBox ID="txtNoticeTitle" runat="server" CssClass="input" placeholder="Notice title" />
                            <asp:DropDownList ID="ddlNoticeCategory" runat="server" CssClass="input">
                                <asp:ListItem>General</asp:ListItem><asp:ListItem>Finance</asp:ListItem><asp:ListItem>Maintenance</asp:ListItem><asp:ListItem>Event</asp:ListItem><asp:ListItem>Mess</asp:ListItem>
                            </asp:DropDownList>
                            <asp:TextBox ID="txtNoticeDate" runat="server" CssClass="input" TextMode="Date" />
                            <asp:CheckBox ID="chkNoticeImportant" runat="server" Text=" Important" />
                        </div>
                        <asp:TextBox ID="txtNoticeContent" runat="server" CssClass="input textarea" TextMode="MultiLine" placeholder="Notice content" />
                        <asp:Button ID="btnCreateNotice" runat="server" Text="Post Notice" CssClass="btn primary" OnClick="btnCreateNotice_Click" />
                    </section>
                    <section class="section">
                        <h2>All Notices</h2>
                        <asp:GridView ID="gvNotices" runat="server" CssClass="grid" AutoGenerateColumns="false" DataKeyNames="NoticeId" OnRowCommand="gvNotices_RowCommand">
                            <Columns>
                                <asp:BoundField DataField="NoticeId" HeaderText="ID" />
                                <asp:BoundField DataField="Title" HeaderText="Title" />
                                <asp:BoundField DataField="Category" HeaderText="Category" />
                                <asp:TemplateField HeaderText="Priority"><ItemTemplate><span class='<%# Convert.ToBoolean(Eval("Important")) ? "badge important" : "badge" %>'><%# Convert.ToBoolean(Eval("Important")) ? "Important" : "Normal" %></span></ItemTemplate></asp:TemplateField>
                                <asp:BoundField DataField="NoticeDate" HeaderText="Date" DataFormatString="{0:yyyy-MM-dd}" />
                                <asp:BoundField DataField="Author" HeaderText="Author" />
                                <asp:BoundField DataField="Status" HeaderText="Status" />
                                <asp:TemplateField HeaderText="Action"><ItemTemplate><asp:LinkButton runat="server" CommandName="DeleteNotice" CommandArgument='<%# Eval("NoticeId") %>' CssClass="mini danger" CausesValidation="false">Deactivate</asp:LinkButton></ItemTemplate></asp:TemplateField>
                            </Columns>
                        </asp:GridView>
                    </section>
                </asp:View>

                <asp:View ID="viewUsers" runat="server">
                    <h1>Manage Users</h1>
                    <section class="section">
                        <h2>Add User</h2>
                        <div class="form-grid">
                            <asp:TextBox ID="txtUserName" runat="server" CssClass="input" placeholder="Full name" />
                            <asp:TextBox ID="txtUserUsername" runat="server" CssClass="input" placeholder="Username" />
                            <asp:TextBox ID="txtUserPassword" runat="server" CssClass="input" TextMode="Password" placeholder="Password" />
                            <asp:TextBox ID="txtUserEmail" runat="server" CssClass="input" TextMode="Email" placeholder="Email" />
                            <div class="student-code-field">
                                <asp:TextBox ID="txtUserStudentCode" runat="server" CssClass="input" placeholder="Student code" />
                            </div>
                            <asp:DropDownList ID="ddlUserRole" runat="server" CssClass="input student-role-select">
                                <asp:ListItem>Student</asp:ListItem><asp:ListItem>Admin</asp:ListItem><asp:ListItem>Warden</asp:ListItem><asp:ListItem>Payment Clerk</asp:ListItem><asp:ListItem>Mess Staff</asp:ListItem>
                            </asp:DropDownList>
                        </div>
                        <asp:Button ID="btnCreateUser" runat="server" Text="Add User" CssClass="btn primary" OnClick="btnCreateUser_Click" />
                    </section>
                    <section class="section">
                        <h2>User Directory</h2>
                        <asp:GridView ID="gvUsers" runat="server" CssClass="grid" AutoGenerateColumns="true" OnRowCommand="gvUsers_RowCommand">
                            <Columns><asp:TemplateField HeaderText="Action"><ItemTemplate><asp:LinkButton runat="server" CommandName="ToggleUser" CommandArgument='<%# Eval("UserId") %>' CssClass="mini" CausesValidation="false">Toggle</asp:LinkButton></ItemTemplate></asp:TemplateField></Columns>
                        </asp:GridView>
                    </section>
                </asp:View>

                <asp:View ID="viewRooms" runat="server">
                    <h1>Manage Rooms</h1>
                    <section class="section">
                        <h2>Add Room</h2>
                        <div class="form-grid">
                            <asp:TextBox ID="txtRoomNumber" runat="server" CssClass="input" placeholder="Room number e.g. A-101" />
                            <asp:TextBox ID="txtRoomBlock" runat="server" CssClass="input" placeholder="Block" />
                            <asp:TextBox ID="txtRoomType" runat="server" CssClass="input" placeholder="Type" />
                            <asp:TextBox ID="txtRoomCapacity" runat="server" CssClass="input" TextMode="Number" placeholder="Capacity" />
                        </div>
                        <asp:Button ID="btnCreateRoom" runat="server" Text="Add Room" CssClass="btn primary" OnClick="btnCreateRoom_Click" />
                    </section>
                    <section class="section">
                        <h2>Rooms</h2>
                        <asp:GridView ID="gvRooms" runat="server" CssClass="grid" AutoGenerateColumns="true" OnRowCommand="gvRooms_RowCommand">
                            <Columns><asp:TemplateField HeaderText="Action"><ItemTemplate><asp:LinkButton runat="server" CommandName="DeleteRoom" CommandArgument='<%# Eval("RoomId") %>' CssClass="mini danger" CausesValidation="false">Delete</asp:LinkButton></ItemTemplate></asp:TemplateField></Columns>
                        </asp:GridView>
                    </section>
                </asp:View>

                <asp:View ID="viewStudents" runat="server">
                    <h1>Student Directory</h1>
                    <section id="sectionStudentForm" runat="server" class="section">
                        <h2>Add Student</h2>
                        <div class="form-grid">
                            <asp:TextBox ID="txtStudentCode" runat="server" CssClass="input" placeholder="STU006" />
                            <asp:TextBox ID="txtStudentName" runat="server" CssClass="input" placeholder="Student name" />
                            <asp:TextBox ID="txtCourse" runat="server" CssClass="input" placeholder="Course" />
                            <asp:TextBox ID="txtStudyYear" runat="server" CssClass="input" placeholder="Year" />
                            <asp:TextBox ID="txtPhone" runat="server" CssClass="input" placeholder="Phone" />
                            <asp:TextBox ID="txtStudentEmail" runat="server" CssClass="input" TextMode="Email" placeholder="Email" />
                            <asp:TextBox ID="txtJoinDate" runat="server" CssClass="input" TextMode="Date" />
                        </div>
                        <asp:Button ID="btnCreateStudent" runat="server" Text="Add Student" CssClass="btn primary" OnClick="btnCreateStudent_Click" />
                    </section>
                    <section class="section"><h2>Students</h2><asp:GridView ID="gvStudents" runat="server" CssClass="grid" AutoGenerateColumns="true" /></section>
                </asp:View>

                <asp:View ID="viewAllocations" runat="server">
                    <h1>Room Allocation</h1>
                    <section class="section">
                        <h2>Allocate Room</h2>
                        <div class="form-grid">
                            <asp:TextBox ID="txtAllocStudentCode" runat="server" CssClass="input" placeholder="Student code" />
                            <asp:TextBox ID="txtAllocRoomNumber" runat="server" CssClass="input" placeholder="Room number" />
                            <asp:TextBox ID="txtAllocDate" runat="server" CssClass="input" TextMode="Date" />
                        </div>
                        <asp:Button ID="btnAllocate" runat="server" Text="Allocate" CssClass="btn primary" OnClick="btnAllocate_Click" />
                    </section>
                    <section class="section">
                        <h2>Allocations and Deallocation</h2>
                        <asp:TextBox ID="txtDeallocReason" runat="server" CssClass="input compact" placeholder="Reason for deallocation" />
                        <asp:GridView ID="gvAllocations" runat="server" CssClass="grid" AutoGenerateColumns="true" OnRowCommand="gvAllocations_RowCommand">
                            <Columns><asp:TemplateField HeaderText="Action"><ItemTemplate><asp:LinkButton runat="server" CommandName="Deallocate" CommandArgument='<%# Eval("AllocationId") %>' CssClass="mini danger" CausesValidation="false">Deallocate</asp:LinkButton></ItemTemplate></asp:TemplateField></Columns>
                        </asp:GridView>
                    </section>
                </asp:View>

                <asp:View ID="viewComplaints" runat="server">
                    <h1>Complaints</h1>
                    <section id="sectionComplaintForm" runat="server" class="section">
                        <h2>Submit Complaint</h2>
                        <div class="form-grid">
                            <asp:TextBox ID="txtComplaintStudentCode" runat="server" CssClass="input" placeholder="Student code" />
                            <asp:TextBox ID="txtComplaintType" runat="server" CssClass="input" placeholder="Type" />
                            <asp:DropDownList ID="ddlComplaintPriority" runat="server" CssClass="input"><asp:ListItem>Medium</asp:ListItem><asp:ListItem>High</asp:ListItem><asp:ListItem>Low</asp:ListItem></asp:DropDownList>
                        </div>
                        <asp:TextBox ID="txtComplaintDescription" runat="server" CssClass="input textarea" TextMode="MultiLine" placeholder="Description" />
                        <asp:Button ID="btnCreateComplaint" runat="server" Text="Submit Complaint" CssClass="btn primary" OnClick="btnCreateComplaint_Click" />
                    </section>
                    <section class="section">
                        <h2>Complaint Queue</h2>
                        <asp:GridView ID="gvComplaints" runat="server" CssClass="grid" AutoGenerateColumns="true" OnRowCommand="gvComplaints_RowCommand">
                            <Columns>
                                <asp:TemplateField HeaderText="Actions"><ItemTemplate>
                                    <asp:LinkButton runat="server" CommandName="StartComplaint" CommandArgument='<%# Eval("ComplaintId") %>' CssClass="mini" CausesValidation="false" Visible='<%# Convert.ToString(Eval("Status")) == "Pending" %>'>Start</asp:LinkButton>
                                    <asp:LinkButton runat="server" CommandName="ResolveComplaint" CommandArgument='<%# Eval("ComplaintId") %>' CssClass="mini success" CausesValidation="false" Visible='<%# Convert.ToString(Eval("Status")) == "Pending" || Convert.ToString(Eval("Status")) == "In Progress" %>'>Resolve</asp:LinkButton>
                                </ItemTemplate></asp:TemplateField>
                            </Columns>
                        </asp:GridView>
                    </section>
                </asp:View>

                <asp:View ID="viewPayments" runat="server">
                    <h1>Payments</h1>
                    <section id="sectionPaymentForm" runat="server" class="section">
                        <h2>Add Payment</h2>
                        <div class="form-grid">
                            <asp:TextBox ID="txtPaymentStudentCode" runat="server" CssClass="input" placeholder="Student code" />
                            <asp:TextBox ID="txtPaymentRoomNumber" runat="server" CssClass="input" placeholder="Room number to allocate" />
                            <asp:TextBox ID="txtFeeMonth" runat="server" CssClass="input" placeholder="May 2026" />
                            <asp:TextBox ID="txtAmount" runat="server" CssClass="input" TextMode="Number" placeholder="Amount" />
                            <asp:TextBox ID="txtPaid" runat="server" CssClass="input" TextMode="Number" placeholder="Paid" />
                            <asp:TextBox ID="txtMethod" runat="server" CssClass="input" placeholder="Cash/Online/UPI" />
                            <asp:TextBox ID="txtPaymentDate" runat="server" CssClass="input" TextMode="Date" />
                        </div>
                        <asp:Button ID="btnCreatePayment" runat="server" Text="Save Payment" CssClass="btn primary" OnClick="btnCreatePayment_Click" />
                    </section>
                    <section class="section"><h2>Payment Ledger</h2><asp:GridView ID="gvPayments" runat="server" CssClass="grid" AutoGenerateColumns="true" /></section>
                </asp:View>

                <asp:View ID="viewReports" runat="server">
                    <h1>Reports</h1>
                    <section class="section"><h2>Occupancy Report View</h2><asp:GridView ID="gvOccupancyReport" runat="server" CssClass="grid" AutoGenerateColumns="true" /></section>
                    <section class="section"><h2>Revenue Report View</h2><asp:GridView ID="gvRevenueReport" runat="server" CssClass="grid" AutoGenerateColumns="true" /></section>
                    <section class="section"><h2>Complaint Report View</h2><asp:GridView ID="gvComplaintReport" runat="server" CssClass="grid" AutoGenerateColumns="true" /></section>
                </asp:View>

                <asp:View ID="viewMess" runat="server">
                    <h1><asp:Literal ID="litMessTitle" runat="server" /></h1>
                    <section id="sectionMessAttendanceForm" runat="server" class="section">
                        <h2>Mark Attendance</h2>
                        <div class="form-grid">
                            <asp:TextBox ID="txtAttendanceDate" runat="server" CssClass="input" TextMode="Date" />
                            <asp:DropDownList ID="ddlMeal" runat="server" CssClass="input"><asp:ListItem>Breakfast</asp:ListItem><asp:ListItem>Lunch</asp:ListItem><asp:ListItem>Snacks</asp:ListItem><asp:ListItem>Dinner</asp:ListItem></asp:DropDownList>
                            <asp:TextBox ID="txtPresent" runat="server" CssClass="input" TextMode="Number" placeholder="Present" />
                            <asp:TextBox ID="txtTotal" runat="server" CssClass="input" TextMode="Number" placeholder="Total" />
                        </div>
                        <asp:Button ID="btnCreateAttendance" runat="server" Text="Save Attendance" CssClass="btn primary" OnClick="btnCreateAttendance_Click" />
                    </section>
                    <section id="sectionMessMenuForm" runat="server" class="section">
                        <h2>Menu Update</h2>
                        <div class="form-grid">
                            <asp:TextBox ID="txtMenuDay" runat="server" CssClass="input" placeholder="Monday" />
                            <asp:TextBox ID="txtBreakfast" runat="server" CssClass="input" placeholder="Breakfast" />
                            <asp:TextBox ID="txtLunch" runat="server" CssClass="input" placeholder="Lunch" />
                            <asp:TextBox ID="txtSnacks" runat="server" CssClass="input" placeholder="Snacks" />
                            <asp:TextBox ID="txtDinner" runat="server" CssClass="input" placeholder="Dinner" />
                        </div>
                        <asp:Button ID="btnUpsertMenu" runat="server" Text="Save Menu" CssClass="btn primary" OnClick="btnUpsertMenu_Click" />
                    </section>
                    <section id="sectionMessEnrollForm" runat="server" class="section">
                        <h2>Enroll Student</h2>
                        <div class="form-grid">
                            <asp:TextBox ID="txtMessStudentCode" runat="server" CssClass="input" placeholder="Student code" />
                            <asp:TextBox ID="txtMessPlan" runat="server" CssClass="input" placeholder="Plan name" />
                            <asp:TextBox ID="txtMessEnrollDate" runat="server" CssClass="input" TextMode="Date" />
                        </div>
                        <asp:Button ID="btnEnrollMess" runat="server" Text="Enroll" CssClass="btn primary" OnClick="btnEnrollMess_Click" />
                    </section>
                    <section class="section"><h2>Attendance</h2><asp:GridView ID="gvMessAttendance" runat="server" CssClass="grid" AutoGenerateColumns="true" /></section>
                    <section class="section"><h2>Weekly Menu</h2><asp:GridView ID="gvMessMenu" runat="server" CssClass="grid" AutoGenerateColumns="true" /></section>
                    <section class="section"><h2>Charges</h2><asp:GridView ID="gvMessCharges" runat="server" CssClass="grid" AutoGenerateColumns="true" /></section>
                    <section class="section"><h2>Mess Students</h2><asp:GridView ID="gvMessStudents" runat="server" CssClass="grid" AutoGenerateColumns="true" /></section>
                </asp:View>
            </asp:MultiView>
        </main>
    </div>
</asp:Content>
