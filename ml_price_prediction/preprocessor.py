"""Inference preprocessing pipeline matching `bayut_real_estate_end_to_end.ipynb`.

Applies every required cleaning, domain-rule, and encoding step needed before
feeding UI inputs to `best_model.pkl` (`RandomForestRegressor`):
1. Numeric sanitization (strip commas, 'Sq. M.', 'EGP', whitespace).
2. Domain bounds validation (`area_sqm >= 20`, non-negative beds/baths/dp).
3. Studio & Residential Land rules (`is_studio`, `beds=0, baths=0` for land, `Room` -> 1 bed).
4. Down payment & plan_type normalization (`Ready=0`, `Off-Plan=1`).
5. Train-only target mean encoding for `compound` and `city_district`.
6. Exact One-Hot column alignment with `best_model.pkl.feature_names_in_`.
"""

import re
from typing import Any, Dict, List, Tuple
import pandas as pd

from .config import LOCATION_ALIASES


def _parse_float(value: Any, default: float = 0.0) -> float:
    if value is None:
        return default
    if isinstance(value, (int, float)):
        return float(value)
    cleaned = re.sub(r"[^0-9.\-]", "", str(value).replace(",", ""))
    if not cleaned:
        return default
    return float(cleaned)


def _parse_int(value: Any, default: int = 0) -> int:
    return int(round(_parse_float(value, float(default))))


def resolve_location(
    governorate: str,
    city_district: str,
    compound: str,
    artifacts: Dict[str, Any],
) -> Tuple[str, str, str]:
    raw_dist = (city_district or "").strip()
    raw_gov = (governorate or "").strip()
    raw_comp = (compound or "").strip() or "No Compound"

    alias_key = raw_dist.lower()
    if alias_key in LOCATION_ALIASES:
        mapped_gov, mapped_dist = LOCATION_ALIASES[alias_key]
        raw_gov = raw_gov or mapped_gov
        raw_dist = mapped_dist

    # Infer governorate from district lookup if omitted
    gov_to_districts: Dict[str, List[str]] = artifacts.get("gov_to_districts", {})
    if not raw_gov and raw_dist:
        for gov_name, districts in gov_to_districts.items():
            if raw_dist in districts:
                raw_gov = gov_name
                break

    if not raw_gov:
        raw_gov = "Cairo"
    if not raw_dist:
        raw_dist = "New Cairo"

    return raw_gov, raw_dist, raw_comp


def preprocess_input(
    payload: Dict[str, Any],
    feature_columns: List[str],
    artifacts: Dict[str, Any],
) -> Tuple[pd.DataFrame, Dict[str, Any]]:
    prop_type = str(payload.get("type") or "Apartment").strip()
    raw_gov = str(payload.get("governorate") or "").strip()
    raw_district = str(
        payload.get("city_district") or payload.get("area") or "New Cairo"
    ).strip()
    raw_compound = str(payload.get("compound") or "No Compound").strip()
    plan_raw = str(payload.get("plan_type") or "Ready").strip().lower()

    area_sqm = int(round(_parse_float(payload.get("area_sqm"), 0.0)))
    beds = _parse_int(payload.get("beds"), 0)
    baths = _parse_int(payload.get("baths"), 0)
    is_studio_flag = bool(payload.get("is_studio", False))

    if area_sqm < 20:
        raise ValueError("Property area must be at least 20 sq.m. (matching training rules).")
    if prop_type != "Residential Land" and area_sqm > 5000:
        raise ValueError("Built-up area cannot exceed 5,000 sq.m. (except Residential Land).")
    if beds < 0 or baths < 0:
        raise ValueError("Bedrooms and bathrooms cannot be negative.")

    # Apply exact notebook cleaning rules for Studio / Room / Residential Land
    if prop_type == "Residential Land":
        beds = 0
        baths = 0
        is_studio = 0
    elif prop_type == "Room":
        beds = 1
        baths = max(baths, 1)
        is_studio = 1
    elif is_studio_flag:
        beds = 0
        is_studio = 1
    else:
        is_studio = (
            1
            if (beds == 0 and prop_type in ("Apartment", "Chalet", "Hotel Apartment") and area_sqm <= 100)
            else 0
        )

    # Apply exact notebook down-payment logic
    dp_egp = _parse_float(payload.get("down_payment_egp"), 0.0)
    dp_pct = _parse_float(payload.get("down_payment_percent"), 0.0)
    if dp_egp < 0 or dp_pct < 0:
        raise ValueError("Down payment values cannot be negative.")
    if 0 < dp_egp <= 50 and dp_pct == 0:
        dp_pct = dp_egp
        dp_egp = 0.0
    has_down_payment = 1 if (dp_egp > 0 or dp_pct > 0) else 0

    # Binary plan_type encoding ('Ready' -> 0, 'Off-Plan' -> 1)
    plan_type = 1 if ("off" in plan_raw or plan_raw == "1") else 0

    governorate, city_district, compound = resolve_location(
        raw_gov, raw_district, raw_compound, artifacts
    )

    global_mean = float(artifacts["global_mean"])
    district_means: Dict[str, float] = artifacts.get("district_means", {})
    compound_means: Dict[str, float] = artifacts.get("compound_means", {})

    district_encoded = float(district_means.get(city_district, global_mean))
    compound_encoded = float(
        compound_means.get(
            compound,
            district_encoded if compound == "No Compound" else global_mean,
        )
    )

    # Zero-initialized 37-column vector aligned to best_model.pkl
    row: Dict[str, Any] = {col: 0 for col in feature_columns}
    row["area_sqm"] = area_sqm
    row["beds"] = beds
    row["baths"] = baths
    row["is_studio"] = is_studio
    row["down_payment_egp"] = dp_egp
    row["down_payment_percent"] = round(dp_pct, 2)
    row["has_down_payment"] = has_down_payment
    row["plan_type"] = plan_type
    row["compound"] = compound_encoded
    row["city_district"] = district_encoded

    type_col = f"type_{prop_type}"
    if type_col in row:
        row[type_col] = 1

    gov_col = f"governorate_{governorate}"
    if gov_col in row:
        row[gov_col] = 1

    df_row = pd.DataFrame([row], columns=feature_columns)

    summary = {
        "type": prop_type,
        "governorate": governorate,
        "city_district": city_district,
        "compound": compound,
        "area_sqm": area_sqm,
        "beds": beds,
        "baths": baths,
        "is_studio": is_studio,
        "plan_type": "Off-Plan" if plan_type == 1 else "Ready",
        "down_payment_egp": dp_egp,
        "down_payment_percent": round(dp_pct, 2),
        "has_down_payment": has_down_payment,
        "district_mean_egp": round(district_encoded, 0),
        "compound_mean_egp": round(compound_encoded, 0),
    }
    return df_row, summary
