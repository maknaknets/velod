using System;
using System.Windows;
using System.Windows.Media;

namespace BikeShop
{
    /// <summary>Авторизованный пользователь.</summary>
    public class User
    {
        public int Id { get; set; }
        public string FullName { get; set; } = "";
        public string RoleName { get; set; } = "";

        public bool IsAdmin
        {
            get { return RoleName == "Администратор"; }
        }

        public bool IsManager
        {
            get { return RoleName == "Менеджер"; }
        }
    }

    /// <summary>Элемент справочника для выпадающих списков.</summary>
    public class LookupItem
    {
        public int Id { get; set; }
        public string Name { get; set; } = "";
    }

    /// <summary>Строка состава заказа: артикул товара и количество.</summary>
    public class OrderLine
    {
        public string Article { get; set; } = "";
        public int Quantity { get; set; }
    }

    /// <summary>Заказ.</summary>
    public class Order
    {
        public int Id { get; set; }
        public string ItemsText { get; set; } = "";
        public DateTime OrderDate { get; set; }
        public DateTime DeliveryDate { get; set; }
        public int PickupPointId { get; set; }
        public string Address { get; set; } = "";
        public int StatusId { get; set; }
        public string StatusName { get; set; } = "";
    }

    /// <summary>Товар. Содержит данные из БД и свойства для оформления строки списка.</summary>
    public class Product
    {
        // Скидка выше этого значения подсвечивается цветом из руководства по стилю
        private const int HighDiscountLimit = 15;

        public int Id { get; set; }
        public string Article { get; set; } = "";
        public string Name { get; set; } = "";
        public string Category { get; set; } = "";
        public string Description { get; set; } = "";
        public string Manufacturer { get; set; } = "";
        public string Supplier { get; set; } = "";
        public string Unit { get; set; } = "";
        public decimal Price { get; set; }
        public int StockQuantity { get; set; }
        public int Discount { get; set; }
        public string PhotoName { get; set; }

        /// <summary>Цена с учётом скидки.</summary>
        public decimal FinalPrice
        {
            get { return Math.Round(Price * (100 - Discount) / 100, 2); }
        }

        /// <summary>Старая цена показывается (перечёркнутой), только если есть скидка.</summary>
        public Visibility OldPriceVisibility
        {
            get { return Discount > 0 ? Visibility.Visible : Visibility.Collapsed; }
        }

        public string DiscountText
        {
            get { return Discount + "%"; }
        }

        /// <summary>Фото товара или картинка-заглушка, если фото нет.</summary>
        public ImageSource Photo
        {
            get { return ImageStorage.LoadProductPhoto(PhotoName); }
        }

        /// <summary>Цвет фона строки: нет на складе - особый цвет, большая скидка - цвет из руководства по стилю.</summary>
        public Brush RowBackground
        {
            get
            {
                if (StockQuantity <= 0)
                    return Make("#D3D3D3");
                if (Discount > HighDiscountLimit)
                    return Make("#483D8B");
                return Brushes.White;
            }
        }

        /// <summary>Строка для поиска по всем текстовым полям.</summary>
        public string SearchText
        {
            get
            {
                string all = Article + " " + Name + " " + Category + " " + Description + " "
                    + Manufacturer + " " + Supplier + " " + Unit;
                return all.ToLower();
            }
        }

        private static Brush Make(string hex)
        {
            return (Brush)new BrushConverter().ConvertFromString(hex);
        }
    }
}
