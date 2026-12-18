using System;
using System.Collections.Generic;
using System.Globalization;
using System.Linq;
using System.Windows;
using System.Windows.Controls;
using Microsoft.Win32;

namespace BikeShop
{
    /// <summary>Форма добавления / редактирования товара (доступна администратору).</summary>
    public partial class ProductEditWindow : Window
    {
        private readonly Product product;
        private readonly bool isNew;
        private string selectedImagePath = null;

        /// <param name="existing">Редактируемый товар; null - добавление нового.</param>
        public ProductEditWindow(Product existing)
        {
            InitializeComponent();
            isNew = existing == null;
            product = isNew ? new Product() : existing;
            Title = "ВелосипедДрайв - " + (isNew ? "Добавление товара" : "Редактирование товара");
            FillForm();
        }

        /// <summary>Подгружает значения товара из БД в поля формы.</summary>
        private void FillForm()
        {
            try
            {
                FillComboBox(CategoryComboBox, "categories", "category_id", "category_name", product.Category);
                ManufacturerTextBox.Text = product.Manufacturer;
                FillComboBox(SupplierComboBox, "suppliers", "supplier_id", "supplier_name", product.Supplier);
            }
            catch (Exception ex)
            {
                MessageBox.Show("Не удалось загрузить справочники из базы данных.\n\n" + ex.Message,
                    "Ошибка загрузки", MessageBoxButton.OK, MessageBoxImage.Error);
            }
            if (isNew)
            {
                // ID новому товару присваивается автоматически, поэтому не показываем его
                IdPanel.Visibility = Visibility.Collapsed;
                DeleteButton.Visibility = Visibility.Collapsed;
                UnitTextBox.Text = "шт.";
            }
            else
            {
                IdTextBox.Text = product.Id.ToString();
                ArticleTextBox.Text = product.Article;
                NameTextBox.Text = product.Name;
                DescriptionTextBox.Text = product.Description;
                PriceTextBox.Text = product.Price.ToString("0.00");
                UnitTextBox.Text = product.Unit;
                QuantityTextBox.Text = product.StockQuantity.ToString();
                DiscountTextBox.Text = product.Discount.ToString();
            }
            PhotoImage.Source = product.Photo;
        }

        private void FillComboBox(ComboBox box, string table, string idColumn, string nameColumn, string selectedName)
        {
            List<LookupItem> items = Db.GetLookup(table, idColumn, nameColumn);
            box.ItemsSource = items;
            box.DisplayMemberPath = "Name";
            box.SelectedItem = items.FirstOrDefault(i => i.Name == selectedName);
        }

        private string GetComboBoxName(ComboBox box)
        {
            LookupItem item = box.SelectedItem as LookupItem;
            return item == null ? "" : item.Name;
        }

        private string ReadManufacturer()
        {
            return ManufacturerTextBox.Text.Trim();
        }

        private string ReadSupplier()
        {
            return GetComboBoxName(SupplierComboBox);
        }

        private void ChoosePhotoButton_Click(object sender, RoutedEventArgs e)
        {
            OpenFileDialog dialog = new OpenFileDialog();
            dialog.Title = "Выбор фотографии товара";
            dialog.Filter = "Изображения (*.jpg;*.jpeg;*.png)|*.jpg;*.jpeg;*.png";
            if (dialog.ShowDialog() != true)
                return;
            try
            {
                PhotoImage.Source = ImageStorage.Load(dialog.FileName);
                selectedImagePath = dialog.FileName;
            }
            catch (Exception)
            {
                MessageBox.Show("Не удалось открыть файл как изображение. Выберите файл JPG или PNG.",
                    "Ошибка изображения", MessageBoxButton.OK, MessageBoxImage.Error);
            }
        }

