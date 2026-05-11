from locust import HttpUser, task, between
from urllib.parse import quote

class ExtratorLinksUser(HttpUser):
    
    wait_time = between(1, 3) 
    
    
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

    @task
    def extrair_links_em_sequencia(self):
        
        for url in self.urls:
            encoded_url = quote(url, safe='')
            self.client.get(f"/api/{encoded_url}", name="Extracao de Links")


