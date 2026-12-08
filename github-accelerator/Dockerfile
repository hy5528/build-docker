FROM python:3.9-slim

WORKDIR /app

COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

COPY github_accelerator/ ./github_accelerator/
COPY setup.py .

RUN pip install -e .

EXPOSE 8080

CMD ["ghacc", "proxy", "-p", "8080", "-h", "0.0.0.0"]
