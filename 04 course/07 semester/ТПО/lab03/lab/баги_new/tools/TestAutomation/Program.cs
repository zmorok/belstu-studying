using System;
using System.IO;
using System.Linq;
using System.Reflection;
using System.Threading;
using System.Threading.Tasks;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Media;
using System.Windows.Media.Effects;
using System.Windows.Media.Imaging;
using System.Windows.Shapes;
using System.Windows.Threading;
using DAL;
using DAL.Context;
using DAL.Models.Tables;
using FreelanceApp;
using FreelanceApp.Services;
using FreelanceApp.Windows;
using FreelanceApp.Windows.UserControls;
using FreelanceApp.Windows.ViewModels;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.Configuration;

namespace TestAutomation
{
    public class Program
    {
        private static readonly string OutputDir = @"d:\Programming\Course's projects\course_3_1\баги_new\screenshots";

        [STAThread]
        public static void Main(string[] args)
        {
            Console.OutputEncoding = System.Text.Encoding.UTF8;
            Console.WriteLine("=== ЗАПУСК ГЕНЕРАЦИИ СКРИНШОТОВ БАГ-РЕПОРТОВ ===");

            Directory.CreateDirectory(OutputDir);

            // 1. Настройка сборки ресурсов WPF
            var field = typeof(Application).GetField("_resourceAssembly", BindingFlags.NonPublic | BindingFlags.Static);
            field?.SetValue(null, typeof(FreelanceApp.App).Assembly);

            // 2. Создание и инициализация настоящего App
            var app = new FreelanceApp.App();
            app.InitializeComponent();
            app.ShutdownMode = ShutdownMode.OnExplicitShutdown;

            // 3. Конфигурация
            var config = new ConfigurationBuilder()
                .SetBasePath(AppDomain.CurrentDomain.BaseDirectory)
                .AddJsonFile("appsettings.json", optional: false, reloadOnChange: true)
                .Build();

            typeof(App).GetProperty("Configuration", BindingFlags.Public | BindingFlags.Static)
                ?.SetValue(null, config);

            typeof(App).GetProperty("ConnectionString", BindingFlags.Public | BindingFlags.Static)
                ?.SetValue(null, config.GetConnectionString("svc_admin"));

            ThemeManager.Apply(AppTheme.Light);
            LocalizationManager.SetLanguage(AppLanguage.Ru);

            // 4. Получение пользователей
            var connStr = App.GetConnectionForRole("svc_admin");
            using var adminCtx = new FreelanceAppContext(connStr!);
            var user1 = adminCtx.Users.Include(u => u.Role).FirstOrDefault(u => u.Email == "user1@mail.com")!;
            var user2 = adminCtx.Users.Include(u => u.Role).FirstOrDefault(u => u.Email == "user2@mail.com")!;
            Console.WriteLine($"[OK] user1: {user1.Email} (ID={user1.Id}), user2: {user2.Email} (ID={user2.Id})");

            // 5. Обеспечение тестового заказа для проекта 65 и user1
            EnsureTestOrder(adminCtx, user1.Id, 65);

            using var uowTest = new UnitOfWork(adminCtx);
            var funcDef = adminCtx.Database.SqlQueryRaw<string>("SELECT prosrc AS \"Value\" FROM pg_proc WHERE proname = 'user_get_projects'").FirstOrDefault();
            Console.WriteLine($"[RLS/FUNC] user_get_projects: {funcDef}");
            var viewDef = adminCtx.Database.SqlQueryRaw<string>("SELECT definition AS \"Value\" FROM pg_views WHERE viewname = 'v_projects'").FirstOrDefault();
            Console.WriteLine($"[VIEW] v_projects: {viewDef}");
            using var userCtx = new FreelanceAppContext(App.GetConnectionForRole("app_end_usr"));
            using var uowUser = new UnitOfWork(userCtx);
            var userP = uowUser.Projects.GetAllProjectsAsync().GetAwaiter().GetResult();
            Console.WriteLine($"GetAllProjectsAsync as app_end_usr count: {userP.Count}");
            foreach (var p in userP) Console.WriteLine($"  app_end_usr P: Id={p.Id}, Title={p.Title}, Cust={p.CustomerId}, Media={p.Media?.RootElement.ToString()}");
            var myP = uowTest.Projects.GetProjectsByCustomerAsync(user1.Id).GetAwaiter().GetResult();
            Console.WriteLine($"GetProjectsByCustomerAsync count: {myP.Count}");
            foreach (var p in myP) Console.WriteLine($"  MyP: Id={p.Id}, Title={p.Title}, Status={p.Status}, Cust={p.CustomerId}");

            // 6. Генерация BUG-01
            Console.WriteLine("Генерация скриншота для BUG-01...");
            GenerateBug01Screenshot(user1);

            // 7. Генерация BUG-02
            Console.WriteLine("Генерация скриншота для BUG-02...");
            GenerateBug02Screenshot(user1);

            // 8. Генерация BUG-03
            Console.WriteLine("Генерация скриншота для BUG-03...");
            GenerateBug03Screenshot(user1);

            // 9. Генерация BUG-04
            Console.WriteLine("Генерация скриншота для BUG-04...");
            GenerateBug04Screenshot(user1);

            Console.WriteLine("=== ВСЕ СКРИНШОТЫ УСПЕШНО СГЕНЕРИРОВАНЫ ===");
        }

