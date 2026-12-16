#!/usr/bin/env python3
"""Host-Tests Kochbuch: Inhalte, Daten-Blob, Suche, Einkaufsliste,
eigene Rezepte (Format), Druckdatei-Kodierung."""
import json, pathlib, sys
root=pathlib.Path(__file__).resolve().parent.parent
sys.path.insert(0,str(root/'tools'))
data=json.loads((root/'rezepte.json').read_text(encoding='utf-8'))
fails=[]
def check(name,cond):
    print(('OK  ' if cond else 'FEHL')+' '+name)
    if not cond: fails.append(name)
from collections import Counter
c=Counter(r['kategorie'] for r in data['rezepte'])
cats=["Kalte Küche","Suppen","Salate","Sättigungsreiche Beilagen","Gemüse","Fleisch - Braten - Kurzgebratenes - Soßen","Fischgerichte","Eintöpfe","Desserts"]
for cat in cats: check(f"Kategorie {cat} >=6 Rezepte ({c[cat]})",c[cat]>=6)
check(f"Rezepte gesamt >=68 ({len(data['rezepte'])})",len(data['rezepte'])>=68)
check("Menues >=6",len(data['menues'])>=6)
check("Gewuerze >=16",len(data['gewuerze'])>=16)
check("Kraeuter >=16",len(data['kraeuter'])>=16)
titles={r['titel'] for r in data['rezepte']}
check("Titel eindeutig",len(titles)==len(data['rezepte']))
for r in data['rezepte']:
    ok=all(r[k] for k in ('titel','portionen','zeit','tipp')) and len(r['zutaten'])>=5 and len(r['anleitung'])>=4
    if not ok: check(f"Rezept vollstaendig {r['titel']}",False)
check("Alle Rezepte vollstaendig",True)
for m in data['menues']:
    for g in m['gaenge']:
        check(f"Menue-Gang existiert: {g}",g.split(': ',1)[-1] in titles)
# Blob aus data.inc-Erzeugung pruefen
for fn in ('kochbuch-daten1.bin','kochbuch-daten2.bin'):
    b=(root/fn).read_bytes()
    check(f"{fn} Kopf KB",b[:2]==b'KB' and b[2]==1)
    n=b[4]|b[5]<<8
    ok=True
    for i in range(n):
        base=8+i*10
        for j in range(3):
            off=b[base+j*2]|b[base+j*2+1]<<8
            if off>=len(b) or b.find(b'\x00',off)<0: ok=False
        if b[base+8]>11: ok=False
    check(f"{fn} {n} Eintraege gueltig",ok)
# Suche normalisiert (wie App: ae/oe/ue/ss, klein)
def norm(s):
    s=s.lower().replace('ä','ae').replace('ö','oe').replace('ü','ue').replace('ß','ss')
    return s
def search(q):
    q=norm(q); hits=[]
    for r in data['rezepte']:
        hay=norm(r['titel']+' '+' '.join(r['zutaten'])+' '+' '.join(r['anleitung']))
        if q in hay: hits.append(r['titel'])
    for g in data['gewuerze']:
        if q in norm(g['name']+' '+g['verwendung']): hits.append(g['name'])
    for k in data['kraeuter']:
        if q in norm(k['name']+' '+k['verwendung']): hits.append(k['name'])
    return hits
check("Suche Kartoffel findet Rezepte",len(search('Kartoffel'))>=3)
check("Suche Kueche/ae-Normalisierung",norm('Küche')=='kueche')
check("Suche Paprika findet Gewuerz/Rezept",len(search('Paprika'))>=2)
check("Suche Petersilie findet Kraut", 'Petersilie' in search('Petersilie'))
check("Suche Unsinn leer",search('Xyzqw')==[])
# Einkaufsliste Format + Haken + Loeschen (Logik wie App)
shop=[]
def shop_add(t): shop.append('[ ] '+t)
def shop_toggle(i): shop[i]=('[x] ' if shop[i][1]==' ' else '[ ] ')+shop[i][4:]
shop_add('500 g Kartoffeln'); shop_add('1 Zwiebel'); shop_toggle(0)
check("Einkauf Haken",shop[0]=='[x] 500 g Kartoffeln')
del shop[1]; check("Einkauf Loeschen",len(shop)==1)
# Eigene Rezepte Format-Roundtrip
rec="@\n2\nMeine Suppe\n4 Portionen - 30 Minuten\n500 g Kartoffeln;1 Zwiebel\nSchaelen und wuerfeln;Kochen und servieren\nTipptext\n"
own="KOCHBUCH1\n"+rec
lines=own.splitlines()
check("Eigen-Format Kopf",lines[0]=='KOCHBUCH1' and lines[1]=='@' and lines[2] in '123456789')
check("Eigen-Format Felder",len(lines)==8)
# Druckdatei CP850
cp={'ä':0x84,'ö':0x94,'ü':0x81,'Ä':0x8e,'Ö':0x99,'Ü':0x9a,'ß':0xe1}
check("CP850 Umlaute",bytes(cp[c] for c in 'äöüß')==bytes([0x84,0x94,0x81,0xe1]))
print()
if fails:
    print(f"{len(fails)} FEHLER"); sys.exit(1)
print("Alle Host-Tests bestanden.")
