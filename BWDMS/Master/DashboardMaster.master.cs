using System;
using System.Data;
using System.Data.SqlClient;

namespace BWDMS.Master
{
    public partial class DashboardMaster : System.Web.UI.MasterPage
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            // ==========================================
            // PREVENT BROWSER CACHE
            // ==========================================

            Response.Cache.SetCacheability(
                System.Web.HttpCacheability.NoCache);

            Response.Cache.SetNoStore();

            Response.Cache.SetExpires(
                DateTime.UtcNow.AddYears(-1));

            Response.Cache.SetRevalidation(
                System.Web.HttpCacheRevalidation.AllCaches);


            // ==========================================
            // CHECK LOGIN
            // ==========================================

            if (Session["UserId"] == null)
            {
                Response.Redirect(
                    "~/Account/Login.aspx",
                    false);

                Context.ApplicationInstance
                       .CompleteRequest();

                return;
            }


            // ==========================================
            // LOAD USER INFORMATION
            // ==========================================

            // The role menus are declared Visible="false" in the markup, so the
            // right one has to be re-shown on EVERY request. Guarding this with
            // !IsPostBack made the whole sidebar menu disappear on the first
            // postback (search, paging or a filter change).
            LoadUserInformation();


            // ==========================================
            // HIGHLIGHT THE CURRENT MENU ITEM
            // ==========================================

