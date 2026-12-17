using System.Xml.Linq;
using Microsoft.AspNetCore.DataProtection.Repositories;

namespace UniRide;

public class DbKeyRepository(Db db) : IXmlRepository
{
    public IReadOnlyCollection<XElement> GetAllElements()
    {
        var xml = db.Scalar("SELECT STRING_AGG(Xml, '') FROM dbo.DataProtectionKeys", new { }) as string;
        return XElement.Parse("<keys>" + xml + "</keys>").Elements().ToList();
    }

    public void StoreElement(XElement element, string friendlyName) =>
        db.Scalar("INSERT INTO dbo.DataProtectionKeys (Xml) VALUES (@xml)",
            new { xml = element.ToString(SaveOptions.DisableFormatting) });
}
