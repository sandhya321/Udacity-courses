import logging
import math
from functools import lru_cache
from pathlib import Path

import joblib
import pandas as pd
from flask import Flask, jsonify, request
from flask.logging import create_logger


FEATURES = ("CHAS", "RM", "TAX", "PTRATIO", "B", "LSTAT")
MODEL_PATH = Path(__file__).parent / "Housing_price_model" / "LinearRegression.joblib"

app = Flask(__name__)
LOG = create_logger(app)
LOG.setLevel(logging.INFO)


@lru_cache(maxsize=1)
def get_model():
    return joblib.load(MODEL_PATH)


def parse_payload(payload):
    """Convert supported JSON shapes to an ordered, numeric feature frame."""
    if not isinstance(payload, (dict, list)):
        raise ValueError("JSON must be an object of feature columns or a list of records")

    try:
        frame = pd.DataFrame(payload)
    except (TypeError, ValueError) as error:
        raise ValueError("JSON features must contain equally sized rows") from error

    missing = [feature for feature in FEATURES if feature not in frame.columns]
    extra = [feature for feature in frame.columns if feature not in FEATURES]
    if missing or extra:
        details = []
        if missing:
            details.append("missing features: " + ", ".join(missing))
        if extra:
            details.append("unknown features: " + ", ".join(map(str, extra)))
        raise ValueError("; ".join(details))
    if frame.empty:
        raise ValueError("At least one prediction row is required")

    try:
        frame = frame.loc[:, FEATURES].apply(pd.to_numeric, errors="raise")
    except (TypeError, ValueError) as error:
        raise ValueError("All feature values must be numeric") from error

    if not all(math.isfinite(value) for value in frame.to_numpy().flatten()):
        raise ValueError("Feature values must be finite numbers")
    return frame


@app.route("/")
def home():
    return "<h3>Sklearn Prediction API</h3>"


@app.route("/predict", methods=["POST"])
def predict():
    payload = request.get_json(silent=True)
    if payload is None:
        return jsonify(error="Request body must contain valid JSON"), 400

    try:
        inference_payload = parse_payload(payload)
    except ValueError as error:
        return jsonify(error=str(error)), 400

    prediction = get_model().predict(inference_payload.to_numpy())
    predictions = [float(value) for value in prediction]
    LOG.info("Generated %s prediction(s)", len(predictions))
    return jsonify(prediction=predictions)


if __name__ == "__main__":
    app.run(host="0.0.0.0", port=5000, debug=False)
