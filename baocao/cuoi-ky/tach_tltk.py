# -*- coding: utf-8 -*-
"""Chia danh mục tài liệu tham khảo (main.bbl do bibtex sinh) thành hai nhóm
"Tiếng Việt" và "Tiếng Anh".

Chạy SAU bibtex, TRƯỚC hai lần pdflatex cuối:
    pdflatex main && bibtex main && python tach_tltk.py && pdflatex main && pdflatex main

Tài liệu tiếng Việt được nhận diện theo khóa trong VIET_KEYS; thêm tài liệu
tiếng Việt mới thì thêm khóa của nó vào đây.
"""
import io
import re

VIET_KEYS = {"chogia_fpt_2026", "viettel_officewan_2023"}
BBL = "main.bbl"
BS = chr(92)

s = io.open(BBL, encoding="utf-8").read()
if "Tiếng Việt" in s:
    raise SystemExit("main.bbl đã được chia nhóm, bỏ qua")

head, rest = s.split(BS + "bibitem", 1)
rest = BS + "bibitem" + rest
end_mark = BS + "end{thebibliography}"
body, tail = rest.rsplit(end_mark, 1)

items = [BS + "bibitem" + x for x in body.split(BS + "bibitem") if x.strip()]


def key_of(item):
    m = re.search(r"\]\{%\s*([^}\s]+)\}", item)
    return m.group(1) if m else ""


viet = [i for i in items if key_of(i) in VIET_KEYS]
eng = [i for i in items if key_of(i) not in VIET_KEYS]
assert len(viet) == len(VIET_KEYS), [key_of(i) for i in viet]


def heading(text):
    return (BS + "item[]" + BS + "hspace*{-" + BS + "leftmargin}"
            + BS + "textbf{" + text + "}\n\n")


out = (head + heading("Tiếng Việt") + "".join(viet)
       + heading("Tiếng Anh") + "".join(eng) + end_mark + tail)
io.open(BBL, "w", encoding="utf-8", newline="").write(out)
print("Tiếng Việt:", len(viet), "| Tiếng Anh:", len(eng))
