import unittest
from unittest.mock import patch
from pymongo.errors import PyMongoError
from app import app


class TestFlaskAPI(unittest.TestCase):

    def setUp(self):
        self.client = app.test_client()

    def test_home(self):
        response = self.client.get("/")
        self.assertEqual(response.status_code, 200)
        self.assertIn(b"Welcome to the Flask app", response.data)

    def test_health(self):
        response = self.client.get("/health")
        self.assertEqual(response.status_code, 200)
        self.assertEqual(response.json["status"], "healthy")

    @patch("app.client")
    def test_readiness(self, mock_client):
        mock_client.admin.command.return_value = {"ok": 1}
        response = self.client.get("/ready")
        self.assertEqual(response.status_code, 200)
        self.assertEqual(response.json["status"], "ready")
        mock_client.admin.command.assert_called_once_with("ping")

    @patch("app.collection.insert_one")
    def test_insert_data(self, mock_insert):
        response = self.client.post(
            "/data", json={"project": "FarAlpha"}
        )
        self.assertEqual(response.status_code, 201)
        mock_insert.assert_called_once()

    @patch("app.collection.find")
    def test_get_data(self, mock_find):
        mock_find.return_value = [{"project": "FarAlpha"}]
        response = self.client.get("/data")
        self.assertEqual(response.status_code, 200)
        self.assertEqual(response.json, [{"project": "FarAlpha"}])

    def test_invalid_json(self):
        response = self.client.post("/data", json={})
        self.assertEqual(response.status_code, 400)

    @patch("app.collection.find")
    def test_database_failure(self, mock_find):
        mock_find.side_effect = PyMongoError("Database unavailable")

        with self.assertLogs("app", level="ERROR"):
            response = self.client.get("/data")

        self.assertEqual(response.status_code, 503)


if __name__ == "__main__":
    unittest.main()