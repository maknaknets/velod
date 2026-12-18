using System;
using System.Collections.Generic;
using System.Data.SqlClient;

namespace BikeShop
{
    /// <summary>Доступ к базе данных через ADO.NET (SqlConnection, SqlCommand, SqlDataReader).</summary>
    public static class Db
    {
        // Строка подключения. При другом SQL Server измените Server=...
        private const string ConnectionString =
            @"Server=(localdb)\MSSQLLocalDB;Database=VeloDrive;Integrated Security=True;";

        public static SqlConnection OpenConnection()
        {
            SqlConnection connection = new SqlConnection(ConnectionString);
            connection.Open();
            return connection;
        }

        // ---------- Вспомогательные методы ----------

        /// <summary>Выполняет INSERT/UPDATE/DELETE. Параметры в запросе: @p0, @p1, ...</summary>
        private static int Execute(SqlConnection connection, SqlTransaction transaction, string sql, params object[] values)
        {
            using (SqlCommand command = new SqlCommand(sql, connection, transaction))
            {
                for (int i = 0; i < values.Length; i++)
                    command.Parameters.AddWithValue("@p" + i, values[i] ?? DBNull.Value);
                return command.ExecuteNonQuery();
            }
        }

        /// <summary>Выполняет запрос и возвращает первое значение. Параметры: @p0, @p1, ...</summary>
        private static object Scalar(SqlConnection connection, SqlTransaction transaction, string sql, params object[] values)
        {
            using (SqlCommand command = new SqlCommand(sql, connection, transaction))
            {
                for (int i = 0; i < values.Length; i++)
                    command.Parameters.AddWithValue("@p" + i, values[i] ?? DBNull.Value);
                return command.ExecuteScalar();
            }
        }

        /// <summary>Возвращает Id записи справочника по названию, при отсутствии создаёт запись.</summary>
        private static int GetOrCreateId(SqlConnection connection, SqlTransaction transaction,
            string table, string idColumn, string nameColumn, string name)
        {
            string selectSql = "SELECT " + idColumn + " FROM " + table + " WHERE " + nameColumn + " = @p0";
            object found = Scalar(connection, transaction, selectSql, name);
            if (found != null)
                return Convert.ToInt32(found);
            string insertSql = "INSERT INTO " + table + " (" + nameColumn + ") OUTPUT INSERTED." + idColumn + " VALUES (@p0)";
            return Convert.ToInt32(Scalar(connection, transaction, insertSql, name));
        }

        // ---------- Пользователи ----------

        /// <summary>Ищет пользователя по логину и паролю. Возвращает null, если не найден.</summary>
        public static User Login(string login, string password)
        {
            string sql = "SELECT u.user_id, u.full_name, r.role_name FROM users u "
                + "JOIN roles r ON r.role_id = u.role_id WHERE u.login = @login AND u.password = @password";
            using (SqlConnection connection = OpenConnection())
            using (SqlCommand command = new SqlCommand(sql, connection))
            {
                command.Parameters.AddWithValue("@login", login);
                command.Parameters.AddWithValue("@password", password);
                using (SqlDataReader reader = command.ExecuteReader())
                {
                    if (!reader.Read())
                        return null;
                    User user = new User();
                    user.Id = reader.GetInt32(0);
                    user.FullName = reader.GetString(1);
                    user.RoleName = reader.GetString(2);
                    return user;
                }
            }
        }

        // ---------- Справочники ----------

        /// <summary>Читает справочник (Id + название) для выпадающего списка.</summary>
        public static List<LookupItem> GetLookup(string table, string idColumn, string nameColumn)
        {
            List<LookupItem> items = new List<LookupItem>();
            string sql = "SELECT " + idColumn + ", " + nameColumn + " FROM " + table + " ORDER BY " + nameColumn;
            using (SqlConnection connection = OpenConnection())
            using (SqlCommand command = new SqlCommand(sql, connection))
            using (SqlDataReader reader = command.ExecuteReader())
            {
                while (reader.Read())
                {
                    LookupItem item = new LookupItem();
                    item.Id = reader.GetInt32(0);
                    item.Name = reader.GetString(1);
                    items.Add(item);
                }
            }
            return items;
        }

        // ---------- Товары ----------