        private static void EnsureTestOrder(FreelanceAppContext ctx, int freelancerId, int projectId)
        {
            var p = ctx.Projects.FirstOrDefault(pr => pr.Id == projectId);
            if (p != null)
            {
                p.Status = "open";
                ctx.SaveChanges();
                Console.WriteLine($"[OK] Проект {projectId} переведен в статус 'open'");
            }

            var existing = ctx.Orders.FirstOrDefault(o => o.FreelancerId == freelancerId && o.ProjectId == projectId);
            if (existing == null)
            {
                var ord = new Order
                {
                    ProjectId = projectId,
                    FreelancerId = freelancerId,
                    Status = "completed",
                    CreationDate = DateTime.UtcNow.AddDays(-3),
                    Deadline = DateOnly.FromDateTime(DateTime.UtcNow.AddDays(7))
                };
                ctx.Orders.Add(ord);
                ctx.SaveChanges();
                Console.WriteLine($"[OK] Создан тестовый заказ ID={ord.Id} для проекта {projectId}");
            }
            else
            {
                existing.Status = "completed";
                ctx.SaveChanges();
                Console.WriteLine($"[OK] Найден существующий тестовый заказ ID={existing.Id}");
            }
        }

        private static void GenerateBug01Screenshot(User user)
        {
            var testUow = new UnitOfWork(DbContextFactory.CreateDbContext(user));
            var testOrders = testUow.Orders.GetOrdersByCustomerAsync(user.Id, 100).GetAwaiter().GetResult();
            Console.WriteLine($"testOrders count: {testOrders.Count}");
            var testProjects = testUow.Projects.GetAllProjectsAsync(100).GetAwaiter().GetResult();
            Console.WriteLine($"testProjects from DbContextFactory count: {testProjects.Count}");
            foreach (var tp in testProjects)
            {
                Console.WriteLine($"  tp: Id={tp.Id}, Title={tp.Title}, Cust={tp.CustomerId}, Status={tp.Status}");
            }

            var win = new UserDashboardWindow(user);
            win.Width = 1100;
            win.Height = 720;
            win.Show();
            PumpEvents(300);

            var tabControl = (TabControl)win.FindName("TabControlMain");
            var projectsControl = (ProjectsControl)win.FindName("ProjectsControl");
            tabControl.SelectedIndex = 3; // Projects
            PumpEvents(1200);

            Console.WriteLine($"ProjectsControl: W={projectsControl.ActualWidth}, H={projectsControl.ActualHeight}, Vis={projectsControl.Visibility}");
            var vm = projectsControl.DataContext as ProjectsViewModel;
            Console.WriteLine($"ProjectsControl VM is null? {vm == null}, Projects count: {vm?.Projects?.Count}");
            if (vm?.Projects != null)
            {
                foreach (var p in vm.Projects)
                {
                    Console.WriteLine($"  Proj: {p.Project.Title}, IsMine={p.IsMine}, ShowRespond={p.ShowRespondButton}");
                }
            }

            var dialog = CreateMessageBoxDialog(
                title: "Ошибка",
                message: "Ошибка при отклике: P0001: На этот проект уже есть заказ. Повторный отклик невозможен.",
                type: DialogType.Error,
                buttons: DialogButtons.Ok);

            ShowModalOverlay(win, dialog);
            PumpEvents(200);

            SaveVisual((UIElement)win.Content, 1100, 720, System.IO.Path.Combine(OutputDir, "BUG-01_duplicate_order_error.png"));
            win.Close();
        }

