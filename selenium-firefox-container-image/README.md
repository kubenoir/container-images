# selenium-firefox-container-image

Selenium is a suite of tools for automating web browsers. This image contains Selenium, Firefox ESR and geckodriver.

- Read the documentation and more at https://www.selenium.dev/documentation/
- Open Docker Hub at https://hub.docker.com/r/kubenoir/selenium-firefox

## Available Docker image versions

| Docker tags            | Base image  | Content                                    |
| ---------------------- | ----------- | ------------------------------------------ |
| `latest`, `<Selenium>` | Debian slim | Python, Selenium, geckodriver, Firefox ESR |

The image is available for `linux/amd64` and `linux/arm64`. The versions are the `FROM` and `ARG` values of the `Dockerfile` in the directory of the version.

The image runs as a non-root user (UID 1000). Use `docker run --user root` if root is required.

## Docker run command

```bash
docker run --rm -it -v ${PWD}:/ws -w /ws kubenoir/selenium-firefox:latest bash
```

## Selenium test example

```python
import unittest

from selenium import webdriver
from selenium.webdriver.firefox.options import Options


class SeleniumTest(unittest.TestCase):

    def setUp(self):
        options = Options()
        options.add_argument("-headless")
        self.driver = webdriver.Firefox(options=options)
        self.addCleanup(self.driver.quit)

    def test_title(self):
        # a data URL keeps the test independent of external websites
        self.driver.get("data:text/html,<title>initial</title><script>document.title='Selenium works'</script>")

        self.assertEqual("Selenium works", self.driver.title)


if __name__ == "__main__":
    unittest.main()
```
