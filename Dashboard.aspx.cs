using System;
using System.Data;
using System.Text.RegularExpressions;
using System.Web.UI.WebControls;

namespace HostelManagement
{
    public partial class Dashboard : System.Web.UI.Page
    {
        private readonly DAL _dal = new DAL();

        protected void Page_Load(object sender, EventArgs e)
        {
            if (Session["UserId"] == null)
            {
                Response.Redirect("Login.aspx");
                return;
            }

            if (!IsPostBack)
            {
                ConfigureRoleNavigation();
                BindProfile();
                ShowView("profile");
            }
        }

        protected void Navigate_Command(object sender, CommandEventArgs e)
        {
            ShowView(e.CommandArgument.ToString());
        }

        private void ConfigureRoleNavigation()
        {
            string role = RoleName;
            litRole.Text = role;

            navNotices.Visible = role == "Admin" || role == "Student";
            navNotices.Text = role == "Admin" ? "Manage Notices" : "Notices";
            navUsers.Visible = role == "Admin";
            navRooms.Visible = role == "Warden";
            navStudents.Visible = role == "Warden";
            navAllocations.Visible = role == "Warden";
            navComplaints.Visible = role == "Warden" || role == "Student";
            navPayments.Visible = role == "Payment Clerk" || role == "Student";
            navReports.Visible = role == "Admin";
            navMess.Visible = role == "Mess Staff" || role == "Student";
        }

        private string RoleName { get { return Convert.ToString(Session["RoleName"]); } }

        private void BindProfile()
        {
            litName.Text = Convert.ToString(Session["FullName"]);
            litUsername.Text = Convert.ToString(Session["Username"]);
            litProfileRole.Text = RoleName;
            string studentCode = Convert.ToString(Session["StudentCode"]);
            litStudentCode.Text = string.IsNullOrWhiteSpace(studentCode) ? "N/A" : studentCode;
        }

        private void ShowView(string key)
        {
            lblStatus.Text = string.Empty;
            switch (key)
            {
                case "notices":
                    views.SetActiveView(viewNotices);
                    ConfigureNoticesView();
                    BindNotices();
                    break;
                case "users":
                    views.SetActiveView(viewUsers);
                    BindUsers();
                    break;
                case "rooms":
                    views.SetActiveView(viewRooms);
                    BindRooms();
                    break;
                case "students":
                    views.SetActiveView(viewStudents);
                    ConfigureStudentsView();
                    BindStudents();
                    break;
                case "allocations":
                    views.SetActiveView(viewAllocations);
                    BindAllocations();
                    break;
                case "complaints":
                    views.SetActiveView(viewComplaints);
                    ConfigureComplaintsView();
                    BindComplaints();
                    break;
                case "payments":
                    views.SetActiveView(viewPayments);
                    ConfigurePaymentsView();
                    BindPayments();
                    break;
                case "reports":
                    views.SetActiveView(viewReports);
                    BindReports();
                    break;
                case "mess":
                    views.SetActiveView(viewMess);
                    ConfigureMessView();
                    BindMess();
                    break;
                default:
                    views.SetActiveView(viewProfile);
                    BindProfile();
                    break;
            }
            ViewState["ActiveView"] = key;
        }

        private void ShowCurrent()
        {
            ShowView(Convert.ToString(ViewState["ActiveView"] ?? "profile"));
        }

        private void ConfigureNoticesView()
        {
            bool canManage = RoleName == "Admin";
            litNoticesTitle.Text = canManage ? "Manage Notices" : "Notices";
            sectionNoticeForm.Visible = canManage;
            if (gvNotices.Columns.Count > 7)
            {
                gvNotices.Columns[7].Visible = canManage;
            }
        }

        private void ConfigureComplaintsView()
        {
            bool canManage = RoleName == "Warden";
            sectionComplaintForm.Visible = RoleName == "Student";
            if (gvComplaints.Columns.Count > 0)
            {
                gvComplaints.Columns[0].Visible = canManage;
            }
            txtComplaintStudentCode.Visible = false;
        }

