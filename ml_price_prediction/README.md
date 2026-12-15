# AQARI ML Price Prediction Service (`best_model.pkl`)

Organized inference backend matching `bayut_real_estate_end_to_end.ipynb`.

## Folder Layout
- `build_artifacts.py`: Generates leak-free Train-split (`70/10/20`, `random_state=42`) mean encodings (`compound_means`, `district_means`, `global_mean`) & location lookup maps into `artifacts/bayut_encoding_artifacts.json`.
- `preprocessor.py`: Applies every mandatory training preprocessing rule to incoming UI data (`area_sqm` bounds, `Studio`/`Room`/`Residential Land` rules, `down_payment_egp`/`%`, `plan_type` `Ready=0`/`Off-Plan=1`, Train mean encoding, 37-column One-Hot alignment).
- `predictor_service.py`: Loads `../best_model.pkl` (`RandomForestRegressor`) and computes estimated EGP price, EGP/m², and 25th–75th percentile bounds across the 80 trees.
- `api_server.py`: Flask REST API (`http://127.0.0.1:8000`) consumed by Flutter (`s05_ai_price_prediction_screen.dart`).
- `start_ml_server.bat`: Double-click launcher on Windows.
- `test_pipeline.py`: Unit & API integration tests.

## Quick Commands
```powershell
# 1. Build lookup & mean-encoding artifacts JSON
C:\Users\hp\anaconda3\python.exe -m ml_price_prediction.build_artifacts

# 2. Run pipeline unit tests
C:\Users\hp\anaconda3\python.exe -m unittest ml_price_prediction.test_pipeline -v

# 3. Start API server for Flutter App
C:\Users\hp\anaconda3\python.exe -m ml_price_prediction.api_server
```
