#!/usr/bin/env python3
"""rezepte.json -> data.inc (NASM, GEOS-Zeichensatz) fuer Kochbuch 1.0.
Eintragstabelle: dw titel, dw info, dw text, dw zutaten(0=keine), db kategorie, db 0
Kategorien: 0 Kalte Kueche,1 Beilagen,2 Gemuese braten,3 Kurz Gebratenes,
4 Salate,5 Desserts,6 Menuevorschlaege,7 Gewuerzkunde,8 Kraeuterkunde"""
import json, sys, pathlib
root = pathlib.Path(__file__).resolve().parent.parent
data = json.loads((root/'rezepte.json').read_text(encoding='utf-8'))
CATS = ["Kalte Küche","Suppen","Salate","Sättigungsreiche Beilagen","Gemüse","Fleisch - Braten - Kurzgebratenes - Soßen","Fischgerichte","Eintöpfe","Desserts"]
GEOS = {'ä':0x8a,'ö':0x9a,'ü':0x9f,'Ä':0x80,'Ö':0x85,'Ü':0x86,'ß':0xa7}
def enc(s):
    out=[]
    for ch in s:
        if ch in GEOS: out.append(GEOS[ch])
        elif ch=='\n': out.append(10)
        elif 32 <= ord(ch) <= 126: out.append(ord(ch))
        else: raise ValueError(f"Zeichen nicht darstellbar: {ch!r} in {s[:60]!r}")
    return out
def db(s):
    b=enc(s)+[0]
    return ' db '+','.join(str(x) for x in b)
entries=[]  # (cat,titel,info,body,zutaten_str_or_None)
rez=data['rezepte'] if 'rezepte' in data else data.get('recipes',[])
assert rez, "keine Rezepte"
titles=set()
for r in rez:
    assert r['kategorie'] in CATS, r
    assert r['titel'] not in titles; titles.add(r['titel'])
    assert len(r['zutaten'])>=4 and len(r['anleitung'])>=4, r['titel']
    body="Zutaten:\n"+"\n".join("- "+z for z in r['zutaten'])
    body+="\n\nZubereitung:\n"+"\n".join(f"{i+1}. {s}" for i,s in enumerate(r['anleitung']))
    if r.get('tipp'): body+="\n\nTipp: "+r['tipp']
    info=(r.get('gruppe')+" - " if r.get('gruppe') else "")+f"{r['portionen']} - {r['zeit']}"
    entries.append((CATS.index(r['kategorie']),r['titel'],info,body,";".join(r['zutaten'])))
for m in data['menues']:
    for g in m['gaenge']:
        # Gangzeile enthaelt exakten Rezepttitel nach ': '
        t=g.split(': ',1)[-1].strip()
        assert t in titles, f"Menue-Rezept unbekannt: {g}"
    body=f"Anlass: {m['anlass']}\n\nMenüfolge:\n"+"\n".join("- "+g for g in m['gaenge'])
    body+="\n\nAblauf:\n"+"\n".join(f"{i+1}. {s}" for i,s in enumerate(m['ablauf']))
    entries.append((9,m['titel'],m['anlass'],body,None))
for g in data['gewuerze']:
    body=(f"Geschmack: {g['geschmack']}\n\nVerwendung: {g['verwendung']}\n\n"
          f"Dosierung: {g['dosierung']}\n\nLagerung: {g['lagerung']}\n\nPasst zu: {g['passt_zu']}")
    entries.append((10,g['name'],"Gewürzkunde",body,None))
for k in data['kraeuter']:
    body=(f"Geschmack: {k['geschmack']}\n\nVerwendung: {k['verwendung']}\n\n"
          f"Zugabe: {k['zugabe']}\n\nLagerung und Anbau: {k['lagerung']}")
    entries.append((11,k['name'],"Kräuterkunde",body,None))
