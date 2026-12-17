import configparser
import os
from flask import Flask, jsonify

app = Flask(__name__)

CONFIG_PATH = os.getenv("APP_CONFIG_PATH", "/etc/webapp/app.conf")
APP_ENV = os.getenv("APP_ENV", "production")
APP_PORT = int(os.getenv("APP_PORT", "8000"))

parser = configparser.ConfigParser()
parser.read(CONFIG_PATH)
APP_TITLE = parser.get("service", "title", fallback="STDE202 Web App")
LOG_LEVEL = parser.get("service", "log_level", fallback="info")


@app.route("/")
def home():
    return jsonify({
        "service": APP_TITLE,
        "environment": APP_ENV,
        "log_level": LOG_LEVEL,
        "status": "running"
    }), 200


@app.route("/health")
def health():
    return jsonify({"status": "ok", "environment": APP_ENV}), 200


if __name__ == "__main__":
    app.run(host="127.0.0.1", port=APP_PORT)
