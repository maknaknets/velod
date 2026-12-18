using System;
using System.Windows;

namespace BikeShop
{
    /// <summary>Окно входа: первое окно приложения.</summary>
    public partial class MainWindow : Window
    {
        public MainWindow()
        {
            InitializeComponent();
        }

        private void LoginButton_Click(object sender, RoutedEventArgs e)
        {
            string login = LoginTextBox.Text.Trim();
            string password = PasswordBox.Password;
            if (login == "" || password == "")
            {
                MessageBox.Show("Введите логин и пароль или войдите как гость.",
                    "Не заполнены поля", MessageBoxButton.OK, MessageBoxImage.Warning);
                return;
            }
            try
            {
                User user = Db.Login(login, password);
                if (user == null)
                {
                    MessageBox.Show("Неверный логин или пароль. Проверьте раскладку клавиатуры и попробуйте снова.",
                        "Ошибка авторизации", MessageBoxButton.OK, MessageBoxImage.Error);
                    return;
                }
                OpenProducts(user);
            }
            catch (Exception ex)
            {
                MessageBox.Show("Не удалось подключиться к базе данных. Убедитесь, что SQL Server запущен "
                    + "и база создана скриптом db/schema.sql.\n\n" + ex.Message,
                    "Ошибка подключения", MessageBoxButton.OK, MessageBoxImage.Error);
            }
        }

        private void GuestButton_Click(object sender, RoutedEventArgs e)
        {
            OpenProducts(null);
        }

        /// <summary>Открывает список товаров. user = null означает гостя.</summary>
        private void OpenProducts(User user)
        {
            ProductsWindow window = new ProductsWindow(user);
            window.Show();
            Close();
        }
    }
}
