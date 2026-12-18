using System;
using System.Collections.Generic;
using System.Linq;
using System.Windows;
using System.Windows.Controls;

namespace BikeShop
{
    /// <summary>
    /// Список товаров. Гость и клиент видят только список; менеджер и администратор
    /// - ещё поиск, сортировку и фильтр; администратор - добавление и редактирование.
    /// </summary>
    public partial class ProductsWindow : Window
    {
        private readonly User currentUser;
        private List<Product> allProducts = new List<Product>();
        private bool isReady = false;

        /// <param name="user">Пользователь; null - гость.</param>
        public ProductsWindow(User user)
        {
            InitializeComponent();
            currentUser = user;
            UserNameTextBlock.Text = user == null ? "Гость" : user.FullName;
            ConfigureByRole();
            LoadProducts();

            isReady = true;
            ApplyView();
        }

        private bool CanManage
        {
            get { return currentUser != null && (currentUser.IsAdmin || currentUser.IsManager); }
        }

        private bool IsAdmin
        {
            get { return currentUser != null && currentUser.IsAdmin; }
        }

        /// <summary>Показывает элементы управления в зависимости от роли.</summary>
        private void ConfigureByRole()
        {
            ToolPanel.Visibility = CanManage ? Visibility.Visible : Visibility.Collapsed;
            AddButton.Visibility = IsAdmin ? Visibility.Visible : Visibility.Collapsed;
            OrdersButton.Visibility = CanManage ? Visibility.Visible : Visibility.Collapsed;
        }

        private void LoadProducts()
        {
            try
            {
                allProducts = Db.GetProducts();
            }
            catch (Exception ex)
            {
                allProducts = new List<Product>();
                MessageBox.Show("Не удалось загрузить список товаров из базы данных.\n\n" + ex.Message,
                    "Ошибка загрузки", MessageBoxButton.OK, MessageBoxImage.Error);
            }
        }

        /// <summary>
        /// Применяет поиск, фильтр и сортировку вместе. Вызывается при любом изменении
        /// параметров, поэтому ранее выбранная сортировка сохраняется.
        /// </summary>
        private void ApplyView()
        {
            if (!isReady)
                return;
            IEnumerable<Product> result = allProducts;
            if (CanManage)
            {
                string text = SearchTextBox.Text.Trim().ToLower();
                if (text != "")
                    result = result.Where(p => p.SearchText.Contains(text));
                result = ApplyFilter(result);
                result = ApplySort(result);
            }
            ProductsListBox.ItemsSource = result.ToList();
        }

        /// <summary>Фильтр по размеру скидки: 0-11,99%, 12-18,99%, 19% и более.</summary>
        private IEnumerable<Product> ApplyFilter(IEnumerable<Product> products)
        {
            switch (FilterComboBox.SelectedIndex)
            {
                case 1: return products.Where(p => p.Discount < 12);
                case 2: return products.Where(p => p.Discount >= 12 && p.Discount < 19);
                case 3: return products.Where(p => p.Discount >= 19);
                default: return products;
            }
        }

        private IEnumerable<Product> ApplySort(IEnumerable<Product> products)
        {
            switch (SortComboBox.SelectedIndex)
            {
                case 1: return products.OrderBy(p => p.StockQuantity);
                case 2: return products.OrderByDescending(p => p.StockQuantity);
                case 3: return products.OrderBy(p => p.Price);
                case 4: return products.OrderByDescending(p => p.Price);
                case 5: return products.OrderBy(p => p.Discount);
                case 6: return products.OrderByDescending(p => p.Discount);
                default: return products;
            }
        }

        private void SearchTextBox_TextChanged(object sender, TextChangedEventArgs e)
        {
            ApplyView();
        }

        private void SortComboBox_SelectionChanged(object sender, SelectionChangedEventArgs e)
        {
            ApplyView();
        }

        private void FilterComboBox_SelectionChanged(object sender, SelectionChangedEventArgs e)
        {
            ApplyView();
        }

        /// <summary>Клик по товару: администратор открывает форму редактирования.</summary>
        private void ProductsListBox_SelectionChanged(object sender, SelectionChangedEventArgs e)
        {
            Product selected = ProductsListBox.SelectedItem as Product;
            if (selected == null)
                return;
            ProductsListBox.SelectedItem = null;
            if (!IsAdmin)
                return;
            OpenEditor(selected);
        }

        private void AddButton_Click(object sender, RoutedEventArgs e)
        {
            OpenEditor(null);
        }

        /// <summary>
        /// Открывает форму товара. Окно модальное (ShowDialog), поэтому открыть
        /// сразу несколько окон редактирования невозможно.
        /// </summary>
        private void OpenEditor(Product product)
        {
            ProductEditWindow window = new ProductEditWindow(product);
            window.Owner = this;
            window.ShowDialog();
            LoadProducts();

            ApplyView();
        }

        private void OrdersButton_Click(object sender, RoutedEventArgs e)
        {
            OrdersWindow window = new OrdersWindow(currentUser);
            window.Owner = this;
            window.ShowDialog();
        }

        private void LogoutButton_Click(object sender, RoutedEventArgs e)
        {
            MainWindow loginWindow = new MainWindow();
            loginWindow.Show();
            Close();
        }
    }
}
