#!/usr/bin/env python3
"""Пересобирает village.zip из project/ и обновляет размер и хэш в index.html.

Запуск из корня репозитория:  python3 tools/build.py
Порядок файлов в архиве берётся из текущего village.zip, новые файлы идут в конец.
"""
import hashlib, os, re, sys, zipfile

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SRC = os.path.join(ROOT, "project")
ZIP = os.path.join(ROOT, "village.zip")
HTML = os.path.join(ROOT, "index.html")

def skip(rel):
    """Служебные файлы редактора Godot в пакет не кладём."""
    if rel == ".gitignore":
        return True
    if rel.startswith(".godot/"):
        return rel != ".godot/global_script_class_cache.cfg"
    return rel.endswith(".uid") or rel.endswith(".import")

def main():
    old_order = []
    if os.path.exists(ZIP):
        with zipfile.ZipFile(ZIP) as z:
            old_order = [i.filename for i in z.infolist()]
    present = []
    for d, _, files in os.walk(SRC):
        for f in files:
            rel = os.path.relpath(os.path.join(d, f), SRC).replace(os.sep, "/")
            if skip(rel):
                continue
            present.append(rel)
    present_set = set(present)
    order = [n for n in old_order if n in present_set] + sorted(present_set - set(old_order))
    tmp = ZIP + ".tmp"
    with zipfile.ZipFile(tmp, "w", zipfile.ZIP_DEFLATED, compresslevel=9) as z:
        for name in order:
            info = zipfile.ZipInfo(name, date_time=(2026, 1, 1, 0, 0, 0))
            info.compress_type = zipfile.ZIP_DEFLATED
            with open(os.path.join(SRC, name), "rb") as fh:
                z.writestr(info, fh.read())
    os.replace(tmp, ZIP)
    data = open(ZIP, "rb").read()
    size, tag = len(data), hashlib.sha256(data).hexdigest()[:12]
    html = open(HTML, encoding="utf-8").read()
    html, n1 = re.subn(r"village\.zip\?v=[0-9a-f]+", "village.zip?v=" + tag, html)
    html, n2 = re.subn(r"('village\.zip':)\d+", r"\g<1>%d" % size, html)
    if n1 < 1 or n2 < 1:
        sys.exit("index.html: не нашёл хэш или размер village.zip, ничего не записано")
    open(HTML, "w", encoding="utf-8").write(html)
    print("village.zip: %d байт, v=%s, файлов %d" % (size, tag, len(order)))

if __name__ == "__main__":
    main()