        private void ConfigureStudentsView()
        {
            sectionStudentForm.Visible = false;
        }

        private void ConfigurePaymentsView()
        {
            sectionPaymentForm.Visible = RoleName == "Payment Clerk";
        }

        private void ConfigureMessView()
        {
            bool canManage = RoleName == "Mess Staff";
            litMessTitle.Text = canManage ? "Mess Management" : "Mess Services";
            sectionMessAttendanceForm.Visible = canManage;
            sectionMessMenuForm.Visible = canManage;
            sectionMessEnrollForm.Visible = canManage;
        }

        private void Success(string message)
        {
            lblStatus.CssClass = "message success";
            lblStatus.Text = message;
        }

        private void Fail(Exception ex)
        {
            lblStatus.CssClass = "message error";
            lblStatus.Text = ex.Message;
        }

        protected void btnCreateNotice_Click(object sender, EventArgs e)
        {
            try
            {
                RequireRole("Admin");
                _dal.CreateNotice(Required(txtNoticeTitle.Text, "Notice title", 150), ValidateChoice(ddlNoticeCategory.SelectedValue, "Notice category", "General", "Finance", "Maintenance", "Event", "Mess"), RequiredDateOrToday(txtNoticeDate.Text, "Notice date"), Required(txtNoticeContent.Text, "Notice content", 4000), Convert.ToString(Session["FullName"]), chkNoticeImportant.Checked);
                ClearText(txtNoticeTitle, txtNoticeContent);
                Success("Notice posted successfully.");
                BindNotices();
            }
            catch (Exception ex) { Fail(ex); }
        }

        protected void gvNotices_RowCommand(object sender, GridViewCommandEventArgs e)
        {
            try
            {
                if (e.CommandName == "DeleteNotice")
                {
                    RequireRole("Admin");
                    _dal.DeleteNotice(Convert.ToInt32(e.CommandArgument));
                    Success("Notice deactivated.");
                    BindNotices();
                }
            }
            catch (Exception ex) { Fail(ex); }
        }

        protected void btnCreateUser_Click(object sender, EventArgs e)
        {
            try
            {
                RequireRole("Admin");
                string roleName = ValidateChoice(ddlUserRole.SelectedValue, "Role", "Admin", "Warden", "Student", "Payment Clerk", "Mess Staff");
                string studentCode = roleName == "Student" ? StudentCode(txtUserStudentCode.Text, "Student code") : OptionalStudentCode(txtUserStudentCode.Text, "Student code");
                _dal.CreateUser(Name(txtUserName.Text, "Full name"), Code(txtUserUsername.Text, "Username", 50), Password(txtUserPassword.Text), roleName, Email(txtUserEmail.Text), studentCode);
                ClearText(txtUserName, txtUserUsername, txtUserPassword, txtUserEmail, txtUserStudentCode);
                Success("User added successfully.");
                BindUsers();
            }
            catch (Exception ex) { Fail(ex); }
        }

        protected void gvUsers_RowCommand(object sender, GridViewCommandEventArgs e)
        {
            try
            {
                if (e.CommandName == "ToggleUser")
                {
                    RequireRole("Admin");
                    _dal.ToggleUserStatus(Convert.ToInt32(e.CommandArgument));
                    Success("User status changed.");
                    BindUsers();
                }
            }
            catch (Exception ex) { Fail(ex); }
        }

        protected void btnCreateRoom_Click(object sender, EventArgs e)
        {
            try
            {
                RequireRole("Warden");
                _dal.CreateRoom(RoomNumber(txtRoomNumber.Text), Code(txtRoomBlock.Text, "Block", 20), Code(txtRoomType.Text, "Room type", 30), PositiveInt(txtRoomCapacity.Text, "Capacity"));
                ClearText(txtRoomNumber, txtRoomBlock, txtRoomType, txtRoomCapacity);
                Success("Room added successfully.");
                BindRooms();
            }
            catch (Exception ex) { Fail(ex); }
        }

