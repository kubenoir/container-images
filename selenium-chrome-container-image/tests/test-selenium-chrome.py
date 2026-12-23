import unittest

from selenium import webdriver
from selenium.webdriver.chrome.options import Options


class SeleniumTest(unittest.TestCase):

    def setUp(self):
        options = Options()
        options.add_argument("--headless")
        options.add_argument("--no-sandbox")
        options.add_argument("--disable-dev-shm-usage")
        options.add_argument("--window-size=1920,1080")
        self.driver = webdriver.Chrome(options=options)
        self.addCleanup(self.driver.quit)

    def test_title(self):
        # a data URL keeps the test independent of external websites
        self.driver.get("data:text/html,<title>initial</title><script>document.title='Selenium works'</script>")

        self.assertEqual("Selenium works", self.driver.title)


if __name__ == "__main__":
    unittest.main()