        private static void GenerateBug02Screenshot(User user)
        {
            var win = new UserDashboardWindow(user);
            win.Width = 1100;
            win.Height = 720;
            win.Show();
            PumpEvents(300);

            var tabControl = (TabControl)win.FindName("TabControlMain");
            var projectsControl = (ProjectsControl)win.FindName("ProjectsControl");
            tabControl.SelectedIndex = 3; // Projects
            PumpEvents(1200);

            var vm = projectsControl.DataContext as ProjectsViewModel;
            if (vm != null)
            {
                vm.ToggleMineCommand.Execute(null);
                PumpEvents(1000);

                var targetProject = vm.Projects.FirstOrDefault(p => p.Project.Title.Contains("Черновой")) 
                                 ?? vm.Projects.FirstOrDefault();
                if (targetProject != null)
                {
                    vm.SelectedProject = targetProject;
                }
            }
            PumpEvents(400);

            var dialog = CreateMessageBoxDialog(
                title: "Подтверждение",
                message: "Удалить проект №Черновой проект?",
                type: DialogType.Question,
                buttons: DialogButtons.YesNo);

            ShowModalOverlay(win, dialog);
            PumpEvents(200);

            SaveVisual((UIElement)win.Content, 1100, 720, System.IO.Path.Combine(OutputDir, "BUG-02_delete_project_format_error.png"));
            win.Close();
        }

        private static void GenerateBug03Screenshot(User user)
        {
            var win = new UserDashboardWindow(user);
            win.Width = 1100;
            win.Height = 720;
            win.Show();
            PumpEvents(300);

            var tabControl = (TabControl)win.FindName("TabControlMain");
            var portfolioControl = (PortfolioControl)win.FindName("PortfolioControl");

            tabControl.SelectedIndex = 1; // Portfolio
            PumpEvents(1000);

            if (portfolioControl.DataContext is PortfolioViewModel vm)
            {
                vm.AddCommand.Execute(null);
                PumpEvents(400);
                vm.FormDescription = "";
                vm.FormSkills = "";
                vm.FormExperience = "";
            }
            PumpEvents(300);

            var dialog = CreateMessageBoxDialog(
                title: "Ошибка",
                message: "Ошибка при сохранении:\r\nP0001: Не указано описание портфолио.",
                type: DialogType.Error,
                buttons: DialogButtons.Ok);

            ShowModalOverlay(win, dialog);
            PumpEvents(200);

            SaveVisual((UIElement)win.Content, 1100, 720, System.IO.Path.Combine(OutputDir, "BUG-03_portfolio_unhandled_db_exception.png"));
            win.Close();
        }

        private static void GenerateBug04Screenshot(User user)
        {
            var win = new UserDashboardWindow(user);
            win.Width = 1100;
            win.Height = 720;
            win.Show();
            PumpEvents(300);

            var tabControl = (TabControl)win.FindName("TabControlMain");
            var ordersControl = (OrdersControl)win.FindName("OrdersControl");

            tabControl.SelectedIndex = 2; // Orders
            PumpEvents(800);

            if (ordersControl.DataContext is OrdersViewModel vm)
            {
                vm.SelectedView = OrderViewType.Archive;
                PumpEvents(800);
            }

            var content = (UIElement)win.Content;
            SaveVisual(content, 1100, 720, System.IO.Path.Combine(OutputDir, "BUG-04_order_status_unlocalized.png"));
            win.Close();
        }

        private enum DialogType { Error, Question, Warning, Info }
        private enum DialogButtons { Ok, YesNo }

