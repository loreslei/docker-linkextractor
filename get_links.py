import urllib.request
import re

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
        req = urllib.request.Request(url, headers={"User-Agent": "Mozilla/5.0"})
        html = urllib.request.urlopen(req).read().decode('utf-8', errors='ignore')
        # roughly count '<a ' or '<a\n'
        links = len(re.findall(r'<a\s+[^>]*href=["\'][^"\']+["\']', html, re.IGNORECASE))
        print(f"{url}: ~{links} links")
    except Exception as e:
        print(f"{url}: erro - {e}")
