import secrets
import sqlite3
from decimal import Decimal, InvalidOperation
from uuid import uuid4

from flask import Blueprint, flash, redirect, render_template, request, send_from_directory, session, url_for
from PIL import Image, ImageOps

from store import UPLOADS, db, require, row_or_404

products = Blueprint("products", __name__)
fields = {"category_id": "categories", "maker_id": "makers", "supplier_id": "suppliers", "unit_id": "units"}


@products.get("/catalog")
@require()
def catalog():
    rows = db().execute("""
        SELECT p.*, c.name AS category, m.name AS maker, s.name AS supplier, u.name AS unit
        FROM products p JOIN categories c ON c.id=p.category_id JOIN makers m ON m.id=p.maker_id
        JOIN suppliers s ON s.id=p.supplier_id JOIN units u ON u.id=p.unit_id ORDER BY p.id
    """).fetchall()
    suppliers = db().execute("SELECT * FROM suppliers ORDER BY name").fetchall()
    return render_template("catalog.html", title="Каталог обуви", rows=rows, suppliers=suppliers)


@products.get("/photo/<name>")
@require()
def photo(name):
    return send_from_directory(UPLOADS, name)


def save_photo(file):
    if not file or not file.filename:
        return None
    try:
        with Image.open(file.stream) as image:
            if image.format not in ("JPEG", "PNG", "WEBP") or image.width * image.height > 20000000:
                raise ValueError("Выберите фото JPG, PNG или WebP до 20 мегапикселей")
            image = ImageOps.exif_transpose(image)
            image.thumbnail((300, 200))
            name = uuid4().hex + ".jpg"
            image.convert("L").save(UPLOADS / name, "JPEG")
            return name
    except (OSError, Image.DecompressionBombError):
        raise ValueError("Не удалось прочитать изображение")


@products.route("/products/new", methods=["GET", "POST"])
@products.route("/products/<int:product_id>/edit", methods=["GET", "POST"])
@require("Администратор")
def edit(product_id=None):
    old = row_or_404("SELECT * FROM products WHERE id=?", product_id) if product_id else {}
    # При открытии второй карточки сохранять можно только последнюю форму
    if request.method == "GET":
        session["product_form"] = secrets.token_hex(16)
    elif not session.get("product_form") or session["product_form"] != request.form.get("editor"):
        flash("Открыта другая форма. Откройте нужный товар снова")
        return redirect(url_for("products.catalog"))
    lookups = {key: db().execute(f"SELECT * FROM {table} ORDER BY name").fetchall()
               for key, table in fields.items()}
    form = dict(old)
    if old:
        form["price"] = f"{Decimal(old['price']) / 100:.2f}"
    if request.method == "POST":
        form = request.form.to_dict()
        added = None
        try:
            article, name, description = [form.get(k, "").strip() for k in ("article", "name", "description")]
            if not all((article, name, description)):
                raise ValueError("Заполните артикул, название и описание")
            price = Decimal(form.get("price", "").replace(",", "."))
            if not price.is_finite() or not 0 <= price <= 999999999 or price * 100 != (price * 100).to_integral_value():
                raise ValueError("Введите цену с точностью до копеек")
            stock, discount = int(form["stock"]), int(form["discount"])
            if not 0 <= stock <= 999999999 or not 0 <= discount <= 100:
                raise ValueError("Проверьте остаток и скидку от 0 до 100")
            ids = [int(form[key]) for key in fields]
            for key, value in zip(fields, ids):
                if value not in [r["id"] for r in lookups[key]]:
                    raise ValueError("Выберите значение из списка")
            added = save_photo(request.files.get("photo"))
            previous = old["photo"] if old else None
            values = (article, name, description, *ids, int(price * 100), discount, stock, added or previous)
            with db():
                if product_id:
                    db().execute("""UPDATE products SET article=?,name=?,description=?,category_id=?,maker_id=?,
                        supplier_id=?,unit_id=?,price=?,discount=?,stock=?,photo=? WHERE id=?""", (*values, product_id))
                else:
                    db().execute("""INSERT INTO products(article,name,description,category_id,maker_id,
                        supplier_id,unit_id,price,discount,stock,photo) VALUES(?,?,?,?,?,?,?,?,?,?,?)""", values)
            if previous and added:
                (UPLOADS / previous).unlink(missing_ok=True)
            session.pop("product_form", None)
            flash("Товар сохранён")
            return redirect(url_for("products.catalog"))
        except (ValueError, KeyError, InvalidOperation, sqlite3.IntegrityError) as error:
            if added:
                (UPLOADS / added).unlink(missing_ok=True)
            if isinstance(error, sqlite3.IntegrityError):
                flash("Такой артикул уже есть")
            elif isinstance(error, ValueError) and str(error) and str(error)[0].isupper():
                flash(str(error))
            else:
                flash("Проверьте числа и обязательные поля")
    next_id = db().execute("SELECT COALESCE(MAX(id),0)+1 FROM products").fetchone()[0]
    return render_template("product.html", title="Изменить товар" if old else "Добавить товар",
                           form=form, old=old, lookups=lookups, number=product_id or next_id)


@products.post("/products/<int:product_id>/delete")
@require("Администратор")
def delete(product_id):
    if not session.get("product_form") or session["product_form"] != request.form.get("editor"):
        flash("Форма устарела. Откройте товар снова")
        return redirect(url_for("products.catalog"))
    row = row_or_404("SELECT photo FROM products WHERE id=?", product_id)
    try:
        with db():
            db().execute("DELETE FROM products WHERE id=?", (product_id,))
        if row["photo"]:
            (UPLOADS / row["photo"]).unlink(missing_ok=True)
        session.pop("product_form", None)
        flash("Товар удалён")
    except sqlite3.IntegrityError:
        flash("Товар есть в заказе, удалить его нельзя")
    return redirect(url_for("products.catalog"))