            HighlightActiveMenuItem();
        }


        // ==============================================
        // LOAD USER INFORMATION
        // ==============================================

        private void LoadUserInformation()
        {
            string fullName = "User";

            string role = "User";


            // ------------------------------------------
            // GET FULL NAME
            // ------------------------------------------

            if (Session["FullName"] != null)
            {
                fullName =
                    Session["FullName"].ToString();
            }


            // ------------------------------------------
            // GET ROLE
            // ------------------------------------------

            if (Session["UserRole"] != null)
            {
                role =
                    Session["UserRole"].ToString();
            }


            // ------------------------------------------
            // DISPLAY USER INFORMATION
            // ------------------------------------------

            lblUserName.Text =
                fullName;

            lblUserRole.Text =
                role;


            // ------------------------------------------
            // USER INITIAL
            // ------------------------------------------

            if (!string.IsNullOrWhiteSpace(fullName))
            {
                lblUserInitial.Text =
                    fullName.Substring(0, 1).ToUpper();
            }


            // ------------------------------------------
            // COPYRIGHT YEAR (never written into markup)
            // ------------------------------------------

            litFooterYear.Text =
                DateTime.Now.Year.ToString();


            // ==========================================
            // HIDE ALL ROLE MENUS FIRST
            // ==========================================

            pnlAdminMenu.Visible = false;

            pnlDealerMenu.Visible = false;

            pnlSalesmanMenu.Visible = false;


            // ==========================================
            // SHOW MENU ACCORDING TO ROLE
            // ==========================================

            if (role.Equals(
                "Admin",
                StringComparison.OrdinalIgnoreCase))
            {
                pnlAdminMenu.Visible = true;

                lnkDashboard.NavigateUrl =
                    "~/Admin/Dashboard.aspx";
            }


            else if (role.Equals(
                "Dealer",
                StringComparison.OrdinalIgnoreCase))
            {
                pnlDealerMenu.Visible = true;

                lnkDashboard.NavigateUrl =
                    "~/Dealer/Dashboard.aspx";

                // The bell badge and the footer signature are
                // live database values for dealers only; Admin
                // and Salesman keep the markup defaults.
                LoadDealerShell();
            }


            else if (role.Equals(
                "Salesman",
                StringComparison.OrdinalIgnoreCase))
            {
                pnlSalesmanMenu.Visible = true;

                lnkDashboard.NavigateUrl =
                    "~/Salesman/Dashboard.aspx";
            }


            else
            {
                // Unknown role

                Response.Redirect(
                    "~/Account/Login.aspx",
                    false);

                Context.ApplicationInstance
                       .CompleteRequest();

                return;
            }
        }


        // ==============================================
        // DEALER-ONLY SHELL DATA (read from the database)
        // ==============================================
        //
        // Two figures in the shell are real numbers rather than
        // markup defaults, and only for a logged-in dealer:
        //
        //   * the bell badge - how many of this dealer's orders are
        //     still Pending, i.e. taken but not yet dispatched;
        //   * the footer signature - which dealership this session
        //     belongs to.
        //
        // Admin and Salesman never reach this method, so their
        // header and footer render exactly as before.

        private void LoadDealerShell()
        {
            // ==========================================
            // DEALER-ONLY CSS SCOPE HOOK
            // ==========================================
            //
            // LoadDealerShell() runs only for Role == "Dealer",
            // so Admin and Salesman markup is untouched. The
            // class lets Dashboard.css relax the shared
            // .table-responsive clipping for dealer pages only
            // (wide tables become scrollable instead of cut off).

            string existingClass =
                form1.Attributes["class"];

            form1.Attributes["class"] =
                string.IsNullOrEmpty(existingClass)
                    ? "dealer-scope"
                    : existingClass + " dealer-scope";

            int dealerId;

            if (!int.TryParse(
                    Convert.ToString(Session["UserId"]),
                    out dealerId))
            {
                return;
            }

            string query = @"
                SELECT
                    PendingOrders =
                        ISNULL(
                            (SELECT COUNT(*)
                             FROM Orders
                             WHERE DealerId = @DealerId
                               AND Status = 'Pending'),
                            0),
                    FullName =
                        ISNULL(
                            (SELECT TOP (1) FullName
                             FROM Users
                             WHERE UserId = @DealerId),
                            '')";

            int pendingOrders = 0;

            string fullName = string.Empty;

            using (SqlConnection con =
                BWDMS.Data.DatabaseHelper.GetConnection())
            {
                con.Open();

                using (SqlCommand cmd =
                    new SqlCommand(query, con))
                {
                    cmd.Parameters.Add(
                        "@DealerId",
                        SqlDbType.Int).Value = dealerId;

                    using (SqlDataReader reader =
                        cmd.ExecuteReader())
                    {
                        if (reader.Read())
                        {
                            pendingOrders =
                                Convert.ToInt32(
                                    reader["PendingOrders"]);

                            fullName =
                                Convert.ToString(
                                    reader["FullName"]);
                        }
                    }
                }
            }

            // The badge is a fixed 16px circle, so anything
            // three digits long is summarised instead of being
            // allowed to overflow it.
            litNotificationBadge.Text =
                pendingOrders > 99
                    ? "99+"
                    : pendingOrders.ToString();

            if (!string.IsNullOrWhiteSpace(fullName))
            {
                litFooterDealer.Text =
                    " \u00b7 " +
                    Server.HtmlEncode(fullName.Trim());
            }
        }


        // ==============================================
        // HIGHLIGHT THE MENU ITEM OF THE PAGE SHOWN
        // ==============================================

        private void HighlightActiveMenuItem()
        {
            string currentFile = System.IO.Path.GetFileName(
                Request.Path ?? string.Empty);

            if (string.IsNullOrWhiteSpace(currentFile))
            {
                return;
            }

            MarkActiveMenuItem(this, currentFile);
        }


        private void MarkActiveMenuItem(
            System.Web.UI.Control root,
            string currentFile)
        {
            foreach (System.Web.UI.Control child in root.Controls)
            {
                System.Web.UI.WebControls.HyperLink link =
                    child as System.Web.UI.WebControls.HyperLink;

                if (link != null &&
                    !string.IsNullOrEmpty(link.NavigateUrl) &&
                    link.CssClass != null &&
                    link.CssClass.Contains("menu-item"))
                {
                    string target = System.IO.Path.GetFileName(
                        link.NavigateUrl);

                    if (string.Equals(
                            target,
                            currentFile,
                            StringComparison.OrdinalIgnoreCase) &&
                        !link.CssClass.Contains("active"))
                    {
                        link.CssClass += " active";
                    }
                }

                if (child.HasControls())
                {
                    MarkActiveMenuItem(child, currentFile);
                }
            }
        }


        // ==============================================
        // LOGOUT
        // ==============================================

        protected void btnLogout_Click(
            object sender,
            EventArgs e)
        {
            // ------------------------------------------
            // CLEAR SESSION
            // ------------------------------------------

            Session.Clear();

            Session.RemoveAll();

            Session.Abandon();


            // ------------------------------------------
            // PREVENT CACHE
            // ------------------------------------------

            Response.Cache.SetCacheability(
                System.Web.HttpCacheability.NoCache);

            Response.Cache.SetNoStore();

            Response.Cache.SetExpires(
                DateTime.UtcNow.AddYears(-1));

            Response.Cache.SetRevalidation(
                System.Web.HttpCacheRevalidation.AllCaches);


            // ------------------------------------------
            // REDIRECT TO LOGIN
            // ------------------------------------------

            Response.Redirect(
                "~/Account/Login.aspx",
                false);

            Context.ApplicationInstance
                   .CompleteRequest();
        }
    }
}