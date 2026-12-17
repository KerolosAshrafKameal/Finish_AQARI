"""Flask REST API exposing `best_model.pkl` predictions to AQARI Flutter & Web UI."""

from flask import Flask, jsonify, request
from .config import API_HOST, API_PORT
from .predictor_service import PricePredictionService

app = Flask(__name__)


@app.after_request
def add_cors_headers(response):
    response.headers["Access-Control-Allow-Origin"] = "*"
    response.headers["Access-Control-Allow-Methods"] = "GET, POST, OPTIONS"
    response.headers["Access-Control-Allow-Headers"] = "Content-Type, Authorization"
    return response


@app.route("/health", methods=["GET"])
def health():
    svc = PricePredictionService.get_instance()
    return jsonify(
        {
            "status": "ok",
            "model_loaded": True,
            "model_type": type(svc.model).__name__,
            "features_count": len(svc.feature_columns),
        }
    )


@app.route("/api/metadata", methods=["GET"])
def metadata():
    svc = PricePredictionService.get_instance()
    return jsonify({"success": True, "metadata": svc.metadata()})


@app.route("/api/predict", methods=["POST", "OPTIONS"])
def predict():
    if request.method == "OPTIONS":
        return ("", 204)
    payload = request.get_json(silent=True) or {}
    try:
        svc = PricePredictionService.get_instance()
        result = svc.predict(payload)
        return jsonify({"success": True, "prediction": result})
    except ValueError as err:
        return jsonify({"success": False, "error": str(err)}), 400
    except Exception as err:
        return jsonify({"success": False, "error": f"Prediction failed: {err}"}), 500


if __name__ == "__main__":
    # Warm up model & artifacts on boot
    PricePredictionService.get_instance()
    print(f"AQARI ML Price Prediction API listening on http://{API_HOST}:{API_PORT}")
    app.run(host=API_HOST, port=API_PORT, debug=False)
