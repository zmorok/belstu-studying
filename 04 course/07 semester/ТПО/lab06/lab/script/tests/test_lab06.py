from pathlib import Path
from urllib.parse import urlparse
from urllib.request import urlopen
import os
import re
import shutil
import subprocess
import time

import pytest
from selenium import webdriver
from selenium.common.exceptions import NoSuchElementException, StaleElementReferenceException
from selenium.webdriver.common.by import By
from selenium.webdriver.common.keys import Keys
from selenium.webdriver.support import expected_conditions as EC
from selenium.webdriver.support.ui import WebDriverWait

ROOT = Path(__file__).resolve().parent.parent
DNS = 'https://www.dns-shop.ru'
CATALOG = DNS + '/catalog/17a8a01d16404e77/smartfony/'
DEBUG_PORT = 9346


@pytest.fixture(scope='session')
def driver():
    # запуск отдельного процесса с браузером
    endpoint = f'http://127.0.0.1:{DEBUG_PORT}/json/version'
    try:
        with urlopen(endpoint, timeout=2):
            pass
    except OSError:
        locations = [Path(os.environ.get(folder, '')) / 'Google/Chrome/Application/chrome.exe'
                     for folder in ('PROGRAMFILES', 'LOCALAPPDATA', 'PROGRAMFILES(X86)')]
        chrome = next((str(p) for p in locations if p.is_file()), shutil.which('chrome'))
        assert chrome, 'Установите Google Chrome'
        subprocess.Popen([chrome, f'--remote-debugging-port={DEBUG_PORT}',
                          '--remote-debugging-address=127.0.0.1',
                          f'--user-data-dir={ROOT / ".chrome-profile"}',
                          '--no-first-run', '--no-default-browser-check',
                          '--window-size=1440,1000', DNS],
                         stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
        for _ in range(60):
            try:
                with urlopen(endpoint, timeout=1):
                    break
            except OSError:
                time.sleep(0.25)
        else:
            pytest.fail(f'Chrome не открыл порт {DEBUG_PORT}. Закройте учебное окно и повторите запуск.')

    # подключение к запущенному браузеру Selenium
    options = webdriver.ChromeOptions()
    options.debugger_address = f'127.0.0.1:{DEBUG_PORT}'
    options.page_load_strategy = 'none'
    browser = webdriver.Chrome(options=options)
    browser.command_executor.client_config.timeout = 45
    browser.command_executor.client_config.keep_alive = False
    browser.command_executor.client_config.init_args_for_pool_manager = {'init_args_for_pool_manager': {'retries': 0}}
    # таймауты для поиска элементов
    browser.implicitly_wait(2)
    browser.set_script_timeout(35)
    browser.set_page_load_timeout(35)
    browser.set_window_size(1440, 1000)
    browser.get(DNS)
    print('\nОжидаем готовности DNS. Если сайт попросит проверку, пройдите её в учебном окне Chrome.')
    WebDriverWait(browser, 60).until(
        EC.visibility_of_element_located((By.NAME, 'q')),
        'DNS не открыл поле поиска. Проверьте учебное окно Chrome и повторите запуск.')
    yield browser
    browser.service.stop()


# не смешивание неявного ожидания с явным
# чтобы избегать исключений при обновлении страниц
def wait(driver, condition):
    previous = driver.timeouts.implicit_wait
    driver.implicitly_wait(0)
    try:
        return WebDriverWait(driver, 35, poll_frequency=0.3, ignored_exceptions=(NoSuchElementException, StaleElementReferenceException)).until(condition)
    finally:
        driver.implicitly_wait(previous)


def find(driver, by, selector):
    return wait(driver, lambda d: next((e for e in d.find_elements(by, selector) if e.is_displayed()), False))


def click(driver, by, selector):
    element = find(driver, by, selector)
    driver.execute_script('arguments[0].scrollIntoView({block:"center"});', element)
    wait(driver, lambda d: element.is_enabled())
    element.click()
    return element


def open_page(driver, url, ready=(By.NAME, 'q')):
    old_body = driver.find_element(By.TAG_NAME, 'body')
    driver.get(url)
    wait(driver, EC.staleness_of(old_body))
    wait(driver, lambda d: d.find_element(By.TAG_NAME, 'body').text.strip())
    body = driver.find_element(By.TAG_NAME, 'body').text
    assert '403 Error' not in body and 'Доступ к сайту www.dns-shop.ru запрещен' not in body, ('DNS вернул 403. Пройдите проверку сайта вручную в учебном окне Chrome и повторите запуск.')
    find(driver, *ready)
    driver.implicitly_wait(0)
    try:
        for button in driver.find_elements(By.XPATH, "//*[normalize-space()='Понятно' and not(*)]"):
            if button.is_displayed():
                button.click()
                break
    finally:
        driver.implicitly_wait(2)


def money(text):
    return int(re.sub(r'\D', '', text.replace('\xa0', ' ').split('\n')[0].split('₽')[0]))


def prices(driver):
    return [money(e.text) for e in driver.find_elements(By.CSS_SELECTOR, '.catalog-product .product-buy__price') if e.text.strip()]


def cart_total(driver):
    return money(find(driver, By.CSS_SELECTOR, '.summary-header__current').text)


def clear_cart(driver):
    open_page(driver, DNS + '/cart/')
    wait(driver, lambda d: d.find_elements(By.CSS_SELECTOR, '.cart-items__item, .empty-message__title-empty-cart'))
    while driver.find_elements(By.CSS_SELECTOR, '.cart-items__item'):
        count = len(driver.find_elements(By.CSS_SELECTOR, '.cart-items__item'))
        click(driver, By.CSS_SELECTOR, '.cart-items__item .remove-button')
        click(driver, By.XPATH, "//button[normalize-space()='Удалить']")
        wait(driver, lambda d: len(d.find_elements(By.CSS_SELECTOR, '.cart-items__item')) < count)


def test_01_locators(driver):
    # задание 1: семь способов поиска и список названий товаров
    open_page(driver, CATALOG, (By.CSS_SELECTOR, '.catalog-product__name'))
    locators = [
        ('NAME', By.NAME, 'q'),
        ('ID', By.ID, 'base-header'),
        ('CSS-1', By.CSS_SELECTOR, 'div.catalog-product a.catalog-product__name'),
        ('CSS-2', By.CSS_SELECTOR, '.catalog-product .product-buy__price'),
        ('XPath-1', By.XPATH, "(//div[@data-id='product']//a[contains(@class,'catalog-product__name')])[1]"),
        ('XPath-2', By.XPATH, "(//div[@data-id='product'][.//a[contains(@class,'catalog-product__name')]]//button[contains(@class,'buy-btn')])[1]"),
        ('PARTIAL_LINK_TEXT', By.PARTIAL_LINK_TEXT, 'Достав'),
    ]
    found = {}
    for title, by, selector in locators:
        found[title] = find(driver, by, selector)
        print(title, selector, found[title].text or found[title].get_attribute('placeholder'))
    names = [e.text for e in driver.find_elements(By.CSS_SELECTOR, '.catalog-product__name') if e.text.strip()]
    print('Найденные товары:', names)
    assert found['NAME'].get_attribute('name') == 'q'
    assert found['CSS-1'].text == found['XPath-1'].text
    assert len(found) == 7
    assert names


def test_02_authorization(driver):
    # Публичная учётная запись учебного сайта
    original = driver.current_window_handle
    driver.switch_to.new_window('tab')
    try:
        open_page(driver, 'https://the-internet.herokuapp.com/login', (By.ID, 'username'))
        driver.find_element(By.ID, 'username').send_keys('tomsmith')
        driver.find_element(By.ID, 'password').send_keys('SuperSecretPassword!')
        click(driver, By.CSS_SELECTOR, 'form#login button[type=submit]')
        wait(driver, lambda d: urlparse(d.current_url).path == '/secure')
        flash = find(driver, By.ID, 'flash').text
        logout = find(driver, By.CSS_SELECTOR, 'a[href="/logout"]')
        assert urlparse(driver.current_url).path == '/secure'
        assert 'You logged into a secure area!' in flash
        assert logout.is_displayed()
    finally:
        driver.close()
        driver.switch_to.window(original)


def test_03_price_filter_tc01(driver):
    # TC-01: диапазон и сравнивание цен и счётчика каталога
    open_page(driver, CATALOG, (By.CSS_SELECTOR, '.catalog-product__name'))
    before_count = int(re.sub(r'\D', '', find(driver, By.CSS_SELECTOR, '.products-count').text))
    click(driver, By.XPATH, "//button[normalize-space()='Все фильтры']")
    price_section = find(driver, By.XPATH, "//a[span[normalize-space()='Цена']]")
    if 'ui-collapse__link_in' not in price_section.get_attribute('class').split():
        price_section.click()
    fields = wait(driver, lambda d: [e for e in d.find_elements(By.CSS_SELECTOR, '[data-id=price] input[type=number]') if e.is_displayed()] or False)
    assert len(fields) == 2
    for field, value in zip(fields, (25000, 40000)):
        field.send_keys(Keys.CONTROL, 'a')
        field.send_keys(str(value), Keys.TAB)
    old_card = driver.find_element(By.CSS_SELECTOR, '.catalog-product')
    click(driver, By.XPATH, "//button[normalize-space()='Применить']")
    wait(driver, lambda d: 'price=25000-40000' in d.current_url)
    wait(driver, EC.staleness_of(old_card))
    wait(driver, lambda d: prices(d) and all(25000 <= p <= 40000 for p in prices(d)))
    actual_prices = prices(driver)
    after_count = int(re.sub(r'\D', '', find(driver, By.CSS_SELECTOR, '.products-count').text))
    driver.execute_script('window.scrollTo(0,0)')
    print('Цены:', actual_prices, 'Счётчик:', before_count, '->', after_count)
    assert 'price=25000-40000' in driver.current_url
    assert actual_prices and all(25000 <= p <= 40000 for p in actual_prices)
    assert 0 < after_count < before_count


def test_04_cart_quantity_tc03(driver):
    # TC-03: доступный товар по реальной цене, увеличивание количества с 1 до 2
    clear_cart(driver)
    open_page(driver, CATALOG, (By.CSS_SELECTOR, '.catalog-product__name'))
    for card in driver.find_elements(By.CSS_SELECTOR, '.catalog-product'):
        buttons = card.find_elements(By.CSS_SELECTOR, 'button.buy-btn')
        if buttons and buttons[0].text.strip() == 'Купить' and buttons[0].is_enabled():
            name = card.find_element(By.CSS_SELECTOR, '.catalog-product__name').text
            price = money(card.find_element(By.CSS_SELECTOR, '.product-buy__price').text)
            buttons[0].click()
            wait(driver, lambda d: buttons[0].text.strip() == 'В корзине')
            break
    else:
        pytest.fail('Нет доступного для покупки товара')
    open_page(driver, DNS + '/cart/')
    wait(driver, lambda d: cart_total(d) == price)
    quantity = find(driver, By.CSS_SELECTOR, '.count-buttons__input')
    assert quantity.get_attribute('value') == '1'
    old_body_id = driver.find_element(By.TAG_NAME, 'body').id
    click(driver, By.CSS_SELECTOR, '.count-buttons__button_plus')
    wait(driver, lambda d: quantity.get_attribute('value') == '2' and cart_total(d) == 2 * price)
    row_price = money(driver.find_element(By.CSS_SELECTOR, '.cart-items__item .price__current').text)
    print('Товар:', name, 'Цена:', price, 'Сумма:', cart_total(driver))
    assert quantity.get_attribute('value') == '2'
    assert row_price == cart_total(driver) == 2 * price
    assert driver.find_element(By.TAG_NAME, 'body').id == old_body_id
    clear_cart(driver)


def test_05_radio_catalog_view(driver):
    # список -> плитка -> список, проверка radio-button
    open_page(driver, CATALOG, (By.CSS_SELECTOR, '.catalog-product__name'))
    simple = driver.find_element(By.CSS_SELECTOR, '[data-role=catalog-view-mode-form] input[value=simple]')
    tile = driver.find_element(By.CSS_SELECTOR, '[data-role=catalog-view-mode-form] input[value=tile]')
    click(driver, By.CSS_SELECTOR, f'label[for="{simple.get_attribute("id")}"]')
    wait(driver, lambda d: simple.is_selected())
    click(driver, By.CSS_SELECTOR, f'label[for="{tile.get_attribute("id")}"]')
    wait(driver, lambda d: tile.is_selected() and not simple.is_selected())
    wait(driver, lambda d: d.find_elements(By.CSS_SELECTOR, '.catalog-products.view-tile'))
    driver.execute_script('window.scrollBy(0,250)')
    assert tile.is_selected() and not simple.is_selected()
    assert driver.find_elements(By.CSS_SELECTOR, '.catalog-products.view-tile')
    click(driver, By.CSS_SELECTOR, f'label[for="{simple.get_attribute("id")}"]')
    wait(driver, lambda d: simple.is_selected() and not tile.is_selected())
    assert simple.is_selected() and not tile.is_selected()


def test_06_end_to_end_targeted_search(driver):
    # 1. поиск Samsung Galaxy S24 и выбор доступной конфигурации с самовывозом
    clear_cart(driver)
    open_page(driver, DNS)
    field = find(driver, By.NAME, 'q')
    old_body = driver.find_element(By.TAG_NAME, 'body')
    field.clear()
    field.send_keys('Samsung Galaxy S24', Keys.ENTER)
    wait(driver, EC.staleness_of(old_body))
    find(driver, By.CSS_SELECTOR, '.catalog-product__name')
    wait(driver, lambda d: prices(d))
    for card in driver.find_elements(By.CSS_SELECTOR, '.catalog-product'):
        link = card.find_element(By.CSS_SELECTOR, '.catalog-product__name')
        if 'Samsung Galaxy S24' in link.text and card.find_elements(
                By.CSS_SELECTOR, '.order-avail-wrap__link[href*="/shops/"]'):
            name, url = link.text, link.get_attribute('href')
            break
    else:
        pytest.fail('Нет Samsung Galaxy S24 с самовывозом в выбранном городе')
    print('Выбран товар:', name)

    # 2. чтение трёх характеристик выбранного смартфона
    open_page(driver, url, (By.CSS_SELECTOR, 'h1'))
    specs_url = driver.find_element(By.CSS_SELECTOR, 'a[href*="/product/characteristics/"]').get_attribute('href')
    reviews_url = driver.find_element(By.CSS_SELECTOR, 'a[href*="/product/opinion/"]').get_attribute('href')
    open_page(driver, specs_url, (By.CSS_SELECTOR, '.product-characteristics'))
    click(driver, By.CSS_SELECTOR, '.product-characteristics__expand')
    for label in ('Модель процессора', 'Диагональ экрана (дюйм)', 'Объем встроенной памяти'):
        row = find(driver, By.XPATH, "//li[contains(@class,'product-characteristics__spec')]"
                   f"[.//span[normalize-space()='{label}']]")
        value = row.find_element(By.CSS_SELECTOR, '.product-characteristics__spec-value').text
        print(label, value)
        assert value.strip()
    driver.execute_script('arguments[0].scrollIntoView({block:"center"});', row)

    # 3. радиокнопка в отзывах для фото и выбор сортировку по популярности
    open_page(driver, reviews_url, (By.XPATH, "//label[contains(.,'С фото')]"))
    photo = find(driver, By.XPATH, "//label[contains(.,'С фото')]")
    checkbox = photo.find_element(By.CSS_SELECTOR, 'input[type=checkbox]')
    if not checkbox.is_selected():
        click(driver, By.XPATH, "//label[contains(.,'С фото')]")
    wait(driver, lambda d: checkbox.is_selected())
    click(driver, By.CSS_SELECTOR, 'button[class*="sort-selector"]')
    click(driver, By.XPATH, "//label[normalize-space()='По популярности']")
    wait(driver, lambda d: 'По популярности' in d.find_element(By.CSS_SELECTOR, 'button[class*="sort-selector"]').text)
    assert checkbox.is_selected()
    assert driver.find_element(By.CSS_SELECTOR, 'button[class*="sort-selector"]').text.strip() == 'По популярности'

    # 4. добавление в корзину и проверка названия и суммы
    open_page(driver, url, (By.CSS_SELECTOR, 'h1'))
    price = money(find(driver, By.CSS_SELECTOR, '.product-buy__price').text)
    buy = click(driver, By.CSS_SELECTOR, 'button.buy-btn')
    wait(driver, lambda d: buy.text.strip() == 'В корзине')
    open_page(driver, DNS + '/cart/')
    wait(driver, lambda d: cart_total(d) == price)
    assert find(driver, By.CSS_SELECTOR, '.cart-items__item .widget-header__title a').text == name

    # 5. выбор магазина и проверка данных
    click(driver, By.CSS_SELECTOR, 'button.buy-button')
    wait(driver, lambda d: '/checkout-main/' in d.current_url)
    click(driver, By.XPATH, "//button[normalize-space()='Самовывоз']")
    click(driver, By.XPATH, "//button[normalize-space()='Изменить магазин']")
    choose = find(driver, By.XPATH, "//button[contains(@class,'shop-choose-list__select-shop-btn') and (normalize-space()='Выбрать' or normalize-space()='Выбран')]")
    shop_info = choose.find_element(By.XPATH, 'ancestor::div[contains(@class,"shop-choose-list__info_container")]')
    expected_shop = shop_info.find_element(By.CSS_SELECTOR, '.shop-view__title-p span').text
    expected_address = shop_info.find_element(By.CSS_SELECTOR, '.shop-view__address').text
    choose.click()
    wait(driver, lambda d: not any(e.is_displayed() for e in d.find_elements(By.CSS_SELECTOR, '.input-search__input')))
    shop = find(driver, By.CSS_SELECTOR, '[class*="checkout-getting-pickup__base-shop-view"] [class*="base-shop-view__title"]').text
    address = find(driver, By.CSS_SELECTOR, '[class*="checkout-getting-pickup__address"]').text
    count = find(driver, By.CSS_SELECTOR, '[class*="base-checkout-products__info"]').text
    total = find(driver, By.CSS_SELECTOR, '[class*="base-checkout-products__price"]').text
    print('Самовывоз:', shop, address, 'Количество:', count, 'Сумма:', total)
    assert urlparse(driver.current_url).path == '/checkout-main/'
    assert shop == expected_shop and address == expected_address
    assert int(re.sub(r'\D', '', count)) == 1
    assert money(total) == price
    clear_cart(driver)
