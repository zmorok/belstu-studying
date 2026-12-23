using System.Collections.Generic;
using System.DirectoryServices;

namespace WebPortal.Models
{
    public class UserContext
    {
        public static List<UserModel> Users()
        {
            var userList = new List<UserModel>();
            using (var domain = new DirectoryEntry("LDAP://DC=DNSAD,DC=com"))
            using (var searcher = new DirectorySearcher(domain))
            {
                searcher.Filter = "(&(objectCategory=person)(objectClass=user))";
                using (var results = searcher.FindAll())
                {
                    foreach (SearchResult result in results)
                    {
                        var res = result.Properties;
                        var user = new UserModel();

                        string surname = res["sn"].Count > 0 ? res["sn"][0].ToString() : "";
                        string firstName = res["givenname"].Count > 0 ? res["givenname"][0].ToString() : "";
                        user.Username = (surname + " " + firstName).Trim();
                        user.Login = res["samaccountname"].Count > 0 ? res["samaccountname"][0].ToString() : "";
                        user.Phone = res["telephonenumber"].Count > 0 ? res["telephonenumber"][0].ToString() : "";
                        user.Email = res["mail"].Count > 0 ? res["mail"][0].ToString() : "";
                        userList.Add(user);
                    }
                }
            }

            return userList;
        }
    }
}