        protected void gvRooms_RowCommand(object sender, GridViewCommandEventArgs e)
        {
            try
            {
                if (e.CommandName == "DeleteRoom")
                {
                    RequireRole("Warden");
                    _dal.DeleteRoom(Convert.ToInt32(e.CommandArgument));
                    Success("Room deleted.");
                    BindRooms();
                }
            }
            catch (Exception ex) { Fail(ex); }
        }

        protected void btnCreateStudent_Click(object sender, EventArgs e)
        {
            try
            {
                RequireRole("Admin");
                _dal.CreateStudent(StudentCode(txtStudentCode.Text, "Student code"), Name(txtStudentName.Text, "Student name"), Code(txtCourse.Text, "Course", 80), Code(txtStudyYear.Text, "Study year", 20), Phone(txtPhone.Text), Email(txtStudentEmail.Text), RequiredPastDate(txtJoinDate.Text, "Join date"));
                ClearText(txtStudentCode, txtStudentName, txtCourse, txtStudyYear, txtPhone, txtStudentEmail, txtJoinDate);
                Success("Student added successfully.");
                BindStudents();
            }
            catch (Exception ex) { Fail(ex); }
        }

        protected void btnAllocate_Click(object sender, EventArgs e)
        {
            try
            {
                RequireRole("Warden");
                _dal.AllocateRoom(StudentCode(txtAllocStudentCode.Text, "Student code"), RoomNumber(txtAllocRoomNumber.Text), RequiredPastDateOrToday(txtAllocDate.Text, "Allocation date"));
                ClearText(txtAllocStudentCode, txtAllocRoomNumber, txtAllocDate);
                Success("Room allocated successfully.");
                BindAllocations();
            }
            catch (Exception ex) { Fail(ex); }
        }

        protected void gvAllocations_RowCommand(object sender, GridViewCommandEventArgs e)
        {
            try
            {
                if (e.CommandName == "Deallocate")
                {
                    RequireRole("Warden");
                    _dal.DeallocateRoom(Convert.ToInt32(e.CommandArgument), Required(txtDeallocReason.Text, "Reason", 250));
                    txtDeallocReason.Text = string.Empty;
                    Success("Room deallocated successfully.");
                    BindAllocations();
                }
            }
            catch (Exception ex) { Fail(ex); }
        }

        protected void btnCreateComplaint_Click(object sender, EventArgs e)
        {
            try
            {
                RequireRole("Student");
                string studentCode = !string.IsNullOrWhiteSpace(Convert.ToString(Session["StudentCode"]))
                    ? Convert.ToString(Session["StudentCode"])
                    : StudentCode(txtComplaintStudentCode.Text, "Student code");
                _dal.CreateComplaint(StudentCode(studentCode, "Student code"), Required(txtComplaintType.Text, "Complaint type", 60), Required(txtComplaintDescription.Text, "Description", 500), ValidateChoice(ddlComplaintPriority.SelectedValue, "Priority", "Low", "Medium", "High"));
                ClearText(txtComplaintStudentCode, txtComplaintType, txtComplaintDescription);
                Success("Complaint submitted.");
                BindComplaints();
            }
            catch (Exception ex) { Fail(ex); }
        }

        protected void gvComplaints_RowCommand(object sender, GridViewCommandEventArgs e)
        {
            try
            {
                if (e.CommandName == "StartComplaint")
                {
                    RequireRole("Warden");
                    _dal.UpdateComplaintStatus(Convert.ToInt32(e.CommandArgument), "In Progress");
                    Success("Complaint moved to in progress.");
                }
                if (e.CommandName == "ResolveComplaint")
                {
                    RequireRole("Warden");
                    _dal.UpdateComplaintStatus(Convert.ToInt32(e.CommandArgument), "Resolved");
                    Success("Complaint resolved.");
                }
                BindComplaints();
            }
            catch (Exception ex) { Fail(ex); }
        }

