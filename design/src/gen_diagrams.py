"""design/ klasöründeki Kullanıcı Akışı ve Navigasyon diyagramlarını SVG/HTML olarak üretir.

Kullanım:  python3 design/src/gen_diagrams.py
Çıktılar:  design/src/user-flow.html, design/src/navigation-map.html
PNG için:  design/src/render.sh
"""
from pathlib import Path
from html import escape

OUT = Path(__file__).parent
COL = {
    "screen": ("#DCE6F5", "#3F557B"),
    "action": ("#FFFFFF", "#20232A"),
    "system": ("#FFE7D9", "#B5562F"),
    "decision": ("#FFF6CC", "#8A6D00"),
    "term": ("#20232A", "#20232A"),
    "note": ("#F4F4F4", "#888888"),
}


def text_lines(x, y, lines, size=17, color="#20232A", weight="normal"):
    lh = size * 1.3
    y0 = y - (len(lines) - 1) * lh / 2
    return "".join(
        f'<text x="{x}" y="{y0 + i * lh}" font-size="{size}" fill="{color}" font-weight="{weight}" '
        f'text-anchor="middle" dominant-baseline="middle">{escape(l)}</text>'
        for i, l in enumerate(lines)
    )


class D:
    def __init__(self):
        self.parts = []
        self.nodes = {}

    def node(self, key, kind, x, y, label, w=360, h=None):
        lines = label.split("\n")
        h = h or (40 + 23 * len(lines))
        fill, stroke = COL[kind]
        self.nodes[key] = (x, y, w, h, kind)
        if kind == "decision":
            hw, hh = w / 2, h / 2 + 14
            self.nodes[key] = (x, y, w, hh * 2, kind)
            self.parts.append(
                f'<polygon points="{x},{y - hh} {x + hw},{y} {x},{y + hh} {x - hw},{y}" fill="{fill}" stroke="{stroke}" stroke-width="3"/>'
            )
            self.parts.append(text_lines(x, y, lines, 17, "#20232A", "bold"))
        elif kind == "term":
            self.parts.append(
                f'<rect x="{x - w / 2}" y="{y - h / 2}" width="{w}" height="{h}" rx="{h / 2}" fill="{fill}" stroke="{stroke}" stroke-width="3"/>'
            )
            self.parts.append(text_lines(x, y, lines, 18, "#FCB08C", "bold"))
        else:
            dash = ' stroke-dasharray="8 6"' if kind == "note" else ""
            rx = 4 if kind == "screen" else 12
            self.parts.append(
                f'<rect x="{x - w / 2}" y="{y - h / 2}" width="{w}" height="{h}" rx="{rx}" fill="{fill}" stroke="{stroke}" stroke-width="3"{dash}/>'
            )
            if kind == "screen":
                self.parts.append(
                    f'<rect x="{x - w / 2}" y="{y - h / 2}" width="{w}" height="8" fill="{stroke}"/>'
                )
            self.parts.append(text_lines(x, y + (3 if kind == "screen" else 0), lines, 17,
                                         "#20232A", "bold" if kind == "screen" else "normal"))

    def port(self, key, side):
        x, y, w, h, _ = self.nodes[key]
        return {"t": (x, y - h / 2), "b": (x, y + h / 2), "l": (x - w / 2, y), "r": (x + w / 2, y)}[side]

    def path(self, pts, label=None, lpos=None, color="#20232A", dashed=False, arrow=True):
        d = "M" + " L".join(f"{px},{py}" for px, py in pts)
        dash = ' stroke-dasharray="9 7"' if dashed else ""
        marker = ' marker-end="url(#arr)"' if arrow else ""
        self.parts.append(
            f'<path d="{d}" fill="none" stroke="{color}" stroke-width="2.6"{dash}{marker}/>'
        )
        if label:
            lx, ly = lpos or pts[0]
            w = 12 + 9.5 * len(label)
            self.parts.append(
                f'<rect x="{lx - w / 2}" y="{ly - 14}" width="{w}" height="26" rx="6" fill="#fff" stroke="{color}" stroke-width="1.5"/>'
            )
            self.parts.append(text_lines(lx, ly, [label], 15, color, "bold"))

    def edge(self, a, sa, b, sb, via=(), **kw):
        self.path([self.port(a, sa), *via, self.port(b, sb)], **kw)

    def svg(self, w, h):
        return (
            f'<svg xmlns="http://www.w3.org/2000/svg" width="{w}" height="{h}" viewBox="0 0 {w} {h}" '
            f'font-family="-apple-system, Helvetica Neue, Arial, sans-serif">'
            '<defs><marker id="arr" viewBox="0 0 10 10" refX="9" refY="5" markerWidth="9" markerHeight="9" orient="auto-start-reverse">'
            '<path d="M0,0 L10,5 L0,10 z" fill="context-stroke"/></marker></defs>'
            + "".join(self.parts) + "</svg>"
        )