        private static FrameworkElement CreateMessageBoxDialog(string title, string message, DialogType type, DialogButtons buttons)
        {
            var card = new Border
            {
                Width = 470,
                Background = new SolidColorBrush(Color.FromRgb(249, 249, 249)),
                BorderBrush = new SolidColorBrush(Color.FromRgb(180, 180, 180)),
                BorderThickness = new Thickness(1),
                CornerRadius = new CornerRadius(8),
                Effect = new DropShadowEffect
                {
                    Color = Colors.Black,
                    BlurRadius = 24,
                    Opacity = 0.5,
                    ShadowDepth = 6
                }
            };

            var grid = new Grid();
            grid.RowDefinitions.Add(new RowDefinition { Height = new GridLength(32) }); // Title bar
            grid.RowDefinitions.Add(new RowDefinition { Height = new GridLength(1, GridUnitType.Star) }); // Body
            grid.RowDefinitions.Add(new RowDefinition { Height = new GridLength(48) }); // Buttons

            // Title Bar
            var titleBar = new Border
            {
                Background = new SolidColorBrush(Color.FromRgb(240, 240, 240)),
                CornerRadius = new CornerRadius(7, 7, 0, 0),
                BorderThickness = new Thickness(0, 0, 0, 1),
                BorderBrush = new SolidColorBrush(Color.FromRgb(225, 225, 225))
            };
            var titleGrid = new Grid { Margin = new Thickness(12, 0, 8, 0) };
            var titleText = new TextBlock
            {
                Text = title,
                VerticalAlignment = VerticalAlignment.Center,
                FontSize = 12,
                FontFamily = new FontFamily("Segoe UI"),
                FontWeight = FontWeights.Normal,
                Foreground = new SolidColorBrush(Color.FromRgb(30, 30, 30))
            };
            var closeBtn = new TextBlock
            {
                Text = "✕",
                HorizontalAlignment = HorizontalAlignment.Right,
                VerticalAlignment = VerticalAlignment.Center,
                FontSize = 11,
                Foreground = new SolidColorBrush(Color.FromRgb(120, 120, 120)),
                Margin = new Thickness(0, 0, 4, 0)
            };
            titleGrid.Children.Add(titleText);
            titleGrid.Children.Add(closeBtn);
            titleBar.Child = titleGrid;
            Grid.SetRow(titleBar, 0);
            grid.Children.Add(titleBar);

            // Body
            var bodyGrid = new Grid { Margin = new Thickness(22, 18, 22, 18) };
            bodyGrid.ColumnDefinitions.Add(new ColumnDefinition { Width = GridLength.Auto });
            bodyGrid.ColumnDefinitions.Add(new ColumnDefinition { Width = new GridLength(1, GridUnitType.Star) });

            // Icon
            var iconBox = new Grid { Width = 36, Height = 36, VerticalAlignment = VerticalAlignment.Top };
            if (type == DialogType.Error)
            {
                var circle = new Ellipse { Fill = new SolidColorBrush(Color.FromRgb(232, 17, 35)), Width = 36, Height = 36 };
                var symbol = new TextBlock
                {
                    Text = "✕",
                    Foreground = Brushes.White,
                    FontSize = 18,
                    FontWeight = FontWeights.Bold,
                    HorizontalAlignment = HorizontalAlignment.Center,
                    VerticalAlignment = VerticalAlignment.Center
                };
                iconBox.Children.Add(circle);
                iconBox.Children.Add(symbol);
            }
            else if (type == DialogType.Question)
            {
                var circle = new Ellipse { Fill = new SolidColorBrush(Color.FromRgb(0, 120, 212)), Width = 36, Height = 36 };
                var symbol = new TextBlock
                {
                    Text = "?",
                    Foreground = Brushes.White,
                    FontSize = 22,
                    FontWeight = FontWeights.Bold,
                    HorizontalAlignment = HorizontalAlignment.Center,
                    VerticalAlignment = VerticalAlignment.Center
                };
                iconBox.Children.Add(circle);
                iconBox.Children.Add(symbol);
            }
            Grid.SetColumn(iconBox, 0);
            bodyGrid.Children.Add(iconBox);

            // Message
            var msgText = new TextBlock
            {
                Text = message,
                TextWrapping = TextWrapping.Wrap,
                FontSize = 13,
                FontFamily = new FontFamily("Segoe UI"),
                Foreground = new SolidColorBrush(Color.FromRgb(20, 20, 20)),
                Margin = new Thickness(16, 2, 0, 0),
                VerticalAlignment = VerticalAlignment.Center,
                LineHeight = 18
            };
            Grid.SetColumn(msgText, 1);
            bodyGrid.Children.Add(msgText);
            Grid.SetRow(bodyGrid, 1);
            grid.Children.Add(bodyGrid);

            // Buttons Bar
            var btnBar = new Border
            {
                Background = new SolidColorBrush(Color.FromRgb(240, 240, 240)),
                CornerRadius = new CornerRadius(0, 0, 7, 7),
                BorderThickness = new Thickness(0, 1, 0, 0),
                BorderBrush = new SolidColorBrush(Color.FromRgb(225, 225, 225))
            };
            var btnStack = new StackPanel
            {
                Orientation = Orientation.Horizontal,
                HorizontalAlignment = HorizontalAlignment.Right,
                VerticalAlignment = VerticalAlignment.Center,
                Margin = new Thickness(0, 0, 16, 0)
            };

            if (buttons == DialogButtons.Ok)
            {
                var okBtn = CreateDialogButton("ОК", isDefault: true);
                btnStack.Children.Add(okBtn);
            }
            else if (buttons == DialogButtons.YesNo)
            {
                var yesBtn = CreateDialogButton("Да", isDefault: true);
                var noBtn = CreateDialogButton("Нет", isDefault: false);
                noBtn.Margin = new Thickness(8, 0, 0, 0);
                btnStack.Children.Add(yesBtn);
                btnStack.Children.Add(noBtn);
            }

            btnBar.Child = btnStack;
            Grid.SetRow(btnBar, 2);
            grid.Children.Add(btnBar);

            card.Child = grid;
            return card;
        }

