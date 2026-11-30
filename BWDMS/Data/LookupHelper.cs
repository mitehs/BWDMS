using System;
using System.Collections.Generic;
using System.Data;
using System.Data.SqlClient;
using System.Web.UI.WebControls;

namespace BWDMS.Data
{
    /// <summary>
    /// Binds option lists (DropDownList / CheckBoxList) from dbo.AppLookups.
    ///
    /// Every choice shown in the UI now lives in the database, not in markup
    /// or code. Add/change a row in Database\07_Lookups.sql (or edit the row
    /// directly) and every page using that Category picks it up.
    ///
    /// Items are always cleared first, so this is safe to call after a
    /// declarative list has rendered its own (now removed) items.
    /// </summary>
    public static class LookupHelper
    {
        /// <summary>
        /// Replace all items in a list control with the values of one Category.
        /// </summary>
        public static void Bind(ListControl control, string category)
        {
            if (control == null)
            {
                return;
            }

            control.Items.Clear();

            foreach (LookupItem item in Items(category))
            {
                control.Items.Add(
                    new ListItem(item.Label, item.Code));
            }
        }


        /// <summary>
        /// Return the options of a Category as Text/Value pairs, in SortOrder.
        /// </summary>
        public static List<LookupItem> Items(string category)
        {
            List<LookupItem> result = new List<LookupItem>();

            if (string.IsNullOrWhiteSpace(category))
            {
                return result;
            }

            const string query = @"
                SELECT Code, Label
                FROM dbo.AppLookups
                WHERE Category = @Category
                  AND IsActive = 1
                ORDER BY SortOrder, Label";

            using (SqlConnection con = DatabaseHelper.GetConnection())
            {
                using (SqlCommand cmd = new SqlCommand(query, con))
                {
                    cmd.Parameters.Add(
                        "@Category",
                        SqlDbType.NVarChar,
                        100).Value = category;

                    con.Open();

                    using (SqlDataReader reader = cmd.ExecuteReader())
                    {
                        while (reader.Read())
                        {
                            result.Add(new LookupItem(
                                reader["Label"].ToString(),
                                reader["Code"] == DBNull.Value
                                    ? string.Empty
                                    : reader["Code"].ToString()));
                        }
                    }
                }
            }

            return result;
        }


        public sealed class LookupItem
        {
            public LookupItem(string label, string code)
            {
                Label = label;
                Code = code;
            }

            public string Label { get; private set; }
            public string Code { get; private set; }
        }
    }
}
