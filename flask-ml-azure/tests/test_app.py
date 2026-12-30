import pytest

import app as service


class StubModel:
    def __init__(self):
        self.payload = None

    def predict(self, payload):
        self.payload = payload
        return [float(index + 1) for index in range(len(payload))]


def sample_payload(rows=1):
    features = {
        "CHAS": 0,
        "RM": 6.575,
        "TAX": 296.0,
        "PTRATIO": 15.3,
        "B": 396.9,
        "LSTAT": 4.98,
    }
    return {name: {str(index): value for index in range(rows)} for name, value in features.items()}


def test_predict_returns_one_prediction_per_row(client, monkeypatch):
    model = StubModel()
    monkeypatch.setattr(service, "get_model", lambda: model)

    response = client.post("/predict", json=sample_payload(rows=2))

    assert response.status_code == 200
    assert response.get_json() == {"prediction": [1.0, 2.0]}
    assert model.payload[0][service.FEATURES.index("RM")] == 6.575


def test_predict_accepts_list_of_records(client, monkeypatch):
    monkeypatch.setattr(service, "get_model", lambda: StubModel())
    payload = [
        {"CHAS": 0, "RM": 6.575, "TAX": 296, "PTRATIO": 15.3, "B": 396.9, "LSTAT": 4.98}
    ]

    response = client.post("/predict", json=payload)

    assert response.status_code == 200
    assert response.get_json() == {"prediction": [1.0]}


def test_predict_rejects_missing_features(client):
    response = client.post("/predict", json={"RM": {"0": 6.575}})

    assert response.status_code == 400
    assert "missing features" in response.get_json()["error"]


def test_predict_rejects_non_numeric_values(client):
    payload = sample_payload()
    payload["RM"]["0"] = "not-a-number"

    response = client.post("/predict", json=payload)

    assert response.status_code == 400
    assert response.get_json()["error"] == "All feature values must be numeric"


def test_predict_rejects_non_finite_values(client):
    payload = sample_payload()
    payload["RM"]["0"] = "inf"

    response = client.post("/predict", json=payload)

    assert response.status_code == 400
    assert response.get_json()["error"] == "Feature values must be finite numbers"


def test_predict_rejects_non_json_request(client):
    response = client.post("/predict", data="not json", content_type="text/plain")

    assert response.status_code == 400
    assert response.get_json()["error"] == "Request body must contain valid JSON"


@pytest.fixture
def client():
    service.app.config.update(TESTING=True)
    with service.app.test_client() as test_client:
        yield test_client
