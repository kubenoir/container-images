# selenium-chrome-container-image

Selenium is a suite of tools for automating web browsers. This image contains Selenium, Chrome for Testing and ChromeDriver.

- Read the documentation and more at https://www.selenium.dev/documentation/
- Open Docker Hub at https://hub.docker.com/r/kubenoir/selenium-chrome

## Available Docker image versions

| Docker tags            | Base image  | Content                              |
| ---------------------- | ----------- | ------------------------------------ |
| `latest`, `<Selenium>` | Debian slim | Python, Selenium, Chrome for Testing |

The image is available for `linux/amd64` and `linux/arm64`. The versions are the `FROM` and `ARG` values of the `Dockerfile` in the directory of the version.

The image runs as a non-root user (UID 1000). Use `docker run --user root` if root is required.

## Docker run commands

```bash
docker run --rm -it -v ${PWD}:/ws -w /ws kubenoir/selenium-chrome:latest bash
```

## Selenium test example

```python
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
```
