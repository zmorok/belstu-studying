# Лабораторная работа 7

Весь Python-код находится в `script/test_lab07.py`: настройка браузера, классы
Page Object и тесты. Сохранены шесть сценариев текущей лабораторной 6.

## Запуск

Дважды нажмите `script/run.bat`. Нужны Python 3.10+, Google Chrome и интернет.
BAT подготовит окружение и запустит тесты.

Из PowerShell в папке `script`, если окружение уже подготовлено:

```powershell
.\.venv\Scripts\python.exe -X utf8 test_lab07.py
```

## Минимум по заданию

- Page Object: `BasePage`, `CatalogPage`, `LoginPage`, `CartPage`, `ProductPage`, `CheckoutPage`.
- Опции: `ChromeOptions`, `page_load_strategy`, отдельный профиль и размер окна.
- Cookies: создание, вывод и удаление одной тестовой cookie при проверке входа.
- Скриншоты: результаты входа и корзина сохраняются в `script/screenshots/`.
- Параметризация: правильный и неправильный пароль.
- Управление: `pytest-order`, метки `dns`, `auth`, `management`, отдельные SKIP и XFAIL.
- Отчёт: стандартный pytest-html в [отчёт.html](отчёт.html).

Всего 9 случаев: шесть исходных сценариев, второй вариант входа и два учебных
примера управления. При успешном прогоне: 7 PASSED, 1 SKIPPED, 1 XFAIL.
Проверено 20 октября 2026 года: 7 PASSED, 1 SKIPPED, 1 XFAIL, код завершения 0.
XFAIL намеренно сравнивает `Login Page` с неверным заголовком `Авторизация`;
это учебная демонстрация, а не обнаруженный дефект сайта.

## Выборочный запуск

В папке `script`:

```powershell
.\.venv\Scripts\python.exe -X utf8 test_lab07.py -m auth
.\.venv\Scripts\python.exe -X utf8 test_lab07.py -m management
.\.venv\Scripts\python.exe -X utf8 test_lab07.py -k price_filter
.\.venv\Scripts\python.exe -X utf8 test_lab07.py -k end_to_end
```

Аргументы можно передавать и BAT: `run.bat -m auth`.
Каждый запуск перезаписывает `отчёт.html`; скриншоты хранятся отдельно.
[Выборочный запуск](выборочный_запуск.html) по `-k end_to_end` сохранён отдельной
копией: 1 PASSED, 8 DESELECTED.

DNS использует учебный профиль `.chrome-profile` и порт 9347. Если появится
проверка на робота, пройдите её в этом окне и повторите запуск. Тесты очищают
учебную корзину; заказ не подтверждается. Личные покупки в этом профиле не храните.

Предыдущий вариант кода и отчётов сохранён в `script/.work/previous_version.zip`.
Старые прогоны находятся в `script/artifacts/` и новым кодом не используются.
