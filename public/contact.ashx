<%@ WebHandler Language="C#" Class="ContactHandler" %>

using System;
using System.Configuration;
using System.Net;
using System.Net.Mail;
using System.Text.RegularExpressions;
using System.Web;
using System.Web.Caching;

// Receives the contact form (POST /contact.ashx) and emails it to the CalicoWay inbox.
// Mail settings and the mailbox password live in mail.config (never commit that file).
public class ContactHandler : IHttpHandler
{
    const int MaxPerWindow = 5;                  // submissions allowed per IP...
    const int MinFillMs = 3000;                  // minimum time on the page before sending
    const int MaxLinks = 2;                      // links allowed in a message
    static readonly TimeSpan Window = TimeSpan.FromMinutes(15); // ...in this window

    public bool IsReusable { get { return true; } }

    public void ProcessRequest(HttpContext ctx)
    {
        ctx.Response.ContentType = "application/json";
        ctx.Response.Cache.SetCacheability(HttpCacheability.NoCache);

        if (ctx.Request.HttpMethod != "POST") { Fail(ctx, 405, "Method not allowed."); return; }

        string name = Clean(ctx.Request.Form["name"], 100);
        string email = Clean(ctx.Request.Form["email"], 254);
        string message = (ctx.Request.Form["message"] ?? "").Trim();
        string honeypot = ctx.Request.Form["_gotcha"];

        // Bots fill the hidden field: pretend success and drop it.
        if (!string.IsNullOrEmpty(honeypot)) { Blocked(ctx, "honeypot", name, email); Ok(ctx); return; }

        // The page adds a token when it runs in a real browser. Scripts that post straight here don't have it.
        string tk = ctx.Request.Form["_tk"], sg = ctx.Request.Form["_sg"], el = ctx.Request.Form["_el"];
        if (string.IsNullOrEmpty(tk) || string.IsNullOrEmpty(sg))
        {
            Blocked(ctx, "no-token", name, email);
            Fail(ctx, 400, "Please enable JavaScript to use this form, or email info@calicoway.com.");
            return;
        }
        long loaded;
        if (!TryParseBase36(tk, out loaded) || Sign(loaded) != sg) { Blocked(ctx, "bad-token", name, email); Ok(ctx); return; }

        // People can't fill in the form in under 3 seconds; bots do it instantly.
        int elapsed;
        if (!int.TryParse(el, out elapsed) || elapsed < MinFillMs) { Blocked(ctx, "too-fast (" + el + " ms)", name, email); Ok(ctx); return; }

        // Spam markup, or a link in the name field: drop quietly.
        if (Regex.IsMatch(message, @"\[url|<a\s|\[link", RegexOptions.IgnoreCase) || Regex.IsMatch(name, @"https?://|www\.", RegexOptions.IgnoreCase))
        { Blocked(ctx, "spam-markup", name, email); Ok(ctx); return; }

        if (name.Length == 0 || email.Length == 0 || message.Length == 0) { Fail(ctx, 400, "Please fill in all fields."); return; }
        if (!Regex.IsMatch(email, @"^[^@\s]+@[^@\s]+\.[^@\s]+$")) { Fail(ctx, 400, "Please enter a valid email address."); return; }
        if (message.Length > 5000) { Fail(ctx, 400, "Message is too long."); return; }
        if (Regex.Matches(message, @"https?://|www\.", RegexOptions.IgnoreCase).Count > MaxLinks)
        { Blocked(ctx, "too-many-links", name, email); Fail(ctx, 400, "Please include no more than " + MaxLinks + " links in your message."); return; }

        if (TooMany(ctx.Request.UserHostAddress ?? "unknown")) { Fail(ctx, 429, "Too many messages. Please try again later."); return; }

        // Re-read mail.config on every send: edits to that file don't restart the site.
        ConfigurationManager.RefreshSection("appSettings");
        var s = ConfigurationManager.AppSettings;
        string settings = "host=" + s["Mail.Host"] + " port=" + s["Mail.Port"] + " ssl=" + s["Mail.EnableSsl"] + " user=" + s["Mail.User"];

        try
        {
            string from = s["Mail.From"];
            using (var mail = new MailMessage())
            {
                mail.From = new MailAddress(from, "CalicoWay Website");
                mail.To.Add(new MailAddress(s["Mail.To"] ?? from));
                mail.ReplyToList.Add(new MailAddress(email, name));   // hit Reply to answer the visitor
                mail.Subject = "Website message from " + name;
                mail.IsBodyHtml = false;
                mail.Body = "Name: " + name + "\r\nEmail: " + email + "\r\nSent: " + DateTime.Now.ToString("f") +
                            "\r\nIP: " + ctx.Request.UserHostAddress + "\r\n\r\n" + message;

                using (var smtp = new SmtpClient(s["Mail.Host"], int.Parse(s["Mail.Port"] ?? "587")))
                {
                    smtp.EnableSsl = (s["Mail.EnableSsl"] ?? "false").Trim().ToLowerInvariant() == "true";
                    smtp.DeliveryMethod = SmtpDeliveryMethod.Network;
                    smtp.UseDefaultCredentials = false;
                    smtp.Credentials = new NetworkCredential(s["Mail.User"], s["Mail.Password"]);
                    smtp.Timeout = 15000;
                    smtp.Send(mail);
                }
            }
            Ok(ctx);
        }
        catch (Exception ex)
        {
            // Log details for troubleshooting, but never show them to visitors.
            // App_Data is never served by IIS; open the log in Plesk File Manager.
            try
            {
                string dir = ctx.Server.MapPath("~/App_Data");
                System.IO.Directory.CreateDirectory(dir);
                System.IO.File.AppendAllText(System.IO.Path.Combine(dir, "contact-errors.log"),
                    DateTime.Now.ToString("yyyy-MM-dd HH:mm:ss") + "  [" + settings + "]\r\n" + ex + "\r\n\r\n");
            }
            catch { }
            Fail(ctx, 500, "Sorry, your message could not be sent. Please email us directly.");
        }
    }

