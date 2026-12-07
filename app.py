
import os
import logging
from datetime import datetime
from flask import Flask, request, jsonify
from pymongo import MongoClient
from pymongo.errors import PyMongoError

app = Flask(__name__)

logging.basicConfig(level=logging.INFO)
logger = logging.getLogger(__name__)

client = MongoClient(
    os.getenv("MONGODB_URI", "mongodb://localhost:27017/"),
    serverSelectionTimeoutMS=3000
)

db = client["flask_db"]
collection = db["data"]


@app.route("/")
def index():
    return f"Welcome to the Flask app! The current time is: {datetime.now()}"


@app.route("/data", methods=["GET", "POST"])
def data():
    try:
        if request.method == "POST":
            payload = request.get_json(silent=True)

            if not isinstance(payload, dict) or not payload:
                return jsonify({"error": "A valid JSON object is required"}), 400

            collection.insert_one(payload)
            logger.info("Data inserted successfully")

            return jsonify({"status": "Data inserted"}), 201

        records = list(collection.find({}, {"_id": 0}))
        return jsonify(records), 200

    except PyMongoError:
        logger.exception("Database operation failed")
        return jsonify({"error": "Database unavailable"}), 503


@app.route("/health")
def health():
    return jsonify({"status": "healthy"}), 200


@app.route("/ready")
def ready():
    try:
        client.admin.command("ping")
        return jsonify({"status": "ready"}), 200
    except PyMongoError:
        return jsonify({"status": "not ready"}), 503


if __name__ == "__main__":
    app.run(host="0.0.0.0", port=5000)