def legend(items):
    out = '<div class="legend">'
    for kind, label in items:
        fill, stroke = COL[kind]
        shape = "border-radius:20px" if kind == "term" else ("transform:rotate(45deg);width:20px;height:20px" if kind == "decision" else "")
        out += f'<span><i style="background:{fill};border:3px solid {stroke};{shape}"></i>{label}</span>'
    return out + "</div>"


PAGE = """<!DOCTYPE html><html lang="tr"><head><meta charset="utf-8"><title>{title}</title><style>
*{{margin:0;padding:0;box-sizing:border-box}} body{{font-family:-apple-system,"Helvetica Neue",Arial,sans-serif;padding:36px;background:#fff;color:#20232A;width:{w}px}}
h1{{font-size:30px;margin-bottom:6px}} .sub{{color:#666;font-size:17px;margin-bottom:18px}}
.legend{{display:flex;gap:28px;font-size:16px;margin-bottom:12px;flex-wrap:wrap}} .legend span{{display:flex;align-items:center;gap:10px}}
.legend i{{display:inline-block;width:30px;height:22px}}
table{{border-collapse:collapse;font-size:15px;margin-top:18px;width:100%}} td,th{{border:1px solid #bbb;padding:7px 10px;text-align:left}} th{{background:#EEF2F8}}
</style></head><body><h1>{title}</h1><p class="sub">{sub}</p>{legend}{svg}{extra}</body></html>"""


# ------------------------------------------------------------------ Kullanıcı Akışı
def user_flow():
    d = D()
    X = 560
    d.node("start", "term", X, 60, "Uygulamayı aç", w=280, h=56)
    d.node("login", "screen", X, 160, "Server Giriş Ekranı\n(komutlar · son 10 bağlantı)")
    d.node("q1", "decision", X, 300, "Oturum açık mı?", w=300, h=70)
    d.node("tapG", "action", X, 430, "“Google ile giriş yap”\nbutonuna dokun")
    d.node("picker", "screen", X, 540, "Demo Hesap Seçici (Dialog)")
    d.node("q2", "decision", X, 665, "Hesap seçildi mi?", w=300, h=70)
    d.node("vault", "screen", X, 800, "ZX Vault Ekranı\n(canavar · eklenen dosyalar)")
    d.node("tapM", "action", X, 920, "Canavara dokun")
    d.node("fp", "system", X, 1020, "Android sistem dosya seçicisi\n(Storage Access Framework)")
    d.node("q3", "decision", X, 1150, "Dosya seçildi mi?", w=300, h=70)
    d.node("q4", "decision", X, 1300, "Uzantı .tap / .tpa / .sna mı?", w=380, h=76)
    d.node("save", "system", X, 1440, "Dosya Vault’a kaydedilir (60 gün)\nIsırma animasyonu · “Ham hum!”")
    d.node("list", "screen", X, 1560, "Liste güncellenir:\ndosya adı + kalan gün")
    d.node("zx", "action", X, 1690, "ZX Spectrum’da: %mount 0,\"zx.tr\"\n→ /zxvault dizini → dosyayı yükle")
    d.node("end", "term", X, 1800, "Hedef tamamlandı", w=280, h=56)

    d.node("cancel", "note", 1060, 1150, "Vazgeçme sayacı +1\n3. vazgeçişte canavar\n“Dosyam nerdeeee?” der", w=320)
    d.node("reject", "note", 1060, 1300, "Balon: “Bunu yiyemem!”\nListe değişmez", w=320)
    d.node("roar", "note", 1270, 800, "Paralel olay (her 20 sn):\nCanavar “A Ç I M” der\nekran sallanır + titreşim\n(Ayarlar’dan kapatılabilir)", w=330)
    d.node("crit", "note", 1270, 420, "Her ekranda (paralel):\nOyun alanındaki yaratığa\ndokun → YAKALANDI!\nsayaç +1, sürükle-bırak", w=330)

    for a, b in [("start", "login"), ("login", "q1"), ("tapG", "picker"), ("picker", "q2"),
                 ("vault", "tapM"), ("tapM", "fp"), ("fp", "q3"), ("save", "list"),
                 ("list", "zx"), ("zx", "end")]:
        d.edge(a, "b", b, "t")
    d.edge("q1", "b", "tapG", "t", label="Hayır", lpos=(X, 375))
    d.edge("q2", "b", "vault", "t", label="Evet", lpos=(X, 735))
    d.edge("q3", "b", "q4", "t", label="Evet", lpos=(X, 1222))
    d.edge("q4", "b", "save", "t", label="Evet", lpos=(X, 1380))
    # Evet (oturum açık) → doğrudan Vault
    q1r = d.port("q1", "r")
    d.path([q1r, (860, 300), (860, 785), (d.port("vault", "r")[0], 785)], label="Evet → “Vault’a dön”", lpos=(860, 250))
    # İptal → giriş ekranına dön
    q2l = d.port("q2", "l")
    d.path([q2l, (180, 665), (180, 160), (d.port("login", "l")[0], 160)], label="Hayır (İptal)", lpos=(180, 420))
    # Hatalı durumlar
    d.edge("q3", "r", "cancel", "l", label="Hayır", lpos=(800, 1150))
    d.edge("q4", "r", "reject", "l", label="Hayır", lpos=(810, 1300))
    d.path([d.port("cancel", "r"), (1260, 1150)], color="#888", dashed=True, arrow=False)
    d.path([d.port("reject", "r"), (1260, 1300), (1260, 990), (960, 990), (960, 815), (d.port("vault", "r")[0], 815)],
           color="#888", dashed=True, label="Vault’ta kal", lpos=(1100, 990))
    d.path([d.port("roar", "l"), (d.port("vault", "r")[0] + 120, 800)], color="#888", dashed=True)

    html = PAGE.format(
        title="ZX.TR Mobil — Kullanıcı Akışı (User Flow)",
        sub="Kullanıcının uygulamayı açmasından, bir oyun dosyasını Vault’a yükleyip ZX Spectrum’da çalıştırmasına kadar izlediği adımlar.",
        legend=legend([("term", "Başlangıç / Bitiş"), ("screen", "Ekran"), ("action", "Kullanıcı eylemi"),
                       ("system", "Sistem işlemi"), ("decision", "Karar"), ("note", "Hata / paralel olay")]),
        svg=d.svg(1460, 1850), extra="", w=1460)
    (OUT / "user-flow.html").write_text(html, encoding="utf-8")