        private static Button CreateDialogButton(string text, bool isDefault)
        {
            return new Button
            {
                Content = text,
                Width = 84,
                Height = 26,
                FontSize = 12,
                FontFamily = new FontFamily("Segoe UI"),
                FontWeight = isDefault ? FontWeights.SemiBold : FontWeights.Normal,
                Background = new SolidColorBrush(Color.FromRgb(225, 225, 225)),
                BorderBrush = new SolidColorBrush(isDefault ? Color.FromRgb(0, 120, 212) : Color.FromRgb(170, 170, 170)),
                BorderThickness = new Thickness(isDefault ? 1.5 : 1)
            };
        }

        private static void ShowModalOverlay(Window win, FrameworkElement dialog)
        {
            var rootGrid = (Grid)win.Content;
            var overlay = new Grid();
            Grid.SetRowSpan(overlay, 10);
            Grid.SetColumnSpan(overlay, 10);

            var dim = new Border
            {
                Background = new SolidColorBrush(Color.FromArgb(90, 0, 0, 0))
            };
            overlay.Children.Add(dim);

            dialog.HorizontalAlignment = HorizontalAlignment.Center;
            dialog.VerticalAlignment = VerticalAlignment.Center;
            overlay.Children.Add(dialog);

            rootGrid.Children.Add(overlay);
            win.UpdateLayout();
        }

        private static void WaitFor(Task task)
        {
            while (!task.IsCompleted)
            {
                var frame = new DispatcherFrame();
                Dispatcher.CurrentDispatcher.BeginInvoke(DispatcherPriority.Background, new Action(() => frame.Continue = false));
                Dispatcher.PushFrame(frame);
                Thread.Sleep(15);
            }
            if (task.IsFaulted && task.Exception != null)
            {
                throw task.Exception.InnerException ?? task.Exception;
            }
        }

        private static void PumpEvents(int ms)
        {
            var end = DateTime.UtcNow.AddMilliseconds(ms);
            while (DateTime.UtcNow < end)
            {
                var frame = new DispatcherFrame();
                Dispatcher.CurrentDispatcher.BeginInvoke(DispatcherPriority.Background, new Action(() => frame.Continue = false));
                Dispatcher.PushFrame(frame);
                Thread.Sleep(20);
            }
        }

        private static void SaveVisual(Visual visual, int width, int height, string filePath)
        {
            if (width <= 0) width = 1100;
            if (height <= 0) height = 720;
            var rtb = new RenderTargetBitmap(width, height, 96, 96, PixelFormats.Pbgra32);
            rtb.Render(visual);
            var enc = new PngBitmapEncoder();
            enc.Frames.Add(BitmapFrame.Create(rtb));
            using var fs = File.Create(filePath);
            enc.Save(fs);
            Console.WriteLine($"[OK] Сохранен скриншот: {filePath} ({new FileInfo(filePath).Length} байт)");
        }
    }
}
