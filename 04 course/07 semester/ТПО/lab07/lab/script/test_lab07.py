"""Лабораторная 7: Page Object и тесты в одном файле. Запуск: python test_lab07.py."""
from pathlib import Path
from urllib.parse import urlparse
from urllib.request import urlopen
import os
import re
import subprocess
import sys
import time

import pytest
from selenium import webdriver
from selenium.webdriver.common.by import By
from selenium.webdriver.common.keys import Keys
from selenium.webdriver.support import expected_conditions as EC
from selenium.webdriver.support.ui import WebDriverWait
from selenium.common.exceptions import NoSuchElementException, StaleElementReferenceException

ROOT = Path(__file__).resolve().parent
DNS = 'https://www.dns-shop.ru'
CATALOG = DNS + '/catalog/17a8a01d16404e77/smartfony/'
LOGIN = 'https://the-internet.herokuapp.com/login'
PORT = 9347


# Подготовка браузера из лабораторной 6. Отдельный профиль сохраняет cookies DNS.
@pytest.fixture(scope='session')
def driver():
    endpoint = f'http://127.0.0.1:{PORT}/json/version'
    try:
        urlopen(endpoint, timeout=1).close()
    except OSError:
        paths = [Path(os.environ.get(key, '')) / 'Google/Chrome/Application/chrome.exe'
                 for key in ('PROGRAMFILES', 'LOCALAPPDATA', 'PROGRAMFILES(X86)')]
        chrome = next(p for p in paths if p.is_file())
        subprocess.Popen([str(chrome), f'--remote-debugging-port={PORT}',
                          '--remote-debugging-address=127.0.0.1',
                          f'--user-data-dir={ROOT / ".chrome-profile"}',
                          '--window-size=1440,1000', '--disable-notifications',
                          '--no-first-run', '--no-default-browser-check', 'about:blank'],
                         stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
        for _ in range(80):
            try:
                urlopen(endpoint, timeout=1).close()
                break
            except OSError:
                time.sleep(0.25)
        else:
            raise RuntimeError('Не удалось открыть учебный Chrome')
    options = webdriver.ChromeOptions()
    options.debugger_address = f'127.0.0.1:{PORT}'
    options.page_load_strategy = 'eager'  # Ждём загрузки DOM, не всех картинок и ресурсов.
    browser = webdriver.Chrome(options=options)
    browser.command_executor.client_config.timeout = 45
    browser.command_executor.client_config.keep_alive = False
    browser.command_executor.client_config.init_args_for_pool_manager = {
        'init_args_for_pool_manager': {'retries': 0}}
    browser.implicitly_wait(2)
    browser.set_page_load_timeout(35)
    browser.set_script_timeout(35)
    browser.set_window_size(1440, 1000)
    yield browser
    browser.service.stop()


def money(text):
    return int(re.sub(r'\D', '', text.split('\n')[0].split('₽')[0]))


# Page Objects: локаторы и действия находятся в классах, assert — в тестах.
class BasePage:
    def __init__(self, driver):
        self.driver = driver

    def wait(self, condition):
        previous = self.driver.timeouts.implicit_wait
        self.driver.implicitly_wait(0)
        try:
            return WebDriverWait(self.driver, 35, poll_frequency=0.3,
                ignored_exceptions=(NoSuchElementException, StaleElementReferenceException)).until(condition)
        finally:
            self.driver.implicitly_wait(previous)

    def find(self, by, selector):
        return self.wait(lambda d: next(
            (e for e in d.find_elements(by, selector) if e.is_displayed()), False))

    def click(self, by, selector):
        element = self.find(by, selector)
        self.driver.execute_script('arguments[0].scrollIntoView({block:"center"});', element)
        self.wait(lambda d: element.is_enabled())
        element.click()
        return element

    def open(self, url, ready=(By.NAME, 'q')):
        # Ввод работает и при повторном подключении к окну Chrome в фоне.
        self.driver.execute_cdp_cmd('Emulation.setFocusEmulationEnabled', {'enabled': True})
        self.driver.get(url)
        self.find(*ready)
        for button in self.driver.find_elements(By.XPATH, "//*[normalize-space()='Понятно' and not(*)]"):
            if button.is_displayed():
                button.click()
                break
        return self

    def screenshot(self, name):
        folder = ROOT / 'screenshots'
        folder.mkdir(exist_ok=True)
        if not self.driver.save_screenshot(str(folder / name)):
            raise RuntimeError('Скриншот не сохранён')


class CatalogPage(BasePage):
    def open(self):
        return super().open(CATALOG, (By.CSS_SELECTOR, '.catalog-product__name'))

    def locator_examples(self):
        locators = {
            'NAME': (By.NAME, 'q'),
            'ID': (By.ID, 'base-header'),
            'CSS-1': (By.CSS_SELECTOR, 'div.catalog-product a.catalog-product__name'),
            'CSS-2': (By.CSS_SELECTOR, '.catalog-product .product-buy__price'),
            'XPath-1': (By.XPATH, "(//div[@data-id='product']//a[contains(@class,'catalog-product__name')])[1]"),
            'XPath-2': (By.XPATH, "(//div[@data-id='product']//button[contains(@class,'buy-btn')])[1]"),
            'PARTIAL_LINK_TEXT': (By.PARTIAL_LINK_TEXT, 'Достав'),
        }
        found = {name: self.find(*locator) for name, locator in locators.items()}
        return {'name': found['NAME'].get_attribute('name'),
                'texts': {name: element.text for name, element in found.items()},
                'products': [e.text for e in self.driver.find_elements(By.CSS_SELECTOR, '.catalog-product__name')]}

    def prices(self):
        return [money(e.text) for e in self.driver.find_elements(
            By.CSS_SELECTOR, '.catalog-product .product-buy__price') if e.text.strip()]

    def count(self):
        return int(re.sub(r'\D', '', self.find(By.CSS_SELECTOR, '.products-count').text))

    def filter_price(self, minimum, maximum):
        self.click(By.XPATH, "//button[normalize-space()='Все фильтры']")
        section = self.find(By.XPATH, "//a[span[normalize-space()='Цена']]")
        if 'ui-collapse__link_in' not in section.get_attribute('class').split():
            section.click()
        fields = self.wait(lambda d: [e for e in d.find_elements(
            By.CSS_SELECTOR, '[data-id=price] input[type=number]') if e.is_displayed()] or False)
        for field, value in zip(fields, (minimum, maximum)):
            field.send_keys(Keys.CONTROL, 'a', Keys.NULL)
            field.send_keys(str(value), Keys.TAB)
        card = self.driver.find_element(By.CSS_SELECTOR, '.catalog-product')
        self.click(By.XPATH, "//button[normalize-space()='Применить']")
        self.wait(lambda d: f'price={minimum}-{maximum}' in d.current_url)
        self.wait(EC.staleness_of(card))
        self.wait(lambda d: self.prices())

    def add_first(self):
        for card in self.driver.find_elements(By.CSS_SELECTOR, '.catalog-product'):
            buttons = card.find_elements(By.CSS_SELECTOR, 'button.buy-btn')
            if buttons and buttons[0].text.strip() == 'Купить' and buttons[0].is_enabled():
                name = card.find_element(By.CSS_SELECTOR, '.catalog-product__name').text
                price = money(card.find_element(By.CSS_SELECTOR, '.product-buy__price').text)
                buttons[0].click()
                self.wait(lambda d: buttons[0].text.strip() == 'В корзине')
                return name, price
        raise RuntimeError('Нет доступного товара')

    def select_view(self, mode):
        radio = self.driver.find_element(By.CSS_SELECTOR,
            f'[data-role=catalog-view-mode-form] input[value={mode}]')
        self.click(By.CSS_SELECTOR, f'label[for="{radio.get_attribute("id")}"]')
        self.wait(lambda d: radio.is_selected())
        self.wait(lambda d: d.find_elements(By.CSS_SELECTOR, f'.catalog-products.view-{mode}'))

    def view_state(self):
        return {mode: self.driver.find_element(By.CSS_SELECTOR,
            f'[data-role=catalog-view-mode-form] input[value={mode}]').is_selected()
            for mode in ('simple', 'tile')}

    def search_pickup(self, model):
        super().open(DNS)
        field = self.find(By.NAME, 'q')
        body = self.driver.find_element(By.TAG_NAME, 'body')
        field.send_keys(model, Keys.ENTER)
        self.wait(EC.staleness_of(body))
        self.find(By.CSS_SELECTOR, '.catalog-product__name')
        for card in self.driver.find_elements(By.CSS_SELECTOR, '.catalog-product'):
            link = card.find_element(By.CSS_SELECTOR, '.catalog-product__name')
            if model in link.text and card.find_elements(By.CSS_SELECTOR, '.order-avail-wrap__link[href*="/shops/"]'):
                return link.text, link.get_attribute('href')
        raise RuntimeError(f'Нет {model} с самовывозом')


class LoginPage(BasePage):
    def open(self):
        return super().open(LOGIN, (By.ID, 'username'))

    def login(self, username, password):
        self.find(By.ID, 'username').send_keys(username)
        self.find(By.ID, 'password').send_keys(password)
        body = self.driver.find_element(By.TAG_NAME, 'body')
        self.click(By.CSS_SELECTOR, 'form#login button[type=submit]')
        self.wait(EC.staleness_of(body))
        return self.find(By.ID, 'flash').text

    def cookie_demo(self):
        self.driver.add_cookie({'name': 'lab07_demo', 'value': 'pom', 'path': '/'})
        cookie = self.driver.get_cookie('lab07_demo')
        print('Тестовая cookie:', cookie)
        self.driver.delete_cookie('lab07_demo')
        return cookie

    def heading(self):
        return self.find(By.CSS_SELECTOR, 'h2').text


class CartPage(BasePage):
    def open(self):
        super().open(DNS + '/cart/')
        self.wait(lambda d: d.find_elements(By.CSS_SELECTOR, '.cart-items__item, .empty-message__title-empty-cart'))
        return self

    def clear(self):
        self.open()
        while self.driver.find_elements(By.CSS_SELECTOR, '.cart-items__item'):
            count = len(self.driver.find_elements(By.CSS_SELECTOR, '.cart-items__item'))
            self.click(By.CSS_SELECTOR, '.cart-items__item .remove-button')
            self.click(By.XPATH, "//button[normalize-space()='Удалить']")
            self.wait(lambda d: len(d.find_elements(By.CSS_SELECTOR, '.cart-items__item')) < count)

    def total(self):
        return money(self.find(By.CSS_SELECTOR, '.summary-header__current').text)

    def quantity(self):
        return int(self.find(By.CSS_SELECTOR, '.count-buttons__input').get_attribute('value'))

    def info(self):
        return {'name': self.find(By.CSS_SELECTOR, '.cart-items__item .widget-header__title a').text,
                'quantity': int(self.find(By.CSS_SELECTOR, '.count-buttons__input').get_attribute('value')),
                'row': money(self.find(By.CSS_SELECTOR, '.cart-items__item .price__current').text),
                'total': self.total(), 'body': self.driver.find_element(By.TAG_NAME, 'body').id}

    def increase(self):
        self.click(By.CSS_SELECTOR, '.count-buttons__button_plus')

    def checkout(self):
        self.click(By.CSS_SELECTOR, 'button.buy-button')
        self.wait(lambda d: '/checkout-main/' in d.current_url)
        return CheckoutPage(self.driver)


class ProductPage(BasePage):
    def open(self, url):
        return super().open(url, (By.CSS_SELECTOR, 'h1'))

    def details_links(self):
        return [self.find(By.CSS_SELECTOR, f'a[href*="/product/{part}/"]').get_attribute('href')
                for part in ('characteristics', 'opinion')]

    def specifications(self, url):
        super().open(url, (By.CSS_SELECTOR, '.product-characteristics'))
        self.click(By.CSS_SELECTOR, '.product-characteristics__expand')
        result = {}
        for label in ('Модель процессора', 'Диагональ экрана (дюйм)', 'Объем встроенной памяти'):
            row = self.find(By.XPATH, "//li[contains(@class,'product-characteristics__spec')]"
                            f"[.//span[normalize-space()='{label}']]")
            result[label] = row.find_element(By.CSS_SELECTOR, '.product-characteristics__spec-value').text
        return result

    def reviews(self, url):
        super().open(url, (By.XPATH, "//label[contains(.,'С фото')]"))
        photo = self.find(By.XPATH, "//label[contains(.,'С фото')]")
        checkbox = photo.find_element(By.CSS_SELECTOR, 'input[type=checkbox]')
        if not checkbox.is_selected():
            photo.click()
        self.wait(lambda d: checkbox.is_selected())
        self.click(By.CSS_SELECTOR, 'button[class*="sort-selector"]')
        self.click(By.XPATH, "//label[normalize-space()='По популярности']")
        self.wait(lambda d: 'По популярности' in self.find(By.CSS_SELECTOR, 'button[class*="sort-selector"]').text)
        return checkbox.is_selected(), self.find(By.CSS_SELECTOR, 'button[class*="sort-selector"]').text.strip()

    def add_to_cart(self):
        price = money(self.find(By.CSS_SELECTOR, '.product-buy__price').text)
        button = self.click(By.CSS_SELECTOR, 'button.buy-btn')
        self.wait(lambda d: button.text.strip() == 'В корзине')
        return price


class CheckoutPage(BasePage):
    def select_pickup(self):
        self.click(By.XPATH, "//button[normalize-space()='Самовывоз']")
        self.click(By.XPATH, "//button[normalize-space()='Изменить магазин']")
        button = self.find(By.XPATH, "//button[contains(@class,'shop-choose-list__select-shop-btn') "
                           "and (normalize-space()='Выбрать' or normalize-space()='Выбран')]")
        info = button.find_element(By.XPATH, 'ancestor::div[contains(@class,"shop-choose-list__info_container")]')
        expected = (info.find_element(By.CSS_SELECTOR, '.shop-view__title-p span').text,
                    info.find_element(By.CSS_SELECTOR, '.shop-view__address').text)
        button.click()
        self.wait(lambda d: not any(e.is_displayed() for e in d.find_elements(By.CSS_SELECTOR, '.input-search__input')))
        actual = (self.find(By.CSS_SELECTOR,
                  '[class*="checkout-getting-pickup__base-shop-view"] [class*="base-shop-view__title"]').text,
                  self.find(By.CSS_SELECTOR, '[class*="checkout-getting-pickup__address"]').text)
        count = self.find(By.CSS_SELECTOR, '[class*="base-checkout-products__info"]').text
        total = self.find(By.CSS_SELECTOR, '[class*="base-checkout-products__price"]').text
        return expected, actual, int(re.sub(r'\D', '', count)), money(total)


@pytest.fixture
def login(driver):
    original = driver.current_window_handle
    driver.switch_to.new_window('tab')
    try:
        yield LoginPage(driver).open()
    finally:
        driver.close()
        driver.switch_to.window(original)


@pytest.mark.order(1)
@pytest.mark.dns
def test_01_locators(driver):
    data = CatalogPage(driver).open().locator_examples()
    print(data)
    assert data['name'] == 'q'
    assert len(data['texts']) == 7
    assert data['texts']['CSS-1'] == data['texts']['XPath-1']
    assert data['products']


@pytest.mark.order(2)
@pytest.mark.auth
@pytest.mark.parametrize('password,path,message', [
    pytest.param('SuperSecretPassword!', '/secure', 'You logged into a secure area!', id='valid'),
    pytest.param('wrong-password', '/login', 'Your password is invalid!', id='invalid'),
])
def test_02_authorization(driver, login, password, path, message):
    assert login.cookie_demo()['value'] == 'pom'
    actual = login.login('tomsmith', password)
    login.screenshot(f'login_{path.strip("/")}.png')
    assert urlparse(driver.current_url).path == path
    assert message in actual


@pytest.mark.order(3)
@pytest.mark.dns
def test_03_price_filter(driver):
    page = CatalogPage(driver).open()
    before = page.count()
    page.filter_price(25000, 40000)
    prices = page.prices()
    print('Цены:', prices)
    assert 'price=25000-40000' in driver.current_url
    assert prices and all(25000 <= price <= 40000 for price in prices)
    assert 0 < page.count() < before


@pytest.mark.order(4)
@pytest.mark.dns
def test_04_cart_quantity(driver):
    cart = CartPage(driver)
    cart.clear()
    try:
        name, price = CatalogPage(driver).open().add_first()
        cart.open()
        cart.wait(lambda d: cart.total() == price)
        before = cart.info()
        print('Товар:', name, 'Цена:', price, 'Корзина до:', before)
        assert before['quantity'] == 1
        cart.increase()
        cart.screenshot('cart.png')
        cart.wait(lambda d: cart.quantity() == 2)
        cart.wait(lambda d: cart.total() == 2 * price)
        after = cart.info()
        print('Корзина после:', after)
        assert after['name'] == name
        assert after['quantity'] == 2
        assert after['row'] == after['total'] == 2 * price
        assert after['body'] == before['body']
    finally:
        cart.clear()


@pytest.mark.order(5)
@pytest.mark.dns
def test_05_catalog_view(driver):
    page = CatalogPage(driver).open()
    page.select_view('simple')
    assert page.view_state() == {'simple': True, 'tile': False}
    page.select_view('tile')
    assert page.view_state() == {'simple': False, 'tile': True}
    page.select_view('simple')
    assert page.view_state() == {'simple': True, 'tile': False}


@pytest.mark.order(6)
@pytest.mark.dns
def test_06_end_to_end(driver):
    cart = CartPage(driver)
    cart.clear()
    try:
        name, url = CatalogPage(driver).search_pickup('Samsung Galaxy S24')
        product = ProductPage(driver).open(url)
        specs_url, reviews_url = product.details_links()
        specs = product.specifications(specs_url)
        print('Товар:', name, 'Характеристики:', specs)
        assert len(specs) == 3 and all(value.strip() for value in specs.values())
        assert product.reviews(reviews_url) == (True, 'По популярности')
        price = product.open(url).add_to_cart()
        cart.open()
        cart.wait(lambda d: cart.total() == price)
        assert cart.info()['name'] == name
        checkout = cart.checkout()
        expected, actual, count, total = checkout.select_pickup()
        assert urlparse(driver.current_url).path == '/checkout-main/'
        assert actual == expected
        assert count == 1 and total == price
    finally:
        cart.clear()


@pytest.mark.order(7)
@pytest.mark.management
@pytest.mark.xfail(strict=True, raises=AssertionError,
                  reason='Учебный пример: заведомо неверный заголовок, не дефект сайта')
def test_07_expected_failure(login):
    assert login.heading() == 'Авторизация'


@pytest.mark.order(8)
@pytest.mark.management
@pytest.mark.skip(reason='Учебный пример: подтверждение реального заказа не выполняем')
def test_08_skip():
    pass


if __name__ == '__main__':
    report = ROOT.parent / 'отчёт.html'
    code = pytest.main([__file__, f'--html={report}', '--self-contained-html', *sys.argv[1:]])
    if report.exists():
        report.write_text(report.read_text(encoding='utf-8').replace('unescape(url.href)', 'url.href'), encoding='utf-8')
    raise SystemExit(code)
