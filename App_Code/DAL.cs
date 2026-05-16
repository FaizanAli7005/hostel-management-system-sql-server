using System;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;

namespace HostelManagement
{
    public class DAL
    {
        private readonly string _connectionString;

        public DAL()
        {
            _connectionString = ConfigurationManager.ConnectionStrings["HostelDb"].ConnectionString;
        }

        public static string HashPassword(string password)
        {
            return password ?? string.Empty;
        }

        public DataTable ExecuteProcedure(string procedureName, params SqlParameter[] parameters)
        {
            using (SqlConnection connection = new SqlConnection(_connectionString))
            using (SqlCommand command = new SqlCommand(procedureName, connection))
            using (SqlDataAdapter adapter = new SqlDataAdapter(command))
            {
                command.CommandType = CommandType.StoredProcedure;
                if (parameters != null)
                {
                    command.Parameters.AddRange(parameters);
                }

                DataTable table = new DataTable();
                adapter.Fill(table);
                return table;
            }
        }

        public DataSet ExecuteProcedureDataSet(string procedureName, params SqlParameter[] parameters)
        {
            using (SqlConnection connection = new SqlConnection(_connectionString))
            using (SqlCommand command = new SqlCommand(procedureName, connection))
            using (SqlDataAdapter adapter = new SqlDataAdapter(command))
            {
                command.CommandType = CommandType.StoredProcedure;
                if (parameters != null)
                {
                    command.Parameters.AddRange(parameters);
                }

                DataSet dataSet = new DataSet();
                adapter.Fill(dataSet);
                return dataSet;
            }
        }

        public int ExecuteNonQueryProcedure(string procedureName, params SqlParameter[] parameters)
        {
            using (SqlConnection connection = new SqlConnection(_connectionString))
            using (SqlCommand command = new SqlCommand(procedureName, connection))
            {
                command.CommandType = CommandType.StoredProcedure;
                if (parameters != null)
                {
                    command.Parameters.AddRange(parameters);
                }

                connection.Open();
                return command.ExecuteNonQuery();
            }
        }

        public DataRow LoginUser(string username, string password, string roleName)
        {
            DataTable result = ExecuteProcedure(
                "spLoginUser",
                new SqlParameter("@Username", username),
                new SqlParameter("@PasswordHash", HashPassword(password)),
                new SqlParameter("@RoleName", roleName));

            return result.Rows.Count == 0 ? null : result.Rows[0];
        }

        public void SignupUser(string fullName, string username, string password, string roleName, string email, string studentCode)
        {
            ExecuteNonQueryProcedure(
                "spSignupUser",
                new SqlParameter("@FullName", fullName),
                new SqlParameter("@Username", username),
                new SqlParameter("@PasswordHash", HashPassword(password)),
                new SqlParameter("@RoleName", roleName),
                new SqlParameter("@Email", EmptyToDbNull(email)),
                new SqlParameter("@StudentCode", EmptyToDbNull(studentCode)));
        }

        public DataTable GetNotices(bool includeInactive = false) { return ExecuteProcedure("spGetNotices", new SqlParameter("@IncludeInactive", includeInactive)); }
        public DataTable GetUsers() { return ExecuteProcedure("spGetUsers"); }
        public DataTable GetRooms() { return ExecuteProcedure("spGetRooms"); }
        public DataTable GetStudents() { return ExecuteProcedure("spGetStudents"); }
        public DataTable GetAllocations() { return ExecuteProcedure("spGetAllocations"); }
        public DataTable GetComplaints(string studentCode = null) { return ExecuteProcedure("spGetComplaints", new SqlParameter("@StudentCode", EmptyToDbNull(studentCode))); }
        public DataTable GetPayments(string studentCode = null) { return ExecuteProcedure("spGetPayments", new SqlParameter("@StudentCode", EmptyToDbNull(studentCode))); }
        public DataSet GetReports() { return ExecuteProcedureDataSet("spGetReports"); }
        public DataSet GetMess() { return ExecuteProcedureDataSet("spGetMess"); }

        public void CreateNotice(string title, string category, DateTime noticeDate, string content, string author, bool important)
        {
            ExecuteNonQueryProcedure("spCreateNotice",
                new SqlParameter("@Title", title),
                new SqlParameter("@Category", category),
                new SqlParameter("@NoticeDate", noticeDate),
                new SqlParameter("@Content", EmptyToDbNull(content)),
                new SqlParameter("@Author", EmptyToDbNull(author)),
                new SqlParameter("@Important", important));
        }

        public void DeleteNotice(int noticeId)
        {
            ExecuteNonQueryProcedure("spDeleteNotice", new SqlParameter("@NoticeId", noticeId));
        }

        public void CreateUser(string fullName, string username, string password, string roleName, string email, string studentCode)
        {
            ExecuteNonQueryProcedure("spCreateUser",
                new SqlParameter("@FullName", fullName),
                new SqlParameter("@Username", username),
                new SqlParameter("@PasswordHash", HashPassword(password)),
                new SqlParameter("@RoleName", roleName),
                new SqlParameter("@Email", EmptyToDbNull(email)),
                new SqlParameter("@StudentCode", EmptyToDbNull(studentCode)));
        }

        public void ToggleUserStatus(int userId)
        {
            ExecuteNonQueryProcedure("spToggleUserStatus", new SqlParameter("@UserId", userId));
        }