        public static List<Product> GetProducts()
        {
            List<Product> products = new List<Product>();
            string sql = "SELECT p.product_id, p.article, p.product_name, c.category_name, p.description, "
                + "m.manufacturer_name, s.supplier_name, p.price, u.unit_name, p.stock_quantity, p.discount, p.photo "
                + "FROM products p "
                + "JOIN categories c ON c.category_id = p.category_id "
                + "JOIN manufacturers m ON m.manufacturer_id = p.manufacturer_id "
                + "JOIN suppliers s ON s.supplier_id = p.supplier_id "
                + "JOIN units u ON u.unit_id = p.unit_id "
                + "ORDER BY p.product_id";
            using (SqlConnection connection = OpenConnection())
            using (SqlCommand command = new SqlCommand(sql, connection))
            using (SqlDataReader reader = command.ExecuteReader())
            {
                while (reader.Read())
                {
                    Product product = new Product();
                    product.Id = reader.GetInt32(0);
                    product.Article = reader.GetString(1);
                    product.Name = reader.GetString(2);
                    product.Category = reader.GetString(3);
                    product.Description = reader.IsDBNull(4) ? "" : reader.GetString(4);
                    product.Manufacturer = reader.GetString(5);
                    product.Supplier = reader.GetString(6);
                    product.Price = reader.GetDecimal(7);
                    product.Unit = reader.GetString(8);
                    product.StockQuantity = reader.GetInt32(9);
                    product.Discount = reader.GetInt32(10);
                    product.PhotoName = reader.IsDBNull(11) ? null : reader.GetString(11);
                    products.Add(product);
                }
            }
            return products;
        }

        /// <summary>Добавляет или обновляет товар. Новому товару присваивается Id = максимальный + 1.</summary>
        public static void SaveProduct(Product product, bool isNew)
        {
            using (SqlConnection connection = OpenConnection())
            using (SqlTransaction transaction = connection.BeginTransaction())
            {
                int categoryId = GetOrCreateId(connection, transaction, "categories", "category_id", "category_name", product.Category);
                int manufacturerId = GetOrCreateId(connection, transaction, "manufacturers", "manufacturer_id", "manufacturer_name", product.Manufacturer);
                int supplierId = GetOrCreateId(connection, transaction, "suppliers", "supplier_id", "supplier_name", product.Supplier);
                int unitId = GetOrCreateId(connection, transaction, "units", "unit_id", "unit_name", product.Unit);
                if (isNew)
                {
                    product.Id = Convert.ToInt32(Scalar(connection, transaction, "SELECT ISNULL(MAX(product_id), 0) + 1 FROM products"));
                    string insertSql = "INSERT INTO products (product_id, article, product_name, unit_id, price, supplier_id, "
                        + "manufacturer_id, category_id, discount, stock_quantity, description, photo) "
                        + "VALUES (@p0, @p1, @p2, @p3, @p4, @p5, @p6, @p7, @p8, @p9, @p10, @p11)";
                    Execute(connection, transaction, insertSql, product.Id, product.Article, product.Name, unitId,
                        product.Price, supplierId, manufacturerId, categoryId, product.Discount,
                        product.StockQuantity, product.Description, product.PhotoName);
                }
                else
                {
                    string updateSql = "UPDATE products SET article = @p1, product_name = @p2, unit_id = @p3, price = @p4, "
                        + "supplier_id = @p5, manufacturer_id = @p6, category_id = @p7, discount = @p8, "
                        + "stock_quantity = @p9, description = @p10, photo = @p11 WHERE product_id = @p0";
                    Execute(connection, transaction, updateSql, product.Id, product.Article, product.Name, unitId,
                        product.Price, supplierId, manufacturerId, categoryId, product.Discount,
                        product.StockQuantity, product.Description, product.PhotoName);
                }
                transaction.Commit();
            }
        }

        /// <summary>Есть ли товар в составе каких-либо заказов (тогда удалять нельзя).</summary>
        public static bool ProductInOrders(int productId)
        {
            using (SqlConnection connection = OpenConnection())
            {
                string sql = "SELECT COUNT(*) FROM order_items WHERE product_id = @p0";
                return Convert.ToInt32(Scalar(connection, null, sql, productId)) > 0;
            }
        }

        public static void DeleteProduct(int productId)
        {
            using (SqlConnection connection = OpenConnection())
            {
                Execute(connection, null, "DELETE FROM products WHERE product_id = @p0", productId);
            }
        }

