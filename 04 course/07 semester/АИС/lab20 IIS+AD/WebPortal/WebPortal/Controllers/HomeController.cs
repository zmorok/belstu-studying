using System;
using System.Collections.Generic;
using System.Linq;
using System.DirectoryServices;
using System.Web;
using System.Web.Mvc;

using WebPortal.Models;

namespace WebPortal.Controllers
{
    public class HomeController : Controller
    {
        public ActionResult Index()
        {
            try
            {
                using (var root = new DirectoryEntry("LDAP://RootDSE"))
                {
                    string domain = root.Properties["defaultNamingContext"].Value.ToString();
                    ViewBag.Domain = domain.Replace("DC=", "").Replace(",", ".");
                }
                string username = User.Identity.Name;
                ViewBag.Username = username.Substring(username.IndexOf("\\") + 1);
                ViewBag.UserList = UserContext.Users();
            }
            catch (Exception ex)
            {
                ViewBag.Error = ex.Message;
            }

            return View();
        }

        public ActionResult About()
        {
            ViewBag.Message = "Your application description page.";

            return View();
        }

        public ActionResult Contact()
        {
            ViewBag.Message = "Your contact page.";

            return View();
        }
    }
}