using System;
using System.Data.SqlClient;
using System.Collections.Generic;
using System.Text;
using System.Web.Script.Serialization;
using System.Text.RegularExpressions;

// One local PHP call per process. Never pass passwords or SQL in the command line.
class SqlBridge {
    public class Request {
        public string server, database, user, sql;
        public string[] args;
        public bool script, web;
    }
    static void Main() {
        Console.InputEncoding = Console.OutputEncoding = new UTF8Encoding(false);
        var json = new JavaScriptSerializer { MaxJsonLength = 16777216 };
        var rows = new List<Dictionary<string,object>>();
        try {
            var r = json.Deserialize<Request>(Console.In.ReadToEnd());
            var options = new SqlConnectionStringBuilder {
                DataSource=r.server, InitialCatalog=r.database, IntegratedSecurity=true,
                ConnectTimeout=5, Pooling=false, ApplicationName="HocVu66"
            };
            using(var db = new SqlConnection(options.ConnectionString)) {
                db.Open();
                using(var init = db.CreateCommand()) {
                    init.CommandText="SET ANSI_DEFAULTS ON; SET IMPLICIT_TRANSACTIONS OFF; SET ARITHABORT ON; SET CONCAT_NULL_YIELDS_NULL ON; SET NUMERIC_ROUNDABORT OFF; SET NOCOUNT ON;";
                    if(r.web) init.CommandText+="EXECUTE AS USER = 'hv_web' WITH NO REVERT;";
                    if(r.user!=null) {
                        if(!Regex.IsMatch(r.user, @"\Aq66_[a-z0-9_]{1,36}\z")) throw new Exception("Invalid principal");
                        r.sql="EXECUTE AS USER = N'"+r.user+"'; IF NOT EXISTS(SELECT 1 FROM dbo.v_Toi) THROW 50100,N'Tài khoản đã khóa.',1; "+r.sql;
                        
                    }
                    init.ExecuteNonQuery();
                }
                var batches = r.script ? Regex.Split(r.sql, @"(?im)^[ \t]*GO[ \t]*\r?$") : new[]{r.sql};
                foreach(string batch in batches) {
                    if(String.IsNullOrWhiteSpace(batch)) continue;
                    using(var cmd = new SqlCommand(batch,db)) {
                        for(int i=0;i<r.args.Length;i++)
                            cmd.Parameters.AddWithValue("@p"+i, (object)r.args[i] ?? DBNull.Value);
                        using(var reader = cmd.ExecuteReader()) {
                            do {
                                while(reader.Read()) {
                                    var row = new Dictionary<string,object>();
                                    for(int i=0;i<reader.FieldCount;i++) {
                                        object v=reader.GetValue(i);
                                        row[reader.GetName(i)] = v is DateTime ? ((DateTime)v).ToString("yyyy-MM-dd") : v==DBNull.Value ? null : v;
                                    }
                                    rows.Add(row);
                                }
                            } while(reader.NextResult());
                        }
                    }
                }
            }
            Console.Write(json.Serialize(new {rows}));
        } catch(Exception ex) {
            var sql=ex as SqlException;
            Console.Write(json.Serialize(new {error=ex.Message,number=sql==null ? -1 : sql.Number}));
        }
    }
}

