@echo off
cd /d "%~dp0\.."
echo Starting AQARI ML Price Prediction API (best_model.pkl)...
C:\Users\hp\anaconda3\python.exe -m ml_price_prediction.api_server
pause
