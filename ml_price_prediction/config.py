import os

ML_DIR = os.path.dirname(os.path.abspath(__file__))
PROJECT_ROOT = os.path.dirname(ML_DIR)

MODEL_PATH = os.path.join(PROJECT_ROOT, "best_model.pkl")
CLEANED_CSV_PATH = os.path.join(
    PROJECT_ROOT, "DataSet", "archive (1)", "real_estate_data_bayut_cleaned.csv"
)
ARTIFACTS_DIR = os.path.join(ML_DIR, "artifacts")
ARTIFACTS_PATH = os.path.join(ARTIFACTS_DIR, "bayut_encoding_artifacts.json")

API_HOST = os.environ.get("AQARI_ML_HOST", "0.0.0.0")
API_PORT = int(os.environ.get("AQARI_ML_PORT", "8000"))

LOCATION_ALIASES = {
    "new capital": ("Cairo", "New Capital City"),
    "new administrative capital": ("Cairo", "New Capital City"),
    "new cairo": ("Cairo", "New Cairo"),
    "sheikh zayed": ("Giza", "Sheikh Zayed"),
    "north coast": ("Matruh", "North Coast"),
    "6th of october": ("Giza", "6th of October"),
    "maadi": ("Cairo", "Maadi"),
    "mostakbal city": ("Cairo", "Mostakbal City"),
    "madinaty": ("Cairo", "Madinaty"),
    "el gouna": ("Red Sea", "Gouna"),
    "gouna": ("Red Sea", "Gouna"),
    "ain sukhna": ("Suez", "Ain Sukhna"),
}
