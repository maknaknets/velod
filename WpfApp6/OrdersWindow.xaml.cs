using System;
using System.Collections.Generic;
using System.Windows;
using System.Windows.Controls;

namespace BikeShop
{
    /// <summary>
    /// Список заказов для менеджера и администратора.
    /// Добавлять, редактировать и удалять заказы может только администратор.
    /// </summary>
    public partial class OrdersWindow : Window
    {
        private readonly User currentUser;

        public OrdersWindow(User user)
        {
            InitializeComponent();
            currentUser = user;
            UserNameTextBlock.Text = user.FullName;
            AddButton.Visibility = user.IsAdmin ? Visibility.Visible : Visibility.Collapsed;
            LoadOrders();
        }

        private void LoadOrders()
        {
            try
            {
                OrdersListBox.ItemsSource = Db.GetOrders();
            }
            catch (Exception ex)
            {
                MessageBox.Show("Не удалось загрузить заказы из базы данных.\n\n" + ex.Message,
                    "Ошибка загрузки", MessageBoxButton.OK, MessageBoxImage.Error);
            }
        }

        /// <summary>Клик по заказу: администратор открывает форму редактирования.</summary>
        private void OrdersListBox_SelectionChanged(object sender, SelectionChangedEventArgs e)
        {
            Order selected = OrdersListBox.SelectedItem as Order;
            if (selected == null)
                return;
            OrdersListBox.SelectedItem = null;
            if (!currentUser.IsAdmin)
                return;
            OpenEditor(selected);
        }

        private void AddButton_Click(object sender, RoutedEventArgs e)
        {
            OpenEditor(null);
        }

        private void OpenEditor(Order order)
        {
            OrderEditWindow window = new OrderEditWindow(order, currentUser);
            window.Owner = this;
            window.ShowDialog();
            LoadOrders();
        }

        private void BackButton_Click(object sender, RoutedEventArgs e)
        {
            Close();
        }
    }
}