    static string Clean(string v, int max)
    {
        v = (v ?? "").Trim().Replace("\r", " ").Replace("\n", " ");   // no header injection
        return v.Length > max ? v.Substring(0, max) : v;
    }

    static bool TooMany(string ip)
    {
        string key = "contact-rate:" + ip;
        var cache = HttpRuntime.Cache;
        lock (cache)
        {
            int count = cache[key] is int ? (int)cache[key] : 0;
            if (count >= MaxPerWindow) return true;
            cache.Insert(key, count + 1, null, DateTime.UtcNow.Add(Window), Cache.NoSlidingExpiration);
            return false;
        }
    }

    // Must match sign() in the contact page script.
    static string Sign(long t)
    {
        long v = ((t % 1000003L) * 31L + 17L) % 999983L;
        return ToBase36(v);
    }

    static string ToBase36(long v)
    {
        const string digits = "0123456789abcdefghijklmnopqrstuvwxyz";
        if (v == 0) return "0";
        string r = "";
        while (v > 0) { r = digits[(int)(v % 36)] + r; v /= 36; }
        return r;
    }

    static bool TryParseBase36(string s, out long v)
    {
        v = 0;
        if (s.Length == 0 || s.Length > 12) return false;
        foreach (char c in s.ToLowerInvariant())
        {
            int d = c >= '0' && c <= '9' ? c - '0' : c >= 'a' && c <= 'z' ? c - 'a' + 10 : -1;
            if (d < 0) return false;
            v = v * 36 + d;
        }
        return true;
    }

    // Records blocked attempts in App_Data\contact-blocked.log (kept under 1 MB).
    static void Blocked(HttpContext ctx, string reason, string name, string email)
    {
        try
        {
            string dir = ctx.Server.MapPath("~/App_Data");
            System.IO.Directory.CreateDirectory(dir);
            string path = System.IO.Path.Combine(dir, "contact-blocked.log");
            if (System.IO.File.Exists(path) && new System.IO.FileInfo(path).Length > 1024 * 1024) System.IO.File.Delete(path);
            System.IO.File.AppendAllText(path, DateTime.Now.ToString("yyyy-MM-dd HH:mm:ss") + "  " + reason + "  ip=" +
                ctx.Request.UserHostAddress + "  name=" + name + "  email=" + email + "\r\n");
        }
        catch { }
    }

    static void Ok(HttpContext ctx) { ctx.Response.Write("{\"ok\":true}"); }

    static void Fail(HttpContext ctx, int status, string msg)
    {
        ctx.Response.StatusCode = status;
        ctx.Response.TrySkipIisCustomErrors = true;
        ctx.Response.Write("{\"ok\":false,\"error\":\"" + HttpUtility.JavaScriptStringEncode(msg) + "\"}");
    }
}
