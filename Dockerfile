# INTENTIONALLY OUTDATED BASE IMAGE FOR SECURITY TESTING ONLY.
# Python 3.8 is end-of-life. Do not use this image in production.
FROM python:3.8-slim

WORKDIR /app
COPY app.py .

EXPOSE 8080
CMD ["python", "app.py"]