        protected void btnCreatePayment_Click(object sender, EventArgs e)
        {
            try
            {
                RequireRole("Payment Clerk");
                string studentCode = StudentCode(txtPaymentStudentCode.Text, "Student code");
                string roomNumber = RoomNumber(txtPaymentRoomNumber.Text);
                decimal amount = PositiveDecimal(txtAmount.Text, "Amount");
                decimal paid = NonNegativeDecimal(txtPaid.Text, "Paid");
                if (paid > amount)
                {
                    throw new ApplicationException("Paid amount cannot be greater than total amount.");
                }
                DateTime paymentDate = RequiredPastDate(txtPaymentDate.Text, "Payment date");
                _dal.CreatePayment(studentCode, roomNumber, Required(txtFeeMonth.Text, "Fee month", 30), amount, paid, Required(txtMethod.Text, "Payment method", 40), paymentDate, paymentDate);
                ClearText(txtPaymentStudentCode, txtPaymentRoomNumber, txtFeeMonth, txtAmount, txtPaid, txtMethod, txtPaymentDate);
                Success("Payment saved and room allocation verified.");
                BindPayments();
            }
            catch (Exception ex) { Fail(ex); }
        }

        protected void btnCreateAttendance_Click(object sender, EventArgs e)
        {
            try
            {
                RequireRole("Mess Staff");
                int present = NonNegativeInt(txtPresent.Text, "Present");
                int total = PositiveInt(txtTotal.Text, "Total");
                if (present > total)
                {
                    throw new ApplicationException("Present count cannot be greater than total count.");
                }
                _dal.CreateMessAttendance(RequiredPastDateOrToday(txtAttendanceDate.Text, "Attendance date"), ValidateChoice(ddlMeal.SelectedValue, "Meal", "Breakfast", "Lunch", "Snacks", "Dinner"), present, total);
                ClearText(txtAttendanceDate, txtPresent, txtTotal);
                Success("Attendance saved.");
                BindMess();
            }
            catch (Exception ex) { Fail(ex); }
        }

        protected void btnUpsertMenu_Click(object sender, EventArgs e)
        {
            try
            {
                RequireRole("Mess Staff");
                _dal.UpsertMessMenu(ValidateChoice(Required(txtMenuDay.Text, "Menu day", 20), "Menu day", "Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday", "Sunday"), Required(txtBreakfast.Text, "Breakfast", 250), Required(txtLunch.Text, "Lunch", 250), Required(txtSnacks.Text, "Snacks", 250), Required(txtDinner.Text, "Dinner", 250));
                ClearText(txtMenuDay, txtBreakfast, txtLunch, txtSnacks, txtDinner);
                Success("Menu saved.");
                BindMess();
            }
            catch (Exception ex) { Fail(ex); }
        }

        protected void btnEnrollMess_Click(object sender, EventArgs e)
        {
            try
            {
                RequireRole("Mess Staff");
                _dal.EnrollMessStudent(StudentCode(txtMessStudentCode.Text, "Student code"), Required(txtMessPlan.Text, "Plan name", 60), RequiredPastDateOrToday(txtMessEnrollDate.Text, "Enrollment date"));
                ClearText(txtMessStudentCode, txtMessPlan, txtMessEnrollDate);
                Success("Student enrolled in mess.");
                BindMess();
            }
            catch (Exception ex) { Fail(ex); }
        }

        private void BindNotices() { gvNotices.DataSource = _dal.GetNotices(RoleName == "Admin"); gvNotices.DataBind(); }
        private void BindUsers() { gvUsers.DataSource = _dal.GetUsers(); gvUsers.DataBind(); }
        private void BindRooms() { gvRooms.DataSource = _dal.GetRooms(); gvRooms.DataBind(); }
        private void BindStudents() { gvStudents.DataSource = _dal.GetStudents(); gvStudents.DataBind(); }
        private void BindAllocations() { gvAllocations.DataSource = _dal.GetAllocations(); gvAllocations.DataBind(); }
        private void BindComplaints() { gvComplaints.DataSource = _dal.GetComplaints(RoleName == "Student" ? Convert.ToString(Session["StudentCode"]) : null); gvComplaints.DataBind(); }
        private void BindPayments() { gvPayments.DataSource = _dal.GetPayments(RoleName == "Student" ? Convert.ToString(Session["StudentCode"]) : null); gvPayments.DataBind(); }

