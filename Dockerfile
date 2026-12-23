# The app as an image
FROM python:3.12-slim

WORKDIR /app
COPY requirements.lock .
RUN pip install --no-cache-dir -r requirements.lock

COPY roomready ./roomready
COPY seed ./seed

ENV HOST=0.0.0.0 \
    PORT=8080 \
    PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1
EXPOSE 8080

CMD ["sh", "-c", "exec uvicorn roomready.app:app --host \"$HOST\" --port \"$PORT\""]

##Run it

```bash
docker build -t roomready .
docker run -d --name roomready -p 8080:8080 roomready
```
The image starts the app with

```dockerfile
CMD ["sh", "-c", "exec uvicorn roomready.app:app --host \"$HOST\" --port \"$PORT\""]
```

so `HOST` and `PORT` come from the image's `ENV` defaults, `0.0.0.0` and `8080`.

Open `http://<back-office-pc-ip>:8080/` from the front-desk screen — the floor, the work screen, one room's card, the
rule book, the API and the runtime, with a walkthrough. Docs at `/docs`, health at `/healthz`.