        public void CreateRoom(string roomNumber, string block, string roomType, int capacity)
        {
            ExecuteNonQueryProcedure("spCreateRoom",
                new SqlParameter("@RoomNumber", roomNumber),
                new SqlParameter("@Block", block),
                new SqlParameter("@RoomType", roomType),
                new SqlParameter("@Capacity", capacity));
        }

        public void DeleteRoom(int roomId)
        {
            ExecuteNonQueryProcedure("spDeleteRoom", new SqlParameter("@RoomId", roomId));
        }

        public void CreateStudent(string studentCode, string studentName, string course, string studyYear, string phone, string email, DateTime? joinDate)
        {
            ExecuteNonQueryProcedure("spCreateStudent",
                new SqlParameter("@StudentCode", studentCode),
                new SqlParameter("@StudentName", studentName),
                new SqlParameter("@Course", EmptyToDbNull(course)),
                new SqlParameter("@StudyYear", EmptyToDbNull(studyYear)),
                new SqlParameter("@Phone", EmptyToDbNull(phone)),
                new SqlParameter("@Email", EmptyToDbNull(email)),
                new SqlParameter("@JoinDate", DateToDbNull(joinDate)));
        }

        public void AllocateRoom(string studentCode, string roomNumber, DateTime allocationDate)
        {
            ExecuteNonQueryProcedure("spAllocateRoom",
                new SqlParameter("@StudentCode", studentCode),
                new SqlParameter("@RoomNumber", roomNumber),
                new SqlParameter("@AllocationDate", allocationDate));
        }

        public void DeallocateRoom(int allocationId, string reason)
        {
            ExecuteNonQueryProcedure("spDeallocateRoom",
                new SqlParameter("@AllocationId", allocationId),
                new SqlParameter("@Reason", EmptyToDbNull(reason)));
        }

        public void CreateComplaint(string studentCode, string complaintType, string description, string priority)
        {
            ExecuteNonQueryProcedure("spCreateComplaint",
                new SqlParameter("@StudentCode", studentCode),
                new SqlParameter("@ComplaintType", complaintType),
                new SqlParameter("@Description", description),
                new SqlParameter("@Priority", priority));
        }

        public void UpdateComplaintStatus(int complaintId, string status)
        {
            ExecuteNonQueryProcedure("spUpdateComplaintStatus",
                new SqlParameter("@ComplaintId", complaintId),
                new SqlParameter("@Status", status));
        }

        public void CreatePayment(string studentCode, string roomNumber, string feeMonth, decimal amount, decimal paid, string method, DateTime? paymentDate, DateTime allocationDate)
        {
            ExecuteNonQueryProcedure("spCreatePaymentWithAllocation",
                new SqlParameter("@StudentCode", studentCode),
                new SqlParameter("@RoomNumber", roomNumber),
                new SqlParameter("@FeeMonth", feeMonth),
                new SqlParameter("@Amount", amount),
                new SqlParameter("@Paid", paid),
                new SqlParameter("@Method", EmptyToDbNull(method)),
                new SqlParameter("@PaymentDate", DateToDbNull(paymentDate)),
                new SqlParameter("@AllocationDate", allocationDate));
        }

        public void MarkPaymentPaid(int paymentId, decimal paid, string method, DateTime paymentDate)
        {
            ExecuteNonQueryProcedure("spMarkPaymentPaid",
                new SqlParameter("@PaymentId", paymentId),
                new SqlParameter("@Paid", paid),
                new SqlParameter("@Method", method),
                new SqlParameter("@PaymentDate", paymentDate));
        }

        public void CreateMessAttendance(DateTime attendanceDate, string meal, int presentCount, int totalCount)
        {
            ExecuteNonQueryProcedure("spCreateMessAttendance",
                new SqlParameter("@AttendanceDate", attendanceDate),
                new SqlParameter("@Meal", meal),
                new SqlParameter("@PresentCount", presentCount),
                new SqlParameter("@TotalCount", totalCount));
        }

        public void UpsertMessMenu(string day, string breakfast, string lunch, string snacks, string dinner)
        {
            ExecuteNonQueryProcedure("spUpsertMessMenu",
                new SqlParameter("@MenuDay", day),
                new SqlParameter("@Breakfast", EmptyToDbNull(breakfast)),
                new SqlParameter("@Lunch", EmptyToDbNull(lunch)),
                new SqlParameter("@Snacks", EmptyToDbNull(snacks)),
                new SqlParameter("@Dinner", EmptyToDbNull(dinner)));
        }

        public void CreateMessCharge(string planName, decimal monthlyAmount, string description)
        {
            ExecuteNonQueryProcedure("spCreateMessCharge",
                new SqlParameter("@PlanName", planName),
                new SqlParameter("@MonthlyAmount", monthlyAmount),
                new SqlParameter("@Description", EmptyToDbNull(description)));
        }

        public void EnrollMessStudent(string studentCode, string planName, DateTime enrolledDate)
        {
            ExecuteNonQueryProcedure("spEnrollMessStudent",
                new SqlParameter("@StudentCode", studentCode),
                new SqlParameter("@PlanName", planName),
                new SqlParameter("@EnrolledDate", enrolledDate));
        }

        private static object EmptyToDbNull(string value)
        {
            return string.IsNullOrWhiteSpace(value) ? (object)DBNull.Value : value.Trim();
        }

        private static object DateToDbNull(DateTime? value)
        {
            return value.HasValue ? (object)value.Value : DBNull.Value;
        }
    }
}
