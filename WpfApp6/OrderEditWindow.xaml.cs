using System;
using System.Collections.Generic;
using System.Linq;
using System.Windows;

namespace BikeShop
{
    /// <summary>Форма добавления / редактирования заказа (доступна администратору).</summary>
    public partial class OrderEditWindow : Window
    {
        private readonly Order order;
        private readonly bool isNew;
        private readonly User currentUser;

        /// <param name="existing">Редактируемый заказ; null - добавление нового.</param>
        public OrderEditWindow(Order existing, User user)
        {
            InitializeComponent();
            currentUser = user;
            isNew = existing == null;
            order = isNew ? new Order() : existing;
            Title = "ВелосипедДрайв - " + (isNew ? "Добавление заказа" : "Редактирование заказа");
            FillForm();
        }

        private void FillForm()
        {
            try
            {
                StatusComboBox.ItemsSource = Db.GetLookup("order_statuses", "status_id", "status_name");
                PickupPointComboBox.ItemsSource = Db.GetLookup("pickup_points", "pickup_point_id", "address");
            }
            catch (Exception ex)
            {
                MessageBox.Show("Не удалось загрузить справочники из базы данных.\n\n" + ex.Message,
                    "Ошибка загрузки", MessageBoxButton.OK, MessageBoxImage.Error);
            }
            if (isNew)
            {
                IdPanel.Visibility = Visibility.Collapsed;
                DeleteButton.Visibility = Visibility.Collapsed;
                OrderDatePicker.SelectedDate = DateTime.Today;
                return;
            }
            IdTextBox.Text = order.Id.ToString();
            ItemsTextBox.Text = order.ItemsText;
            StatusComboBox.SelectedValue = order.StatusId;
            PickupPointComboBox.SelectedValue = order.PickupPointId;
            OrderDatePicker.SelectedDate = order.OrderDate;
            DeliveryDatePicker.SelectedDate = order.DeliveryDate;
        }

        /// <summary>
        /// Разбирает строку «артикул, количество, артикул, количество».
        /// Возвращает текст ошибки или null, если строка верна.
        /// </summary>
        private string ParseItems(string text, List<OrderLine> lines)
        {
            HashSet<string> articles = new HashSet<string>(
                Db.GetProducts().Select(p => p.Article), StringComparer.OrdinalIgnoreCase);
            string[] parts = text.Split(',');
            if (parts.Length < 2 || parts.Length % 2 != 0)
                return "Артикул заказа введён неверно. Используйте формат: артикул, количество, артикул, количество "
                    + "(например: G843H5, 1, F325D4, 2).";
            for (int i = 0; i < parts.Length; i += 2)
            {
                string article = parts[i].Trim();
                if (!articles.Contains(article))
                    return "Товар с артикулом «" + article + "» не найден. Проверьте артикул в списке товаров.";
                int quantity;
                if (!int.TryParse(parts[i + 1].Trim(), out quantity) || quantity <= 0)
                    return "Количество для артикула «" + article + "» должно быть целым числом больше 0.";
                if (lines.Any(l => string.Equals(l.Article, article, StringComparison.OrdinalIgnoreCase)))
                    return "Артикул «" + article + "» указан в заказе дважды. Объедините количество в одну запись.";
                OrderLine line = new OrderLine();
                line.Article = article;
                line.Quantity = quantity;
                lines.Add(line);
            }
            return null;
        }

        private void SaveButton_Click(object sender, RoutedEventArgs e)
        {
            List<OrderLine> lines = new List<OrderLine>();
            string error = null;
            try
            {
                error = ParseItems(ItemsTextBox.Text.Trim(), lines);
            }
            catch (Exception ex)
            {
                MessageBox.Show("Не удалось проверить артикулы по базе данных.\n\n" + ex.Message,
                    "Ошибка базы данных", MessageBoxButton.OK, MessageBoxImage.Error);
                return;
            }
            if (error == null && StatusComboBox.SelectedValue == null)
                error = "Выберите статус заказа из списка.";
            if (error == null && PickupPointComboBox.SelectedValue == null)
                error = "Выберите адрес пункта выдачи из списка.";
            if (error == null && OrderDatePicker.SelectedDate == null)
                error = "Укажите дату заказа.";
            if (error == null && DeliveryDatePicker.SelectedDate == null)
                error = "Укажите дату выдачи.";
            if (error == null && DeliveryDatePicker.SelectedDate < OrderDatePicker.SelectedDate)
                error = "Дата выдачи не может быть раньше даты заказа. Исправьте даты.";
            if (error != null)
            {
                MessageBox.Show(error, "Проверьте введённые данные", MessageBoxButton.OK, MessageBoxImage.Warning);
                return;
            }
            try
            {
                order.StatusId = (int)StatusComboBox.SelectedValue;
                order.PickupPointId = (int)PickupPointComboBox.SelectedValue;
                order.OrderDate = OrderDatePicker.SelectedDate.Value;
                order.DeliveryDate = DeliveryDatePicker.SelectedDate.Value;
                Db.SaveOrder(order, isNew, lines, currentUser.Id);
                DialogResult = true;
            }
            catch (Exception ex)
            {
                MessageBox.Show("Не удалось сохранить заказ.\n\n" + ex.Message,
                    "Ошибка сохранения", MessageBoxButton.OK, MessageBoxImage.Error);
            }
        }

        private void DeleteButton_Click(object sender, RoutedEventArgs e)
        {
            MessageBoxResult answer = MessageBox.Show(
                "Удалить заказ №" + order.Id + "? Это действие нельзя отменить.",
                "Подтверждение удаления", MessageBoxButton.YesNo, MessageBoxImage.Warning);
            if (answer != MessageBoxResult.Yes)
                return;
            try
            {
                Db.DeleteOrder(order.Id);
                DialogResult = true;
            }
            catch (Exception ex)
            {
                MessageBox.Show("Не удалось удалить заказ.\n\n" + ex.Message,
                    "Ошибка удаления", MessageBoxButton.OK, MessageBoxImage.Error);
            }
        }

        private void CancelButton_Click(object sender, RoutedEventArgs e)
        {
            DialogResult = false;
        }
    }
}
