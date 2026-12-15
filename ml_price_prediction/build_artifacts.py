"""Builds leak-free Train-split encoding artifacts from Bayut cleaned dataset.

Replicates the exact 70/10/20 split (`random_state=42`) used during training in
`bayut_real_estate_end_to_end.ipynb` so inference target-mean encodings for
`compound` and `city_district` match `best_model.pkl` with zero mismatch.
"""

import json
import os
import pickle
import pandas as pd
from sklearn.model_selection import train_test_split

from .config import ARTIFACTS_DIR, ARTIFACTS_PATH, CLEANED_CSV_PATH, MODEL_PATH


def build_artifacts() -> dict:
    if not os.path.exists(CLEANED_CSV_PATH):
        raise FileNotFoundError(f"Cleaned dataset not found at: {CLEANED_CSV_PATH}")

    df = pd.read_csv(CLEANED_CSV_PATH)

    # Exact 70 / 10 / 20 split matching bayut_real_estate_end_to_end.ipynb Cell 12
    X_temp, _, y_temp, _ = train_test_split(
        df, df["price_egp"], test_size=0.20, random_state=42
    )
    X_train, _, y_train, _ = train_test_split(
        X_temp, y_temp, test_size=0.125, random_state=42
    )

    global_mean = float(y_train.mean())
    compound_means = {
        str(k): float(v)
        for k, v in y_train.groupby(X_train["compound"]).mean().items()
    }
    district_means = {
        str(k): float(v)
        for k, v in y_train.groupby(X_train["city_district"]).mean().items()
    }

    gov_to_districts = (
        df.groupby("governorate")["city_district"]
        .unique()
        .apply(lambda arr: sorted(str(x) for x in arr))
        .to_dict()
    )
    district_to_compounds = (
        df.groupby("city_district")["compound"]
        .unique()
        .apply(lambda arr: sorted(str(x) for x in arr))
        .to_dict()
    )

    feature_columns = []
    if os.path.exists(MODEL_PATH):
        with open(MODEL_PATH, "rb") as f:
            model = pickle.load(f)
        if hasattr(model, "feature_names_in_"):
            feature_columns = [str(c) for c in model.feature_names_in_]

    artifacts = {
        "split_random_state": 42,
        "dataset_rows": int(len(df)),
        "train_rows": int(len(X_train)),
        "global_mean": global_mean,
        "compound_means": compound_means,
        "district_means": district_means,
        "property_types": sorted(str(x) for x in df["type"].unique()),
        "governorates": sorted(str(x) for x in df["governorate"].unique()),
        "gov_to_districts": gov_to_districts,
        "district_to_compounds": district_to_compounds,
        "feature_columns": feature_columns,
    }

    os.makedirs(ARTIFACTS_DIR, exist_ok=True)
    with open(ARTIFACTS_PATH, "w", encoding="utf-8") as f:
        json.dump(artifacts, f, ensure_ascii=False, indent=2)

    return artifacts


if __name__ == "__main__":
    data = build_artifacts()
    print(
        f"Saved artifacts to {ARTIFACTS_PATH}: "
        f"{len(data['district_means'])} districts, "
        f"{len(data['compound_means'])} compounds, "
        f"{len(data['feature_columns'])} model features."
    )