# --- Zwei Blobs bauen (je ein MemAlloc-Segment): Kopf 8 Byte,
# Eintraege a 10 Byte, dann Strings. Aufteilung nach Textmenge. ---
def build_blob(ents):
    blob=bytearray(b"KB\x01\x00")+bytearray([len(ents)&0xff,len(ents)>>8,0,0])
    table_off=len(blob); blob+=bytes(len(ents)*10)
    offs=[]
    for cat,t,info,body,ing in ents:
        o=[]
        for txt in (t,info,body,ing):
            if txt is None: o.append(0xffff)
            else:
                o.append(len(blob)); blob+=bytes(enc(txt))+b"\x00"
        offs.append(o)
    for i,(cat,t,info,body,ing) in enumerate(ents):
        base=table_off+i*10
        for j in range(4):
            blob[base+j*2]=offs[i][j]&0xff; blob[base+j*2+1]=offs[i][j]>>8
        blob[base+8]=cat; blob[base+9]=0
    return bytes(blob)
sizes=[len(e[1])+len(e[2])+len(e[3])+(len(e[4]) if e[4] else 0) for e in entries]
total=sum(sizes); acc=0; split=len(entries)//2
for i,sz in enumerate(sizes):
    acc+=sz
    if acc>=total//2:
        split=i+1; break
blob1=build_blob(entries[:split]); blob2=build_blob(entries[split:])
assert len(blob1)<0xE800 and len(blob2)<0xE800, (len(blob1),len(blob2))
# LZ77 wie GeoBibel (Fenster 2048, Match 3..18)
def lz77_compress(data, window=2048, max_match=18):
    out=bytearray(); n=len(data); table={}; i=0; lit=0
    def flush(end):
        s=lit
        while s<end:
            run=min(128,end-s); out.append(run-1); out.extend(data[s:s+run]); s+=run
    while i<n:
        best_len,best_off=0,0
        if i+3<=n:
            for cand in reversed(table.get(bytes(data[i:i+3]),[])[-24:]):
                off=i-cand
                if off>window or off<=0: continue
                length=0
                while length<max_match and i+length<n and data[cand+length]==data[i+length]: length+=1
                if length>best_len:
                    best_len,best_off=length,off
                    if length>=max_match: break
        if best_len>=3:
            flush(i); o=best_off-1
            out.append(0x80|((o>>8)<<4)|(best_len-3)); out.append(o&0xff)
            for j in range(i,i+best_len):
                if j+3<=n: table.setdefault(bytes(data[j:j+3]),[]).append(j)
            i+=best_len; lit=i
        else:
            if i+3<=n: table.setdefault(bytes(data[i:i+3]),[]).append(i)
            i+=1
    flush(n); return bytes(out)
comp1=lz77_compress(blob1); comp2=lz77_compress(blob2)
# Selbsttest Entpacken
def lz77_decompress(data,raw_len):
    out=bytearray(); i=0
    while i<len(data) and len(out)<raw_len:
        c=data[i]; i+=1
        if c<128:
            out.extend(data[i:i+c+1]); i+=c+1
        else:
            length=(c&0xf)+3; off=(((c>>4)&7)<<8|data[i])+1; i+=1
            st=len(out)-off
            for k in range(length): out.append(out[st+k])
    return bytes(out)
assert lz77_decompress(comp1,len(blob1))==blob1
assert lz77_decompress(comp2,len(blob2))==blob2
lines=["; Automatisch erzeugt aus rezepte.json - nicht von Hand aendern.",
 f"ENTRY_COUNT equ {len(entries)}",
 f"ENTRY_COUNT1 equ {split}",
 f"DATA1_RAW_LEN equ {len(blob1)}",
 f"DATA1_COMP_LEN equ {len(comp1)}",
 f"DATA2_RAW_LEN equ {len(blob2)}",
 f"DATA2_COMP_LEN equ {len(comp2)}",
 "data1_comp:"]
for i in range(0,len(comp1),24):
    lines.append(" db "+",".join(str(b) for b in comp1[i:i+24]))
lines.append("data2_comp:")
for i in range(0,len(comp2),24):
    lines.append(" db "+",".join(str(b) for b in comp2[i:i+24]))
(root/'data.inc').write_text("\n".join(lines)+"\n",encoding='ascii')
(root/'kochbuch-daten1.bin').write_bytes(blob1)
(root/'kochbuch-daten2.bin').write_bytes(blob2)
from collections import Counter
c=Counter(e[0] for e in entries)
print("Eintraege:",len(entries),"je Kategorie:",[c[i] for i in range(12)])
print("Blob1 roh/komp:",len(blob1),len(comp1)," Blob2 roh/komp:",len(blob2),len(comp2)," Split:",split)