        private void BindReports()
        {
            DataSet reports = _dal.GetReports();
            gvOccupancyReport.DataSource = reports.Tables.Count > 0 ? reports.Tables[0] : null;
            gvRevenueReport.DataSource = reports.Tables.Count > 1 ? reports.Tables[1] : null;
            gvComplaintReport.DataSource = reports.Tables.Count > 2 ? reports.Tables[2] : null;
            gvOccupancyReport.DataBind();
            gvRevenueReport.DataBind();
            gvComplaintReport.DataBind();
        }

        private void BindMess()
        {
            DataSet mess = _dal.GetMess();
            gvMessAttendance.DataSource = mess.Tables.Count > 0 ? mess.Tables[0] : null;
            gvMessMenu.DataSource = mess.Tables.Count > 1 ? mess.Tables[1] : null;
            gvMessCharges.DataSource = mess.Tables.Count > 2 ? mess.Tables[2] : null;
            gvMessStudents.DataSource = mess.Tables.Count > 3 ? mess.Tables[3] : null;
            gvMessAttendance.DataBind();
            gvMessMenu.DataBind();
            gvMessCharges.DataBind();
            gvMessStudents.DataBind();
        }

        private static string Required(string value, string label)
        {
            return Required(value, label, 250);
        }

        private static string Required(string value, string label, int maxLength)
        {
            if (string.IsNullOrWhiteSpace(value))
            {
                throw new ApplicationException(label + " is required.");
            }
            return Limit(value.Trim(), label, maxLength);
        }

        private static string EmptyDefault(string value, string fallback)
        {
            return string.IsNullOrWhiteSpace(value) ? fallback : value.Trim();
        }

        private static int NonNegativeInt(string value, string label)
        {
            int parsed;
            if (!int.TryParse(value, out parsed) || parsed < 0)
            {
                throw new ApplicationException(label + " must be a valid non-negative number.");
            }
            return parsed;
        }

        private static int PositiveInt(string value, string label)
        {
            int parsed = NonNegativeInt(value, label);
            if (parsed <= 0)
            {
                throw new ApplicationException(label + " must be greater than zero.");
            }
            return parsed;
        }

        private static decimal NonNegativeDecimal(string value, string label)
        {
            decimal parsed;
            if (!decimal.TryParse(value, out parsed) || parsed < 0)
            {
                throw new ApplicationException(label + " must be a valid non-negative amount.");
            }
            return parsed;
        }

        private static decimal PositiveDecimal(string value, string label)
        {
            decimal parsed = NonNegativeDecimal(value, label);
            if (parsed <= 0)
            {
                throw new ApplicationException(label + " must be greater than zero.");
            }
            return parsed;
        }

        private static DateTime RequiredPastDateOrToday(string value, string label)
        {
            DateTime parsed;
            if (string.IsNullOrWhiteSpace(value))
            {
                return DateTime.Today;
            }
            if (!DateTime.TryParse(value, out parsed))
            {
                throw new ApplicationException(label + " must be a valid date.");
            }
            if (parsed.Date > DateTime.Today)
            {
                throw new ApplicationException(label + " cannot be in the future.");
            }
            return parsed.Date;
        }

        private static DateTime RequiredPastDate(string value, string label)
        {
            DateTime parsed;
            if (string.IsNullOrWhiteSpace(value))
            {
                throw new ApplicationException(label + " is required.");
            }
            if (!DateTime.TryParse(value, out parsed))
            {
                throw new ApplicationException(label + " must be a valid date.");
            }
            if (parsed.Date > DateTime.Today)
            {
                throw new ApplicationException(label + " cannot be in the future.");
            }
            return parsed.Date;
        }

