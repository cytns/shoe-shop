import sqlite3
from datetime import date

from flask import Blueprint, flash, redirect, render_template, request, url_for
from store import db, require, row_or_404

orders = Blueprint("orders", __name__)


@orders.get("/orders")
@require("Менеджер", "Администратор")
def listing():
    rows = db().execute("""
        SELECT o.*, u.name AS customer, p.address, s.name AS status
        FROM orders o JOIN users u ON u.id=o.user_id JOIN pickup_points p ON p.id=o.point_id
        JOIN statuses s ON s.id=o.status_id ORDER BY o.id DESC
    """).fetchall()
    items = {}
    for row in db().execute("""
        SELECT i.order_id, i.quantity, p.name, p.article FROM order_items i
        JOIN products p ON p.id=i.product_id ORDER BY i.order_id,p.article
    """):
        items.setdefault(row["order_id"], []).append(row)
    return render_template("orders.html", title="Заказы", rows=rows, items=items)


def read_items(text):
    # В каждой строке формы артикул и количество, например F635R4 2
    items = {}
    for line in text.splitlines():
        if not line.strip():
            continue
        parts = line.split()
        if len(parts) != 2 or not parts[1].isascii() or not parts[1].isdecimal():
            raise ValueError("В каждой строке укажите артикул и целое количество")
        product = db().execute("SELECT id FROM products WHERE article=?", (parts[0],)).fetchone()
        if not product or not 1 <= int(parts[1]) <= 999999 or product["id"] in items:
            raise ValueError("Проверьте артикулы, повторы и количество")
        items[product["id"]] = int(parts[1])
    if not items:
        raise ValueError("Добавьте в заказ хотя бы один товар")
    return items


@orders.route("/orders/new", methods=["GET", "POST"])
@orders.route("/orders/<int:order_id>/edit", methods=["GET", "POST"])
@require("Администратор")
def edit(order_id=None):
    form = {}
    if order_id:
        form = dict(row_or_404("SELECT * FROM orders WHERE id=?", order_id))
        lines = db().execute("""SELECT p.article,i.quantity FROM order_items i
            JOIN products p ON p.id=i.product_id WHERE i.order_id=? ORDER BY p.id""", (order_id,))
        form["items"] = "\n".join(f"{r['article']} {r['quantity']}" for r in lines)
    customers = db().execute("""SELECT u.id,u.name FROM users u JOIN roles r ON r.id=u.role_id
                              WHERE r.name='Клиент' ORDER BY u.name""").fetchall()
    if request.method == "POST":
        form = request.form.to_dict()
        try:
            code = form.get("code", "").strip()
            if not code or len(code) > 20:
                raise ValueError("Введите код получения длиной до 20 символов")
            ordered = date.fromisoformat(form["ordered"])
            delivery = date.fromisoformat(form["delivery"])
            if delivery < ordered:
                raise ValueError("Доставка не может быть раньше заказа")
            if form["user_id"] not in [str(r["id"]) for r in customers]:
                raise ValueError("Выберите клиента из списка")
            items = read_items(form.get("items", ""))
            values = (form["user_id"], form["point_id"], form["status_id"], ordered.isoformat(), delivery.isoformat(), code)
            with db():
                if order_id:
                    db().execute("UPDATE orders SET user_id=?,point_id=?,status_id=?,ordered=?,delivery=?,code=? WHERE id=?",
                                 (*values, order_id))
                    db().execute("DELETE FROM order_items WHERE order_id=?", (order_id,))
                else:
                    order_id = db().execute("""INSERT INTO orders(user_id,point_id,status_id,ordered,delivery,code)
                                            VALUES (?,?,?,?,?,?)""", values).lastrowid
                db().executemany("INSERT INTO order_items VALUES (?,?,?)", [(order_id, p, q) for p,q in items.items()])
            flash("Заказ сохранён")
            return redirect(url_for("orders.listing"))
        except (ValueError, KeyError, sqlite3.IntegrityError) as error:
            message = str(error)
            flash(message if message and message[0] in "АБВГДЕЖЗИКЛМНОПРСТУФХЦЧШЭЮЯ" else "Проверьте даты и поля заказа")
    return render_template("order.html", title="Изменить заказ" if order_id else "Добавить заказ",
                           form=form, customers=customers, points=db().execute("SELECT * FROM pickup_points ORDER BY id"),
                           statuses=db().execute("SELECT * FROM statuses ORDER BY name"), order_id=order_id)


@orders.post("/orders/<int:order_id>/delete")
@require("Администратор")
def delete(order_id):
    row_or_404("SELECT id FROM orders WHERE id=?", order_id)
    with db():
        db().execute("DELETE FROM orders WHERE id=?", (order_id,))
    flash("Заказ удалён")
    return redirect(url_for("orders.listing"))
