import os

from flask import jsonify
from app import app
from app.models import Menu


@app.route('/')
def home():
    return jsonify({"status": "ok"})


@app.route('/health')
def health():
    return jsonify({"status": "ok"})


@app.route('/version')
def version():
    return jsonify({"commit": os.environ.get("GIT_SHA", "dev")})


@app.route('/menu')
def menu():
    today = Menu.query.first()
    if today:
        body = {"today_special": today.name, "price": today.price}
        status = 200
    else:
        body = {"error": "Sorry, the service is not available today."}
        status = 404
    return jsonify(body), status
