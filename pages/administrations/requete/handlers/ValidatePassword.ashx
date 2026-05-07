<%@ WebHandler Language="C#" Class="ValidatePassword" %>
using System;
using System.Collections.Generic;
using System.Configuration;
using System.Web;
using System.Web.Script.Serialization;

public class ValidatePassword : IHttpHandler
{
    private static readonly string adminPassword = ConfigurationManager.AppSettings["AdminSQLPassword"] ?? "Admin123!";

    public void ProcessRequest(HttpContext context)
    {
        context.Response.ContentType = "application/json";
        context.Response.Headers.Add("Access-Control-Allow-Origin", "*");
        
        try
        {
            if (context.Request.HttpMethod == "GET")
            {
                // Vérifier si session déjà débloquée
                bool isUnlocked = context.Session["IsAdminUnlocked"] != null && (bool)context.Session["IsAdminUnlocked"];
                var result = new { success = true, isUnlocked = isUnlocked };
                context.Response.Write(new JavaScriptSerializer().Serialize(result));
                return;
            }
            
            // POST: valider le mot de passe
            string jsonBody = new System.IO.StreamReader(context.Request.InputStream).ReadToEnd();
            var data = new JavaScriptSerializer().Deserialize<Dictionary<string, object>>(jsonBody);
            string password = data.ContainsKey("password") ? data["password"].ToString() : "";
            
            if (password == adminPassword)
            {
                context.Session["IsAdminUnlocked"] = true;
                var result = new { success = true, message = "Console débloquée" };
                context.Response.Write(new JavaScriptSerializer().Serialize(result));
            }
            else
            {
                var result = new { success = false, message = "Mot de passe incorrect" };
                context.Response.Write(new JavaScriptSerializer().Serialize(result));
            }
        }
        catch (Exception ex)
        {
            var result = new { success = false, message = ex.Message };
            context.Response.Write(new JavaScriptSerializer().Serialize(result));
        }
    }

    public bool IsReusable { get { return false; } }
}