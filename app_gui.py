import os
import pickle
import tkinter as tk
from tkinter import ttk, messagebox
import pandas as pd
from sklearn.model_selection import train_test_split


MODEL_PATH = os.path.join(os.path.dirname(__file__), 'best_model.pkl')
DATA_PATH = os.path.join(os.path.dirname(__file__), 'DataSet', 'archive (1)', 'real_estate_data_bayut_cleaned.csv')


def load_resources():
    # Load trained RandomForest model
    with open(MODEL_PATH, 'rb') as f:
        model = pickle.load(f)

    # Load cleaned dataset to get valid categories and location mean encodings
    df = pd.read_csv(DATA_PATH)
    X_temp, _, y_temp, _ = train_test_split(df, df['price_egp'], test_size=0.20, random_state=42)
    X_train, _, y_train, _ = train_test_split(X_temp, y_temp, test_size=0.125, random_state=42)

    global_mean = float(y_train.mean())
    compound_means = y_train.groupby(X_train['compound']).mean().to_dict()
    district_means = y_train.groupby(X_train['city_district']).mean().to_dict()

    # Build cascading location lookup maps for clean dropdown filtering
    gov_to_districts = (
        df.groupby('governorate')['city_district']
        .unique()
        .apply(lambda arr: sorted(arr.tolist()))
        .to_dict()
    )
    district_to_compounds = (
        df.groupby('city_district')['compound']
        .unique()
        .apply(lambda arr: sorted(arr.tolist()))
        .to_dict()
    )

    return {
        'model': model,
        'types': sorted(df['type'].unique().tolist()),
        'governorates': sorted(df['governorate'].unique().tolist()),
        'gov_to_districts': gov_to_districts,
        'district_to_compounds': district_to_compounds,
        'compound_means': compound_means,
        'district_means': district_means,
        'global_mean': global_mean,
    }


