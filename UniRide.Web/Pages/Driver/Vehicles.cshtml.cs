using Microsoft.AspNetCore.Mvc;
using Microsoft.AspNetCore.Mvc.RazorPages;
using Microsoft.Data.SqlClient;

namespace UniRide.Pages.Driver;

public class VehiclesModel : PageModel
{
    private readonly Db Db;
    public VehiclesModel(Db db) { Db = db; }

    public List<Row> Vehicles;

    // 1. List my vehicles
    public void OnGet() { Vehicles = Db.Query(Q.DriverVehicles, new { DriverID = User.Id() }); }

    // 2. Add a vehicle
    public IActionResult OnPostAdd(string plate, string brand, string model, string color, int? year, int seats)
    {
        if (string.IsNullOrWhiteSpace(plate) || string.IsNullOrWhiteSpace(brand) || string.IsNullOrWhiteSpace(model))
        { TempData["Err"] = "Plate number, brand and model are required."; return RedirectToPage(); }
        try
        {
            Db.Exec(@"INSERT INTO dbo.Vehicle (PlateNumber, Brand, Model, Color, [Year], SeatCapacity, DriverID)
                      VALUES (@plate, @brand, @model, @color, @year, @seats, @d)",
                    new { plate = plate.Trim(), brand = brand.Trim(), model = model.Trim(),
                          color = string.IsNullOrWhiteSpace(color) ? null : color.Trim(), year, seats, d = User.Id() });
            TempData["Msg"] = "Vehicle added.";
        }
        catch (SqlException ex) { TempData["Err"] = Sx.Of(ex); }
        return RedirectToPage();
    }
}
