import urllib.request
import json
from bs4 import BeautifulSoup

urls = [
    "https://tailwindcss.com/plus/ui-blocks/application-ui/forms/checkboxes", 
    "https://www.amazon.com.br/", 
    "https://github.com/",
    "https://www.docker.com/", 
    "https://www.python.org/",
    "https://www.ruby-lang.org/", 
    "https://coolors.co/", 
    "https://ubuntu.com/",
    "https://nodejs.org/",
    "https://reactjs.org/"
]

for url in urls:
    try:
        req = urllib.request.Request(url, headers={"User-Agent": "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/91.0.4472.124 Safari/537.36"})
        html = urllib.request.urlopen(req).read()
        soup = BeautifulSoup(html, "html.parser")
        links = soup.find_all("a")
        # count valid links
        valid_links = []
        for link in links:
            if link.has_attr('href'):
                valid_links.append(link['href'])
        print(f"{url}: {len(valid_links)} links")
    except Exception as e:
        print(f"{url}: erro - {e}")