        /// <summary>Проверяет поля формы. Возвращает текст ошибки или null, если всё верно.</summary>
        private string Validate(out decimal price, out int quantity, out int discount)
        {
            price = 0;
            quantity = 0;
            discount = 0;
            if (ArticleTextBox.Text.Trim() == "")
                return "Укажите артикул товара.";
            if (NameTextBox.Text.Trim() == "")
                return "Укажите наименование товара.";
            if (GetComboBoxName(CategoryComboBox) == "")
                return "Выберите категорию товара из выпадающего списка.";
            if (ReadManufacturer() == "")
                return "Укажите производителя товара.";
            if (ReadSupplier() == "")
                return "Укажите поставщика товара.";
            if (UnitTextBox.Text.Trim() == "")
                return "Укажите единицу измерения, например: шт.";
            string priceText = PriceTextBox.Text.Trim().Replace('.', ',');
            if (!decimal.TryParse(priceText, NumberStyles.Number, new CultureInfo("ru-RU"), out price))
                return "Цена должна быть числом, например 1250,50.";
            if (price < 0)
                return "Цена не может быть отрицательной. Введите значение 0 или больше.";
            if (!int.TryParse(QuantityTextBox.Text.Trim(), out quantity))
                return "Количество на складе должно быть целым числом.";
            if (quantity < 0)
                return "Количество на складе не может быть отрицательным. Введите значение 0 или больше.";
            if (!int.TryParse(DiscountTextBox.Text.Trim(), out discount))
                return "Скидка должна быть целым числом от 0 до 100.";
            if (discount < 0 || discount > 100)
                return "Скидка должна быть в пределах от 0 до 100 процентов.";
            return null;
        }

        private void SaveButton_Click(object sender, RoutedEventArgs e)
        {
            decimal price;
            int quantity;
            int discount;
            string error = Validate(out price, out quantity, out discount);
            if (error != null)
            {
                MessageBox.Show(error, "Проверьте введённые данные", MessageBoxButton.OK, MessageBoxImage.Warning);
                return;
            }
            string oldPhoto = product.PhotoName;
            try
            {
                product.Article = ArticleTextBox.Text.Trim();
                product.Name = NameTextBox.Text.Trim();
                product.Category = GetComboBoxName(CategoryComboBox);
                product.Description = DescriptionTextBox.Text.Trim();
                product.Manufacturer = ReadManufacturer();
                product.Supplier = ReadSupplier();
                product.Unit = UnitTextBox.Text.Trim();
                product.Price = Math.Round(price, 2);
                product.StockQuantity = quantity;
                product.Discount = discount;
                if (selectedImagePath != null)
                    product.PhotoName = ImageStorage.SaveResized(selectedImagePath);
                Db.SaveProduct(product, isNew);
                if (selectedImagePath != null)
                    ImageStorage.Delete(oldPhoto);
                DialogResult = true;
            }
            catch (Exception ex)
            {
                MessageBox.Show("Не удалось сохранить товар.\n\n" + ex.Message,
                    "Ошибка сохранения", MessageBoxButton.OK, MessageBoxImage.Error);
            }
        }

        private void DeleteButton_Click(object sender, RoutedEventArgs e)
        {
            try
            {
                if (Db.ProductInOrders(product.Id))
                {
                    MessageBox.Show("Этот товар входит в состав заказов, поэтому его нельзя удалить. "
                        + "Сначала удалите или измените соответствующие заказы.",
                        "Удаление невозможно", MessageBoxButton.OK, MessageBoxImage.Warning);
                    return;
                }
                MessageBoxResult answer = MessageBox.Show(
                    "Удалить товар «" + product.Name + "»? Это действие нельзя отменить.",
                    "Подтверждение удаления", MessageBoxButton.YesNo, MessageBoxImage.Warning);
                if (answer != MessageBoxResult.Yes)
                    return;
                Db.DeleteProduct(product.Id);
                ImageStorage.Delete(product.PhotoName);
                DialogResult = true;
            }
            catch (Exception ex)
            {
                MessageBox.Show("Не удалось удалить товар.\n\n" + ex.Message,
                    "Ошибка удаления", MessageBoxButton.OK, MessageBoxImage.Error);
            }
        }

        private void CancelButton_Click(object sender, RoutedEventArgs e)
        {
            DialogResult = false;
        }
    }
}