# ------------------------------------------------------------------ Navigasyon Haritası
def nav_map():
    d = D()
    d.node("login", "screen", 330, 330, "A · Server Giriş Ekranı\n(başlangıç ekranı)", w=380)
    d.node("picker", "screen", 330, 760, "B · Demo Hesap Seçici\n(Dialog)", w=380)
    d.node("vault", "screen", 1150, 330, "C · ZX Vault Dosyaları", w=380)
    d.node("settings", "system", 1150, 760, "D1 · Ayarlar Menüsü\n(Popup Menu)", w=380)
    d.node("lang", "system", 1150, 1000, "D2 · Dil Menüsü (Popup Menu)\n“Dil ▾” butonu — her ekranda", w=380)
    d.node("filepicker", "system", 1750, 330, "E · Android Dosya Seçicisi\n(sistem ekranı)", w=330)
    d.node("exit", "term", 330, 1000, "Uygulamadan çık", w=260, h=56)

    # A → B
    d.path([(250, d.port("login", "b")[1]), (250, d.port("picker", "t")[1])], label="① “Google ile giriş yap” (oturum yok)", lpos=(250, 545))
    # B → C
    d.path([d.port("picker", "r"), (740, 760), (740, 360), (d.port("vault", "l")[0], 360)], label="② Hesap satırına dokun", lpos=(740, 600))
    # B → A
    d.path([(410, d.port("picker", "t")[1]), (410, d.port("login", "b")[1])], label="③ İptal / geri", lpos=(410, 470))
    # A → C (oturum var)
    d.path([(d.port("login", "r")[0], 300), (d.port("vault", "l")[0], 300)], label="④ “Vault’a dön” (oturum açık)", lpos=(740, 300))
    # C → A logo/back
    d.path([(1060, d.port("vault", "t")[1]), (1060, 170), (420, 170), (420, d.port("login", "t")[1])],
           label="⑤ Logo/başlık · Android geri tuşu", lpos=(740, 170))
    # C → E
    d.path([d.port("vault", "r"), d.port("filepicker", "l")], label="⑥ Canavara dokun", lpos=(1450, 330))
    d.path([(1750, d.port("filepicker", "b")[1]), (1750, 470), (1250, 470), (1250, d.port("vault", "b")[1])],
           label="⑦ Dosya seçildi / vazgeçildi", lpos=(1500, 470))
    # Settings
    d.path([(1080, d.port("vault", "b")[1]), (1080, d.port("settings", "t")[1])], label="⑧ ⚙ Ayarlar (her ekranda)", lpos=(980, 560), color="#B5562F", dashed=True)
    d.path([(d.port("settings", "l")[0], 740), (600, 740), (600, 360), (d.port("login", "r")[0], 360)],
           label="⑨ Server Giriş Ekranı · Çıkış Yap", lpos=(600, 520), color="#B5562F")
    d.path([(1220, d.port("settings", "t")[1]), (1220, d.port("vault", "b")[1])], label="⑩ ZX Vault Dosyaları", lpos=(1330, 640), color="#B5562F")
    d.path([(d.port("settings", "l")[0], 790), (d.port("picker", "r")[0] + 0, 790)], label="⑪ ZX Vault (oturum yoksa)", lpos=(700, 820), color="#B5562F")
    d.path([d.port("settings", "r"), (1480, 760), (1480, 820), (d.port("settings", "r")[0] + 2, 820)], label="⑫ Sarsıntıyı kapat (aynı ekran)", lpos=(1600, 790), color="#B5562F")
    d.path([d.port("lang", "r"), (1480, 1000), (1480, 1060), (d.port("lang", "r")[0] + 2, 1060)], label="⑬ TR / EN (aynı ekran)", lpos=(1600, 1030), color="#B5562F")
    d.path([d.port("login", "l"), (90, 330), (90, 1000), d.port("exit", "l")], label="⑭ Android geri tuşu", lpos=(90, 680))

    rows = [
        ("①", "A · Giriş", "“Google ile giriş yap” butonu (oturum yok)", "B · Hesap Seçici", "Dialog açılır"),
        ("②", "B · Hesap Seçici", "Hesap satırı (ListTile benzeri)", "C · Vault", "Oturum kaydedilir"),
        ("③", "B · Hesap Seçici", "“İptal” / geri tuşu / dışarı dokunma", "A · Giriş", "Dialog kapanır"),
        ("④", "A · Giriş", "“Vault’a dön” butonu (oturum açık)", "C · Vault", ""),
        ("⑤", "C · Vault", "Logo/başlık (App Bar) · Android geri", "A · Giriş", "PopScope ile yakalanır"),
        ("⑥", "C · Vault", "Canavar butonu", "E · Dosya Seçici", "Sistem ekranı"),
        ("⑦", "E · Dosya Seçici", "Dosya seç / vazgeç", "C · Vault", "Liste yenilenir / sayaç"),
        ("⑧", "Her ekran", "⚙ Ayarlar butonu", "D1 · Ayarlar", "Popup menü"),
        ("⑨", "D1 · Ayarlar", "“Server Giriş Ekranı” · “Çıkış Yap”", "A · Giriş", "Çıkış yalnızca oturum açıkken"),
        ("⑩/⑪", "D1 · Ayarlar", "“ZX Vault Dosyaları”", "C · Vault / B · Seçici", "Oturuma göre"),
        ("⑫", "D1 · Ayarlar", "“Ekran sarsıntısını kapat”", "Aynı ekran", "Tercih kaydedilir"),
        ("⑬", "Her ekran → D2", "“Dil ▾” → TR / EN", "Aynı ekran", "Metinler anında değişir"),
        ("⑭", "A · Giriş", "Android geri tuşu", "Uygulamadan çıkış", ""),
    ]
    table = "<table><tr><th>#</th><th>Kaynak</th><th>Tetikleyici bileşen</th><th>Hedef</th><th>Not</th></tr>" + "".join(
        "<tr>" + "".join(f"<td>{escape(c)}</td>" for c in r) + "</tr>" for r in rows) + "</table>"
    html = PAGE.format(
        title="ZX.TR Mobil — Ekranlar Arası Geçiş Haritası (Navigation)",
        sub="Hangi butona / bileşene dokunulduğunda hangi ekrana geçildiği. Turuncu oklar menü geçişleridir.",
        legend=legend([("screen", "Uygulama ekranı"), ("system", "Menü / sistem ekranı"), ("term", "Çıkış")]),
        svg=d.svg(1960, 1080), extra=table, w=1960)
    (OUT / "navigation-map.html").write_text(html, encoding="utf-8")


if __name__ == "__main__":
    user_flow()
    nav_map()
    print("ok")
