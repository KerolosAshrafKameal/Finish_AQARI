import unittest
from ml_price_prediction.api_server import app
from ml_price_prediction.predictor_service import PricePredictionService


class TestAqariMlPipeline(unittest.TestCase):
    def test_metadata_and_artifacts_loaded(self):
        svc = PricePredictionService.get_instance()
        meta = svc.metadata()
        self.assertEqual(meta["model_type"], "RandomForestRegressor")
        self.assertEqual(meta["features_count"], 37)
        self.assertIn("New Cairo", meta["district_to_compounds"])
        self.assertIn("New Capital City", meta["district_to_compounds"])

    def test_prediction_new_cairo_villa(self):
        svc = PricePredictionService.get_instance()
        res = svc.predict(
            {
                "type": "Villa",
                "governorate": "Cairo",
                "city_district": "New Cairo",
                "compound": "5th Settlement",
                "plan_type": "Off-Plan",
                "area_sqm": 420,
                "beds": 4,
                "baths": 4,
                "down_payment_egp": 3500000,
                "down_payment_percent": 15,
            }
        )
        self.assertGreater(res["estimated_price_egp"], 5_000_000)
        self.assertLessEqual(res["conservative_egp"], res["estimated_price_egp"])
        self.assertGreaterEqual(res["high_bound_egp"], res["estimated_price_egp"])
        self.assertGreater(res["price_per_sqm_egp"], 5_000)

    def test_studio_and_location_alias_preprocessing(self):
        client = app.test_client()
        resp = client.post(
            "/api/predict",
            json={
                "type": "Apartment",
                "city_district": "New Capital",
                "area_sqm": 65,
                "is_studio": True,
                "beds": 2,
                "baths": 1,
                "plan_type": "Ready",
            },
        )
        self.assertEqual(resp.status_code, 200)
        body = resp.get_json()
        self.assertTrue(body["success"])
        prep = body["prediction"]["preprocessed_input"]
        self.assertEqual(prep["city_district"], "New Capital City")
        self.assertEqual(prep["governorate"], "Cairo")
        self.assertEqual(prep["beds"], 0)
        self.assertEqual(prep["is_studio"], 1)

    def test_invalid_area_rejected(self):
        client = app.test_client()
        resp = client.post(
            "/api/predict",
            json={"type": "Apartment", "area_sqm": 5, "beds": 1, "baths": 1},
        )
        self.assertEqual(resp.status_code, 400)
        self.assertFalse(resp.get_json()["success"])


if __name__ == "__main__":
    unittest.main()
