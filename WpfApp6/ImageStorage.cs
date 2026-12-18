using System;
using System.IO;
using System.Windows.Media;
using System.Windows.Media.Imaging;

namespace BikeShop
{
    /// <summary>Работа с фотографиями товаров: папка Images рядом с приложением.</summary>
    public static class ImageStorage
    {
        public static string Folder
        {
            get { return Path.Combine(AppDomain.CurrentDomain.BaseDirectory, "Images"); }
        }

        /// <summary>Загружает изображение из файла, не блокируя файл (чтобы его можно было удалить).</summary>
        public static BitmapImage Load(string path)
        {
            BitmapImage image = new BitmapImage();
            image.BeginInit();
            image.CacheOption = BitmapCacheOption.OnLoad;
            image.UriSource = new Uri(path);
            image.EndInit();
            image.Freeze();
            return image;
        }

        /// <summary>Фото товара из папки Images или заглушка picture.png.</summary>
        public static ImageSource LoadProductPhoto(string photoName)
        {
            if (!string.IsNullOrEmpty(photoName))
            {
                string path = Path.Combine(Folder, photoName);
                if (File.Exists(path))
                    return Load(path);
            }
            return new BitmapImage(new Uri("pack://application:,,,/Resources/picture.png"));
        }

        /// <summary>
        /// Сжимает выбранное изображение до 300x200 пикселей и сохраняет в папку Images.
        /// </summary>
        /// <param name="sourcePath">Путь к выбранному файлу.</param>
        /// <returns>Имя нового файла (его хранят в БД).</returns>
        public static string SaveResized(string sourcePath)
        {
            Directory.CreateDirectory(Folder);
            BitmapImage source = new BitmapImage();
            source.BeginInit();
            source.CacheOption = BitmapCacheOption.OnLoad;
            source.UriSource = new Uri(sourcePath);
            source.DecodePixelWidth = 300;
            source.DecodePixelHeight = 200;
            source.EndInit();
            string fileName = Guid.NewGuid().ToString("N") + ".jpg";
            JpegBitmapEncoder encoder = new JpegBitmapEncoder();
            encoder.Frames.Add(BitmapFrame.Create(source));
            using (FileStream stream = new FileStream(Path.Combine(Folder, fileName), FileMode.Create))
            {
                encoder.Save(stream);
            }
            return fileName;
        }

        /// <summary>Удаляет файл фото из папки Images, если он существует.</summary>
        public static void Delete(string photoName)
        {
            if (string.IsNullOrEmpty(photoName))
                return;
            string path = Path.Combine(Folder, photoName);
            if (File.Exists(path))
                File.Delete(path);
        }
    }
}
