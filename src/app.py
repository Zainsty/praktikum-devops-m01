import os
from datetime import datetime
from flask import Flask, jsonify

app = Flask(__name__)

@app.route("/")
def index():
    return jsonify({
        "service": "sentra-digital-batam",
        "status": "running",
        "build": os.getenv("BUILD_ID", "m06-container"),
        "time": datetime.now().isoformat(timespec="seconds")
    })

@app.route("/health")
def health():
    return jsonify({"status": "healthy"}), 200

if __name__ == "__main__":
    app.run(host=os.getenv("HOST", "0.0.0.0"), port=int(os.getenv("PORT", 5000)))
