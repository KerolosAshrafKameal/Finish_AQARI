"""Model retrieval and inference service around `best_model.pkl`."""

import json
import os
import pickle
from typing import Any, Dict, Optional
import numpy as np

from .build_artifacts import build_artifacts
from .config import ARTIFACTS_PATH, MODEL_PATH
from .preprocessor import preprocess_input


class PricePredictionService:
    _instance: Optional["PricePredictionService"] = None

    def __init__(self) -> None:
        if not os.path.exists(MODEL_PATH):
            raise FileNotFoundError(f"Trained model not found at: {MODEL_PATH}")

        with open(MODEL_PATH, "rb") as f:
            self.model = pickle.load(f)

        if os.path.exists(ARTIFACTS_PATH):
            with open(ARTIFACTS_PATH, "r", encoding="utf-8") as f:
                self.artifacts: Dict[str, Any] = json.load(f)
        else:
            self.artifacts = build_artifacts()

        if hasattr(self.model, "feature_names_in_"):
            self.feature_columns = [str(c) for c in self.model.feature_names_in_]
        else:
            self.feature_columns = list(self.artifacts.get("feature_columns", []))

    @classmethod
    def get_instance(cls) -> "PricePredictionService":
        if cls._instance is None:
            cls._instance = cls()
        return cls._instance

    def metadata(self) -> Dict[str, Any]:
        return {
            "model_type": type(self.model).__name__,
            "features_count": len(self.feature_columns),
            "property_types": self.artifacts.get("property_types", []),
            "governorates": self.artifacts.get("governorates", []),
            "gov_to_districts": self.artifacts.get("gov_to_districts", {}),
            "district_to_compounds": self.artifacts.get("district_to_compounds", {}),
        }

    def predict(self, payload: Dict[str, Any]) -> Dict[str, Any]:
        input_df, preprocessed_summary = preprocess_input(
            payload=payload,
            feature_columns=self.feature_columns,
            artifacts=self.artifacts,
        )

        area_sqm = preprocessed_summary["area_sqm"]
        estimated_price = float(self.model.predict(input_df)[0])

        # Compute realistic prediction interval across RandomForest trees (IQR)
        conservative_egp = estimated_price * 0.94
        high_bound_egp = estimated_price * 1.06
        if hasattr(self.model, "estimators_") and len(self.model.estimators_) > 0:
            X_arr = input_df.to_numpy()
            tree_preds = np.array([float(est.predict(X_arr)[0]) for est in self.model.estimators_])
            conservative_egp = float(np.percentile(tree_preds, 25))
            high_bound_egp = float(np.percentile(tree_preds, 75))

        rounded_price = int(round(estimated_price / 10000.0) * 10000)
        rounded_low = int(round(min(conservative_egp, estimated_price) / 10000.0) * 10000)
        rounded_high = int(round(max(high_bound_egp, estimated_price) / 10000.0) * 10000)
        price_per_sqm = int(round(rounded_price / max(area_sqm, 1)))

        return {
            "estimated_price_egp": rounded_price,
            "estimated_price_millions": round(rounded_price / 1_000_000.0, 2),
            "price_per_sqm_egp": price_per_sqm,
            "conservative_egp": rounded_low,
            "conservative_millions": round(rounded_low / 1_000_000.0, 2),
            "high_bound_egp": rounded_high,
            "high_bound_millions": round(rounded_high / 1_000_000.0, 2),
            "model_version": "best_model.pkl (RandomForestRegressor • Bayut Egypt)",
            "preprocessed_input": preprocessed_summary,
        }