class RealEstateApp:
    def __init__(self, root, resources):
        self.root = root
        self.res = resources
        self.model = resources['model']

        self.root.title("Bayut Egypt Real Estate - Price Predictor")
        self.root.geometry("540x610")
        self.root.resizable(False, False)
        self.root.configure(bg="#f4f6f9")

        self._build_ui()
        self._on_gov_change()

    def _build_ui(self):
        style = ttk.Style()
        style.theme_use('clam')
        style.configure('TLabel', background='#f4f6f9', font=('Segoe UI', 10))
        style.configure('TCheckbutton', background='#f4f6f9', font=('Segoe UI', 10))
        style.configure('Predict.TButton', font=('Segoe UI', 11, 'bold'), padding=8)

        # Title Header
        header = tk.Frame(self.root, bg="#1e3a5f", height=65)
        header.pack(fill='x')
        tk.Label(
            header, text="Bayut Egypt Price Predictor",
            bg="#1e3a5f", fg="white", font=('Segoe UI', 15, 'bold')
        ).pack(pady=(12, 2))
        tk.Label(
            header, text="Test Trained RandomForest Model (.pkl)",
            bg="#1e3a5f", fg="#cfd8dc", font=('Segoe UI', 9)
        ).pack(pady=(0, 8))

        # Main Form Frame
        form = tk.Frame(self.root, bg="#f4f6f9", padx=25, pady=15)
        form.pack(fill='both', expand=True)

        # Variables
        self.type_var = tk.StringVar(value='Apartment')
        self.gov_var = tk.StringVar(value='Cairo' if 'Cairo' in self.res['governorates'] else self.res['governorates'][0])
        self.district_var = tk.StringVar()
        self.compound_var = tk.StringVar()
        self.plan_var = tk.StringVar(value='Ready')
        self.area_var = tk.StringVar(value='150')
        self.beds_var = tk.StringVar(value='3')
        self.baths_var = tk.StringVar(value='2')
        self.studio_var = tk.BooleanVar(value=False)
        self.dp_egp_var = tk.StringVar(value='0')
        self.dp_pct_var = tk.StringVar(value='0')

        fields = [
            ("Property Type:", ttk.Combobox(form, textvariable=self.type_var, values=self.res['types'], state='readonly')),
            ("Governorate:", ttk.Combobox(form, textvariable=self.gov_var, values=self.res['governorates'], state='readonly')),
            ("City / District:", ttk.Combobox(form, textvariable=self.district_var, state='readonly')),
            ("Compound:", ttk.Combobox(form, textvariable=self.compound_var, state='readonly')),
            ("Plan Type:", ttk.Combobox(form, textvariable=self.plan_var, values=['Ready', 'Off-Plan'], state='readonly')),
            ("Area (Sq. M.):", ttk.Entry(form, textvariable=self.area_var)),
            ("Bedrooms:", ttk.Entry(form, textvariable=self.beds_var)),
            ("Bathrooms:", ttk.Entry(form, textvariable=self.baths_var)),
            ("Down Payment (EGP):", ttk.Entry(form, textvariable=self.dp_egp_var)),
            ("Down Payment (%):", ttk.Entry(form, textvariable=self.dp_pct_var)),
        ]

        self.gov_combo = fields[1][1]
        self.district_combo = fields[2][1]
        self.compound_combo = fields[3][1]

        self.gov_combo.bind('<<ComboboxSelected>>', lambda e: self._on_gov_change())
        self.district_combo.bind('<<ComboboxSelected>>', lambda e: self._on_district_change())

        for row_idx, (label_text, widget) in enumerate(fields):
            ttk.Label(form, text=label_text).grid(row=row_idx, column=0, sticky='w', pady=5, padx=(0, 10))
            widget.grid(row=row_idx, column=1, sticky='ew', pady=5)

        # Studio Checkbox
        ttk.Checkbutton(
            form, text="Is Studio (0 Bedrooms)", variable=self.studio_var, command=self._on_studio_toggle
        ).grid(row=len(fields), column=1, sticky='w', pady=6)

        form.columnconfigure(1, weight=1)

        # Action Buttons
        btn_frame = tk.Frame(form, bg="#f4f6f9")
        btn_frame.grid(row=len(fields) + 1, column=0, columnspan=2, pady=(12, 8), sticky='ew')
        btn_frame.columnconfigure(0, weight=1)
        btn_frame.columnconfigure(1, weight=1)

        ttk.Button(btn_frame, text="Predict Price", style='Predict.TButton', command=self.predict).grid(
            row=0, column=0, sticky='ew', padx=(0, 6)
        )
        ttk.Button(btn_frame, text="Load Sample", command=self.load_sample).grid(
            row=0, column=1, sticky='ew', padx=(6, 0)
        )

        # Result Card
        self.result_frame = tk.Frame(self.root, bg="#ffffff", bd=1, relief='solid', padx=15, pady=12)
        self.result_frame.pack(fill='x', padx=25, pady=(0, 18))

        self.result_label = tk.Label(
            self.result_frame, text="Estimated Price: ---",
            bg="#ffffff", fg="#1e3a5f", font=('Segoe UI', 13, 'bold')
        )
        self.result_label.pack()

        self.sub_label = tk.Label(
            self.result_frame, text="Enter property details and click Predict Price",
            bg="#ffffff", fg="#546e7a", font=('Segoe UI', 9)
        )
        self.sub_label.pack(pady=(3, 0))

    def _on_gov_change(self):
        districts = self.res['gov_to_districts'].get(self.gov_var.get(), [])
        self.district_combo['values'] = districts
        if districts:
            default_d = 'New Cairo' if 'New Cairo' in districts else districts[0]
            self.district_var.set(default_d)
        self._on_district_change()

    def _on_district_change(self):
        compounds = self.res['district_to_compounds'].get(self.district_var.get(), ['No Compound'])
        self.compound_combo['values'] = compounds
        if compounds:
            default_c = 'No Compound' if 'No Compound' in compounds else compounds[0]
            self.compound_var.set(default_c)

    def _on_studio_toggle(self):
        if self.studio_var.get():
            self.beds_var.set('0')

    def load_sample(self):
        self.type_var.set('Villa')
        self.gov_var.set('Giza')
        self._on_gov_change()
        if 'Sheikh Zayed' in self.district_combo['values']:
            self.district_var.set('Sheikh Zayed')
            self._on_district_change()
        self.plan_var.set('Off-Plan')
        self.area_var.set('280')
        self.beds_var.set('4')
        self.baths_var.set('4')
        self.studio_var.set(False)
        self.dp_egp_var.set('1500000')
        self.dp_pct_var.set('10')
        self.predict()

    def build_feature_row(self):
        area = float(self.area_var.get())
        beds = int(float(self.beds_var.get()))
        baths = int(float(self.baths_var.get()))
        dp_egp = float(self.dp_egp_var.get())
        dp_pct = float(self.dp_pct_var.get())

        if area <= 0 or beds < 0 or baths < 0 or dp_egp < 0 or dp_pct < 0:
            raise ValueError("Numeric values cannot be negative (and area must be > 0).")

        # Create zero-filled row matching exact model feature names
        feature_cols = list(self.model.feature_names_in_)
        row = {col: 0 for col in feature_cols}

        row['area_sqm'] = area
        row['beds'] = beds
        row['baths'] = baths
        row['is_studio'] = 1 if self.studio_var.get() else 0
        row['down_payment_egp'] = dp_egp
        row['down_payment_percent'] = dp_pct
        row['has_down_payment'] = 1 if dp_egp > 0 else 0
        row['plan_type'] = 1 if self.plan_var.get() == 'Off-Plan' else 0
        row['compound'] = self.res['compound_means'].get(self.compound_var.get(), self.res['global_mean'])
        row['city_district'] = self.res['district_means'].get(self.district_var.get(), self.res['global_mean'])

        type_col = f"type_{self.type_var.get()}"
        if type_col in row:
            row[type_col] = 1

        gov_col = f"governorate_{self.gov_var.get()}"
        if gov_col in row:
            row[gov_col] = 1

        return pd.DataFrame([row], columns=feature_cols), area

    def predict(self):
        try:
            input_df, area = self.build_feature_row()
            pred_egp = float(self.model.predict(input_df)[0])
            pred_m = pred_egp / 1e6
            ppsqm = pred_egp / area

            self.result_label.config(text=f"Estimated Price: {pred_egp:,.0f} EGP  ({pred_m:.2f}M)")
            self.sub_label.config(text=f"Approx. Price per Sq. M.: {ppsqm:,.0f} EGP/m²")
        except ValueError as err:
            messagebox.showerror("Input Error", f"Please enter valid numbers.\n\nDetails: {err}")


if __name__ == '__main__':
    resources = load_resources()
    root = tk.Tk()
    app = RealEstateApp(root, resources)
    root.mainloop()
