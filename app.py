import secrets
from flask import Flask, abort, flash, g, redirect, render_template, request, session, url_for
from werkzeug.security import check_password_hash

from store import DATA, db
from products import products
from orders import orders

app = Flask(__name__)
app.secret_key = (DATA / "secret").read_bytes()
app.config.update(MAX_CONTENT_LENGTH=5 * 1024 * 1024, SESSION_COOKIE_SAMESITE="Lax")
app.register_blueprint(products)
app.register_blueprint(orders)


@app.before_request
def check_form():
    if request.method == "POST":
        token = session.get("token")
        if not token or request.form.get("token") != token:
            abort(400)


@app.context_processor
def form_token():
    if "token" not in session:
        session["token"] = secrets.token_hex(16)
    return {"token": session["token"]}


@app.teardown_appcontext
def close_db(error):
    if "db" in g:
        g.db.close()


@app.template_filter("rub")
def rub(cents):
    whole = f"{cents // 100:,}".replace(",", " ")
    return f"{whole},{cents % 100:02d} ₽"


@app.route("/", methods=["GET", "POST"])
def login():
    if request.method == "POST":
        if request.form.get("guest"):
            session.clear()
            session.update(role="Гость", name="Гость")
            return redirect(url_for("products.catalog"))
        user = db().execute("""
            SELECT users.*, roles.name AS role FROM users JOIN roles ON roles.id = users.role_id
            WHERE login = ?
        """, (request.form.get("login", "").strip(),)).fetchone()
        if user and check_password_hash(user["password_hash"], request.form.get("password", "")):
            session.clear()
            session.update(role=user["role"], name=user["name"])
            return redirect(url_for("products.catalog"))
        flash("Неверный логин или пароль")
    elif "role" in session:
        return redirect(url_for("products.catalog"))
    return render_template("login.html", title="Вход")


@app.post("/logout")
def logout():
    session.clear()
    return redirect(url_for("login"))


@app.errorhandler(400)
@app.errorhandler(403)
@app.errorhandler(404)
@app.errorhandler(413)
def problem(error):
    labels = {400: "Форма устарела. Откройте страницу ещё раз", 403: "Недостаточно прав",
              404: "Запись не найдена", 413: "Выберите файл меньше 5 МБ"}
    return render_template("error.html", title=labels[error.code]), error.code


if __name__ == "__main__":
    app.run()
