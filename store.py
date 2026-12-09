import os
import secrets
import sqlite3
from functools import wraps
from pathlib import Path
from tempfile import NamedTemporaryFile

from flask import abort, g, redirect, session, url_for

ROOT = Path(__file__).resolve().parent
DATA = Path(os.environ.get("SHOE_DATA", ROOT / "instance"))
DATA.mkdir(parents=True, exist_ok=True)
UPLOADS = DATA / "photos"
UPLOADS.mkdir(exist_ok=True)


def first_copy(path, content):
    # Два запуска могут начаться одновременно. Готовый файл создаём один раз
    if not path.exists():
        with NamedTemporaryFile(dir=DATA) as temp:
            temp.write(content)
            temp.flush()
            try:
                os.link(temp.name, path)
            except FileExistsError:
                pass


if not (DATA / "shop.db").exists():
    for source in (ROOT / "static/photos").glob("*.jpg"):
        first_copy(UPLOADS / source.name, source.read_bytes())
first_copy(DATA / "shop.db", (ROOT / "data/shop.db").read_bytes())
first_copy(DATA / "secret", secrets.token_bytes(32))


def db():
    if "db" not in g:
        g.db = sqlite3.connect(DATA / "shop.db")
        g.db.row_factory = sqlite3.Row
        g.db.execute("PRAGMA foreign_keys = ON")
    return g.db


def require(*roles):
    def decorate(view):
        @wraps(view)
        def checked(*args, **kwargs):
            if "role" not in session:
                return redirect(url_for("login"))
            if roles and session["role"] not in roles:
                abort(403)
            return view(*args, **kwargs)
        return checked
    return decorate


def row_or_404(query, key):
    row = db().execute(query, (key,)).fetchone()
    if row is None:
        abort(404)
    return row