        // ---------- Заказы ----------

        public static List<Order> GetOrders()
        {
            List<Order> orders = new List<Order>();
            Dictionary<int, List<string>> itemsByOrder = new Dictionary<int, List<string>>();
            string ordersSql = "SELECT o.order_id, o.order_date, o.delivery_date, o.pickup_point_id, pp.address, "
                + "o.status_id, st.status_name "
                + "FROM orders o "
                + "JOIN pickup_points pp ON pp.pickup_point_id = o.pickup_point_id "
                + "JOIN order_statuses st ON st.status_id = o.status_id "
                + "ORDER BY o.order_id";
            string itemsSql = "SELECT oi.order_id, p.article, oi.quantity FROM order_items oi "
                + "JOIN products p ON p.product_id = oi.product_id ORDER BY oi.order_id, p.product_id";
            using (SqlConnection connection = OpenConnection())
            {
                using (SqlCommand command = new SqlCommand(itemsSql, connection))
                using (SqlDataReader reader = command.ExecuteReader())
                {
                    while (reader.Read())
                    {
                        int orderId = reader.GetInt32(0);
                        if (!itemsByOrder.ContainsKey(orderId))
                            itemsByOrder[orderId] = new List<string>();
                        itemsByOrder[orderId].Add(reader.GetString(1));
                        itemsByOrder[orderId].Add(reader.GetInt32(2).ToString());
                    }
                }
                using (SqlCommand command = new SqlCommand(ordersSql, connection))
                using (SqlDataReader reader = command.ExecuteReader())
                {
                    while (reader.Read())
                    {
                        Order order = new Order();
                        order.Id = reader.GetInt32(0);
                        order.OrderDate = reader.GetDateTime(1);
                        order.DeliveryDate = reader.GetDateTime(2);
                        order.PickupPointId = reader.GetInt32(3);
                        order.Address = reader.GetString(4);
                        order.StatusId = reader.GetInt32(5);
                        order.StatusName = reader.GetString(6);
                        if (itemsByOrder.ContainsKey(order.Id))
                            order.ItemsText = string.Join(", ", itemsByOrder[order.Id]);
                        orders.Add(order);
                    }
                }
            }
            return orders;
        }

        /// <summary>Добавляет или обновляет заказ вместе с его составом (в одной транзакции).</summary>
        public static void SaveOrder(Order order, bool isNew, List<OrderLine> lines, int clientId)
        {
            using (SqlConnection connection = OpenConnection())
            using (SqlTransaction transaction = connection.BeginTransaction())
            {
                if (isNew)
                {
                    order.Id = Convert.ToInt32(Scalar(connection, transaction, "SELECT ISNULL(MAX(order_id), 0) + 1 FROM orders"));
                    string insertSql = "INSERT INTO orders (order_id, order_date, delivery_date, pickup_point_id, client_id, pickup_code, status_id) "
                        + "VALUES (@p0, @p1, @p2, @p3, @p4, NULL, @p5)";
                    Execute(connection, transaction, insertSql, order.Id, order.OrderDate, order.DeliveryDate,
                        order.PickupPointId, clientId, order.StatusId);
                }
                else
                {
                    string updateSql = "UPDATE orders SET order_date = @p1, delivery_date = @p2, pickup_point_id = @p3, "
                        + "status_id = @p4 WHERE order_id = @p0";
                    Execute(connection, transaction, updateSql, order.Id, order.OrderDate, order.DeliveryDate,
                        order.PickupPointId, order.StatusId);
                    Execute(connection, transaction, "DELETE FROM order_items WHERE order_id = @p0", order.Id);
                }
                string itemSql = "INSERT INTO order_items (order_id, product_id, quantity) "
                    + "SELECT @p0, product_id, @p2 FROM products WHERE article = @p1";
                foreach (OrderLine line in lines)
                {
                    Execute(connection, transaction, itemSql, order.Id, line.Article, line.Quantity);
                }
                transaction.Commit();
            }
        }

        public static void DeleteOrder(int orderId)
        {
            using (SqlConnection connection = OpenConnection())
            {
                // Состав заказа удаляется каскадно (ON DELETE CASCADE)
                Execute(connection, null, "DELETE FROM orders WHERE order_id = @p0", orderId);
            }
        }
    }
}