        private static DateTime RequiredDateOrToday(string value, string label)
        {
            DateTime parsed;
            if (string.IsNullOrWhiteSpace(value))
            {
                return DateTime.Today;
            }
            if (!DateTime.TryParse(value, out parsed))
            {
                throw new ApplicationException(label + " must be a valid date.");
            }
            return parsed.Date;
        }

        private static DateTime? OptionalPastDate(string value, string label)
        {
            DateTime parsed;
            if (string.IsNullOrWhiteSpace(value))
            {
                return null;
            }
            if (!DateTime.TryParse(value, out parsed))
            {
                throw new ApplicationException(label + " must be a valid date.");
            }
            if (parsed.Date > DateTime.Today)
            {
                throw new ApplicationException(label + " cannot be in the future.");
            }
            return parsed.Date;
        }

        private static void ClearText(params TextBox[] boxes)
        {
            foreach (TextBox box in boxes)
            {
                box.Text = string.Empty;
            }
        }

        private void RequireRole(string requiredRole)
        {
            if (RoleName != requiredRole)
            {
                throw new ApplicationException("You do not have permission to perform this action.");
            }
        }

        private static string Name(string value, string label)
        {
            string result = Required(value, label, 100);
            if (!Regex.IsMatch(result, @"^[\p{L}\p{M} .'-]+$"))
            {
                throw new ApplicationException(label + " contains invalid characters.");
            }
            return result;
        }

        private static string StudentCode(string value, string label)
        {
            return Code(value, label, 20);
        }

        private static string OptionalStudentCode(string value, string label)
        {
            return string.IsNullOrWhiteSpace(value) ? null : StudentCode(value, label);
        }

        private static string RoomNumber(string value)
        {
            return Code(value, "Room number", 20);
        }

        private static string Code(string value, string label, int maxLength)
        {
            string result = Required(value, label, maxLength);
            if (!Regex.IsMatch(result, @"^[A-Za-z0-9][A-Za-z0-9 _.-]*$"))
            {
                throw new ApplicationException(label + " contains invalid characters.");
            }
            return result;
        }

        private static string CodeOptional(string value, string label, int maxLength)
        {
            if (string.IsNullOrWhiteSpace(value))
            {
                return null;
            }
            return Code(value, label, maxLength);
        }

        private static string Email(string value)
        {
            string result = Required(value, "Email", 120);
            if (!Regex.IsMatch(result, @"^[^@\s]+@[^@\s]+\.[^@\s]+$"))
            {
                throw new ApplicationException("Email must be valid.");
            }
            return result;
        }

        private static string Phone(string value)
        {
            string result = Required(value, "Phone", 30);
            if (!Regex.IsMatch(result, @"^[0-9+() -]{7,30}$"))
            {
                throw new ApplicationException("Phone must be valid.");
            }
            return result;
        }

        private static string Password(string value)
        {
            string result = Required(value, "Password", 255);
            if (result.Length < 6)
            {
                throw new ApplicationException("Password must be at least 6 characters.");
            }
            return result;
        }

        private static string TrimToNull(string value, string label, int maxLength)
        {
            if (string.IsNullOrWhiteSpace(value))
            {
                return null;
            }
            return Limit(value.Trim(), label, maxLength);
        }

        private static string Limit(string value, string label, int maxLength)
        {
            if (value.Length > maxLength)
            {
                throw new ApplicationException(label + " cannot exceed " + maxLength + " characters.");
            }
            return value;
        }

        private static string ValidateChoice(string value, string label, params string[] allowed)
        {
            string result = Required(value, label, 60);
            foreach (string option in allowed)
            {
                if (string.Equals(result, option, StringComparison.OrdinalIgnoreCase))
                {
                    return option;
                }
            }
            throw new ApplicationException("Invalid " + label.ToLower() + " selected.");
        }
    }
}
