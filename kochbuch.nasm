; SPDX-License-Identifier: MIT
; Kochbuch 1.4.3 fuer GeoWorks Ensemble 1.2 (pcgeos-1-sdk-v2)
; 1.4.3: Echte Skalierung (Johannes: 1.4.2 wuchs maximiert nicht mit):
; View bevorzugte Groesse 0x8000 (Expand, Uki-Muster), feste grosse
; Dokumentgrenzen 10000 statt Rueckkopplung, Knopfleiste Expand-Breite.
; 1.4.2: Maximiert/bildschirmfuellend waechst der Inhalt mit:
; ab 920x540 Berkeley 18 statt 14 Punkt (groesste Bitmap-
; Stufe), Anzahl- und Info-Spalten ruecken mit der Fenster-
; breite nach rechts, Editor-Felder ebenfalls. Kleine Fenster
; unveraendert wie 1.4.1. Infobox nennt 106 statt 68 Rezepte.
; 1.4.1: Nur die Infobox bekommt zusaetzlich die Zeile
; "Programmiert mit Hilfe von KI (Muse, ChatGPT und Claude)"
; unter Copyright/Autor; dafuer waechst die Info-View in
; tools/postbuild.pl von 252 auf 270 Pixel Hoehe. Alle uebrigen
; Info-Inhalte, das Logo, ESC/OK und das Programm bleiben
; unveraendert wie 1.4.
; 1.4: groesseres Startfenster (Johannes: Fenster startet
; etwas zu klein, Hinweiszeile rechts abgeschnitten) -
; Fenstergroessen-Hinweis in tools/postbuild.pl jetzt
; 70% x 70% der Arbeitsflaeche statt 60% x 60%, Schrift
; exakt wie 1.3, Infobox unveraendert, nur Version 1.4.
; 1.3: Inhaltsschrift eine Stufe kleiner (Johannes: Schrift
; etwas zu gross), Hilfe kleiner, Status-Hinweise gekuerzt,
; damit sie im kleinen Fenster nicht rechts abgeschnitten
; werden. Infobox unveraendert, nur Version 1.3.
; 1.2: Info wie PDF-Betrachter (Logo, ESC, im Datei-Menue),
; alle Knoepfe echte PC/GEOS-Knoepfe (GenTrigger-Leiste).
; 1.1: echtes Datei-/Kochbuch-/Hilfe-Menue, echte Rollbalken der
; Oberflaeche (GenView, Dokumenthoehe per Nachricht 0x421F) und
; echtes Hilfefenster (GenTextDisplay) - Objektbaum in
; tools/postbuild.pl, Muster aus PDF-Betrachter/Net/Backbuch.
; Kategorien: Kalte Kueche, Suppen, Salate, Saettigungsreiche
; Beilagen, Gemuese, Fleisch-Braten-Kurzgebratenes-Sossen,
; Fischgerichte, Eintopfe, Desserts, dazu
; Menuevorschlaege, Gewuerzkunde, Kraeuterkunde und eigene Rezepte.
; Eingebaute Rezepte stehen LZ77-komprimiert im Code (data.inc,
; erzeugt aus rezepte.json) und werden beim Start in zwei fest
; gesperrte MemAlloc-Puffer entpackt. Eigene Rezepte und die
; Einkaufsliste wachsen in GEOWORKS\DOCUMENT\KOCHBUCH\EIGEN.DAT
; bzw. EINKAUF.DAT mit (DOS INT 21h, ganze kleine Datei wird neu
; geschrieben - kein Seek, wie bei GeoBibel bewiesen vermieden).
; Drucken: ehrliche Druckdatei GEOWORKS\DOCUMENT\KOCHEINK.TXT
; (CP850, CRLF) zum Oeffnen im GeoManager/GeoWrite und dort
; Drucken ueber den Spooler - das SDK belegt keine Druck-API.
; Alle Texte in Berkeley (Font-ID 0202h). Umlaute als GEOS-Bytes
; (ae=8Ah oe=9Ah ue=9Fh Ae=80h Oe=85h Ue=86h sz=A7h).
; ------------------------------------------------------------------
; Lesehilfe: Eine einzige NASM-Datei fuer das ganze Programm. ensemble12.inc
; (SDK) liefert G1_METHOD/G1_FINISH und KCALL; Menues, Knoepfe, GenView und
; Hilfe-Dialog baut tools/postbuild.pl in den Objektbaum, diese Datei
; enthaelt nur die Logik dahinter. Ablauf: app_open initialisiert einmalig
; (init_state entpackt die Rezepte aus data.inc, laedt EIGEN.DAT und
; EINKAUF.DAT), danach zeichnet view_exposed/draw_all je nach ST_MODE eine
; von sechs Ansichten; kbd_char, start_select (Klick) und menu_action
; (Menue/Knoepfe) aendern Zustand und loesen redraw_full aus. Zustand steht
; im DGROUP ab 88h (ST_*), grosse Daten in drei fest gesperrten Puffern
; BUF1/BUF2 (eingebaute Rezepte) und BUF3 (eigene Rezepte, Einkaufsliste,
; Detailtext, Scratch).
; ------------------------------------------------------------------
%include "ensemble12.inc"
%define PROCESS_CLASS 0x40
%define FONT_BERKELEY 0x0202
%define COL_BLACK 0
%define COL_RED 4
%define COL_GREY 7
%define COL_DGREY 8
%define COL_HILITE 14
%define COL_WHITE 15
; Ansichten (ST_MODE). MODE_HELP hat kein eigenes Zeichnen mehr: die Hilfe
; ist ein echter Dialog (open_help), der Wert bleibt nur fuer Titel/Scroll-
; Verzweigungen aus frueheren Fassungen.
%define MODE_HOME 0
%define MODE_LIST 1
%define MODE_DETAIL 2
%define MODE_SHOP 3
%define MODE_EDIT 4
%define MODE_HELP 5
%define CAT_EIGENE 12
%define CAT_SUCHE 13
; Puffer: BUF1/BUF2 = entpackte Rezeptdaten ab 1000h.
; BUF3: eigene Rezepte 1000h..4FFFh, Einkaufsliste 5000h..5FFFh,
; Detailtext 6000h..6FFFh, Scratch ab 7000h.
%define OWN_OFF 0x1000
%define OWN_MAX 0x4000
%define SHOP_OFF 0x5000
%define SHOP_MAX 0x1000
%define DET_OFF 0x6000
%define SCR_INPUT 0x7000
%define SCR_STATUS 0x7200
%define SCR_NORM 0x7280
%define SCR_LIST 0x7300
%define ED_TITLE 0x7400
%define ED_INFO 0x7440
%define ED_ING 0x7480
%define ED_BODY 0x7580
%define ED_TIPP 0x7780
%define SCR_LINE 0x7800
; Zustand im DGROUP ab 88h
; Zustandsblock im DGROUP: Fenster-/GState-Griff, Fenstermasse,
; Modus/Kategorie/Feld, Eingabelaenge. ST_MAGIC (A5h, willkuerlich
; gewaehltes Kennbyte ohne weitere Bedeutung) zeigt, ob init_state schon
; lief, damit ein zweites Oeffnen nichts zuruecksetzt.
%define ST_WIN 0x88
%define ST_GSTATE 0x8a
%define ST_W 0x8c
%define ST_H 0x8e
%define ST_MAGIC 0x90
%define ST_MODE 0x91
%define ST_CAT 0x92
%define ST_FIELD 0x93
%define ST_INLEN 0xf4       ; dw Eingabelaenge
; 1.1: Scroll-/Menue-Zustand. ST_TOP/ST_SCROLL werden nicht mehr
; zum Blaettern gebraucht (das macht jetzt die GenView selbst),
; ihre Plaetze dienen als Info-Fenstergriff bzw. letzte Breite.
%define ST_TOPREQ 0xf6      ; db 0=Sync 1=Moduswechsel 2=Auswahl gilt
                              ; Bit 7 = Zeichnen laeuft (Wiedereintritt)
%define ST_INFO 0xf7        ; db 1 = Info-Dialog offen
%define ST_ORGX 0xf8        ; dw sichtbarer Ausschnitt (Ursprung)
%define ST_ORGY 0xfa        ; dw
%define ST_DOCH 0xfc        ; dw Dokumenthoehe
%define ST_PREVDOC 0xfe     ; dw zuletzt gemeldete Dokumenthoehe
%define ST_INFOWIN ST_FILEHND ; dw Fenstergriff Info (Platz frei,
                              ; solange keine Datei offen ist)
%define ST_DOCW ST_TMP2     ; dw Dokumentbreite (nie schrumpfen)
%define ST_PREVORG ST_SCROLL ; dw letzter View-Ursprung (Sync-Erkennung)
%define ST_FRAC ST_WV_SKIP  ; dw Restpixel Origin/LH (Platz frei,
                              ; Detail setzt ihn vor Gebrauch neu)
; Menue-Chunks (tools/postbuild.pl): Nachricht 0x0C10, DX = Chunk
%define MN_NEU 0x32
%define MN_EINKAUF 0x3a
%define MN_DRUCK 0x3e
%define MN_START 0x48
%define MN_MENUES 0x4c
%define MN_GEWUERZE 0x50
%define MN_KRAEUTER 0x54
%define MN_EIGENE 0x58
%define MN_INFO 0x86
%define MN_INFO_OK 0x98
%define BTN0 0xaa           ; sieben echte Knoepfe 0xaa..0xc2
%define MN_SPEICHERN 0x10c
%define MN_HAKEN 0x110
%define MN_LOESCHEN 0x114
%define CH_HELP_DLG 0x62
%define CH_INFO_DLG 0x8c
%define CH_VIEW 0x28
%define ST_DATOK 0x95
%define ST_FSIZE 0x96
%define ST_TCOL 0x97
%define ST_TX 0x98
%define ST_TY 0x9a
%define ST_BUF1 0x9c
%define ST_HND1 0x9e
%define ST_BUF2 0xa0
%define ST_HND2 0xa2
%define ST_BUF3 0xa4
%define ST_HND3 0xa6
%define ST_LASTKEY 0xa8
%define ST_BODYFS 0xa9
%define ST_SEL 0xaa
%define ST_TOP 0xac
%define ST_DETAIL 0xae
%define ST_SCROLL 0xb0
%define ST_LISTCOUNT 0xb2
%define ST_LH 0xb4
%define ST_STATUSCOL 0xb6
%define ST_OWNCORRUPT 0xb7
%define ST_LASTKEY_CS 0xb8
%define ST_T1 0xbc
%define ST_T2 0xbe
%define ST_T3 0xc0
%define ST_TXSEG 0xc2
%define ST_ESEG 0xc4
%define ST_EOFF 0xc6
%define ST_BTNW 0xc8
%define ST_TEXTY 0xca
%define ST_TEXTBOT 0xcc
%define ST_OWNCOUNT 0xce
%define ST_OWNLEN 0xd0
%define ST_SHOPCOUNT 0xd2
%define ST_SHOPLEN 0xd4
%define ST_DETLEN 0xd6
%define ST_TMP 0xd8
%define ST_TMP2 0xda
%define ST_WV_PTR 0xdc
%define ST_WV_LEN 0xde
%define ST_WV_X 0xe0
%define ST_WV_Y 0xe2
%define ST_WV_CAP 0xe4
%define ST_WV_MAX 0xe6
%define ST_WV_DRAW 0xe7
%define ST_WV_SKIP 0xe8
%define ST_EDITCAT 0xea
%define ST_ROWS 0xeb
%define ST_FILEHND 0xec
%define ST_T4 0xee
%define ST_T5 0xf0
%define ST_T6 0xf2

; Methodentabelle: Nachrichten-Nummer -> Einsprung. Oeffnen/ Schliessen der
; App, Meta-Anbindung, Expose/Schliessen der View, Tastatur, Klick
; (StartSelect), Timer-Attrappe und die eigene Nachricht 0C10h, mit der
; Menuepunkte und Knoepfe (Chunk in DX) aus dem postbuild-Objektbaum hier
; ankommen.
G1_METHOD 0x0a01, app_open
G1_METHOD 0x0a03, app_close
G1_METHOD 0x0004, meta_attach
G1_METHOD 0x0049, view_exposed
G1_METHOD 0x0057, view_closed
G1_METHOD 0x007b, kbd_char
G1_METHOD 0x00c3, start_select
G1_METHOD 0x0b00, dummy_tick
G1_METHOD 0x0c10, menu_action

; App oeffnen: DS auf das eigene Datensegment (ES beim Eintritt), Register
; sichern, weil init_state sie veraendert. Nur beim ersten Oeffnen
; initialisieren; danach in jedem Fall an die Oberklasse weitergeben (KCALL
; 489), die das Fenster aufbaut.
app_open:
 push es
 pop ds
 push ax
 push cx
 push dx
 push bp
 push si
 push di
 cmp byte [ST_MAGIC],0xa5
 je .ready
 mov byte [ST_MAGIC],0xa5
 call init_state
.ready:
 pop di
 pop si
 pop bp
 pop dx
 pop cx
 pop ax
 mov di,PROCESS_CLASS
 KCALL 489
 retf
dummy_tick:
 retf
; App schliessen: Fenstergriff vergessen, damit redraw_full danach nichts
; mehr in ein totes Fenster zeichnet. CX=0 ist die Rueckmeldung an die
; Oberklasse (kein Veto).
app_close:
 mov word [ST_WIN],0
 xor cx,cx
 retf
meta_attach:
 mov di,PROCESS_CLASS
 KCALL 489
 retf
; Eine View wurde geschlossen. Ist die Infobox offen, war es ihre View:
; Info-Zustand loeschen, Hauptfenstergriff behalten. Sonst war es das
; Hauptfenster und ST_WIN wird ungueltig.
view_closed:
 cmp byte [ST_INFO],0
 je .main
 mov byte [ST_INFO],0
 mov word [ST_INFOWIN],0
 jmp .super
.main:
 mov word [ST_WIN],0
.super:
 mov di,PROCESS_CLASS
 KCALL 489
 retf
; Neuzeichnen angefordert (Expose). Zwei moegliche Fenster: Infobox
; (ST_INFO, Griff in ST_INFOWIN, beim ersten Expose erst aus CX uebernommen)
; oder Hauptfenster. Ablauf je Fenster: GState holen (211), Zeichnen
; beginnen (446), eigenes Bild malen, Zeichnen beenden (447), GState
; freigeben (212).
view_exposed:
 push es
 pop ds
 cmp byte [ST_INFO],0
 je .main
 cmp word [ST_INFOWIN],0
 je .info_first
 cmp cx,[ST_INFOWIN]
 jne .main
 jmp .info
.info_first:
 mov [ST_INFOWIN],cx
.info:
 mov di,cx
 KCALL 211
 mov [ST_GSTATE],di
 KCALL 446
 call info_paint
 mov di,[ST_GSTATE]
 KCALL 447
 mov di,[ST_GSTATE]
 KCALL 212
 retf
.main:
 mov [ST_WIN],cx
 mov di,cx
 KCALL 211
 mov [ST_GSTATE],di
 KCALL 446
 call draw_all
 mov di,[ST_GSTATE]
 KCALL 447
 mov di,[ST_GSTATE]
 KCALL 212
 retf
; Interner Neuzeichnen-Einstieg nach jeder Zustandsaenderung: wie
; view_exposed, aber ohne Begin/End-Paar (446/447), weil draw_all hier
; direkt und nicht aus einem Expose laeuft.
redraw_full:
 push bx
 push cx
 push dx
 push si
 push di
 cmp word [ST_WIN],0
 je .done
 mov di,[ST_WIN]
 KCALL 211
 mov [ST_GSTATE],di
 call draw_all
 mov di,[ST_GSTATE]
 KCALL 212
.done:
 pop di
 pop si
 pop dx
 pop cx
 pop bx
 ret

; Einmalige Initialisierung: Startansicht, Schriftgroessen, angenommene
; Fenstergroesse 640x460 (draw_all misst spaeter echt nach; die Werte sind
; nur Startannahme ohne Herleitung), Scroll-/Info-Zustand und Zaehler auf
; null.
init_state:
 mov byte [ST_MODE],MODE_HOME
 mov byte [ST_CAT],0
 mov byte [ST_FIELD],0
 mov word [ST_INLEN],0
 mov byte [ST_DATOK],0
 mov byte [ST_FSIZE],12
 mov byte [ST_BODYFS],12
 mov word [ST_W],640
 mov word [ST_H],460
 mov word [ST_SEL],0
 mov word [ST_TOP],0
 mov word [ST_SCROLL],0
 mov byte [ST_TOPREQ],0
 mov byte [ST_INFO],0
 mov word [ST_DOCW],0
 mov word [ST_ORGX],0
 mov word [ST_ORGY],0
 mov word [ST_DOCH],0
 mov word [ST_PREVDOC],0
 mov word [ST_OWNCOUNT],0
 mov word [ST_OWNLEN],0
 mov word [ST_SHOPCOUNT],0
 mov word [ST_SHOPLEN],0
 mov byte [ST_OWNCORRUPT],0
 mov byte [ST_LASTKEY],0
 xor ax,ax
 mov [ST_LASTKEY_CS],ax
 mov [ST_LASTKEY_CS+2],ax
 ; Drei Puffer fest+gesperrt, nie MemUnlock (GeoBibel-Lehre)
; Drei Puffer anfordern (KCALL 0 = MemAlloc): BUF1/BUF2 je 0F000h Byte fuer
; die entpackten Rezeptdaten ab Offset 1000h, BUF3 8000h Byte fuer eigene
; Rezepte/Einkauf/Detail/Scratch. CX=0C080h sind die Alloc-Flags (fest und
; gesperrt); die Puffer werden nie entsperrt oder freigegeben, weil sonst
; Segmente wandern koennten (GeoBibel-Lehre, s. u.).
 mov ax,0xf000
 mov cx,0xc080
 KCALL 0
 jc .mem_err
 mov [ST_BUF1],ax
 mov [ST_HND1],bx
 mov ax,0xf000
 mov cx,0xc080
 KCALL 0
 jc .mem_err
 mov [ST_BUF2],ax
 mov [ST_HND2],bx
 mov ax,0x8000
 mov cx,0xc080
 KCALL 0
 jc .mem_err
 mov [ST_BUF3],ax
 mov [ST_HND3],bx
 call status_clear
 call input_clear
 ; Rezeptdaten entpacken und Kopf pruefen
; Beide komprimierten Datenbloecke aus data.inc in ihre Puffer entpacken;
; Fehler (CF) oder falscher Kopf ("KB", Version 1, Eintragszahl je Block)
; setzen ST_DATOK=3, Speichermangel 2. draw_all zeigt dann nur den
; Fehlerbildschirm statt zu raten.
 mov si,data1_comp
 mov di,0x1000
 mov cx,DATA1_COMP_LEN
 mov dx,DATA1_RAW_LEN
 mov ax,[ST_BUF1]
 call lz77_decompress
 jc .data_err
 mov si,data2_comp
 mov di,0x1000
 mov cx,DATA2_COMP_LEN
 mov dx,DATA2_RAW_LEN
 mov ax,[ST_BUF2]
 call lz77_decompress
 jc .data_err
 push es
 mov es,[ST_BUF1]
 cmp word [es:0x1000],0x424b     ; "KB"
 jne .bad_pop
 cmp byte [es:0x1002],1
 jne .bad_pop
 cmp word [es:0x1004],ENTRY_COUNT1
 jne .bad_pop
 mov es,[ST_BUF2]
 cmp word [es:0x1000],0x424b
 jne .bad_pop
 mov ax,ENTRY_COUNT
 sub ax,ENTRY_COUNT1
 cmp [es:0x1004],ax
 jne .bad_pop
 pop es
 call ensure_dirs
 call load_own
 call load_shop
 call build_home_list
 ret
.bad_pop:
 pop es
.data_err:
 mov byte [ST_DATOK],3
 ret
.mem_err:
 mov byte [ST_DATOK],2
 ret

; LZ77: SI=Quelle im CS, DI=Ziel in Segment AX, CX=komp., DX=roh.
; Steuerbyte <128 Literal, >=128 Match (GeoBibel-Format).
; LZ77-Entpacker (GeoBibel-Format). Register: SI Quelle im CS, DI Zieloffset
; in Segment AX, CX komprimierte, DX rohe Laenge. Auf dem Stack liegen
; Zielende [bp-14] und Quellenende [bp-16] als harte Grenzen: Jede Laenge
; wird vor dem Kopieren gegen beide Enden geprueft, damit beschaedigte Daten
; nur CF=1 liefern statt ueber den Puffer hinaus zu schreiben. Steuerbyte
; <128: Literalblock (Byte+1 Rohbytes folgen). Steuerbyte >=128: Match,
; untere 4 Bit Laenge-3, obere 3 Bit plus Folgebyte bilden den Rueckwaerts-
; Offset 1..2048.
lz77_decompress:
 push bp
 mov bp,sp
 push bx
 push cx
 push dx
 push si
 push di
 push es
 mov es,ax
 mov ax,di
 add ax,dx
 push ax                         ; [bp-14] Zielende
 mov ax,si
 add ax,cx
 push ax                         ; [bp-14] Quellenende
.loop:
 cmp di,[bp-14]
 jae .done_ok
 cmp si,[bp-16]
 jae .err
 mov al,[cs:si]
 inc si
 cmp al,128
 jae .match
 xor ah,ah
 inc ax
 mov cx,ax
 mov bx,[bp-14]
 sub bx,di
 cmp cx,bx
 ja .err
 mov bx,[bp-16]
 sub bx,si
 cmp cx,bx
 ja .err
; Literal-Schleife: Byte fuer Byte aus dem CS ins Zielsegment, CX wurde
; vorher gegen Quell- und Zielrest geprueft.
.lit:
 mov al,[cs:si]
 inc si
 mov [es:di],al
 inc di
 loop .lit
 jmp .loop
; Match: Laenge aus den unteren 4 Bit (+3, also 3..18), Offset aus den
; oberen 3 Bit und dem Folgebyte (+1, also 1..2048). Geprueft wird: Quelle
; nicht vor Zielanfang (sonst laese man uninitialisierten Puffer) und Laenge
; passt in den Zielrest. Kopiert wird vorwaerts, Ueberlappung ist erlaubt
; und noetig (so entstehen laengere Wiederholungen aus kurzen Mustern).
.match:
 cmp si,[bp-16]
 jae .err
 mov ah,al
 and al,0x0f
 xor bh,bh
 mov bl,al
 add bx,3
 mov al,ah
 shr al,1
 shr al,1
 shr al,1
 shr al,1
 and al,7
 mov ah,al
 mov al,[cs:si]
 inc si
 inc ax                          ; Offset 1..2048
 mov cx,di
 sub cx,ax
 jc .err
 push ax
 mov ax,[bp-14]
 sub ax,[bp-6]                  ; Zielanfang = Zielende - Rohlaenge (DX)
 cmp cx,ax
 pop ax
 jb .err
 mov cx,[bp-14]
 sub cx,di
 cmp bx,cx
 ja .err
 push si
 mov si,di
 sub si,ax
 mov cx,bx
.mcopy:
 mov al,[es:si]
 inc si
 mov [es:di],al
 inc di
 loop .mcopy
 pop si
 jmp .loop
.done_ok:
 add sp,4
 pop es
 pop di
 pop si
 pop dx
 pop cx
 pop bx
 pop bp
 clc
 ret
.err:
 add sp,4
 pop es
 pop di
 pop si
 pop dx
 pop cx
 pop bx
 pop bp
 stc
 ret

; ---------------------------------------------------------- Datei-Zugriff
; Verzeichnisse anlegen (Fehler "existiert" ignorieren)
; DOCUMENT\KOCHBUCH auf den Laufwerken der dir_table anlegen (DOS 39h).
; Fehler werden bewusst ignoriert: "existiert schon" ist der Normalfall, und
; ob wirklich schreibbar ist, zeigt spaeter der erste Schreibversuch mit
; ehrlicher Meldung.
ensure_dirs:
 push bx
 push cx
 push dx
 push si
 mov si,dir_table
.loop:
 mov dx,[cs:si]
 test dx,dx
 jz .done
 push si
 push ds
 push cs
 pop ds
 mov ah,0x39
 int 0x21
 pop ds
 pop si
 add si,2
 jmp .loop
.done:
 pop si
 pop dx
 pop cx
 pop bx
 ret

; Datei lesen: SI=Pfadtabelle CS, DI=Zieloffset BUF3, CX=max.
; Rueckgabe AX=Laenge, CF=1 wenn nirgends lesbar.
; Datei ueber eine Pfadtabelle lesen (SI: Wortliste im CS, 0-terminiert; DI
; Zieloffset in BUF3, CX Hoechstlaenge). ; Gelesen wird in 800h-Bloecken
; ohne Seek (bewusst wie bei GeoBibel: ganze kleine Datei, kein Dateizeiger-
; Trick); SI zaehlt die gelesenen Bytes, Rueckgabe AX=Laenge. CF=1 heisst:
; kein Pfad lesbar (Datei fehlt oder Fehler).
read_file:
 push bp
 mov bp,sp
 sub sp,6                        ; -2 Tabelle, -4 Ziel, -6 max
 mov [bp-2],si
 mov [bp-4],di
 mov [bp-6],cx
 push bx
 push cx
 push dx
 push si
 push di
 push es
.next_path:
 mov si,[bp-2]
 mov dx,[cs:si]
 test dx,dx
 jz .fail
 add word [bp-2],2
 push ds
 push cs
 pop ds
 mov ax,0x3d00
 int 0x21
 pop ds
 jc .next_path
 mov bx,ax                       ; Handle
 mov di,[bp-4]
 xor si,si                       ; gelesen gesamt in SI
; Leseschleife: Restplatz (max minus schon gelesen) auf 800h kappen, DOS 3Fh
; liest nach BUF3:DI. AX=0 ist EOF, CF ein Lesefehler: Handle schliessen und
; CF=1 melden, damit halb gelesene Daten nicht als gueltig gelten.
.read_loop:
 mov cx,[bp-6]
 sub cx,si
 jz .full
 cmp cx,0x800
 jbe .chunk_ok
 mov cx,0x800
.chunk_ok:
 push ds
 mov ds,[ST_BUF3]
 mov dx,di
 mov ah,0x3f
 int 0x21
 pop ds
 jc .read_err
 test ax,ax
 jz .eof
 add si,ax
 add di,ax
 jmp .read_loop
.full:
.eof:
 mov ah,0x3e
 int 0x21
 mov ax,si
 clc
 jmp .out
.read_err:
 mov ah,0x3e
 int 0x21
.fail:
 xor ax,ax
 stc
.out:
 pop es
 pop di
 pop si
 pop dx
 pop cx
 pop bx
 add sp,6
 pop bp
 ret

; Datei schreiben (erzeugen/ueberschreiben): SI=Pfadtabelle CS,
; DI=Quelloffset BUF3, CX=Laenge. CF=1 bei Fehler auf allen Pfaden.
; Gegenstueck zum Lesen: Datei erzeugen/ueberschreiben (DOS 3Ch) auf dem
; ersten Pfad, der sich oeffnen laesst, Inhalt aus BUF3:DI, CX Byte,
; ebenfalls in 800h-Bloecken. Kurze Schreibmenge (AX<>CX, Platte voll)
; zaehlt als Fehler.
write_file:
 push bp
 mov bp,sp
 sub sp,6
 mov [bp-2],si
 mov [bp-4],di
 mov [bp-6],cx
 push bx
 push cx
 push dx
 push si
 push di
.next_path:
 mov si,[bp-2]
 mov dx,[cs:si]
 test dx,dx
 jz .fail
 add word [bp-2],2
 push ds
 push cs
 pop ds
 mov ah,0x3c
 xor cx,cx
 int 0x21
 pop ds
 jc .next_path
 mov bx,ax
 mov di,[bp-4]
 mov si,[bp-6]                   ; noch zu schreiben
.write_loop:
 test si,si
 jz .close_ok
 mov cx,si
 cmp cx,0x800
 jbe .chunk_ok
 mov cx,0x800
.chunk_ok:
 push ds
 mov ds,[ST_BUF3]
 mov dx,di
 mov ah,0x40
 int 0x21
 pop ds
 jc .write_err
 cmp ax,cx
 jne .write_err                  ; Platte voll / kurze Schreibmenge
 add di,ax
 sub si,ax
 jmp .write_loop
.close_ok:
 mov ah,0x3e
 int 0x21
 clc
 jmp .out
.write_err:
 mov ah,0x3e
 int 0x21
.fail:
 stc
.out:
 pop di
 pop si
 pop dx
 pop cx
 pop bx
 add sp,6
 pop bp
 ret

; Eigene Rezepte laden + zaehlen + validieren.
; Format: "KOCHBUCH1\n" dann je Rezept "@\n<kat>\n<titel>\n<info>\n
; <zutaten ;>\n<schritte ;>\n<tipp>\n" (GEOS-Zeichensatz).
; Eigene Rezepte (EIGEN.DAT) laden und pruefen. Fehlt die Datei oder ist sie
; leer, ist das kein Fehler (noch keine eigenen Rezepte). Sonst muessen
; Kennung "KOCHBUCH1" und die Struktur (count_own) stimmen; bei Schaden wird
; ST_OWNCORRUPT gesetzt und die Datei nie ueberschrieben, damit der Nutzer
; seine Daten von Hand retten kann.
load_own:
 push bx
 push cx
 push si
 push di
 push es
 mov word [ST_OWNCOUNT],0
 mov word [ST_OWNLEN],0
 mov si,own_paths
 mov di,OWN_OFF
 mov cx,OWN_MAX
 call read_file
 jc .missing
 mov [ST_OWNLEN],ax
 test ax,ax
 jz .missing                     ; leere Datei = noch keine Rezepte
 cmp ax,10
 jb .corrupt
 mov es,[ST_BUF3]
 mov si,OWN_OFF
 mov di,str_own_magic
 mov cx,9
.cmp_magic:
 mov al,[es:si]
 cmp al,[cs:di]
 jne .corrupt
 inc si
 inc di
 loop .cmp_magic
 call count_own
 jc .corrupt
 jmp .done
.corrupt:
 mov byte [ST_OWNCORRUPT],1
 mov word [ST_OWNCOUNT],0
 mov si,str_own_corrupt
 call set_status
 mov byte [ST_STATUSCOL],COL_RED
 jmp .done
.missing:
 mov word [ST_OWNLEN],0
.done:
 pop es
 pop di
 pop si
 pop cx
 pop bx
 ret

; Rekorde in OWN-Puffer zaehlen, Struktur pruefen. CF=1 beschaedigt.
; Rekorde zaehlen und Struktur pruefen: je Rezept "@\n" plus sechs
; \n-abgeschlossene Felder, Feld 0 eine Ziffer 1..9. Grenzen: Feld
; hoechstens 600 Byte, hoechstens 200 Rezepte (Schutzwerte ohne
; dokumentierte Herleitung; sie halten den Parser in jedem Fall innerhalb
; des Puffers). CF=1 = Schaden.
count_own:
 push bx
 push cx
 push si
 push di
 push es
 mov es,[ST_BUF3]
 mov si,OWN_OFF+10               ; hinter "KOCHBUCH1\n"
 mov di,OWN_OFF
 add di,[ST_OWNLEN]              ; Ende
 xor bx,bx                       ; Anzahl
.rec_loop:
 cmp si,di
 jae .ok
 cmp byte [es:si],'@'
 jne .bad
 inc si
 cmp si,di
 jae .bad
 cmp byte [es:si],10
 jne .bad
 inc si
 ; 6 Felder, jedes mit \n abgeschlossen, Feld 0 = eine Ziffer 1..9
 mov cx,6
.field_loop:
 xor dx,dx                       ; Feldlaenge
; Innere Schleife: ein Feld bis zum \n abtasten, Laenge in DX mitzaehlen und
; gegen Pufferende und 600-Byte-Grenze pruefen. Eintrag bis zum naechsten
; Semikolon oder Listenende abtasten; danach Praefix und Eintrag ausgeben,
; Nummer erhoehen und hinter dem Semikolon weitermachen.
.scan:
 cmp si,di
 jae .bad
 mov al,[es:si]
 inc si
 cmp al,10
 je .field_done
 inc dx
 cmp dx,600
 ja .bad
 jmp .scan
.field_done:
 cmp cx,6
 jne .next_field
 cmp dx,1
 jne .bad
 mov al,[es:si-2]
 cmp al,'1'
 jb .bad
 cmp al,'9'
 ja .bad
.next_field:
 loop .field_loop
 inc bx
 cmp bx,200
 ja .bad
 jmp .rec_loop
.ok:
 mov [ST_OWNCOUNT],bx
 clc
 jmp .out
.bad:
 stc
.out:
 pop es
 pop di
 pop si
 pop cx
 pop bx
 ret

; Feld eines eigenen Rezepts: AX=Index, BL=Feld 0..5.
; Rueckgabe SI=Offset BUF3, CX=Laenge (ohne \n), CF=1 nicht gefunden.
; Feld BL (0..5) des eigenen Rezepts AX heraussuchen, ohne etwas zu
; kopieren: Rekorde und darin Felder der Reihe nach ueberspringen, bis Index
; und Feldnummer passen. Rueckgabe SI/CX = Offset/Laenge in BUF3 (ohne \n),
; CF=1 nicht gefunden.
own_field:
 push bp
 mov bp,sp
 sub sp,4                        ; -2 Zielindex, -4 Feld
 mov [bp-2],ax
 xor bh,bh
 mov [bp-4],bx
 push bx
 push dx
 push di
 push es
 mov es,[ST_BUF3]
 mov si,OWN_OFF+10
 mov di,OWN_OFF
 add di,[ST_OWNLEN]
 xor bx,bx                       ; aktueller Index
.rec_loop:
 cmp si,di
 jae .fail
 cmp byte [es:si],'@'
 jne .fail
 add si,2
 xor dx,dx                       ; Feldzaehler
.field_loop:
 mov cx,si                       ; Feldanfang merken in CX? -> Stack
 push cx
.scan:
 cmp si,di
 jae .fail_pop
 cmp byte [es:si],10
 je .field_end
 inc si
 jmp .scan
.field_end:
 pop cx                          ; Feldanfang
 cmp bx,[bp-2]
 jne .next_field
 cmp dx,[bp-4]
 jne .next_field
 ; gefunden: SI=Feldende, CX=Anfang
 mov ax,si
 sub ax,cx
 mov si,cx
 mov cx,ax
 clc
 jmp .out
.next_field:
 inc si                          ; \n ueberspringen
 inc dx
 cmp dx,6
 jb .field_loop
 inc bx
 jmp .rec_loop
.fail_pop:
 pop cx
.fail:
 xor cx,cx
 stc
.out:
 pop es
 pop di
 pop dx
 pop bx
 add sp,4
 pop bp
 ret

; Einkaufsliste laden: Zeilen "[ ] Text" / "[x] Text"
; Einkaufsliste (EINKAUF.DAT) laden; fehlt sie, startet die Liste leer.
; Zeilenformat "[ ] Text" bzw. "[x] Text".
load_shop:
 push bx
 push cx
 push si
 push di
 mov word [ST_SHOPCOUNT],0
 mov word [ST_SHOPLEN],0
 mov si,shop_paths
 mov di,SHOP_OFF
 mov cx,SHOP_MAX
 call read_file
 jc .done
 mov [ST_SHOPLEN],ax
 call count_shop
.done:
 pop di
 pop si
 pop cx
 pop bx
 ret

; Einkaufszeilen zaehlen: Jede Zeile muss mit "[" beginnen. Anders als bei
; EIGEN.DAT wird hier nicht hart abgebrochen: Ab der ersten kaputten Zeile
; wird der Rest verworfen und ST_SHOPLEN auf den gueltigen Anfang gekuerzt,
; weil eine Einkaufsliste eher wegwerfbar ist als eigene Rezepte.
count_shop:
 push bx
 push si
 push di
 push es
 mov es,[ST_BUF3]
 mov si,SHOP_OFF
 mov di,SHOP_OFF
 add di,[ST_SHOPLEN]
 xor bx,bx
.line_loop:
 cmp si,di
 jae .ok
 cmp byte [es:si],'['
 jne .bad
 inc bx
.scan:
 cmp si,di
 jae .ok
 mov al,[es:si]
 inc si
 cmp al,10
 je .line_loop
 jmp .scan
.bad:
 ; beschaedigte Zeile: Rest verwerfen, gueltigen Anfang behalten
 mov ax,si
 sub ax,SHOP_OFF
 dec ax
 mov [ST_SHOPLEN],ax
.ok:
 mov [ST_SHOPCOUNT],bx
 pop es
 pop di
 pop si
 pop bx
 ret

; Einkaufsliste bzw. eigene Rezepte als ganze Datei zurueck-schreiben
; (write_file probiert die Schreib-Pfade durch).
save_shop:
 push si
 push di
 push cx
 mov si,shop_write_paths
 mov di,SHOP_OFF
 mov cx,[ST_SHOPLEN]
 call write_file
 pop cx
 pop di
 pop si
 ret

save_own:
 push si
 push di
 push cx
 mov si,own_write_paths
 mov di,OWN_OFF
 mov cx,[ST_OWNLEN]
 call write_file
 pop cx
 pop di
 pop si
 ret
; Flaechenfarbe AL setzen (GrSetAreaColor).
set_color:                        ; AL = Palettenindex (Flaechenfarbe)
 push ax
 push bx
 push cx
 push dx
 push si
 push bp
 push di
 xor ah,ah
 mov di,[ST_GSTATE]
 KCALL 355                       ; GrSetAreaColor
 pop di
 pop bp
 pop si
 pop dx
 pop cx
 pop bx
 pop ax
 ret

; Rechteck fuellen: AX/BX linke obere Ecke, CX/DX Breite/ Hoehe in
; Dokumentkoordinaten. Der View-Ursprung (ST_ORGX/ ST_ORGY, Scrollposition)
; wird addiert und aus Breite/Hoehe die rechte untere Ecke fuer GrFillRect
; gebildet.
fill_rect:                        ; AX=x BX=y CX=Breite DX=Hoehe, Farbe gesetzt
 push bp
 push si
 push di
 add ax,[ST_ORGX]                ; Dokument- -> Fensterkoordinaten
 add bx,[ST_ORGY]
 add cx,ax
 add dx,bx
 mov di,[ST_GSTATE]
 KCALL 336                       ; GrFillRect
 pop di
 pop si
 pop bp
 ret

; Rahmen aus vier 1-Pixel-Rechtecken (oben, unten, links, rechts), weil es
; keinen eigenen Rahmen-Aufruf gibt, der zur Flaechenfarbe passt. Die vier
; Masse liegen auf dem Stack ([bp-2]..[bp-8]), weil fill_rect Register
; frisst.
draw_frame:                       ; AX=x BX=y CX=Breite DX=Hoehe, Farbe gesetzt
 push bp
 mov bp,sp
 push ax
 push bx
 push cx
 push dx
 mov cx,[bp-6]
 mov dx,1
 call fill_rect
 mov ax,[bp-2]
 mov bx,[bp-4]
 add bx,[bp-8]
 dec bx
 mov cx,[bp-6]
 mov dx,1
 call fill_rect
 mov ax,[bp-2]
 mov bx,[bp-4]
 mov cx,1
 mov dx,[bp-8]
 call fill_rect
 mov ax,[bp-2]
 add ax,[bp-6]
 dec ax
 mov bx,[bp-4]
 mov cx,1
 mov dx,[bp-8]
 call fill_rect
 add sp,8
 pop bp
 ret

; ------------------------------------------------------- Systemschrift Berkeley
; ST_TX/ST_TY = linke obere Ecke der Textzeile, ST_TCOL = Farbe,
; ST_FSIZE = Punktgroesse. GrDrawText bekommt TY unveraendert
; (y = Oberkante der Glyphen, in den anderen Apps geprueft).
; Berkeley in ST_FSIZE Punkt und Textfarbe ST_TCOL einstellen; vor jedem
; Textstueck aufgerufen, damit keine Routine sich auf eine von der vorigen
; hinterlassene Schrift verlassen muss.
set_text_font:
 push ax
 push cx
 push dx
 push di
 mov di,[ST_GSTATE]
 mov cx,FONT_BERKELEY
 xor dh,dh
 mov dl,[ST_FSIZE]
 xor ah,ah
 KCALL 366                       ; GrSetFont
 xor ah,ah
 mov al,[ST_TCOL]
 mov di,[ST_GSTATE]
 KCALL 359                       ; GrSetTextColor
 pop di
 pop dx
 pop cx
 pop ax
 ret

; Zeichenbreite in Prozent der Punktgroesse (Serifenschrift-Schaetzung,
; Gross-/Kleinbuchstaben, Umlaute, Ziffern, Satzzeichen).
; Geschaetzte Zeichenbreite in Prozent der Punktgroesse. Die Tabellen
; width_caps/width_lower und die Satzzeichen-Werte sind
; Erfahrungs-/Schaetzwerte ohne vermessene Quelle (keine Font-Metrik im
; SDK); pct_to_px korrigiert pauschal.
char_width_pct:                   ; AL = Zeichen -> AX = Prozent
 push bx
 cmp al,'A'
 jb .not_caps
 cmp al,'Z'
 ja .not_caps
 sub al,'A'
 xor bh,bh
 mov bl,al
 mov al,[cs:width_caps+bx]
 xor ah,ah
 pop bx
 ret
.not_caps:
 cmp al,'a'
 jb .not_lower
 cmp al,'z'
 ja .not_lower
 sub al,'a'
 xor bh,bh
 mov bl,al
 mov al,[cs:width_lower+bx]
 xor ah,ah
 pop bx
 ret
.not_lower:
 cmp al,'0'
 jb .punct
 cmp al,'9'
 ja .punct
 mov ax,50
 pop bx
 ret
.punct:
 cmp al,' '
 je .w25
 cmp al,'.'
 je .w25
 cmp al,','
 je .w25
 cmp al,':'
 je .w28
 cmp al,';'
 je .w28
 cmp al,'/'
 je .w28
 cmp al,'-'
 je .w33
 cmp al,'!'
 je .w33
 cmp al,'?'
 je .w44
 cmp al,'('
 je .w33
 cmp al,')'
 je .w33
 cmp al,'+'
 je .w56
 cmp al,'<'
 je .w56
 cmp al,'>'
 je .w56
 cmp al,'='
 je .w56
 cmp al,0x8a                     ; ae
 je .w56
 cmp al,0x9a                     ; oe
 je .w56
 cmp al,0x9f                     ; ue
 je .w56
 cmp al,0x80                     ; Ae
 je .w67
 cmp al,0x85                     ; Oe
 je .w72
 cmp al,0x86                     ; Ue
 je .w72
 cmp al,0xa7                     ; sz
 je .w50
 mov ax,50
 pop bx
 ret
.w25:
 mov ax,25
 pop bx
 ret
.w28:
 mov ax,28
 pop bx
 ret
.w33:
 mov ax,33
 pop bx
 ret
.w44:
 mov ax,44
 pop bx
 ret
.w50:
 mov ax,50
 pop bx
 ret
.w56:
 mov ax,56
 pop bx
 ret
.w67:
 mov ax,67
 pop bx
 ret
.w72:
 mov ax,72
 pop bx
 ret

; Prozent-Summe -> Pixel: AX=Prozent -> AX=Pixel (inkl. 25% Korrektur,
; Berkeley ist deutlich breiter als die Schaetztabelle)
; Prozent-Summe in Pixel: Prozent mal Punktgroesse durch 100, plus ein
; Viertel als Korrektur, weil Berkeley breiter ist als die Schaetztabelle
; (gemessener Erfahrungswert, s. o.).
pct_to_px:
 push bx
 push cx
 push dx
 xor bh,bh
 mov bl,[ST_FSIZE]
 mul bx
 mov bx,100
 xor dx,dx
 div bx
 mov cx,ax
 mov bx,4
 xor dx,dx
 div bx
 add ax,cx
 pop dx
 pop cx
 pop bx
 ret

; Breite eines ASCIIZ-Textes im Codesegment: SI -> AX Pixel, SI bleibt
; Breite eines NUL-Textes im CS in Pixeln: Prozentwerte aller Zeichen
; summieren (CX), dann einmal in Pixel umrechnen.
text_width_cs:
 push bx
 push cx
 push dx
 push si
 xor cx,cx
.loop:
 mov al,[cs:si]
 test al,al
 jz .done
 inc si
 push cx
 call char_width_pct
 pop cx
 add cx,ax
 jmp .loop
.done:
 mov ax,cx
 call pct_to_px
 pop si
 pop dx
 pop cx
 pop bx
 ret

; Breite eines Pufferausschnitts: SI=Offset, CX=Laenge -> AX Pixel
; Wie text_width_cs, aber fuer einen Ausschnitt SI/CX in dem Segment
; ST_TXSEG (BUF3 oder Rezeptpuffer). DX sammelt die Prozent-Summe, weil CX
; als Schleifenzaehler dient.
text_width_buf:
 push bx
 push cx
 push dx
 push si
 push es
 mov es,[ST_TXSEG]
 xor dx,dx                       ; Prozent-Summe in DX (CX=Zaehler)
 test cx,cx
 jz .done
.loop:
 mov al,[es:si]
 inc si
 push cx
 push dx
 call char_width_pct
 pop dx
 pop cx
 add dx,ax
 loop .loop
.done:
 mov ax,dx
 call pct_to_px
 pop es
 pop si
 pop dx
 pop cx
 pop bx
 ret

; ASCIIZ-Text im Codesegment zeichnen: SI, Cursor rueckt vor
; CS-Text an ST_TX/ST_TY zeichnen (GrDrawText, CX=0 heisst NUL-terminiert)
; und ST_TX um die geschaetzte Breite weiterruecken, damit Folgetext direkt
; anschliesst.
text_str:
 push si
 push di
 call text_width_cs
 push ax
 call set_text_font
 mov bx,[ST_TY]
 add bx,[ST_ORGY]
 mov ax,[ST_TX]
 add ax,[ST_ORGX]
 xor cx,cx                       ; CX=0: NUL-terminiert
 mov di,[ST_GSTATE]
 push ds
 push cs
 pop ds
 KCALL 330                       ; GrDrawText
 pop ds
 pop ax
 add [ST_TX],ax
 pop di
 pop si
 ret

; Pufferausschnitt zeichnen: SI=Offset im Puffer, CX=Laenge (>0)
; Pufferausschnitt SI/CX aus ST_TXSEG zeichnen; gleiche Cursor-Logik wie
; text_str.
text_buf:
 push si
 push di
 push cx
 call text_width_buf
 push ax
 call set_text_font
 mov bx,[ST_TY]
 add bx,[ST_ORGY]
 mov ax,[ST_TX]
 add ax,[ST_ORGX]
 pop dx                          ; geschaetzte Breite
 pop cx                          ; Laenge
 push dx
 mov di,[ST_GSTATE]
 push ds
 mov ds,[ST_TXSEG]
 KCALL 330                       ; GrDrawText DS:SI, CX=Laenge
 pop ds
 pop ax
 add [ST_TX],ax
 pop di
 pop si
 ret

; ASCIIZ-Text im Puffer zeichnen: SI=Offset
; NUL-Text im Puffer zeichnen: erst Laenge suchen (hoechstens 200 Zeichen
; als Schutz gegen fehlende Terminierung), dann an text_buf uebergeben.
text_bufz:
 push si
 push cx
 push es
 mov es,[ST_TXSEG]
 xor cx,cx
.len:
 mov bx,si
 add bx,cx
 cmp byte [es:bx],0
 je .have
 inc cx
 cmp cx,200
 jb .len
.have:
 pop es
 test cx,cx
 jz .empty
 call text_buf
.empty:
 pop cx
 pop si
 ret

; Einzelnes Zeichen AL zeichnen: Das Zeichen plus NUL liegt kurz auf dem
; Stack, DS zeigt dafuer auf SS, so braucht es keinen eigenen Ein-Zeichen-
; Puffer. Cursor rueckt wie sonst.
text_char:                        ; AL = einzelnes Zeichen
 push bp
 mov bp,sp
 xor ah,ah
 push ax                         ; Zeichen + NUL auf dem Stack
 push si
 push di
 call char_width_pct
 call pct_to_px
 push ax
 call set_text_font
 mov bx,[ST_TY]
 add bx,[ST_ORGY]
 mov ax,[ST_TX]
 add ax,[ST_ORGX]
 xor cx,cx
 lea si,[bp-2]
 mov di,[ST_GSTATE]
 push ds
 push ss
 pop ds
 KCALL 330
 pop ds
 pop ax
 add [ST_TX],ax
 pop di
 pop si
 add sp,2
 pop bp
 ret

; Zahl AX dezimal ohne fuehrende Nullen: wiederholt durch 10 teilen, Reste
; (Ziffern rueckwaerts) auf den Stack legen, dann in richtiger Reihenfolge
; als Zeichen ausgeben.
text_num:                         ; AX = Zahl dezimal ohne fuehrende Nullen
 push bx
 push cx
 push dx
 xor cx,cx
 mov bx,10
.div:
 xor dx,dx
 div bx
 push dx
 inc cx
 test ax,ax
 jnz .div
.out:
 pop ax
 add al,'0'
 push cx
 call text_char
 pop cx
 loop .out
 pop dx
 pop cx
 pop bx
 ret

; ---------------------------------------------------------------- Vers-Umbruch
; wrap_verse: Vers (ST_WV_PTR/ST_WV_LEN im Puffer) auf Zeilen mit
; Kapazitaet ST_WV_CAP (Prozent) umbrechen. ST_WV_DRAW=0: nur zaehlen,
; Rueckgabe AX=Zeilen. ST_WV_DRAW=1: ab ST_WV_X/ST_WV_Y zeichnen,
; hoechstens ST_WV_MAX Zeilen, Rueckgabe AX=gezeichnete Zeilen.
; Wortweiser Umbruch; zu lange Woerter werden zeichenweise getrennt.

; ---------------------------------------------------------- Status/Eingabe
; Statustext (CS, SI) in den Statuspuffer kopieren, auf 120 Zeichen begrenzt
; und immer NUL-terminiert. draw_bottom zeigt ihn statt des Modus-Hinweises,
; solange er nicht leer ist; ST_STATUSCOL setzt der Aufrufer (rot bei
; Fehlern).
set_status:
 push si
 push di
 push es
 mov es,[ST_BUF3]
 mov di,SCR_STATUS
.copy:
 cmp di,SCR_STATUS+120
 jae .term
 mov al,[cs:si]
 mov [es:di],al
 inc si
 inc di
 test al,al
 jnz .copy
 jmp .out
.term:
 mov byte [es:di],0
.out:
 pop es
 pop di
 pop si
 ret
status_clear:
 push es
 mov es,[ST_BUF3]
 mov byte [es:SCR_STATUS],0
 pop es
 mov byte [ST_STATUSCOL],COL_BLACK
 ret
input_clear:
 mov word [ST_INLEN],0
 push es
 mov es,[ST_BUF3]
 mov byte [es:SCR_INPUT],0
 pop es
 ret

; ---------------------------------------------------------- Eintraege
; Eingebauter Eintrag AX -> ST_ESEG/ST_EOFF (Tabellenoffset)
; Eingebauten Eintrag AX in der Tabelle finden: Die ersten ENTRY_COUNT1
; Eintraege liegen in BUF1, der Rest in BUF2; je Eintrag 10 Byte ab Offset
; 1008h (hinter dem Dateikopf).
entry_locate:
 push ax
 push bx
 cmp ax,ENTRY_COUNT1
 jae .second
 mov bx,[ST_BUF1]
 mov [ST_ESEG],bx
 mov bx,10
 mul bx
 add ax,0x1008
 mov [ST_EOFF],ax
 pop bx
 pop ax
 ret
.second:
 sub ax,ENTRY_COUNT1
 mov bx,[ST_BUF2]
 mov [ST_ESEG],bx
 mov bx,10
 mul bx
 add ax,0x1008
 mov [ST_EOFF],ax
 pop bx
 pop ax
 ret

; Kategorie eines eingebauten Eintrags AX -> AL
; Kategorie-Byte eines eingebauten Eintrags lesen (Offset +8 im
; Tabelleneintrag), fuer Listenaufbau und Zaehlen.
entry_cat:
 push bx
 push es
 call entry_locate
 mov es,[ST_ESEG]
 mov bx,[ST_EOFF]
 mov al,[es:bx+8]
 pop es
 pop bx
 ret

; Listenindex SCR_LIST mit Eintraegen der Kategorie ST_CAT fuellen.
; Kodierung: eingebaut = Index, eigen = 8000h+Index.
; Anzeigeliste fuer Kategorie ST_CAT in SCR_LIST fuellen. Kodierung je Wort:
; eingebaut = Index, eigen = 8000h+Index, so passen beide Quellen in eine
; Liste und open_detail/ draw_list unterscheiden nur am obersten Bit.
; Ablauf: erst eingebaute Eintraege der Kategorie (ausser bei CAT_EIGENE),
; dann eigene Rezepte, deren Kategorie-Ziffer passt (bei CAT_EIGENE alle).
; Hoechstens 120 Eintraege (Schutzwert; SCR_LIST hat bis zum naechsten
; Scratch Platz).
build_list:
 push ax
 push bx
 push cx
 push si
 push di
 push es
 mov es,[ST_BUF3]
 xor di,di                       ; Anzahl
 xor bx,bx                       ; eingebauter Index
.builtin_loop:
 cmp bx,ENTRY_COUNT
 jae .own_part
 cmp byte [ST_CAT],CAT_EIGENE
 je .next_builtin
 mov ax,bx
 call entry_cat
 cmp al,[ST_CAT]
 jne .next_builtin
 mov si,di
 add si,si
 add si,SCR_LIST
 mov [es:si],bx
 inc di
.next_builtin:
 inc bx
 jmp .builtin_loop
.own_part:
 cmp byte [ST_CAT],9
 jae .check_eigene
 jmp .own_loop_init
.check_eigene:
 cmp byte [ST_CAT],CAT_EIGENE
 jne .done
.own_loop_init:
 xor bx,bx
; Eigene Rezepte durchsehen: Feld 0 (Ziffer 1..9) lesen und mit der
; Kategorie vergleichen; Treffer mit 8000h-Markierung anhaengen.
.own_loop:
 cmp bx,[ST_OWNCOUNT]
 jae .done
 cmp byte [ST_CAT],CAT_EIGENE
 je .add_own
 mov ax,bx
 push bx
 xor bl,bl
 call own_field                  ; Feld 0 Kategorie-Ziffer
 pop bx
 jc .next_own
 push es
 mov es,[ST_BUF3]
 mov al,[es:si]
 pop es
 sub al,'1'
 cmp al,[ST_CAT]
 jne .next_own
.add_own:
 mov si,di
 add si,si
 add si,SCR_LIST
 mov ax,bx
 or ax,0x8000
 mov [es:si],ax
 inc di
.next_own:
 inc bx
 cmp di,120
 jb .own_loop
.done:
 mov [ST_LISTCOUNT],di
 mov word [ST_SEL],0
 mov word [ST_TOP],0
 pop es
 pop di
 pop si
 pop cx
 pop bx
 pop ax
 ret

build_home_list:
 mov word [ST_LISTCOUNT],13
 mov word [ST_SEL],0
 mov word [ST_TOP],0
 ret

; Anzahl Eintraege einer Kategorie AL -> AX (fuer Startseite)
; Eintraege einer Kategorie AL zaehlen (Anzahl in Klammern auf der
; Startseite): eingebaute plus eigene mit passender Ziffer.
cat_count:
 push bx
 push cx
 push dx
 mov cl,al
 xor dx,dx
 xor bx,bx
.loop:
 cmp bx,ENTRY_COUNT
 jae .own
 mov ax,bx
 push cx
 push dx
 call entry_cat
 pop dx
 pop cx
 cmp al,cl
 jne .next
 inc dx
.next:
 inc bx
 jmp .loop
.own:
 cmp cl,9
 jae .done
 xor bx,bx
.own_loop:
 cmp bx,[ST_OWNCOUNT]
 jae .done
 mov ax,bx
 push bx
 push cx
 push dx
 xor bl,bl
 call own_field
 pop dx
 pop cx
 pop bx
 jc .own_next
 push es
 mov es,[ST_BUF3]
 mov al,[es:si]
 pop es
 sub al,'1'
 cmp al,cl
 jne .own_next
 inc dx
.own_next:
 inc bx
 jmp .own_loop
.done:
 mov ax,dx
 pop dx
 pop cx
 pop bx
 ret

; ---------------------------------------------------------- Zeilenumbruch
; Absatz (ST_WV_PTR/LEN in BUF3) wortweise umbrechen.
; ST_WV_DRAW=1 zeichnet ab ST_WV_X/Y, erste ST_WV_SKIP Zeilen
; werden uebersprungen, hoechstens ST_WV_MAX Zeilen gezeichnet.
; Rueckgabe AX=Zeilen gesamt.
; Absatz wortweise umbrechen (Kern des Rezepttexts). Eingaben stehen in
; ST_WV_*: Pufferposition/-laenge in BUF3, Kapazitaet ST_WV_CAP in Prozent,
; Zeichnen ja/nein, Startposition, zu ueberspringende und hoechstens zu
; zeichnende Zeilen. Lokale Variablen auf dem Stack: [bp-2] Leseposition,
; [bp-4] Zeilenzahl, [bp-6] laufende Zeilenbreite in Prozent, [bp-8]/[bp-10]
; Zeilenanfang/-ende, [bp-12]/[bp-14] Wort-anfang/-ende, [bp-16] Wortbreite,
; [bp-18] gezeichnete Zeilen, [bp-20] Absatzende, [bp-22] Zeilennummer im
; Absatz.
wrap_para:
 push bp
 mov bp,sp
 sub sp,24
 ; -2 i, -4 Zeilen, -6 Breite, -8 Zeilenanfang, -10 Zeilenende
 ; -12 Wortanfang, -14 Wortende, -16 Wortbreite, -18 gezeichnet
 ; -20 Absatzende, -22 Zeilennummer gesamt
 push bx
 push cx
 push dx
 push si
 push di
 push es
 mov es,[ST_BUF3]
 mov ax,[ST_BUF3]
 mov [ST_TXSEG],ax
 mov word [bp-2],0
 mov word [bp-4],1
 mov word [bp-6],0
 mov word [bp-18],0
 mov word [bp-22],0
 mov ax,[ST_WV_PTR]
 mov [bp-8],ax
 mov [bp-10],ax
 add ax,[ST_WV_LEN]
 mov [bp-20],ax
 cmp word [ST_WV_LEN],0
 jne .word_loop
 call wrap_emit_line             ; Leerzeile
 jmp .finish
; Wortschleife: Leerzeichen zwischen Woertern ueberspringen, dann ein Wort
; abtasten und seine Prozentbreite summieren. Passt das Wort (plus 25
; Prozent fuer das Trenn-Leerzeichen, Schaetzwert wie in char_width_pct)
; nicht mehr in die Zeile, wird die Zeile ausgegeben und das Wort beginnt
; neu.
.word_loop:
 mov si,[ST_WV_PTR]
 add si,[bp-2]
 cmp si,[bp-20]
 jae .finish
 cmp byte [es:si],' '
 jne .word_start
 inc word [bp-2]
 jmp .word_loop
.word_start:
 mov ax,[ST_WV_PTR]
 add ax,[bp-2]
 mov [bp-12],ax
 mov word [bp-16],0
.scan_word:
 mov si,[ST_WV_PTR]
 add si,[bp-2]
 cmp si,[bp-20]
 jae .word_done
 mov al,[es:si]
 cmp al,' '
 je .word_done
 call char_width_pct
 add [bp-16],ax
 inc word [bp-2]
 jmp .scan_word
.word_done:
 mov ax,[ST_WV_PTR]
 add ax,[bp-2]
 mov [bp-14],ax
 mov ax,[bp-6]
 test ax,ax
 jz .no_space
 add ax,25
.no_space:
 add ax,[bp-16]
 cmp ax,[ST_WV_CAP]
 jbe .fits
 cmp word [bp-6],0
 je .long_word
 call wrap_emit_line
 inc word [bp-4]
 mov word [bp-6],0
 mov ax,[bp-12]
 mov [bp-8],ax
 mov [bp-10],ax
; Wort laenger als eine ganze Zeile: zeichenweise so viel abtrennen, wie in
; die Kapazitaet passt (mindestens ein Zeichen, sonst bliebe die Schleife
; stehen), Teilzeile ausgeben, Restbreite neu messen und erneut pruefen.
.long_word:
 mov ax,[bp-16]
 cmp ax,[ST_WV_CAP]
 jbe .fits
 mov si,[bp-12]
 xor dx,dx
.part_scan:
 cmp si,[bp-14]
 jae .part_done
 mov al,[es:si]
 call char_width_pct
 add dx,ax
 cmp dx,[ST_WV_CAP]
 ja .part_done
 inc si
 jmp .part_scan
.part_done:
 cmp si,[bp-12]
 ja .part_ok
 inc si
.part_ok:
 push si
 mov ax,[bp-12]
 mov [bp-8],ax
 mov [bp-10],si
 call wrap_emit_line
 inc word [bp-4]
 pop si
 mov [bp-12],si
 xor dx,dx
.rest_scan:
 cmp si,[bp-14]
 jae .rest_done
 mov al,[es:si]
 call char_width_pct
 add dx,ax
 inc si
 jmp .rest_scan
.rest_done:
 mov [bp-16],dx
 mov ax,[bp-12]
 mov [bp-8],ax
 mov [bp-10],ax
 mov word [bp-6],0
 jmp .long_word
; Wort passt: an die laufende Zeile anhaengen (Breite und Zeilenende
; fortschreiben) und mit dem naechsten Wort weiter. Am Absatzende wird die
; letzte offene Zeile noch ausgegeben.
.fits:
 cmp word [bp-6],0
 je .first_in_line
 add word [bp-6],25
 jmp .add_word
.first_in_line:
 mov ax,[bp-12]
 mov [bp-8],ax
.add_word:
 mov ax,[bp-16]
 add [bp-6],ax
 mov ax,[bp-14]
 mov [bp-10],ax
 jmp .word_loop
.finish:
 cmp word [bp-6],0
 je .count
 call wrap_emit_line
.count:
 mov ax,[bp-4]
 pop es
 pop di
 pop si
 pop dx
 pop cx
 pop bx
 add sp,24
 pop bp
 ret

; Eine fertige Zeile ausgeben oder nur zaehlen. Gezeichnet wird nur, wenn
; ST_WV_DRAW gesetzt ist, die globale Zeile (ST_T6 Zeilen vor dem Absatz
; plus [bp-22]) nicht mehr im Uebersprung-Bereich liegt und ST_WV_MAX nicht
; erreicht ist. Y ergibt sich aus gezeichneten Zeilen mal Zeilenhoehe.
wrap_emit_line:
 push ax
 push bx
 push cx
 push si
 cmp byte [ST_WV_DRAW],0
 je .done
 mov ax,[bp-22]                  ; Zeilennummer in diesem Absatz
 ; globale Zeile = ST_T6 (vor Absatz) + [bp-22]; Vergleich mit Skip
 add ax,[ST_T6]
 cmp ax,[ST_WV_SKIP]
 jb .done
 mov ax,[bp-18]
 xor bh,bh
 mov bl,[ST_WV_MAX]
 cmp ax,bx
 jae .done
 mov ax,[ST_WV_X]
 mov [ST_TX],ax
 mov ax,[bp-18]
 mov bx,[ST_LH]
 mul bx
 add ax,[ST_WV_Y]
 mov [ST_TY],ax
 mov si,[bp-8]
 mov cx,[bp-10]
 sub cx,si
 jz .skip_draw
 call text_buf
.skip_draw:
 inc word [bp-18]
.done:
 inc word [bp-22]
 pop si
 pop cx
 pop bx
 pop ax
 ret

; Kapazitaet Prozent aus Pixelbreite AX -> ST_WV_CAP (GeoBibel-Formel)
; Zeilenkapazitaet in Prozent aus der Pixelbreite AX: (Breite-30) mal 58
; durch Punktgroesse, geklemmt auf 900..5200 Prozent. Die 30 Pixel sind
; linker/rechter Rand, die Klemmwerte sind Schutzwerte fuer extreme Fenster;
; zur 58 steht die Messung im Kommentar unten.
compute_cap:
 push bx
 push cx
 push dx
 sub ax,30
 jnc .pos
 mov ax,60
.pos:
 ; Faktor 58 statt 68 (1.2): Mit der kleineren Schrift
 ; ab 1.3 lief der Rezepttext im maximierten Fenster
 ; rechts unter den Rollbalken (in Basebox gemessen:
 ; Zeile 613 px breit bei 632 px Ansicht, nur 5 px Rand).
 ; Berkeley ist bei 10-12 Punkt relativ breiter, als die
 ; Schaetztabelle annimmt, und der Umbruch laesst das
 ; letzte Wort noch ueber die Kapazitaet hinaus zu;
 ; 58 laesst dafuer Reserve und gibt wieder Rand.
 mov bx,58
 mul bx                          ; DX:AX
 xor bh,bh
 mov bl,[ST_BODYFS]
 div bx
 cmp ax,900
 jae .lo_ok
 mov ax,900
.lo_ok:
 cmp ax,5200
 jbe .hi_ok
 mov ax,5200
.hi_ok:
 mov [ST_WV_CAP],ax
 pop dx
 pop cx
 pop bx
 ret

; ---------------------------------------------------------- Detail aufbauen
; Ziel: DET_OFF Titel, +128 Info, +256 Text (alle NUL-terminiert)
; NUL-Text aus Segment AX:SI nach BUF3:DI kopieren, hoechstens CX Zeichen,
; immer NUL-terminiert.
copy_str_to:                      ; AX=Quellsegment, SI=Quelle, DI=Ziel BUF3, CX=max
 push bx
 push si
 push di
 push es
 push ds
 mov bx,[ST_BUF3]
 mov ds,ax
 mov es,bx
 xor bx,bx
.loop:
 cmp bx,cx
 jae .term
 mov al,[si+bx]
 test al,al
 jz .term
 mov [es:di+bx],al
 inc bx
 jmp .loop
.term:
 mov byte [es:di+bx],0
 pop ds
 pop es
 pop di
 pop si
 pop bx
 ret

; Zeichen AL an den wachsenden Text bei ST_TMP anhaengen. Harte Grenze
; DET_OFF+0F00h: darueber wird still verworfen statt in den naechsten
; Scratch-Bereich zu schreiben.
append_char:                      ; AL an ST_TMP anhaengen (Grenze DET+0xF00)
 push bx
 push es
 mov bx,[ST_TMP]
 cmp bx,DET_OFF+0xf00
 jae .done
 mov es,[ST_BUF3]
 mov [es:bx],al
 inc bx
 mov [ST_TMP],bx
.done:
 pop es
 pop bx
 ret

append_cs:                        ; SI=CS-Text
 push ax
 push si
.loop:
 mov al,[cs:si]
 test al,al
 jz .done
 call append_char
 inc si
 jmp .loop
.done:
 pop si
 pop ax
 ret

append_buf:                       ; SI=Offset BUF3, CX=Laenge
 push ax
 push cx
 push si
 push es
 mov es,[ST_BUF3]
 test cx,cx
 jz .done
.loop:
 mov al,[es:si]
 call append_char
 inc si
 loop .loop
.done:
 pop es
 pop si
 pop cx
 pop ax
 ret

; Semikolon-Liste als Zeilen anhaengen: SI/CX in BUF3, BL=1 mit "- ",
; BL=2 nummeriert "1. ", "2. " ...
; Semikolon-Liste (Zutaten/Schritte) als einzelne Zeilen an ST_TMP
; anhaengen: BL=1 mit "- " davor, BL=2 nummeriert "1. ", "2. " ... Leere
; Eintraege (doppeltes Semikolon) werden uebersprungen, fuehrende
; Leerzeichen abgeschnitten.
append_semi_list:
 push bp
 mov bp,sp
 sub sp,8                        ; -2 Ende, -4 Nummer, -6 Modus, -8 Anfang
 mov ax,si
 add ax,cx
 mov [bp-2],ax
 mov word [bp-4],1
 xor bh,bh
 mov [bp-6],bx
 push bx
 push cx
 push dx
 push si
 push di
 push es
 mov es,[ST_BUF3]
.item_loop:
 ; Leerzeichen am Anfang ueberspringen
.skip_sp:
 cmp si,[bp-2]
 jae .done
 cmp byte [es:si],' '
 jne .item_start
 inc si
 jmp .skip_sp
.item_start:
 mov [bp-8],si
.scan:
 cmp si,[bp-2]
 jae .item_end
 cmp byte [es:si],';'
 je .item_end
 inc si
 jmp .scan
.item_end:
 mov cx,si
 sub cx,[bp-8]
 jz .next_item
 cmp word [bp-6],1
 jne .numbered
 push si
 push cx
 mov si,str_dash
 call append_cs
 pop cx
 pop si
 jmp .emit
.numbered:
 push si
 push cx
 mov ax,[bp-4]
 ; Zahl als Text anhaengen (1..99)
 cmp ax,10
 jb .one_digit
 push ax
 mov bx,10
 xor dx,dx
 div bx
 add al,'0'
 call append_char
 mov ax,dx
 add al,'0'
 call append_char
 pop ax
 jmp .num_done
.one_digit:
 add al,'0'
 call append_char
.num_done:
 mov si,str_dot_space
 call append_cs
 pop cx
 pop si
.emit:
 push si
 mov si,[bp-8]
 call append_buf
 pop si
 mov al,10
 call append_char
 inc word [bp-4]
.next_item:
 cmp si,[bp-2]
 jae .done
 inc si                          ; ';' ueberspringen
 jmp .item_loop
.done:
 pop es
 pop di
 pop si
 pop dx
 pop cx
 pop bx
 add sp,8
 pop bp
 ret

; Detail fuer ST_DETAIL (kodiert) aufbauen
; Detailansicht fuer ST_DETAIL (kodiert wie in der Liste) aufbauen: Titel
; nach DET_OFF, Info nach +128, Text nach +256, alles NUL-terminiert in
; BUF3. Eingebaut werden die drei Texte aus dem Rezeptpuffer kopiert (Text
; enthaelt Zutaten und Zubereitung schon fertig formatiert). Eigen wird aus
; den Feldern zusammengesetzt: Zutaten als "- "-Liste, Schritte nummeriert,
; Tipp nur wenn vorhanden.
build_detail:
 push ax
 push bx
 push cx
 push si
 push di
 push es
 mov ax,[ST_DETAIL]
 test ax,0x8000
 jnz .own
 ; eingebaut
 call entry_locate
 mov es,[ST_ESEG]
 mov bx,[ST_EOFF]
 mov si,[es:bx]
 add si,0x1000
 mov ax,[ST_ESEG]
 mov di,DET_OFF
 mov cx,120
 call copy_str_to
 mov es,[ST_ESEG]
 mov bx,[ST_EOFF]
 mov si,[es:bx+2]
 add si,0x1000
 mov ax,[ST_ESEG]
 mov di,DET_OFF+128
 mov cx,120
 call copy_str_to
 mov es,[ST_ESEG]
 mov bx,[ST_EOFF]
 mov si,[es:bx+4]
 add si,0x1000
 mov ax,[ST_ESEG]
 mov di,DET_OFF+256
 mov cx,0xd00
 call copy_str_to
 jmp .finish
.own:
 and ax,0x7fff
 mov [ST_T5],ax
 mov bl,1
 call own_field
 jc .fail
 mov di,DET_OFF
 call copy_field_to
 mov ax,[ST_T5]
 mov bl,2
 call own_field
 jc .fail
 mov di,DET_OFF+128
 call copy_field_to
 mov word [ST_TMP],DET_OFF+256
 mov si,str_zutaten
 call append_cs
 mov ax,[ST_T5]
 mov bl,3
 call own_field
 jc .fail
 mov bl,1
 call append_semi_list
 mov al,10
 call append_char
 mov si,str_zubereitung
 call append_cs
 mov ax,[ST_T5]
 mov bl,4
 call own_field
 jc .fail
 mov bl,2
 call append_semi_list
 mov ax,[ST_T5]
 mov bl,5
 call own_field
 jc .no_tipp
 test cx,cx
 jz .no_tipp
 push si
 push cx
 mov al,10
 call append_char
 mov si,str_tipp
 call append_cs
 pop cx
 pop si
 call append_buf
 mov al,10
 call append_char
.no_tipp:
 mov es,[ST_BUF3]
 mov bx,[ST_TMP]
 mov byte [es:bx],0
.finish:
 ; Textlaenge ermitteln
 mov es,[ST_BUF3]
 mov si,DET_OFF+256
 xor cx,cx
.len_loop:
 cmp byte [es:si],0
 je .len_done
 inc si
 inc cx
 cmp cx,0xd00
 jb .len_loop
.len_done:
 mov [ST_DETLEN],cx
 clc
 jmp .out
.fail:
 stc
.out:
 pop es
 pop di
 pop si
 pop cx
 pop bx
 pop ax
 ret

copy_field_to:                    ; SI/CX Feld BUF3 -> DI Ziel BUF3 (max 120)
 push ax
 push bx
 push es
 mov es,[ST_BUF3]
 xor bx,bx
.loop:
 cmp bx,cx
 jae .term
 cmp bx,120
 jae .term
 mov al,[es:si+bx]
 mov [es:di+bx],al
 inc bx
 jmp .loop
.term:
 mov byte [es:di+bx],0
 pop es
 pop bx
 pop ax
 ret

; Eintrag AX oeffnen: Detail aufbauen, erst bei Erfolg in MODE_DETAIL
; wechseln und von oben zeigen (ST_TOPREQ=1 meldet der View den
; Moduswechsel).
open_detail:                      ; AX=kodierter Index
 mov [ST_DETAIL],ax
 mov byte [ST_TOPREQ],1
 mov word [ST_TOP],0
 call build_detail
 jc .fail
 mov byte [ST_MODE],MODE_DETAIL
 call status_clear
 ret
.fail:
 mov si,str_err_detail
 call set_status
 mov byte [ST_STATUSCOL],COL_RED
 ret

; ---------------------------------------------------------- Zeichnen
; Gesamtes Bild zeichnen. Zuerst Fenstermasse und View-Ursprung echt messen
; (GrGetWinBounds): CX/DX minus Ursprung ist die sichtbare Groesse;
; unplausible Werte (unter 200x160 oder riesig) fallen auf 640x460 zurueck
; (Startannahme). Danach Schrift-/Zeilenmasse aus der Breite ableiten (s.
; u.), Scrollzustand mit der View abgleichen, Inhalt je Modus zeichnen,
; Titel- und Fusszone fest darueberlegen, Rahmen ziehen und der View die
; Dokumenthoehe melden.
draw_all:
 ; Wiedereintritt abwehren: scroll_to (Aufruf) kann mitten im
 ; Zeichnen ein Expose ausloesen.
 test byte [ST_TOPREQ],0x80
 jnz .reentered
 or byte [ST_TOPREQ],0x80
 mov ax,[ST_BUF3]
 mov [ST_TXSEG],ax
 mov di,[ST_GSTATE]
 KCALL 440                       ; GrGetWinBounds: AX,BX = Ursprung
 mov [ST_ORGX],ax                ; (Scrollposition der GenView)
 mov [ST_ORGY],bx
 sub cx,ax
 sub dx,bx
 cmp cx,200
 jb .fallback_w
 cmp cx,2048
 ja .fallback_w
 mov [ST_W],cx
 jmp .width_ok
.fallback_w:
 mov word [ST_W],640
.width_ok:
 cmp dx,160
 jb .fallback_h
 cmp dx,1536
 ja .fallback_h
 mov [ST_H],dx
 jmp .height_ok
.fallback_h:
 mov word [ST_H],460
.height_ok:
 ; Punktgroesse nach Fensterbreite: seit 1.3 eine Stufe
 ; kleiner als 1.2 (11/12/14/15 -> 10/11/12/14), weil
 ; Johannes die Schrift etwas zu gross fand. Die Schwellen
 ; 400/520/760 bleiben wie in 1.2, damit es bei jeder
 ; Fensterbreite genau eine Stufe kleiner wird (die
 ; Backbuch-Schwellen 360/520/900 wuerden Start- und
 ; maximiertes Fenster hier um zwei Stufen verkleinern).
 ; Alle Layout-Masse (Zeilenhoehe LH=BODY+6 statt +8,
 ; Titelzone, sichtbare Zeilen ROWS, Umbruch, Klickziele,
 ; Auswahlbalken) rechnen aus BODYFS, darum passen sich
 ; Liste/Rezept/Einkauf/Editor/Suche automatisch an und
 ; es sind mehr Zeilen sichtbar. Titel = BODY+5 bleibt
 ; relativ groesser, Status = BODY-1 (mind. 9). Menue-/
 ; Knopftexte sind Systemschrift des UI-Stils und bleiben
 ; unveraendert, die Infobox behaelt ihre festen Groessen.
 mov byte [ST_BODYFS],10
 cmp word [ST_W],400
 jb .fs_done
 mov byte [ST_BODYFS],11
 cmp word [ST_W],520
 jb .fs_done
 mov byte [ST_BODYFS],12
 cmp word [ST_W],760
 jb .fs_done
 mov byte [ST_BODYFS],14
 ; 1.4.3 bildschirmfuellend: Berkeley gibt es als Bitmap
 ; in 9/10/12/14/18 Punkt; erst ab grosser Flaeche
 ; (920x540, z. B. maximiert auf 1024er-Flaeche;
 ; Startfenster 70% bleibt darunter) die 18er-Stufe,
 ; damit Start- und kleine Fenster wie bisher aussehen.
 cmp word [ST_W],920
 jb .fs_done
 cmp word [ST_H],540
 jb .fs_done
 mov byte [ST_BODYFS],18
.fs_done:
 cmp word [ST_H],300
 jae .fs_ok
 cmp byte [ST_BODYFS],10
 jbe .fs_ok
 dec byte [ST_BODYFS]
.fs_ok:
 cmp byte [ST_BODYFS],9
 jae .lo_ok
 mov byte [ST_BODYFS],9
.lo_ok:
 cmp byte [ST_BODYFS],18
 jbe .hi_ok
 mov byte [ST_BODYFS],18
.hi_ok:
 mov al,[ST_BODYFS]
 mov [ST_FSIZE],al
 xor ah,ah
 add ax,6
 mov [ST_LH],ax                  ; Zeilenhoehe (1.2: BODY+8)
 mov ax,[ST_BODYFS]
 xor ah,ah
 add ax,17
 mov [ST_TEXTY],ax
 mov ax,[ST_H]
 sub ax,62
 mov [ST_TEXTBOT],ax
 mov ax,[ST_TEXTBOT]
 sub ax,[ST_TEXTY]
 xor dx,dx
 div word [ST_LH]
 test ax,ax
 jnz .rows_ok
 mov ax,1
.rows_ok:
 cmp ax,40
 jbe .rows_cap
 mov ax,40
.rows_cap:
 cmp ax,2
 jb .rows_store
 dec ax
.rows_store:
 mov [ST_ROWS],al
 cmp byte [ST_DATOK],0
 jne .error_screen
 ; Top/FRAC bestimmen: Rollbalken-Sync oder Auswahl gilt.
 mov al,[ST_TOPREQ]
 and al,0x7f
 cmp al,1
 je .keep_way
 cmp al,2
 je .keep_way
 ; Nur synchronisieren, wenn sich der View-Ursprung wirklich
 ; geaendert hat (Rollbalken/Bild-Tasten). Pfeil-Blaettern
 ; aendert nur ST_TOP; ein Expose darf das nicht zuruecksetzen
 ; (die Origin-Nachricht 0x4212 wirkt in GeoWorks 1 nicht,
 ; in Basebox geprueft: Auswahl verschwand unter dem Rand).
 mov ax,[ST_ORGY]
 cmp ax,[ST_PREVORG]
 je .paint                       ; ST_TOP/FRAC gelten weiter
 mov [ST_PREVORG],ax
 cmp word [ST_ORGY],10000
 ja .org_zero
 mov ax,[ST_ORGY]
 xor dx,dx
 div word [ST_LH]
 mov [ST_TOP],ax
 mov [ST_FRAC],dx
 call clamp_top                  ; nie hinter den Inhalt
 jmp .paint
.org_zero:
 mov word [ST_TOP],0
 mov word [ST_FRAC],0
 jmp .paint
.keep_way:
 mov word [ST_FRAC],0
 call desired_top                ; ST_TOP so, dass Auswahl sichtbar
 mov ax,[ST_ORGY]
 mov [ST_PREVORG],ax
; Weisser Grund ueber die ganze Ansicht, dann die zum Modus gehoerende
; Zeichenroutine.
.paint:
 mov al,COL_WHITE
 call set_color
 xor ax,ax
 xor bx,bx
 mov cx,[ST_W]
 mov dx,[ST_H]
 call fill_rect
 cmp byte [ST_MODE],MODE_HOME
 je .home
 cmp byte [ST_MODE],MODE_LIST
 je .list
 cmp byte [ST_MODE],MODE_DETAIL
 je .detail
 cmp byte [ST_MODE],MODE_SHOP
 je .shop
 cmp byte [ST_MODE],MODE_EDIT
 je .edit
 call draw_detail_body
 jmp .overlays
.home:
 call draw_home
 jmp .overlays
.list:
 call draw_list
 jmp .overlays
.detail:
 call draw_detail
 jmp .overlays
.shop:
 call draw_shop
 jmp .overlays
.edit:
 call draw_edit
; Feste Zonen: Titel oben und Status/Eingabe unten bekommen erst weissen
; Grund, damit gescrollter Inhalt nicht durchscheint, dann ihren Text.
; Rahmen 2 Pixel eingerueckt.
.overlays:
 ; Feste Ueberlagerungen mit weissem Grund ueber dem Inhalt
 mov al,COL_WHITE
 call set_color
 xor ax,ax
 xor bx,bx
 mov cx,[ST_W]
 mov dx,[ST_TEXTY]
 call fill_rect
 call draw_title
 mov al,COL_WHITE
 call set_color
 xor ax,ax
 mov bx,[ST_H]
 sub bx,62
 mov cx,[ST_W]
 mov dx,62
 call fill_rect
 call draw_bottom
 mov al,COL_DGREY
 call set_color
 mov ax,2
 mov bx,2
 mov cx,[ST_W]
 sub cx,4
 mov dx,[ST_H]
 sub dx,4
 call draw_frame
 call doc_height
 call doc_size_send
 and byte [ST_TOPREQ],0x80       ; KEEP/Modus verbraucht, Bit bleibt
 and byte [ST_TOPREQ],0x7f       ; Zeichnen fertig
 ret
.reentered:
 ret
; Fehlerbildschirm bei ST_DATOK<>0: nur Titel und Grund (Speicher oder
; beschaedigte Daten), keine weitere Bedienung.
.error_screen:
 mov al,[ST_BODYFS]
 add al,5
 mov [ST_FSIZE],al
 mov byte [ST_TCOL],COL_RED
 mov word [ST_TX],10
 mov word [ST_TY],10
 mov si,str_kochbuch
 call text_str
 mov al,[ST_BODYFS]
 add al,2
 mov [ST_FSIZE],al
 mov byte [ST_TCOL],COL_BLACK
 mov word [ST_TX],10
 mov word [ST_TY],60
 cmp byte [ST_DATOK],2
 je .mem
 mov si,str_err_data
 call text_str
 and byte [ST_TOPREQ],0x7f
 ret
.mem:
 mov si,str_err_mem
 call text_str
 and byte [ST_TOPREQ],0x7f
 ret

; ST_TOP so waehlen, dass die Auswahl sichtbar ist (Listen) bzw.
; unveraendert lassen (Detail: Top ist die Scrollposition).
; Obere Zeile so waehlen, dass die Auswahl sichtbar ist: Auswahl ueber dem
; Fenster zieht ST_TOP hoch, unter dem Fenster (TOP+ROWS) schiebt ihn nach.
desired_top:
 push ax
 push bx
 cmp byte [ST_MODE],MODE_DETAIL
 je .done
 cmp byte [ST_MODE],MODE_HELP
 je .done
 cmp byte [ST_MODE],MODE_EDIT
 je .top0
 mov ax,[ST_TOPREQ]
 and ax,0x7f
 cmp ax,1
 jne .ensure
 ; Moduswechsel: von oben, ausser Auswahl liegt tiefer
 mov word [ST_TOP],0
.ensure:
 mov ax,[ST_SEL]
 cmp ax,[ST_TOP]
 jae .below
 mov [ST_TOP],ax
 jmp .done
.below:
 xor bh,bh
 mov bl,[ST_ROWS]
 mov ax,[ST_TOP]
 add ax,bx
 cmp [ST_SEL],ax
 jb .done
 mov ax,[ST_SEL]
 sub ax,bx
 inc ax
 mov [ST_TOP],ax
 jmp .done
.top0:
 mov word [ST_TOP],0
.done:
 pop bx
 pop ax
 ret

; ST_TOP auf den Inhalt klemmen (Bild ab/Rollbalken koennen
; den Ursprung weiter schieben, als Zeilen da sind).
; ST_TOP auf den Inhalt klemmen, wenn der Rollbalken den Ursprung weiter
; geschoben hat, als Zeilen da sind: Hoechstwert ist Zeilenzahl minus
; sichtbare Zeilen (ROWS), mindestens null; FRAC (Pixelrest) wird dann
; geloescht.
clamp_top:
 push ax
 push bx
 cmp byte [ST_MODE],MODE_HOME
 je .home
 cmp byte [ST_MODE],MODE_LIST
 je .list
 cmp byte [ST_MODE],MODE_DETAIL
 je .detail
 cmp byte [ST_MODE],MODE_SHOP
 je .shop
 cmp byte [ST_MODE],MODE_EDIT
 je .edit
 jmp .done
.home:
 mov ax,13
 jmp .cap
.list:
 mov ax,[ST_LISTCOUNT]
 jmp .cap
.shop:
 mov ax,[ST_SHOPCOUNT]
 jmp .cap
.edit:
 mov ax,8
 jmp .cap
.detail:
 call count_detail_lines
 inc ax
.cap:
 xor bh,bh
 mov bl,[ST_ROWS]
 sub ax,bx
 jnc .max_ok
 xor ax,ax
.max_ok:
 cmp [ST_TOP],ax
 jbe .done
 mov [ST_TOP],ax
 mov word [ST_FRAC],0
.done:
 pop bx
 pop ax
 ret

; Dokumenthoehe: Fensterhoehe plus die Zeilen, die nicht
; sichtbar sind, mal Zeilenhoehe. So laeuft der echte
; Rollbalken genau ueber den Inhalt.
; Dokumenthoehe fuer den echten Rollbalken: Zeilen, die nicht sichtbar sind,
; mal Zeilenhoehe, plus 460 Mindesthoehe, damit die View nicht ans Dokument
; schrumpft (s. u.).
doc_height:
 push ax
 push bx
 push cx
 push dx
 cmp byte [ST_MODE],MODE_HOME
 je .home
 cmp byte [ST_MODE],MODE_LIST
 je .list
 cmp byte [ST_MODE],MODE_DETAIL
 je .detail
 cmp byte [ST_MODE],MODE_SHOP
 je .shop
 cmp byte [ST_MODE],MODE_EDIT
 je .edit
 call count_detail_lines
 jmp .rows
.home:
 mov ax,13
 jmp .rows
.list:
 mov ax,[ST_LISTCOUNT]
 jmp .rows
.shop:
 mov ax,[ST_SHOPCOUNT]
 jmp .rows
.edit:
 mov ax,8
 jmp .rows
.detail:
 call count_detail_lines
 inc ax
.rows:
 xor bh,bh
 mov bl,[ST_ROWS]
 sub ax,bx
 jnc .extra
 xor ax,ax
.extra:
 mov bx,[ST_LH]
 mul bx
 add ax,460                      ; Mindesthoehe wie bisher
 mov [ST_DOCH],ax
 pop dx
 pop cx
 pop bx
 pop ax
 ret

; Dokumentgroesse der Haupt-View melden (Nachricht 0x421F,
; CX = Breite, DX = Hoehe, wie GeoDraw/PDF-Betrachter). Bei
; Moduswechsel (ST_TOPREQ=1) zuerst Hoehe 1 melden, damit die
; View nach oben springt (PDF-Betrachter bei neuer Seite).
; Dokumentbreite nie schrumpfen lassen: Die View passt ihre
; Breite an die Dokumentbreite an, ST_W (sichtbar ohne
; Rollbalken) ist kleiner - mit CX=ST_W schrumpfte die View
; bei jedem Zeichnen weiter (in Basebox gesehen, Backbuch
; hat dieselbe Lehre). Darum mindestens 640 und nur wachsen.
; Dokumentgroesse der View melden, aber nur bei Aenderung (ST_PREVDOC),
; sonst wuerde jedes Zeichnen die View stoeren. Bei Moduswechsel zuerst
; Hoehe 1 melden, damit die View nach oben springt, dann die echte Hoehe
; hinterher.
doc_size_send:
 push ax
 push bx
 push cx
 push dx
 push si
 push bp
 push di
 mov word [ST_DOCW],10000        ; 1.4.3: feste grosse Dokument-
                                 ; grenzen, keine Rueckkopplung mit
                                 ; der sichtbaren Groesse
.w_ok:
 mov al,[ST_TOPREQ]
 and al,0x7f
 cmp al,1
 jne .check
 mov cx,[ST_DOCW]
 mov dx,1
 call view_docsize
 mov word [ST_PREVDOC],0
.check:
 mov ax,10000
 cmp ax,[ST_PREVDOC]
 je .done
 mov cx,[ST_DOCW]
 mov dx,10000
 call view_docsize
.done:
 pop di
 pop bp
 pop si
 pop dx
 pop cx
 pop bx
 pop ax
 ret

; CX x DX an die Haupt-View (Chunk 0x28), Nachricht in Warteschlange
; Groesse CX x DX als Nachricht 421Fh an die View (Chunk CH_VIEW) senden
; (nicht aufrufen): Die View verarbeitet sie in ihrer Warteschlange, wir
; warten nicht darauf.
view_docsize:
 mov [ST_PREVDOC],dx
 push cx
 push dx
 mov bx,3
 KCALL 150                       ; GeodeGetResourceHandle
 pop dx
 pop cx
 mov si,CH_VIEW
 xor bp,bp
 mov ax,0x421f
 xor di,di                       ; senden, nicht aufrufen
 KCALL 169                       ; ObjMessage
 ret

; Ansicht auf Dokument-Y in AX scrollen (geklemmt). Nachricht
; 0x4212 ist der Kandidat fuer MSG_GEN_VIEW_SET_ORIGIN (aus der
; FreeGEOS-Reihenfolge abgeleitet, SET_DOC_BOUNDS 0x421F ist
; belegt; Backbuch prueft denselben Kandidaten). PointDWord
; (x dword, y dword) auf dem Stack, SS:BP darauf, DX = 8.
; Ansicht auf Dokument-Y AX scrollen, auf den Inhalt geklemmt. PointDWord (x
; und y als Doppelworte) liegt auf dem Stack, SS:BP zeigt darauf, DX=8 ist
; die Datenlaenge. Nachricht 4212h ist der Kandidat fuer SET_ORIGIN (siehe
; Kommentar oben, nicht belegt wie 421Fh); Aufruf statt Senden (DI=80C0h),
; damit sie sofort gilt.
scroll_to:
 push bx
 push cx
 push dx
 push si
 push di
 push bp
 mov bx,[ST_DOCH]
 sub bx,[ST_H]
 jnc .max_ok
 xor bx,bx
.max_ok:
 cmp ax,bx
 jbe .y_ok
 mov ax,bx
.y_ok:
 mov [ST_ORGY],ax
 mov word [ST_ORGX],0
 push ax
 mov bx,3
 KCALL 150                       ; GeodeGetResourceHandle
 pop cx                          ; CX = y
 xor ax,ax
 push ax                         ; y oberes Wort
 push cx                         ; y unteres Wort
 push ax                         ; x oberes Wort
 push ax                         ; x unteres Wort
 mov bp,sp
 mov ax,0x4212
 mov si,CH_VIEW
 mov dx,8
 mov di,0x80c0                   ; Aufruf, gilt sofort
 KCALL 169                       ; ObjMessage
 add sp,8
 pop bp
 pop di
 pop si
 pop dx
 pop cx
 pop bx
 ret

; AX = Nachricht, SI = Chunk im Interface-Block (aufrufen)
; Nachricht AX an ein Interface-Objekt SI (Dialog/View im postbuild-
; Objektbaum) aufrufen und auf Verarbeitung warten.
ui_call:
 push bx
 push di
 push ax
 mov bx,3
 KCALL 150
 pop ax
 mov di,0x80c0
 KCALL 169                       ; ObjMessage (call)
 pop di
 pop bx
 ret

; Echtes Hilfefenster oeffnen (Dialog oeffnet sich selbst)
; Echten Hilfe-Dialog oeffnen (INITIATE an CH_HELP_DLG);
open_help:
 push ax
 push si
 mov ax,0x4197                   ; MSG_GEN_INTERACTION_INITIATE
 mov si,CH_HELP_DLG
 call ui_call
 pop si
 pop ax
 ret


; Menue-Knopf gedrueckt: DX = Chunk des Knopfes (postbuild.pl)
; Menuepunkt oder echter Knopf gedrueckt: DX ist der Chunk des ausloesenden
; Objekts (postbuild.pl). Zuerst die festen Menue-Chunks vergleichen, dann
; den Knopfbereich BTN0..: (Chunk-BTN0)/4 ist der Knopf-Index 0..6 fuer
; act_button. ; Aktionen, die nur in einem Modus gehen (Speichern, Haken,
; Loeschen), melden sonst ehrlich im Status, warum nicht.
menu_action:
 push es
 pop ds
 cmp byte [ST_DATOK],0
 jne .done
 cmp dx,MN_NEU
 je .neu
 cmp dx,MN_EINKAUF
 je .einkauf
 cmp dx,MN_DRUCK
 je .druck
 cmp dx,MN_START
 je .start
 cmp dx,MN_MENUES
 je .menues
 cmp dx,MN_GEWUERZE
 je .gewuerze
 cmp dx,MN_KRAEUTER
 je .kraeuter
 cmp dx,MN_EIGENE
 je .eigene
 cmp dx,MN_INFO
 je .info
 cmp dx,MN_INFO_OK
 je .info_ok
 cmp dx,MN_SPEICHERN
 je .speichern
 cmp dx,MN_HAKEN
 je .haken
 cmp dx,MN_LOESCHEN
 je .loeschen
 cmp dx,BTN0
 jb .done
 cmp dx,BTN0+24
 ja .done
 mov ax,dx
 sub ax,BTN0
 shr ax,1
 shr ax,1                ; Knopf-Index 0..5
 call act_button
 jmp .redraw
.done:
 retf
.neu:
 call start_edit
 jmp .redraw
.einkauf:
 mov byte [ST_MODE],MODE_SHOP
 mov word [ST_SEL],0
 mov byte [ST_TOPREQ],1
 mov word [ST_TOP],0
 call status_clear
 jmp .redraw
.druck:
 call write_print_file
 jmp .redraw
.start:
 call go_home
 jmp .redraw
.menues:
 mov al,9
 call open_category
 jmp .redraw
.gewuerze:
 mov al,10
 call open_category
 jmp .redraw
.kraeuter:
 mov al,11
 call open_category
 jmp .redraw
.eigene:
 mov al,CAT_EIGENE
 call open_category
 jmp .redraw
.speichern:
 cmp byte [ST_MODE],MODE_EDIT
 jne .nur_edit
 call save_new_recipe
 jmp .redraw
.nur_edit:
 mov si,str_nur_edit
 call set_status
 jmp .redraw
.haken:
 cmp byte [ST_MODE],MODE_SHOP
 jne .nur_shop
 call shop_toggle
 jmp .redraw
.loeschen:
 cmp byte [ST_MODE],MODE_SHOP
 jne .nur_shop
 call shop_delete
 jmp .redraw
.nur_shop:
 mov si,str_nur_shop
 call set_status
 jmp .redraw
.info:
 mov byte [ST_INFO],1
 mov word [ST_INFOWIN],0
 mov ax,0x4197
 mov si,CH_INFO_DLG
 call ui_call
 retf
.info_ok:
 mov byte [ST_INFO],0
 mov word [ST_INFOWIN],0
 retf
.redraw:
 call redraw_full
 retf

; Info-Dialog zeichnen wie PDF-Betrachter (420x270): Titel,
; Version, JME-Logo (logo.inc, exakt aus dem PDF-Betrachter
; uebernommen), Beschreibung, Copyright - alles mittig, schwarz
; auf Dialoggrau, Berkeley.
; Infobox zeichnen. ; Ablauf: Dialoggrau fuellen, Titel und Version mittig,
; Logo, Beschreibung, Copyright - feste Y-Positionen und Schriftgroessen wie
; im PDF-Betrachter (Gestaltungswerte).
info_paint:
 push word [ST_ORGX]
 push word [ST_ORGY]
 push word [ST_W]
 push word [ST_H]
 mov ax,[ST_BUF3]
 mov [ST_TXSEG],ax
 mov di,[ST_GSTATE]
 KCALL 440
 mov [ST_ORGX],ax
 mov [ST_ORGY],bx
 sub cx,ax
 sub dx,bx
 mov [ST_W],cx
 mov [ST_H],dx
 mov al,COL_GREY
 call set_color
 xor ax,ax
 xor bx,bx
 mov cx,[ST_W]
 mov dx,[ST_H]
 call fill_rect
 mov byte [ST_TCOL],COL_BLACK
 mov byte [ST_FSIZE],18
 mov si,str_kochbuch
 call info_center
 mov word [ST_TY],6
 call text_str
 mov byte [ST_FSIZE],12
 mov si,str_info_version
 call info_center
 mov word [ST_TY],34
 call text_str
 ; Logo 72x72 mittig, Oberkante y=56 (PDF-Betrachter)
 mov ax,[ST_W]
 sub ax,72
 shr ax,1
 add ax,[ST_ORGX]
 mov bx,56
 add bx,[ST_ORGY]
 mov di,[ST_GSTATE]
 push ds
 push cs
 pop ds
 mov si,logo_bmp
 xor cx,cx
 xor dx,dx
 KCALL 326               ; GrDrawBitmap DS:SI an AX,BX
 pop ds
 mov byte [ST_FSIZE],10
 mov si,str_info1
 call info_center
 mov word [ST_TY],136
 call text_str
 mov si,str_info2
 call info_center
 mov word [ST_TY],150
 call text_str
 mov si,str_info3
 call info_center
 mov word [ST_TY],164
 call text_str
 mov si,str_info4
 call info_center
 mov word [ST_TY],178
 call text_str
 mov si,str_info5
 call info_center
 mov word [ST_TY],192
 call text_str
 mov byte [ST_FSIZE],12
 mov si,str_info_copy
 call info_center
 mov word [ST_TY],212
 call text_str
 mov si,str_info_author
 call info_center
 mov word [ST_TY],230
 call text_str
 ; KI-Zeile (1.4.1) als letzte Zeile unter dem Autor. Sie ist
 ; mit 56 Zeichen laenger als alle bisherigen Info-Zeilen: In
 ; 12 Punkt wie Copyright/Autor laeuft sie rechts aus der
 ; 420 Pixel breiten Info-View heraus (in Basebox gesehen),
 ; darum 10 Punkt wie die Beschreibungszeilen. Auch die
 ; Zentrierung ueber info_center geht hier nicht, weil die
 ; Breiten-Schaetztabelle diese Zeile deutlich zu schmal
 ; schaetzt und sie dann rechts abgeschnitten wuerde; der
 ; X-Anfang ist darum fest auf die in Basebox gemessene
 ; wirkliche Breite abgestimmt: Die Zeile ist in 10 Punkt
 ; 342 Pixel breit (Basebox-Messung), Anfang 39 = (420-342)/2.
 ; Die Info-View ist dafuer 18 Pixel hoeher (420x270 statt
 ; 420x252, siehe tools/postbuild.pl), damit nichts abgeschnitten
 ; wird und der Abstand zum unteren Rand wie bisher bleibt.
 mov byte [ST_FSIZE],10
 mov si,str_info_ki
 mov word [ST_TX],39
 mov word [ST_TY],250
 call text_str
 pop word [ST_H]
 pop word [ST_W]
 pop word [ST_ORGY]
 pop word [ST_ORGX]
 ret

; ST_TX so setzen, dass CS-Text SI mittig steht
info_center:
 push ax
 push bx
 call text_width_cs
 mov bx,[ST_W]
 sub bx,ax
 shr bx,1
 mov [ST_TX],bx
 pop bx
 pop ax
 ret

; Zeilen des Detailtexts zaehlen (ohne Zeichnen) -> AX
; Umbruchzeilen des Detailtexts ohne Zeichnen zaehlen (ST_WV_DRAW=0): fuer
; Dokumenthoehe und Scroll-Klemmung.
count_detail_lines:
 push bx
 push cx
 mov ax,[ST_W]
 sub ax,28
 call compute_cap
 mov byte [ST_WV_DRAW],0
 call detail_body_run
 mov ax,[ST_T6]
 pop cx
 pop bx
 ret

; Titelzeile je Modus: Kategoriename, Such-/Einkaufs-/ Editor-Titel oder
; Rezepttitel aus dem Detailpuffer, rot und groesser als der Text. Rechts
; steht "Kochbuch" grau, aber nur, wenn es nicht mit dem Titel
; zusammenstoesst (mindestens 40 Pixel Abstand, Erfahrungswert).
draw_title:
 mov al,[ST_BODYFS]
 add al,5
 cmp al,18
 jbe .title_fs_ok
 mov al,18              ; Berkeley endet bei 18 Punkt
.title_fs_ok:
 mov [ST_FSIZE],al
 mov byte [ST_TCOL],COL_RED
 mov word [ST_TX],10
 mov word [ST_TY],6
 cmp byte [ST_MODE],MODE_HOME
 je .home
 cmp byte [ST_MODE],MODE_LIST
 je .list
 cmp byte [ST_MODE],MODE_DETAIL
 je .detail
 cmp byte [ST_MODE],MODE_SHOP
 je .shop
 cmp byte [ST_MODE],MODE_EDIT
 je .edit
 mov si,str_hilfe
 call text_str
 jmp .right
.home:
 mov si,str_kochbuch
 call text_str
 jmp .right
.list:
 cmp byte [ST_CAT],CAT_SUCHE
 je .suche
 xor bh,bh
 mov bl,[ST_CAT]
 add bx,bx
 mov si,[cs:cat_names+bx]
 call text_str
 jmp .right
.suche:
 mov si,str_suche_titel
 call text_str
 jmp .right
.detail:
 mov si,DET_OFF
 call text_bufz
 jmp .right
.shop:
 mov si,str_einkauf_titel
 call text_str
 jmp .right
.edit:
 mov si,str_neu_titel
 call text_str
.right:
 mov al,[ST_BODYFS]
 mov [ST_FSIZE],al
 mov byte [ST_TCOL],COL_DGREY
 mov si,str_kochbuch
 call text_width_cs
 mov bx,[ST_W]
 sub bx,64
 sub bx,ax
 mov ax,[ST_TX]
 add ax,40
 cmp bx,ax
 jbe .done
 mov [ST_TX],bx
 mov word [ST_TY],10
 call text_str
.done:
 ret

; Auswahlbalken + Zeile: AX=Zeile auf Bildschirm (0..), BX=1 wenn gewaehlt
; Auswahlbalken hinter Zeile AX zeichnen, wenn BX=1: helles Rechteck ueber
; die Fensterbreite (6 Pixel Rand je Seite), Y aus Bildschirmzeile mal
; Zeilenhoehe minus Pixelrest FRAC, damit der Balken beim Rollen mit den
; Zeilen mitlaeuft.
draw_row_bg:
 push ax
 push bx
 push cx
 push dx
 test bx,bx
 jz .done
 push ax
 mov al,COL_HILITE
 call set_color
 pop ax
 mov bx,[ST_LH]
 mul bx
 add ax,[ST_TEXTY]
 sub ax,[ST_FRAC]
 mov bx,ax
 mov ax,6
 mov cx,[ST_W]
 sub cx,12
 mov dx,[ST_LH]
 call fill_rect
.done:
 pop dx
 pop cx
 pop bx
 pop ax
 ret

; Startseite: 13 Kategorien ab ST_TOP, hoechstens ROWS+1 Zeilen (eine mehr
; als sichtbar, fuer den Pixelrest beim Rollen). Name links, Anzahl in
; Klammern rechts (Fensterbreite minus 90, seit 1.4.3 ohne
; 390er-Deckel, damit sie maximiert mitwandern). Eigene
; Rezepte zaehlen direkt aus ST_OWNCOUNT.
draw_home:
 push bp
 mov bp,sp
 sub sp,6                        ; -2 Index, -4 Bildschirmzeile
 mov ax,[ST_TOP]
 mov [bp-2],ax
 mov word [bp-4],0
 push bx
 push cx
 push si
.loop:
 mov ax,[bp-2]
 cmp ax,13
 jae .done
 xor bh,bh
 mov bl,[ST_ROWS]
 inc bx
 cmp [bp-4],bx
 jae .done
 mov bx,0
 cmp ax,[ST_SEL]
 jne .bg
 mov bx,1
.bg:
 mov ax,[bp-4]
 call draw_row_bg
 mov al,[ST_BODYFS]
 mov [ST_FSIZE],al
 mov byte [ST_TCOL],COL_BLACK
 mov word [ST_TX],14
 mov ax,[bp-4]
 mov bx,[ST_LH]
 mul bx
 add ax,[ST_TEXTY]
 add ax,2
 sub ax,[ST_FRAC]
 mov [ST_TY],ax
 mov bx,[bp-2]
 add bx,bx
 mov si,[cs:home_names+bx]
 call text_str
 ; Anzahl rechts (feste Spalte)
 mov byte [ST_TCOL],COL_DGREY
 mov ax,[ST_W]
 sub ax,90              ; 1.4.3: Anzahl ans rechte Fensterende
.count_x:
 mov bx,[ST_TX]
 add bx,24
 cmp ax,bx
 jbe .count_draw
 mov [ST_TX],ax
.count_draw:
 mov ax,[bp-2]
 cmp ax,12
 je .own_count
 call cat_count
 jmp .show_count
.own_count:
 mov ax,[ST_OWNCOUNT]
.show_count:
 push ax
 mov si,str_open_paren
 call text_str
 pop ax
 call text_num
 mov si,str_close_paren
 call text_str
 inc word [bp-4]
 inc word [bp-2]
 jmp .loop
.done:
 pop si
 pop cx
 pop bx
 add sp,6
 pop bp
 ret

; Eintragsliste der Kategorie/Suche ab ST_TOP, gleiche Zeilenlogik wie die
; Startseite. Titel kommt je nach 8000h-Markierung aus dem Rezeptpuffer
; (text_bufz mit ST_TXSEG-Umschaltung) oder als Feld 1 des eigenen Rezepts.
draw_list:
 push bp
 mov bp,sp
 sub sp,6
 mov word [bp-4],0
 mov ax,[ST_TOP]
 mov [bp-2],ax
 push bx
 push cx
 push si
 push di
 push es
 cmp word [ST_LISTCOUNT],0
 jne .loop
 mov al,[ST_BODYFS]
 mov [ST_FSIZE],al
 mov byte [ST_TCOL],COL_BLACK
 mov word [ST_TX],14
 mov ax,[ST_TEXTY]
 add ax,4
 mov [ST_TY],ax
 cmp byte [ST_CAT],CAT_EIGENE
 je .empty_own
 mov si,str_leer
 call text_str
 jmp .done
.empty_own:
 mov si,str_leer_eigen
 call text_str
 jmp .done
.loop:
 mov ax,[bp-2]
 cmp ax,[ST_LISTCOUNT]
 jae .done
 xor bh,bh
 mov bl,[ST_ROWS]
 inc bx
 cmp [bp-4],bx
 jae .done
 mov bx,0
 cmp ax,[ST_SEL]
 jne .bg
 mov bx,1
.bg:
 mov ax,[bp-4]
 call draw_row_bg
 mov al,[ST_BODYFS]
 mov [ST_FSIZE],al
 mov byte [ST_TCOL],COL_BLACK
 mov word [ST_TX],14
 mov ax,[bp-4]
 mov bx,[ST_LH]
 mul bx
 add ax,[ST_TEXTY]
 add ax,2
 sub ax,[ST_FRAC]
 mov [ST_TY],ax
 ; Eintrag holen
 mov es,[ST_BUF3]
 mov bx,[bp-2]
 add bx,bx
 mov ax,[es:SCR_LIST+bx]
 test ax,0x8000
 jnz .own_title
 call entry_locate
 mov es,[ST_ESEG]
 mov bx,[ST_EOFF]
 mov si,[es:bx]
 add si,0x1000
 mov ax,[ST_ESEG]
 mov [ST_TXSEG],ax
 call text_bufz
 mov ax,[ST_BUF3]
 mov [ST_TXSEG],ax
 ; Info (Gruppe/Portionen) grau dahinter, wenn Platz ist
; Info-Spalte (Portionen/Zeit) nur bei echten Kategorien, breitem Fenster
; und kurzem Titel, auf 24 Zeichen gekuerzt, damit sie nie unter den
; Rollbalken oder Titel laeuft.
 cmp byte [ST_CAT],9
 jae .next
 cmp word [ST_W],560
 jb .next
 mov ax,[ST_W]          ; 1.4.3: Info-Spalte max(390, halbe Breite)
 shr ax,1
 cmp ax,390
 jae .info_x
 mov ax,390
.info_x:
 cmp [ST_TX],ax
 jae .next
 mov [ST_TX],ax
 mov byte [ST_TCOL],COL_DGREY
 mov es,[ST_ESEG]
 mov bx,[ST_EOFF]
 mov si,[es:bx+2]
 add si,0x1000
 mov ax,[ST_ESEG]
 mov [ST_TXSEG],ax
 ; Info auf 30 Zeichen kuerzen
 xor cx,cx
.info_len:
 cmp cx,24
 jae .info_draw
 mov bx,si
 add bx,cx
 cmp byte [es:bx],0
 je .info_draw
 inc cx
 jmp .info_len
.info_draw:
 test cx,cx
 jz .info_done
 call text_buf
.info_done:
 mov ax,[ST_BUF3]
 mov [ST_TXSEG],ax
 jmp .next
.own_title:
 and ax,0x7fff
 mov bl,1
 call own_field
 jc .next
 call text_buf
.next:
 inc word [bp-4]
 inc word [bp-2]
 jmp .loop
.done:
 pop es
 pop di
 pop si
 pop cx
 pop bx
 add sp,6
 pop bp
 ret

; Rezeptansicht: Nur ganz oben (ST_TOP=0) steht die Info-Zeile ueber dem
; Text; die Textzone wird dafuer eine Zeile tiefer gelegt und danach
; zurueckgesetzt. Gescrollt wird nur der Text gezeichnet, die Info ist
; weggerollt.
draw_detail:
 cmp word [ST_TOP],0
 jne .body_only
 ; Info-Zeile
 mov al,[ST_BODYFS]
 mov [ST_FSIZE],al
 mov byte [ST_TCOL],COL_DGREY
 mov word [ST_TX],14
 mov ax,[ST_TEXTY]
 mov [ST_TY],ax
 mov si,DET_OFF+128
 call text_bufz
 ; Kategorie + Hinweis rechts
 mov ax,[ST_LH]
 add [ST_TEXTY],ax
 call draw_detail_body
 mov ax,[ST_LH]
 sub [ST_TEXTY],ax
 ret
.body_only:
 call draw_detail_body
 ret

; Text ab DET+256 vollstaendig zeichnen (Scrollen macht die View)
draw_detail_body:
 mov byte [ST_WV_DRAW],1
 ; Fallthrough in den gemeinsamen Lauf
; Detailtext absatzweise umbrechen und zeichnen bzw. zaehlen (gemeinsamer
; Lauf fuer draw_detail_body und Zaehlung). Absaetze trennt \n; kurze
; Absaetze mit Doppelpunkt am Ende gelten als Ueberschrift ("Zutaten:") und
; werden rot. ST_T6 zaehlt die Zeilen vor dem aktuellen Absatz, damit
; wrap_emit_line global ueberspringen und positionieren kann.
detail_body_run:
 push bp
 mov bp,sp
 sub sp,10                       ; -2 Pos, -4 Rest, -6 gezeichnete Zeilen gesamt, -8 max Zeilen, -10 Absatzlaenge
 push bx
 push cx
 push si
 push di
 push es
 mov ax,[ST_W]
 sub ax,28
 call compute_cap
 mov word [bp-8],255             ; alle Zeilen
 mov word [bp-2],DET_OFF+256
 mov ax,[ST_DETLEN]
 mov [bp-4],ax
 mov word [bp-6],0
 mov word [ST_T6],0              ; Zeilen vor aktuellem Absatz
; Absatzschleife: Absatzlaenge bis zum \n messen, Ueberschrift erkennen,
; Umbruch-Parameter setzen (Skip = ST_TOP-1, weil die Info-Zeile als Zeile 0
; zaehlt; Y aus schon sichtbaren Zeilen), wrap_para laufen lassen,
; Zeilenzahl aufsummieren und zum naechsten Absatz weiterruecken.
.para_loop:
 cmp word [bp-4],0
 je .done
 ; Absatzlaenge bis \n
 mov es,[ST_BUF3]
 mov si,[bp-2]
 xor cx,cx
.scan:
 cmp cx,[bp-4]
 jae .para_len
 mov bx,si
 add bx,cx
 cmp byte [es:bx],10
 je .para_len
 inc cx
 jmp .scan
.para_len:
 mov [bp-10],cx
 ; Ueberschrift? kurzer Absatz mit ':' -> rot
 mov byte [ST_TCOL],COL_BLACK
 cmp cx,22
 ja .not_head
 test cx,cx
 jz .not_head
 mov bx,si
 add bx,cx
 dec bx
 cmp byte [es:bx],':'
 jne .not_head
 mov byte [ST_TCOL],COL_RED
.not_head:
 mov al,[ST_BODYFS]
 mov [ST_FSIZE],al
 mov ax,[bp-2]
 mov [ST_WV_PTR],ax
 mov ax,[bp-10]
 mov [ST_WV_LEN],ax
 mov word [ST_WV_X],14
 ; Uebersprungene Textzeilen gesamt: TOP-1 (Info-Zeile
 ; zaehlt als Zeile 0). Pro Absatz nur der Rest ueber den
 ; schon gezaehlten Zeilen (ST_T6) ueberspringen, und die
 ; Y-Position um die schon sichtbaren Zeilen versetzen.
 mov ax,[ST_TOP]
 test ax,ax
 jz .skip0
 dec ax
.skip0:
 mov bx,ax                       ; BX=Skip gesamt
 mov [ST_WV_SKIP],ax             ; wrap_emit vergleicht global
 mov ax,[ST_T6]
 sub ax,bx
 jnc .drawn_pos
 xor ax,ax
.drawn_pos:                       ; AX=schon sichtbare Zeilen
 push dx
 mul word [ST_LH]
 pop dx
 add ax,[ST_TEXTY]
 cmp word [ST_TOP],0
 jne .y_scroll
 jmp .y_set                      ; TEXTY schon um Info-Zeile versetzt
.y_scroll:
 sub ax,[ST_FRAC]
.y_set:
 mov [ST_WV_Y],ax
 xor bh,bh
 mov bl,[ST_ROWS]
 add bx,2
 mov [ST_WV_MAX],bl
 call wrap_para                  ; AX=Zeilen dieses Absatzes
 add [ST_T6],ax
 ; naechster Absatz
 mov ax,[bp-10]
 inc ax
 add [bp-2],ax
 sub [bp-4],ax
 jnc .para_loop
.done:
 pop es
 pop di
 pop si
 pop cx
 pop bx
 add sp,10
 pop bp
 ret

; Einkaufsliste wie die Eintragsliste; abgehakte Zeilen ("[x]") werden grau,
; damit Erledigtes zuruecktritt.
draw_shop:
 push bp
 mov bp,sp
 sub sp,6
 mov word [bp-4],0
 mov ax,[ST_TOP]
 mov [bp-2],ax
 push bx
 push cx
 push si
 push es
 cmp word [ST_SHOPCOUNT],0
 jne .loop
 mov al,[ST_BODYFS]
 mov [ST_FSIZE],al
 mov byte [ST_TCOL],COL_BLACK
 mov word [ST_TX],14
 mov ax,[ST_TEXTY]
 add ax,4
 mov [ST_TY],ax
 mov si,str_shop_leer
 call text_str
 jmp .done
.loop:
 mov ax,[bp-2]
 cmp ax,[ST_SHOPCOUNT]
 jae .done
 xor bh,bh
 mov bl,[ST_ROWS]
 inc bx
 cmp [bp-4],bx
 jae .done
 mov bx,0
 cmp ax,[ST_SEL]
 jne .bg
 mov bx,1
.bg:
 mov ax,[bp-4]
 call draw_row_bg
 mov al,[ST_BODYFS]
 mov [ST_FSIZE],al
 mov byte [ST_TCOL],COL_BLACK
 mov word [ST_TX],14
 mov ax,[bp-4]
 mov bx,[ST_LH]
 mul bx
 add ax,[ST_TEXTY]
 add ax,2
 sub ax,[ST_FRAC]
 mov [ST_TY],ax
 mov ax,[bp-2]
 call shop_line                  ; SI/CX Zeile
 jc .next
 ; abgehakt grau
 push es
 mov es,[ST_BUF3]
 cmp byte [es:si+1],'x'
 jne .color_ok
 mov byte [ST_TCOL],COL_DGREY
.color_ok:
 pop es
 call text_buf
.next:
 inc word [bp-4]
 inc word [bp-2]
 jmp .loop
.done:
 pop es
 pop si
 pop cx
 pop bx
 add sp,6
 pop bp
 ret

; Einkaufszeile AX -> SI/CX (ohne \n) in BUF3, CF=1 fehlt
; Einkaufszeile AX heraussuchen: Zeilen der Reihe nach bis zum \n
; ueberspringen, dann Laenge der Zielzeile messen. Rueckgabe SI/CX in BUF3
; ohne \n, CF=1 wenn es sie nicht gibt.
shop_line:
 push bx
 push dx
 push di
 push es
 mov es,[ST_BUF3]
 mov si,SHOP_OFF
 mov di,SHOP_OFF
 add di,[ST_SHOPLEN]
 xor bx,bx
.line_loop:
 cmp si,di
 jae .fail
 cmp bx,ax
 je .found
.scan:
 cmp si,di
 jae .fail
 mov dl,[es:si]
 inc si
 cmp dl,10
 je .next_line
 jmp .scan
.next_line:
 inc bx
 jmp .line_loop
.found:
 xor cx,cx
.fscan:
 mov bx,si
 add bx,cx
 cmp bx,di
 jae .fdone
 cmp byte [es:bx],10
 je .fdone
 inc cx
 jmp .fscan
.fdone:
 clc
 jmp .out
.fail:
 xor cx,cx
 stc
.out:
 pop es
 pop di
 pop dx
 pop bx
 ret

; Editor-Ansicht: fuenf Hinweiszeilen (inklusive Kategorie-Nummern),
; darunter die schon eingegebenen Felder Titel, Kategorie als Name und Info
; in fester Spalte x=190 (Gestaltungswert), damit man den Fortschritt sieht.
draw_edit:
 push bx
 push cx
 push si
 mov al,[ST_BODYFS]
 mov [ST_FSIZE],al
 mov byte [ST_TCOL],COL_BLACK
 mov word [ST_TX],14
 mov ax,[ST_TEXTY]
 add ax,2
 mov [ST_TY],ax
 mov si,str_edit_hint1
 call text_str
 mov word [ST_TX],14
 mov ax,[ST_LH]
 add [ST_TY],ax
 mov si,str_edit_hint2
 call text_str
 mov word [ST_TX],14
 mov ax,[ST_LH]
 add [ST_TY],ax
 mov si,str_edit_hint3
 call text_str
 ; Kategorie-Nummern hier im Editor statt in der (seit 1.3
 ; gekuerzten) Statuszeile, damit nichts verloren geht.
 mov word [ST_TX],14
 mov ax,[ST_LH]
 add [ST_TY],ax
 mov si,str_edit_hint4
 call text_str
 mov word [ST_TX],14
 mov ax,[ST_LH]
 add [ST_TY],ax
 mov si,str_edit_hint5
 call text_str
 ; bereits eingegebene Felder zeigen
 mov ax,[ST_LH]
 add ax,ax
 add [ST_TY],ax
 mov byte [ST_TCOL],COL_DGREY
 mov word [ST_TX],14
 mov si,str_f_titel
 call text_str
 call edit_field_x
 mov si,ED_TITLE
 call text_bufz
 mov ax,[ST_LH]
 add [ST_TY],ax
 mov word [ST_TX],14
 mov si,str_f_kat
 call text_str
 call edit_field_x
 cmp byte [ST_EDITCAT],0
 je .no_cat
 xor bh,bh
 mov bl,[ST_EDITCAT]
 dec bl
 add bx,bx
 mov si,[cs:cat_names+bx]
 call text_str
.no_cat:
 mov ax,[ST_LH]
 add [ST_TY],ax
 mov word [ST_TX],14
 mov si,str_f_info
 call text_str
 call edit_field_x
 mov si,ED_INFO
 call text_bufz
 pop si
 pop cx
 pop bx
 ret

; Editor-Wertspalte: 190 normal, 280 bildschirmfuellend
; (18 Punkt), damit Beschriftung und Wert nicht kollidieren.
edit_field_x:
 mov word [ST_TX],190
 cmp byte [ST_BODYFS],18
 jb .done
 mov word [ST_TX],280
.done:
 ret

; Fusszone: Statuszeile (eigener Text oder Modus-Hinweis aus hint_labels,
; eine Stufe kleiner, mindestens 9 Punkt) und darunter das Eingabefeld mit
; Rahmen, Beschriftung je Modus (Suche/Eintrag/Feldname) und Unterstrich-
; Cursor.
draw_bottom:
 push bp
 mov bp,sp
 sub sp,6
 push bx
 push cx
 push si
 ; Status
 mov al,[ST_BODYFS]
 dec al
 cmp al,14
 jbe .sfs_hi_ok
 mov al,14              ; Status bleibt eine Stufe kleiner
.sfs_hi_ok:
 cmp al,9
 jae .sfs_ok
 mov al,9
.sfs_ok:
 mov [ST_FSIZE],al
 mov al,[ST_STATUSCOL]
 mov [ST_TCOL],al
 mov word [ST_TX],10
 mov ax,[ST_H]
 sub ax,56
 mov [ST_TY],ax
 push es
 mov es,[ST_BUF3]
 cmp byte [es:SCR_STATUS],0
 pop es
 je .default_status
 mov si,SCR_STATUS
 call text_bufz
 jmp .input
.default_status:
 mov byte [ST_TCOL],COL_DGREY
 xor bh,bh
 mov bl,[ST_MODE]
 add bx,bx
 mov si,[cs:hint_labels+bx]
 call text_str
.input:
 mov al,COL_DGREY
 call set_color
 mov ax,10
 mov bx,[ST_H]
 sub bx,36
 mov cx,[ST_W]
 sub cx,20
 mov dx,26
 call draw_frame
 mov al,[ST_BODYFS]
 mov [ST_FSIZE],al
 mov byte [ST_TCOL],COL_RED
 mov word [ST_TX],16
 mov ax,[ST_H]
 sub ax,31
 mov [ST_TY],ax
 cmp byte [ST_MODE],MODE_SHOP
 je .shop_label
 cmp byte [ST_MODE],MODE_EDIT
 je .edit_label
 mov si,str_suche_label
 call text_str
 jmp .input_text
.shop_label:
 mov si,str_eintrag_label
 call text_str
 jmp .input_text
.edit_label:
 xor bh,bh
 mov bl,[ST_FIELD]
 add bx,bx
 mov si,[cs:field_labels+bx]
 call text_str
.input_text:
 mov byte [ST_TCOL],COL_BLACK
 mov si,SCR_INPUT
 cmp word [ST_INLEN],56
 jbe .input_show
 mov si,[ST_INLEN]
 sub si,56
 add si,SCR_INPUT
.input_show:
 call text_bufz
 mov al,'_'
 call text_char
 ; Knoepfe sind echte GenTrigger unter der View (postbuild.pl)
.done:
 pop si
 pop cx
 pop bx
 add sp,6
 pop bp
 ret

; ---------------------------------------------------------- Einkaufsliste
; Eintrag anhaengen: SI/CX Text in BUF3. CF=1 wenn voll.
; Eintrag SI/CX an die Einkaufsliste anhaengen: auf 90 Zeichen begrenzt,
; Platz gegen SHOP_MAX geprueft (Text plus "[ ] " und \n), dann als "[ ]
; Text\n" geschrieben und Laenge/Anzahl fortgeschrieben. CF=1 heisst Liste
; voll.
shop_add:
 push ax
 push bx
 push cx
 push si
 push di
 push es
 test cx,cx
 jz .fail
 cmp cx,90
 jbe .len_ok
 mov cx,90
.len_ok:
 mov ax,[ST_SHOPLEN]
 add ax,cx
 add ax,6
 cmp ax,SHOP_MAX
 ja .fail
 mov es,[ST_BUF3]
 mov di,SHOP_OFF
 add di,[ST_SHOPLEN]
 mov byte [es:di],'['
 mov byte [es:di+1],' '
 mov byte [es:di+2],']'
 mov byte [es:di+3],' '
 add di,4
.copy:
 mov al,[es:si]
 mov [es:di],al
 inc si
 inc di
 loop .copy
 mov byte [es:di],10
 inc di
 mov ax,di
 sub ax,SHOP_OFF
 mov [ST_SHOPLEN],ax
 inc word [ST_SHOPCOUNT]
 clc
 jmp .out
.fail:
 stc
.out:
 pop es
 pop di
 pop si
 pop cx
 pop bx
 pop ax
 ret

; Haken der ausgewaehlten Zeile umschalten: Zeichen an Position +1 zwischen
; 'x' und Leerzeichen wechseln und sofort speichern; Speicherfehler meldet
; der Status.
shop_toggle:
 push ax
 push si
 push cx
 push es
 mov ax,[ST_SEL]
 cmp ax,[ST_SHOPCOUNT]
 jae .done
 call shop_line
 jc .done
 mov es,[ST_BUF3]
 cmp byte [es:si+1],'x'
 je .untick
 mov byte [es:si+1],'x'
 jmp .save
.untick:
 mov byte [es:si+1],' '
.save:
 call save_shop
 jc .save_err
 call status_clear
 jmp .done
.save_err:
 mov si,str_err_save
 call set_status
 mov byte [ST_STATUSCOL],COL_RED
.done:
 pop es
 pop cx
 pop si
 pop ax
 ret

; Ausgewaehlte Zeile loeschen: Rest der Liste byteweise vorziehen (vorwaerts
; kopieren ist hier sicher, weil das Ziel vor der Quelle liegt),
; Laenge/Anzahl kuerzen, Auswahl notfalls eine Zeile hochziehen, speichern.
shop_delete:
 push ax
 push bx
 push cx
 push si
 push di
 push es
 mov ax,[ST_SEL]
 cmp ax,[ST_SHOPCOUNT]
 jae .done
 call shop_line                  ; SI Anfang, CX Laenge ohne \n
 jc .done
 mov es,[ST_BUF3]
 mov di,si
 add si,cx
 inc si                          ; hinter \n
 mov bx,SHOP_OFF
 add bx,[ST_SHOPLEN]
 sub bx,si                       ; Restlaenge
 mov cx,bx
 jcxz .trunc
.move:
 mov al,[es:si]
 mov [es:di],al
 inc si
 inc di
 loop .move
.trunc:
 mov ax,di
 sub ax,SHOP_OFF
 mov [ST_SHOPLEN],ax
 dec word [ST_SHOPCOUNT]
 mov ax,[ST_SEL]
 cmp ax,[ST_SHOPCOUNT]
 jb .save
 test ax,ax
 jz .save
 dec word [ST_SEL]
.save:
 call save_shop
 jc .save_err
 mov si,str_deleted
 call set_status
 jmp .done
.save_err:
 mov si,str_err_save
 call set_status
 mov byte [ST_STATUSCOL],COL_RED
.done:
 pop es
 pop di
 pop si
 pop cx
 pop bx
 pop ax
 ret

; Zutaten des aktuellen Details in Einkaufsliste uebernehmen
; Zutaten des offenen Rezepts in die Einkaufsliste ueber-nehmen. Quelle je
; nach Markierung: Zutaten-String des eingebauten Eintrags (Offset +6, FFFFh
; heisst keine) oder Feld 3 des eigenen Rezepts; beides erst nach SCR_LINE
; kopieren (hoechstens 240 Zeichen), damit das Zerlegen an Semikolons
; einheitlich in BUF3 laeuft. Jeder Teil wird ein eigener shop_add; ist die
; Liste voll, bleibt das schon Uebernommene und wird gespeichert.
add_ingredients:
 push ax
 push bx
 push cx
 push si
 push di
 push es
 mov ax,[ST_DETAIL]
 test ax,0x8000
 jnz .own
 call entry_locate
 mov es,[ST_ESEG]
 mov bx,[ST_EOFF]
 mov si,[es:bx+6]
 cmp si,0xffff
 je .no_ing
 add si,0x1000
 ; Zutaten-String in SCR_LINE kopieren (Segmentwechsel)
 mov ax,[ST_ESEG]
 mov di,SCR_LINE
 mov cx,240
 call copy_str_to
 jmp .parse
.own:
 and ax,0x7fff
 mov bl,3
 call own_field
 jc .no_ing
 ; Feld in SCR_LINE kopieren
 push si
 push cx
 mov es,[ST_BUF3]
 mov di,SCR_LINE
 xor bx,bx
.copy_own:
 cmp bx,cx
 jae .copy_done
 cmp bx,240
 jae .copy_done
 mov al,[es:si+bx]
 mov [es:di+bx],al
 inc bx
 jmp .copy_own
.copy_done:
 mov byte [es:di+bx],0
 pop cx
 pop si
.parse:
 ; SCR_LINE an ';' trennen und einzeln anhaengen
 mov es,[ST_BUF3]
 mov si,SCR_LINE
 xor di,di                       ; uebernommen
.item_loop:
 cmp byte [es:si],0
 je .finish
 cmp byte [es:si],' '
 jne .item_start
 inc si
 jmp .item_loop
.item_start:
 mov bx,si
.scan:
 cmp byte [es:si],0
 je .item_end
 cmp byte [es:si],';'
 je .item_end
 inc si
 jmp .scan
.item_end:
 mov cx,si
 sub cx,bx
 jz .next_item
 push si
 mov si,bx
 call shop_add
 pop si
 jc .full
 inc di
.next_item:
 cmp byte [es:si],0
 je .finish
 inc si
 jmp .item_loop
.full:
 mov si,str_shop_full
 call set_status
 mov byte [ST_STATUSCOL],COL_RED
 jmp .save_anyway
.finish:
 test di,di
 jz .no_ing
.save_anyway:
 call save_shop
 jc .save_err
 ; Status: "N Zutaten in die Einkaufsliste uebernommen"
 mov si,str_added1
 call set_status
 push es
 mov es,[ST_BUF3]
 mov bx,SCR_STATUS
.find_end:
 cmp byte [es:bx],0
 je .found_end
 inc bx
 jmp .find_end
.found_end:
 mov ax,di
 cmp ax,10
 jb .one_digit
 push bx
 mov bx,10
 xor dx,dx
 div bx
 pop bx
 add al,'0'
 mov [es:bx],al
 inc bx
 mov ax,dx
.one_digit:
 add al,'0'
 mov [es:bx],al
 inc bx
 mov byte [es:bx],0
 pop es
 mov si,str_added2
 call status_append_cs
 jmp .done
.no_ing:
 mov si,str_no_ing
 call set_status
 mov byte [ST_STATUSCOL],COL_RED
 jmp .done
.save_err:
 mov si,str_err_save
 call set_status
 mov byte [ST_STATUSCOL],COL_RED
.done:
 pop es
 pop di
 pop si
 pop cx
 pop bx
 pop ax
 ret

status_append_cs:
 push ax
 push bx
 push si
 push es
 mov es,[ST_BUF3]
 mov bx,SCR_STATUS
.find:
 cmp byte [es:bx],0
 je .copy
 inc bx
 cmp bx,SCR_STATUS+120
 jae .done
 jmp .find
.copy:
 mov al,[cs:si]
 mov [es:bx],al
 inc si
 inc bx
 test al,al
 jnz .copy
.done:
 pop es
 pop si
 pop bx
 pop ax
 ret

; Druckdatei KOCHEINK.TXT (CP850, CRLF) in DOCUMENT schreiben
; Druckdatei KOCHEINK.TXT schreiben: Ueberschrift und Einkaufsliste aus BUF3
; in den Detailpuffer umkodieren (GEOS-Zeichensatz nach CP850, \n wird
; CR+LF), dann als ganze Datei in DOCUMENT schreiben. Kein direkter Druck,
; weil das SDK keine Druck-API belegt (siehe Dateikopf).
write_print_file:
 push ax
 push bx
 push cx
 push si
 push di
 push es
 mov es,[ST_BUF3]
 mov di,DET_OFF
 mov si,str_print_head
.head_copy:
 mov al,[cs:si]
 test al,al
 jz .head_done
 call geos_to_cp850
 mov [es:di],al
 inc si
 inc di
 jmp .head_copy
.head_done:
 mov si,SHOP_OFF
 mov bx,SHOP_OFF
 add bx,[ST_SHOPLEN]
.body_loop:
 cmp si,bx
 jae .body_done
 mov al,[es:si]
 inc si
 cmp al,10
 je .crlf
 call geos_to_cp850
 mov [es:di],al
 inc di
 jmp .body_loop
.crlf:
 mov byte [es:di],13
 mov byte [es:di+1],10
 add di,2
 jmp .body_loop
.body_done:
 mov byte [es:di],13
 mov byte [es:di+1],10
 add di,2
 mov cx,di
 sub cx,DET_OFF
 mov si,print_paths
 mov di,DET_OFF
 call write_file
 jc .err
 mov si,str_print_ok
 call set_status
 jmp .done
.err:
 mov si,str_print_err
 call set_status
 mov byte [ST_STATUSCOL],COL_RED
.done:
 pop es
 pop di
 pop si
 pop cx
 pop bx
 pop ax
 ret

; Ein Zeichen AL vom GEOS-Zeichensatz nach CP850 uebersetzen (Umlaute und
; sz, dazu e-Akut); alles andere bleibt, weil ASCII in beiden Zeichensaetzen
; gleich liegt.
geos_to_cp850:                    ; AL -> AL
 cmp al,0x8a
 je .ae
 cmp al,0x9a
 je .oe
 cmp al,0x9f
 je .ue
 cmp al,0x80
 je .Ae
 cmp al,0x85
 je .Oe
 cmp al,0x86
 je .Ue
 cmp al,0xa7
 je .sz
 cmp al,0x8e
 je .ee
 ret
.ae:
 mov al,0x84
 ret
.oe:
 mov al,0x94
 ret
.ue:
 mov al,0x81
 ret
.Ae:
 mov al,0x8e
 ret
.Oe:
 mov al,0x99
 ret
.Ue:
 mov al,0x9a
 ret
.sz:
 mov al,0xe1
 ret
.ee:
 mov al,0x82
 ret

; ---------------------------------------------------------- Suche
; Normalisieren: klein, ae/oe/ue/ss statt Umlauten.
; Quelle AX:SI NUL-terminiert -> Ziel DI in BUF3, max CX.
; Text fuer die Suche normalisieren: Quelle AX:SI (NUL-Text) nach BUF3:DI,
; hoechstens CX Zeichen. Kleinschreibung, Umlaute werden ae/oe/ue, sz wird
; ss, damit man auch ohne Umlaut-Tasten findet. Die Zwei-Zeichen-Ersetzungen
; pruefen die Grenze vor dem zweiten Zeichen erneut.
normalize_str:
 push bx
 push si
 push di
 push es
 push ds
 mov bx,[ST_BUF3]
 mov ds,ax
 mov es,bx
 xor bx,bx
.loop:
 mov al,[si]
 test al,al
 jz .term
 inc si
 cmp bx,cx
 jae .term
 cmp al,0x8a
 je .ae
 cmp al,0x80
 je .ae
 cmp al,0x9a
 je .oe
 cmp al,0x85
 je .oe
 cmp al,0x9f
 je .ue
 cmp al,0x86
 je .ue
 cmp al,0xa7
 je .ss
 cmp al,'A'
 jb .store
 cmp al,'Z'
 ja .store
 add al,32
.store:
 mov [es:di+bx],al
 inc bx
 jmp .loop
.ae:
 mov byte [es:di+bx],'a'
 inc bx
 cmp bx,cx
 jae .term
 mov byte [es:di+bx],'e'
 inc bx
 jmp .loop
.oe:
 mov byte [es:di+bx],'o'
 inc bx
 cmp bx,cx
 jae .term
 mov byte [es:di+bx],'e'
 inc bx
 jmp .loop
.ue:
 mov byte [es:di+bx],'u'
 inc bx
 cmp bx,cx
 jae .term
 mov byte [es:di+bx],'e'
 inc bx
 jmp .loop
.ss:
 mov byte [es:di+bx],'s'
 inc bx
 cmp bx,cx
 jae .term
 mov byte [es:di+bx],'s'
 inc bx
 jmp .loop
.term:
 mov byte [es:di+bx],0
 pop ds
 pop es
 pop di
 pop si
 pop bx
 ret

; Teilstring in BUF3: SI=Text, DI=Suchwort (beide NUL). CF=1 gefunden.
; Teilstring suchen: aeussere Schleife rueckt die Start-position im Text SI
; vor, innere vergleicht das Suchwort DI Zeichen fuer Zeichen. Leeres
; Suchwort gilt als gefunden, Textende vor Wortende als nicht gefunden. CF=1
; gefunden.
contains_str:
 push ax
 push bx
 push cx
 push si
 push di
 push es
 mov es,[ST_BUF3]
.outer:
 cmp byte [es:si],0
 je .not_found
 push si
 push di
.inner:
 cmp byte [es:di],0
 je .found_pop
 mov al,[es:si]
 test al,al
 jz .not_found_pop
 cmp al,[es:di]
 jne .next_pos
 inc si
 inc di
 jmp .inner
.next_pos:
 pop di
 pop si
 inc si
 jmp .outer
.found_pop:
 pop di
 pop si
.found:
 stc
 jmp .out
.not_found_pop:
 pop di
 pop si
.not_found:
 clc
.out:
 pop es
 pop di
 pop si
 pop cx
 pop bx
 pop ax
 ret

; Suche ausfuehren: Eingabe -> SCR_NORM, Treffer in SCR_LIST
; Suche ausfuehren: Eingabe normalisieren (SCR_NORM), dann alle eingebauten
; Eintraege (Titel und Text, der Text enthaelt die Zutaten) und alle eigenen
; Rezepte (Titel, Zutaten, Schritte) normalisiert in den Detailpuffer
; kopieren und mit contains_str pruefen. Treffer landen kodiert wie in
; build_list in SCR_LIST, hoechstens 120; danach zeigt die Liste sie als
; CAT_SUCHE, Eingabe wird geleert.
do_search:
 push ax
 push bx
 push cx
 push si
 push di
 push es
 cmp word [ST_INLEN],0
 je .empty
 mov ax,[ST_BUF3]
 mov si,SCR_INPUT
 mov di,SCR_NORM
 mov cx,60
 call normalize_str
 mov es,[ST_BUF3]
 xor di,di                       ; Trefferzahl
 xor bx,bx                       ; eingebauter Index
; Eingebaute Eintraege durchsuchen: erst Titel, bei Misserfolg den ganzen
; Text; ein Treffer genuegt, der Eintrag wird einmal aufgenommen und die
; Schleife geht weiter.
.builtin_loop:
 cmp bx,ENTRY_COUNT
 jae .own_part
 mov ax,bx
 call entry_locate
 ; Titel+Info+Text+Zutaten normalisiert in DET-Puffer pruefen:
 ; Text allein enthaelt Zutaten; Titel extra pruefen.
 mov es,[ST_ESEG]
 push bx
 mov bx,[ST_EOFF]
 mov si,[es:bx]
 add si,0x1000
 mov ax,[ST_ESEG]
 push di
 mov di,DET_OFF
 mov cx,0xe00
 call normalize_str
 pop di
 pop bx
 mov si,DET_OFF
 push di
 mov di,SCR_NORM
 call contains_str
 pop di
 jc .hit
 mov es,[ST_ESEG]
 push bx
 mov bx,[ST_EOFF]
 mov si,[es:bx+4]
 add si,0x1000
 mov ax,[ST_ESEG]
 push di
 mov di,DET_OFF
 mov cx,0xe00
 call normalize_str
 pop di
 pop bx
 mov si,DET_OFF
 push di
 mov di,SCR_NORM
 call contains_str
 pop di
 jnc .next_builtin
.hit:
 mov es,[ST_BUF3]
 mov si,di
 add si,si
 add si,SCR_LIST
 mov [es:si],bx
 inc di
 cmp di,120
 jae .own_part
.next_builtin:
 inc bx
 jmp .builtin_loop
.own_part:
 xor bx,bx
.own_loop:
 cmp bx,[ST_OWNCOUNT]
 jae .finish
 cmp di,120
 jae .finish
 ; Titel, Zutaten, Schritte pruefen (Felder 1,3,4)
 mov cx,1
.field_loop:
 push bx
 push cx
 push di
 mov ax,bx
 mov bl,cl
 call own_field
 pop di
 mov [ST_TMP],cx                 ; Feldlaenge sichern
 pop cx
 pop bx
 jc .next_field
 ; Feld in SCR_LINE kopieren + NUL, dann normalisieren
 push bx
 push cx
 push di
 push si
 push cx
 mov cx,[ST_TMP]
 mov es,[ST_BUF3]
 mov di,SCR_LINE
 xor bx,bx
.copy_f:
 cmp bx,cx
 jae .copy_f_done
 cmp bx,500
 jae .copy_f_done
 mov al,[es:si+bx]
 mov [es:di+bx],al
 inc bx
 jmp .copy_f
.copy_f_done:
 mov byte [es:di+bx],0
 pop cx
 pop si
 mov ax,[ST_BUF3]
 mov si,SCR_LINE
 mov di,DET_OFF
 mov cx,0xe00
 call normalize_str
 mov si,DET_OFF
 mov di,SCR_NORM
 call contains_str
 pop di
 pop cx
 pop bx
 jc .own_hit
.next_field:
 cmp cx,1
 je .field3
 cmp cx,3
 je .field4
 jmp .next_own
.field3:
 mov cx,3
 jmp .field_loop
.field4:
 mov cx,4
 jmp .field_loop
.own_hit:
 mov es,[ST_BUF3]
 mov si,di
 add si,si
 add si,SCR_LIST
 mov ax,bx
 or ax,0x8000
 mov [es:si],ax
 inc di
.next_own:
 inc bx
 jmp .own_loop
.finish:
 mov [ST_LISTCOUNT],di
 mov word [ST_SEL],0
 mov word [ST_TOP],0
 mov byte [ST_CAT],CAT_SUCHE
 mov byte [ST_MODE],MODE_LIST
 call input_clear
 test di,di
 jnz .hits
 mov si,str_no_hits
 call set_status
 mov byte [ST_STATUSCOL],COL_RED
 jmp .done
.hits:
 mov si,str_hits
 call set_status
 jmp .done
.empty:
 mov si,str_search_empty
 call set_status
 mov byte [ST_STATUSCOL],COL_RED
.done:
 pop es
 pop di
 pop si
 pop cx
 pop bx
 pop ax
 ret

; ---------------------------------------------------------- Eigenes Rezept
; Neues eigenes Rezept beginnen: Feldpuffer loeschen (380h Byte ab ED_TITLE
; decken alle sechs Felder ab), Feld 0, keine Kategorie, Editor-Modus,
; Eingabe leer.
start_edit:
 push es
 push di
 mov es,[ST_BUF3]
 mov di,ED_TITLE
 mov cx,0x380
.zero:
 mov byte [es:di],0
 inc di
 loop .zero
 pop di
 pop es
 mov byte [ST_FIELD],0
 mov byte [ST_EDITCAT],0
 mov byte [ST_MODE],MODE_EDIT
 mov byte [ST_TOPREQ],1
 mov word [ST_TOP],0
 call input_clear
 mov si,str_edit_start
 call set_status
 ret

; Aktuelles Eingabefeld in Feldpuffer uebernehmen, CF=1 ungueltig
; Eingabezeile ins aktuelle Feld uebernehmen. Feldgrenzen: Titel/Info 60,
; Zutaten 240, Anleitung 480, Tipp 120 Zeichen (Schutzwerte passend zu den
; Feldpuffer-Abstaenden). Kategorie-Feld ist Sonderfall: genau eine Ziffer
; 1..9, sonst CF=1 und der Aufrufer meldet den Fehler.
store_field:
 push ax
 push bx
 push cx
 push si
 push di
 push es
 mov es,[ST_BUF3]
 cmp byte [ST_FIELD],1
 je .cat_field
 cmp byte [ST_FIELD],0
 je .title
 cmp byte [ST_FIELD],2
 je .info
 cmp byte [ST_FIELD],3
 je .ing
 cmp byte [ST_FIELD],4
 je .body
 mov di,ED_TIPP
 mov cx,120
 jmp .copy
.title:
 mov di,ED_TITLE
 mov cx,60
 jmp .copy
.info:
 mov di,ED_INFO
 mov cx,60
 jmp .copy
.ing:
 mov di,ED_ING
 mov cx,240
 jmp .copy
.body:
 mov di,ED_BODY
 mov cx,480
.copy:
 mov si,SCR_INPUT
 xor bx,bx
.copy_loop:
 cmp bx,cx
 jae .term
 mov al,[es:si+bx]
 mov [es:di+bx],al
 test al,al
 jz .ok
 inc bx
 jmp .copy_loop
.term:
 mov byte [es:di+bx],0
.ok:
 clc
 jmp .out
.cat_field:
 mov al,[es:SCR_INPUT]
 cmp al,'1'
 jb .bad
 cmp al,'9'
 ja .bad
 cmp byte [es:SCR_INPUT+1],0
 jne .bad
 sub al,'0'
 mov [ST_EDITCAT],al
 clc
 jmp .out
.bad:
 stc
.out:
 pop es
 pop di
 pop si
 pop cx
 pop bx
 pop ax
 ret

; Feldpuffer in Eingabe laden (beim Zurueckblaettern)
; Feldpuffer zurueck in die Eingabezeile laden (beim Vor-/ Zurueckblaettern
; im Editor), Laenge mitzaehlen; Kategorie wird wieder zur einzelnen Ziffer
; oder leerer Eingabe.
load_field_input:
 push ax
 push bx
 push si
 push di
 push es
 mov es,[ST_BUF3]
 cmp byte [ST_FIELD],1
 je .cat_field
 cmp byte [ST_FIELD],0
 je .title
 cmp byte [ST_FIELD],2
 je .info
 cmp byte [ST_FIELD],3
 je .ing
 cmp byte [ST_FIELD],4
 je .body
 mov si,ED_TIPP
 jmp .copy
.title:
 mov si,ED_TITLE
 jmp .copy
.info:
 mov si,ED_INFO
 jmp .copy
.ing:
 mov si,ED_ING
 jmp .copy
.body:
 mov si,ED_BODY
.copy:
 mov di,SCR_INPUT
 xor bx,bx
.copy_loop:
 mov al,[es:si+bx]
 mov [es:di+bx],al
 test al,al
 jz .len_done
 inc bx
 cmp bx,480
 jb .copy_loop
 mov byte [es:di+bx],0
.len_done:
 mov [ST_INLEN],bx
 jmp .out
.cat_field:
 cmp byte [ST_EDITCAT],0
 je .cat_empty
 mov al,[ST_EDITCAT]
 add al,'0'
 mov [es:SCR_INPUT],al
 mov byte [es:SCR_INPUT+1],0
 mov word [ST_INLEN],1
 jmp .out
.cat_empty:
 call input_clear
.out:
 pop es
 pop di
 pop si
 pop bx
 pop ax
 ret

; Eingabe im Editor: Feld sichern, naechstes Feld laden; nach dem letzten
; Feld (Tipp) wird gespeichert. Ungueltige Kategorie bleibt stehen und
; meldet sich im Status.
edit_next:
 call store_field
 jc .bad_cat
 cmp byte [ST_FIELD],5
 jae .save
 inc byte [ST_FIELD]
 call load_field_input
 call status_clear
 ret
.save:
 call save_new_recipe
 ret
.bad_cat:
 mov si,str_bad_cat
 call set_status
 mov byte [ST_STATUSCOL],COL_RED
 ret

edit_prev:
 call store_field
 cmp byte [ST_FIELD],0
 je .done
 dec byte [ST_FIELD]
 call load_field_input
.done:
 ret

; Eigenes Rezept speichern: aktuelles Feld sichern, Pflichtfelder (Titel,
; Kategorie, Zutaten, Anleitung) pruefen, beschaedigte EIGEN.DAT nie
; ueberschreiben, Platz grosszuegig mit 1200 Byte Reserve pruefen. Neuer
; Datei zuerst die Kennung "KOCHBUCH1\n" geben, dann den Rekord
; "@\n<kat>\n<titel>\n..." ueber append_char/ append_bufz anhaengen (ST_TMP
; zeigt ans Dateiende im Puffer), Laenge/Anzahl fortschreiben und speichern.
save_new_recipe:
 push ax
 push bx
 push cx
 push si
 push di
 push es
 call store_field
 jc .bad_cat
 ; Pflichtfelder pruefen
 mov es,[ST_BUF3]
 cmp byte [es:ED_TITLE],0
 je .missing
 cmp byte [ST_EDITCAT],0
 je .missing
 cmp byte [es:ED_ING],0
 je .missing
 cmp byte [es:ED_BODY],0
 je .missing
 cmp byte [ST_OWNCORRUPT],0
 jne .corrupt
 ; Platz pruefen (grosszuegig 1200 Byte)
 mov ax,[ST_OWNLEN]
 add ax,1200
 cmp ax,OWN_MAX
 ja .full
 ; Kopf anlegen, falls Datei neu
 cmp word [ST_OWNLEN],0
 jne .append
 mov di,OWN_OFF
 mov si,str_own_magic
.copy_magic:
 mov al,[cs:si]
 test al,al
 jz .magic_done
 mov [es:di],al
 inc si
 inc di
 jmp .copy_magic
.magic_done:
 mov byte [es:di],10
 inc di
 mov ax,di
 sub ax,OWN_OFF
 mov [ST_OWNLEN],ax
.append:
 mov word [ST_TMP],OWN_OFF
 mov ax,[ST_OWNLEN]
 add [ST_TMP],ax
 mov al,'@'
 call append_char
 mov al,10
 call append_char
 mov al,[ST_EDITCAT]
 add al,'0'
 call append_char
 mov al,10
 call append_char
 mov si,ED_TITLE
 call append_bufz
 mov al,10
 call append_char
 mov si,ED_INFO
 call append_bufz
 mov al,10
 call append_char
 mov si,ED_ING
 call append_bufz
 mov al,10
 call append_char
 mov si,ED_BODY
 call append_bufz
 mov al,10
 call append_char
 mov si,ED_TIPP
 call append_bufz
 mov al,10
 call append_char
 mov ax,[ST_TMP]
 sub ax,OWN_OFF
 mov [ST_OWNLEN],ax
 inc word [ST_OWNCOUNT]
 call save_own
 jc .save_err
 call input_clear
 mov si,str_saved
 call set_status
 ; neues Rezept gleich zeigen
 mov ax,[ST_OWNCOUNT]
 dec ax
 or ax,0x8000
 call open_detail
 mov si,str_saved
 call set_status
 jmp .done
.missing:
 mov si,str_missing_fields
 call set_status
 mov byte [ST_STATUSCOL],COL_RED
 jmp .done
.bad_cat:
 mov si,str_bad_cat
 call set_status
 mov byte [ST_STATUSCOL],COL_RED
 jmp .done
.corrupt:
 mov si,str_own_corrupt
 call set_status
 mov byte [ST_STATUSCOL],COL_RED
 jmp .done
.full:
 mov si,str_own_full
 call set_status
 mov byte [ST_STATUSCOL],COL_RED
 jmp .done
.save_err:
 ; Rueckbau: Anzahl zurueck, Laenge neu aus Datei lesen waere
 ; sicherer; hier nur Anzahl korrigieren und Fehler melden.
 dec word [ST_OWNCOUNT]
 mov si,str_err_save
 call set_status
 mov byte [ST_STATUSCOL],COL_RED
.done:
 pop es
 pop di
 pop si
 pop cx
 pop bx
 pop ax
 ret

; NUL-Text SI aus BUF3 an ST_TMP anhaengen (Feldinhalte beim Speichern); die
; Grenze prueft append_char bei jedem Byte.
append_bufz:                      ; SI NUL-Text BUF3 an ST_TMP
 push ax
 push si
 push es
 mov es,[ST_BUF3]
.loop:
 mov al,[es:si]
 test al,al
 jz .done
 call append_char
 inc si
 jmp .loop
.done:
 pop es
 pop si
 pop ax
 ret

; ---------------------------------------------------------- Navigation
go_home:
 mov byte [ST_MODE],MODE_HOME
 mov byte [ST_TOPREQ],1
 mov word [ST_TOP],0
 call build_home_list
 call status_clear
 ret

; Kategorie AL oeffnen: Liste neu bauen, Listenmodus, von oben zeigen.
open_category:                    ; AL=Kategorie 0..12
 mov [ST_CAT],al
 mov byte [ST_TOPREQ],1
 mov word [ST_TOP],0
 call build_list
 mov byte [ST_MODE],MODE_LIST
 call status_clear
 ret

; Auswahl oeffnen je Modus: Startseite oeffnet die Kategorie (Zeile 12 ist
; Eigene), Liste oeffnet das Rezept aus SCR_LIST, Einkaufsliste schaltet den
; Haken um.
open_selected:
 cmp byte [ST_MODE],MODE_HOME
 je .home
 cmp byte [ST_MODE],MODE_LIST
 je .list
 cmp byte [ST_MODE],MODE_SHOP
 je .shop
 ret
.home:
 mov ax,[ST_SEL]
 cmp ax,12
 je .eigene
 call open_category
 ret
.eigene:
 mov al,CAT_EIGENE
 call open_category
 ret
.list:
 mov ax,[ST_SEL]
 cmp ax,[ST_LISTCOUNT]
 jae .done
 push es
 mov es,[ST_BUF3]
 mov bx,ax
 add bx,bx
 mov ax,[es:SCR_LIST+bx]
 pop es
 call open_detail
.done:
 ret
.shop:
 call shop_toggle
 ret

; Zurueck (Esc/Knopf): Detail geht in seine Liste zurueck -bei Suche bleibt
; SCR_LIST stehen, sonst wird die Kategorie neu gebaut, damit neue eigene
; Rezepte auftauchen; alle anderen Modi gehen auf die Startseite.
back_action:
 cmp byte [ST_MODE],MODE_DETAIL
 je .to_list
 cmp byte [ST_MODE],MODE_LIST
 je .to_home
 cmp byte [ST_MODE],MODE_SHOP
 je .to_home
 cmp byte [ST_MODE],MODE_HELP
 je .to_home
 cmp byte [ST_MODE],MODE_EDIT
 je .to_home
 ret
.to_list:
 cmp byte [ST_CAT],CAT_SUCHE
 je .list_mode
 ; Kategorie des Details wieder aufbauen (Suche bleibt erhalten,
 ; weil SCR_LIST nicht neu gebaut wird)
 call build_list
.list_mode:
 mov byte [ST_MODE],MODE_LIST
 call status_clear
 ret
.to_home:
 call go_home
 ret

; Auswahl eine Zeile abwaerts, an der jeweiligen Obergrenze (13 Kategorien,
; Listen-/Einkaufsanzahl) ist Schluss. Im Detail/Hilfe bedeutet Abwaerts:
; drei Zeilen scrollen.
sel_down:
 cmp byte [ST_MODE],MODE_DETAIL
 je .scroll_down
 cmp byte [ST_MODE],MODE_HELP
 je .scroll_down
 mov ax,[ST_SEL]
 inc ax
 cmp byte [ST_MODE],MODE_HOME
 je .home_cap
 cmp byte [ST_MODE],MODE_SHOP
 je .shop_cap
 cmp ax,[ST_LISTCOUNT]
 jae .done
 mov [ST_SEL],ax
 mov byte [ST_TOPREQ],2
 ret
.home_cap:
 cmp ax,13
 jae .done
 mov [ST_SEL],ax
 mov byte [ST_TOPREQ],2
 ret
.shop_cap:
 cmp ax,[ST_SHOPCOUNT]
 jae .done
 mov [ST_SEL],ax
.done:
 cmp byte [ST_MODE],MODE_DETAIL
 je .ret
 cmp byte [ST_MODE],MODE_HELP
 je .ret
 cmp byte [ST_MODE],MODE_EDIT
 je .ret
 mov byte [ST_TOPREQ],2
.ret:
 ret
.scroll_down:
 add word [ST_TOP],3
 mov byte [ST_TOPREQ],2
 ret

; Auswahl eine Zeile aufwaerts bzw. im Detail drei Zeilen zurueckscrollen,
; nie unter null.
sel_up:
 cmp byte [ST_MODE],MODE_DETAIL
 je .scroll_up
 cmp byte [ST_MODE],MODE_HELP
 je .scroll_up
 cmp word [ST_SEL],0
 je .done
 dec word [ST_SEL]
 mov byte [ST_TOPREQ],2
.done:
 ret
.scroll_up:
 cmp word [ST_TOP],3
 jb .zero
 sub word [ST_TOP],3
 jmp .set
.zero:
 mov word [ST_TOP],0
.set:
 mov byte [ST_TOPREQ],2
 ret

; Seite abwaerts: Auswahl um ROWS Zeilen weiter, auf den letzten Eintrag
; geklemmt (leere Liste bleibt bei null); im Detail um ROWS-2 Zeilen
; scrollen, damit zwei Zeilen als Anschluss sichtbar bleiben (mindestens
; eine).
page_down:
 mov byte [ST_TOPREQ],2
 cmp byte [ST_MODE],MODE_DETAIL
 je .scroll
 cmp byte [ST_MODE],MODE_HELP
 je .scroll
 xor bh,bh
 mov bl,[ST_ROWS]
 add [ST_SEL],bx
 mov ax,[ST_SEL]
 cmp byte [ST_MODE],MODE_HOME
 je .home_cap
 cmp byte [ST_MODE],MODE_SHOP
 je .shop_cap
 cmp ax,[ST_LISTCOUNT]
 jb .done
 mov ax,[ST_LISTCOUNT]
 test ax,ax
 jz .zero
 dec ax
 mov [ST_SEL],ax
 ret
.home_cap:
 cmp ax,13
 jb .done
 mov word [ST_SEL],12
 ret
.shop_cap:
 cmp ax,[ST_SHOPCOUNT]
 jb .done
 mov ax,[ST_SHOPCOUNT]
 test ax,ax
 jz .zero
 dec ax
 mov [ST_SEL],ax
 ret
.zero:
 mov word [ST_SEL],0
.done:
 ret
.scroll:
 xor bh,bh
 mov bl,[ST_ROWS]
 sub bx,2
 jnc .add
 mov bx,1
.add:
 add [ST_TOP],bx
 mov byte [ST_TOPREQ],2
 ret

page_up:
 mov byte [ST_TOPREQ],2
 cmp byte [ST_MODE],MODE_DETAIL
 je .scroll
 cmp byte [ST_MODE],MODE_HELP
 je .scroll
 xor bh,bh
 mov bl,[ST_ROWS]
 cmp [ST_SEL],bx
 jb .zero
 sub [ST_SEL],bx
 ret
.zero:
 mov word [ST_SEL],0
 ret
.scroll:
 xor bh,bh
 mov bl,[ST_ROWS]
 sub bx,2
 jnc .sub
 mov bx,1
.sub:
 cmp [ST_TOP],bx
 jb .szero
 sub [ST_TOP],bx
 jmp .sset
.szero:
 mov word [ST_TOP],0
.sset:
 mov byte [ST_TOPREQ],2
 ret

; Echter Knopf AL=0..6 (feste Leiste unter der View):
; Zurueck, Suche, Einkauf, Einkauf+, Neu, Auf, Ab.
; Modus-Spezialaktionen stehen in den Menues (Haken/Loeschen/
; Speichern) und auf der Tastatur (Eingabe/Esc).
; Echter Knopf AL (0..6) aus der Leiste unter der View: Zurueck, Suche,
; Einkauf, Einkauf+, Neu, Auf, Ab.
act_button:
 push ax
 cmp al,0
 je .back
 cmp al,1
 je .search_btn
 cmp al,2
 je .shop_btn
 cmp al,3
 je .add_btn
 cmp al,4
 je .new_btn
 cmp al,5
 je .up_btn
 call page_down
 jmp .done
.back:
 call back_action
 jmp .done
.search_btn:
 cmp word [ST_INLEN],0
 je .search_hint
 call do_search
 jmp .done
.search_hint:
 mov si,str_search_hint
 call set_status
 jmp .done
.shop_btn:
 mov byte [ST_MODE],MODE_SHOP
 mov word [ST_SEL],0
 mov byte [ST_TOPREQ],1
 mov word [ST_TOP],0
 call status_clear
 jmp .done
.add_btn:
 cmp byte [ST_MODE],MODE_DETAIL
 jne .add_hint
 call add_ingredients
 jmp .done
.add_hint:
 mov si,str_add_hint
 call set_status
 jmp .done
.new_btn:
 call start_edit
 jmp .done
.up_btn:
 call page_up
.done:
 pop ax
 ret
; Tasten-Entprellung: AL=Zeichen, AH=Art (0 Funktion, 1 Buchstabe/Ziffer, 2
; Satzzeichen). Die Uhrzeit wird in Hundertstelsekunden seit Mitternacht als
; 32-Bit-Wert auf dem Stack gebildet (DOS 2Ch liefert Std/Min/Sek/100stel;
; die Multiplikationen zerlegen das in Sekunden mal 100 plus Rest, ohne
; Gleitkomma). Gleiche Taste zu schnell wiederholt wird verworfen:
; Funktionstasten unter 35, Satzzeichen unter 15 Hundertsteln
; (Erfahrungswerte der anderen Apps); Buchstaben nie, wegen
; Doppelbuchstaben.
debounce:
 push bp
 mov bp,sp
 sub sp,4                        ; [bp-2]=jetzt low, [bp-4]=jetzt high
 push bx
 push cx
 push dx
 mov bl,al
 mov bh,ah
 ; Jetzt in Hundertsteln seit Mitternacht -> Stack (nicht
 ; ST_TMP32, das ist die Dateiposition)
 push bx
 mov ah,0x2c
 int 0x21                        ; CH=Std CL=Min DH=Sek DL=1/100
 xor ah,ah
 mov al,ch
 push dx
 push cx
 mov bx,60
 mul bx
 pop cx
 xor ch,ch
 add ax,cx
 mov bx,60
 mul bx                          ; DX:AX = Sekunden
 mov bx,100
 push dx
 mul bx
 mov [bp-2],ax
 mov cx,dx
 pop ax
 mul bx
 add ax,cx
 mov [bp-4],ax
 pop dx
 xor ah,ah
 mov al,dh
 mov bx,100
 mul bx
 add [bp-2],ax
 adc word [bp-4],0
 xor ah,ah
 mov al,dl
 add [bp-2],ax
 adc word [bp-4],0
 pop bx
 cmp bl,[ST_LASTKEY]
 jne .accept
 mov ax,[bp-2]
 sub ax,[ST_LASTKEY_CS]
 mov dx,[bp-4]
 sbb dx,[ST_LASTKEY_CS+2]
 jnz .accept
 cmp bh,0
 je .func_key
 cmp bh,2
 je .punct_key
 jmp .accept                     ; Buchstaben nie entprellen:
 ;                               ; Doppelbuchstaben (Philipper, Himmel)
 ;                               ; muessen immer gehen; Druecken/Loslassen
 ;                               ; trennt DL Bit0 im kbd_char
.punct_key:
 cmp ax,15
 jb .ignore
 jmp .accept
; Steuertasten: Esc leert erst die Eingabe, dann zurueck; Eingabe wirkt je
; Modus (Editor weiter, Einkauf Eintrag hinzufuegen oder Haken, Suche
; starten, Auswahl oeffnen, im Detail blaettern); Rueckschritt loescht ein
; Zeichen; Tab gilt im Editor wie Eingabe; Pfeile/Bild-Tasten bewegen
; Auswahl oder Scrollposition.
.func_key:
 cmp ax,35
 jb .ignore
.accept:
 mov [ST_LASTKEY],bl
 mov ax,[bp-2]
 mov [ST_LASTKEY_CS],ax
 mov ax,[bp-4]
 mov [ST_LASTKEY_CS+2],ax
 mov byte [ST_T1],1
 jmp .out
.ignore:
 mov byte [ST_T1],0
.out:
 pop dx
 pop cx
 pop bx
 add sp,4                        ; wuerde CF loeschen, daher ST_T1
 pop bp
 cmp byte [ST_T1],0
 je .ret_ignore
 clc
 ret
.ret_ignore:
 stc
 ret

; Ist AL ein Eingabezeichen? CF=1 ja. (Buchstaben, Ziffern, Satzzeichen,
; GEOS-Umlaute; VC-Codes 90h..99h sind Funktionstasten)
; Ist AL ein tippbares Zeichen? Druckbares ASCII 32..126 plus die GEOS-
; Umlaute; alles darueber (VC-Codes der Funktionstasten) ist Steuerung. CF=1
; heisst ja.
is_input_char:
 cmp al,32
 jb .no
 cmp al,126
 jbe .yes
 cmp al,0x80
 je .yes
 cmp al,0x85
 je .yes
 cmp al,0x86
 je .yes
 cmp al,0x8a
 je .yes
 cmp al,0x9a
 je .yes
 cmp al,0x9f
 je .yes
 cmp al,0xa7
 je .yes
 cmp al,0x8e
 je .yes
.no:
 clc
 ret
.yes:
 stc
 ret


; Tastatur-Einsprung: DL Bit 0 markiert Loslassen und wird ignoriert, nur
; Druecken zaehlt. Reihenfolge: Esc schliesst offene Infobox, F1 (CX=FF80h)
; oeffnet die Hilfe, bei Datenfehler ist Schluss. Tippbare Zeichen gehen in
; die Eingabe (mit Entprellung je Art), der Rest ist Steuerung. Leertaste
; bei leerer Eingabe oeffnet die Auswahl bzw. blaettert im Detail, statt ein
; Leerzeichen zu tippen.
kbd_char:
 push es
 pop ds
 test dl,0x01
 jnz .done                       ; Loslassen ignorieren
 cmp byte [ST_INFO],0
 je .no_info
 cmp cl,27                       ; ESC schliesst die Info
 jne .no_info
 mov byte [ST_INFO],0
 mov word [ST_INFOWIN],0
 mov ax,0x419a                   ; MSG_GEN_INTERACTION_DISMISS
 mov si,CH_INFO_DLG
 call ui_call
 jmp .done
.no_info:
 ; F1 oeffnet die Hilfe. F1 kommt als CX=0FF80h an
 ; (CH=0FFh Steuerzeichen, CL=80h VC_F1; PDF-Betrachter
 ; prueft Steuer-Tasten so). CL=80h allein mit CH=0 ist
 ; das Eingabezeichen Ae und bleibt Tippen.
 cmp cx,0xff80
 jne .not_f1
 xor ah,ah
 mov al,cl
 call debounce
 jc .done
 call open_help
 jmp .done
.not_f1:
 cmp byte [ST_DATOK],0
 jne .done
 mov al,cl
 push ax
 call is_input_char
 pop ax
 jc .input_char_key
 xor ah,ah
 call debounce
 jc .done
 jmp .func_key
.input_char_key:
 ; Leertaste bei leerer Eingabe: Auswahl oeffnen / blaettern
 cmp al,' '
 jne .not_space
 cmp word [ST_INLEN],0
 jne .not_space
 cmp byte [ST_MODE],MODE_EDIT
 je .not_space
 cmp byte [ST_MODE],MODE_SHOP
 je .not_space
 xor ah,ah
 call debounce
 jc .done
 cmp byte [ST_MODE],MODE_DETAIL
 je .space_page
 cmp byte [ST_MODE],MODE_HELP
 je .space_page
 call open_selected
 jmp .redraw
.space_page:
 call page_down
 jmp .redraw
.not_space:
 mov ah,2
 cmp al,'0'
 jb .debounce_input
 cmp al,'9'
 jbe .letter_key
 cmp al,'A'
 jb .debounce_input
 cmp al,'Z'
 jbe .letter_key
 cmp al,'a'
 jb .debounce_input
 cmp al,'z'
 ja .debounce_input
.letter_key:
 mov ah,1
.debounce_input:
 call debounce
 jc .done
 mov al,cl
 cmp word [ST_INLEN],480
 jae .done
 push es
 mov es,[ST_BUF3]
 mov bx,[ST_INLEN]
 mov [es:SCR_INPUT+bx],al
 inc bx
 mov byte [es:SCR_INPUT+bx],0
 pop es
 inc word [ST_INLEN]
 jmp .redraw
.func_key:
 mov al,cl
 cmp al,27
 je .esc
 cmp al,13
 je .enter
 cmp al,8
 je .backspace
 cmp al,9
 je .tab
 cmp al,0x90
 je .up
 cmp al,0x91
 je .down
 cmp al,0x92
 je .right
 cmp al,0x93
 je .left
 cmp al,0x96
 je .pgup
 cmp al,0x97
 je .pgdn
 jmp .redraw
.esc:
 cmp word [ST_INLEN],0
 je .esc_back
 call input_clear
 jmp .redraw
.esc_back:
 call back_action
 jmp .redraw
.enter:
 cmp byte [ST_MODE],MODE_EDIT
 je .enter_edit
 cmp byte [ST_MODE],MODE_SHOP
 je .enter_shop
 cmp word [ST_INLEN],0
 jne .enter_search
 cmp byte [ST_MODE],MODE_DETAIL
 je .enter_page
 cmp byte [ST_MODE],MODE_HELP
 je .enter_page
 call open_selected
 jmp .redraw
.enter_page:
 call page_down
 jmp .redraw
.enter_search:
 call do_search
 jmp .redraw
.enter_shop:
 cmp word [ST_INLEN],0
 je .enter_tick
 push es
 push si
 push cx
 mov es,[ST_BUF3]
 mov si,SCR_INPUT
 mov cx,[ST_INLEN]
 call shop_add
 pop cx
 pop si
 pop es
 jc .shop_full
 call save_shop
 jc .save_err
 call input_clear
 mov si,str_shop_added
 call set_status
 jmp .redraw
.shop_full:
 mov si,str_shop_full
 call set_status
 mov byte [ST_STATUSCOL],COL_RED
 jmp .redraw
.save_err:
 mov si,str_err_save
 call set_status
 mov byte [ST_STATUSCOL],COL_RED
 jmp .redraw
.enter_tick:
 call shop_toggle
 jmp .redraw
.enter_edit:
 call edit_next
 jmp .redraw
.backspace:
 cmp word [ST_INLEN],0
 je .done
 dec word [ST_INLEN]
 push es
 mov es,[ST_BUF3]
 mov bx,[ST_INLEN]
 mov byte [es:SCR_INPUT+bx],0
 pop es
 jmp .redraw
.tab:
 cmp byte [ST_MODE],MODE_EDIT
 je .enter_edit
 jmp .done
.up:
 call sel_up
 jmp .redraw
.down:
 call sel_down
 jmp .redraw
.right:
 call page_down
 jmp .redraw
.left:
 call page_up
 jmp .redraw
.pgup:
 call page_up
 jmp .redraw
.pgdn:
 call page_down
 jmp .redraw
.redraw:
 call redraw_full
.done:
 retf

; Klick in die View: CX/DX von Fenster- in Dokument-koordinaten umrechnen
; (Ursprung abziehen). Klicks in Status/Eingabe (unter TEXTBOT) und im
; Editor tun nichts. In Listen ergibt (y-TEXTY+FRAC)/LH die Zeile; erster
; Klick waehlt, Klick auf die Auswahl oeffnet bzw. hakt ab. Im Detail
; blaettert die obere Haelfte zurueck, die untere vor.
start_select:
 push es
 pop ds
 cmp byte [ST_DATOK],0
 jne .done
 push bx
 sub cx,[ST_ORGX]                ; Klick in Dokumentkoordinaten
 sub dx,[ST_ORGY]
 push cx
 push dx
 mov ax,[ST_TEXTBOT]
 cmp dx,ax
 ja .done_pop       ; Status/Eingabe: kein Listen-Klick
 cmp byte [ST_MODE],MODE_DETAIL
 je .detail_click
 cmp byte [ST_MODE],MODE_HELP
 je .detail_click
 cmp byte [ST_MODE],MODE_EDIT
 je .done_pop
 ; Listen: Zeile aus y
 mov ax,dx
 sub ax,[ST_TEXTY]
 jc .done_pop
 add ax,[ST_FRAC]
 xor dx,dx
 div word [ST_LH]
 add ax,[ST_TOP]
 cmp byte [ST_MODE],MODE_HOME
 je .home_click
 cmp byte [ST_MODE],MODE_SHOP
 je .shop_click
 cmp ax,[ST_LISTCOUNT]
 jae .done_pop
 cmp ax,[ST_SEL]
 je .open_click
 mov [ST_SEL],ax
 jmp .redraw_pop
.home_click:
 cmp ax,13
 jae .done_pop
 cmp ax,[ST_SEL]
 je .open_click
 mov [ST_SEL],ax
 jmp .redraw_pop
.shop_click:
 cmp ax,[ST_SHOPCOUNT]
 jae .done_pop
 cmp ax,[ST_SEL]
 je .tick_click
 mov [ST_SEL],ax
 jmp .redraw_pop
.tick_click:
 call shop_toggle
 jmp .redraw_pop
.open_click:
 call open_selected
 jmp .redraw_pop
.detail_click:
 mov ax,[ST_TEXTY]
 cmp dx,ax
 jb .done_pop
 cmp dx,[ST_TEXTBOT]
 ja .done_pop
 mov ax,[ST_TEXTY]
 add ax,[ST_TEXTBOT]
 shr ax,1
 cmp dx,ax
 jae .page_fwd
 call page_up
 jmp .redraw_pop
.page_fwd:
 call page_down
.redraw_pop:
 call redraw_full
.done_pop:
 pop dx
 pop cx
 pop bx
.done:
 retf

; Texte im GEOS-Zeichensatz (Umlaute als Bytewerte, siehe Dateikopf), viele
; als Zahlenfolgen, damit kein Editor die Bytes umkodiert. Darunter
; Kategorie-/Feld-/Hinweistabellen als Wortlisten fuer den Indexzugriff, der
; Hilfetext, die Pfadkandidaten (C:, ohne Laufwerk, relativ) und die
; Breitentabellen.
; ---------------------------------------------------------- Texte
str_add_hint: db 'Einkauf+ geht im ge',0x9a,'ffneten Rezept.',0
str_nur_shop: db 'Das geht in der Einkaufsliste.',0
str_nur_edit: db 'Speichern geht beim neuen Rezept.',0
str_kochbuch: db 75,111,99,104,98,117,99,104,0
str_info_version: db 'Version 1.4.3 f',0x9f,'r GeoWorks Ensemble 1.*',0
str_info1: db '106 Rezepte in neun Kategorien, dazu',0
str_info2: db 'Men',0x9f,'vorschl',0x8a,'ge, Gew',0x9f,'rz- und Kr',0x8a,'uterkunde.',0
str_info3: db 'Einkaufsliste mit Druckdatei, eigene Rezepte',0
str_info4: db 'wachsen in DOCUMENT\KOCHBUCH\EIGEN.DAT.',0
str_info5: db 'Hilfe: Men',0x9f,' Hilfe oder Taste F1.',0
str_info_copy: db '2026 ',0xa9,' by M',0x9a,'llerjaner',0
str_info_author: db 'Johannes M',0x9a,'ller, Syhra',0
; KI-Zeile der Infobox, Wortlaut exakt wie von Johannes vorgegeben.
str_info_ki: db 'Programmiert mit Hilfe von KI (Muse, ChatGPT und Claude)',0
str_hilfe: db 72,105,108,102,101,0
str_suche_titel: db 83,117,99,104,101,0
str_einkauf_titel: db 69,105,110,107,97,117,102,115,108,105,115,116,101,0
str_neu_titel: db 69,105,103,101,110,101,115,32,82,101,122,101,112,116,0
str_err_data: db 68,105,101,32,101,105,110,103,101,98,97,117,116,101,110,32,82,101,122,101,112,116,100,97,116,101,110,32,115,105,110,100,32,98,101,115,99,104,138,100,105,103,116,46,0
str_err_mem: db 75,101,105,110,32,83,112,101,105,99,104,101,114,32,102,159,114,32,100,105,101,32,80,117,102,102,101,114,46,0
str_err_detail: db 69,105,110,116,114,97,103,32,107,111,110,110,116,101,32,110,105,99,104,116,32,103,101,108,97,100,101,110,32,119,101,114,100,101,110,46,0
str_err_save: db 83,112,101,105,99,104,101,114,110,32,102,101,104,108,103,101,115,99,104,108,97,103,101,110,32,45,32,68,97,116,101,110,116,114,138,103,101,114,32,112,114,159,102,101,110,46,0
str_two_spaces: db 32,32,0
str_open_paren: db 32,32,40,0
str_close_paren: db 41,0
str_leer: db 75,101,105,110,101,32,69,105,110,116,114,138,103,101,32,105,110,32,100,105,101,115,101,114,32,75,97,116,101,103,111,114,105,101,46,0
str_leer_eigen: db 78,111,99,104,32,107,101,105,110,101,32,101,105,103,101,110,101,110,32,82,101,122,101,112,116,101,32,45,32,109,105,116,32,78,101,117,32,97,110,108,101,103,101,110,46,0
str_shop_leer: db 68,105,101,32,69,105,110,107,97,117,102,115,108,105,115,116,101,32,105,115,116,32,108,101,101,114,46,32,69,105,110,116,114,97,103,32,117,110,116,101,110,32,101,105,110,103,101,98,101,110,32,111,100,101,114,32,90,117,116,97,116,101,110,32,97,117,115,32,101,105,110,101,109,32,82,101,122,101,112,116,32,159,98,101,114,110,101,104,109,101,110,46,0
str_suche_label: db 83,117,99,104,101,58,32,0
str_eintrag_label: db 69,105,110,116,114,97,103,58,32,0
str_dash: db 45,32,0
str_dot_space: db 46,32,0
str_zutaten: db 90,117,116,97,116,101,110,58,10,0
str_zubereitung: db 90,117,98,101,114,101,105,116,117,110,103,58,10,0
str_tipp: db 84,105,112,112,58,32,0
str_own_magic: db 75,79,67,72,66,85,67,72,49,0
str_own_corrupt: db 69,73,71,69,78,46,68,65,84,32,105,115,116,32,98,101,115,99,104,138,100,105,103,116,32,45,32,101,105,103,101,110,101,32,82,101,122,101,112,116,101,32,119,101,114,100,101,110,32,110,105,99,104,116,32,159,98,101,114,115,99,104,114,105,101,98,101,110,46,0
str_own_full: db 75,101,105,110,32,80,108,97,116,122,32,109,101,104,114,32,102,159,114,32,101,105,103,101,110,101,32,82,101,122,101,112,116,101,46,0
str_deleted: db 69,105,110,116,114,97,103,32,103,101,108,154,115,99,104,116,46,0
str_added1: db 0
str_added2: db 32,90,117,116,97,116,101,110,32,105,110,32,100,105,101,32,69,105,110,107,97,117,102,115,108,105,115,116,101,32,159,98,101,114,110,111,109,109,101,110,46,0
str_no_ing: db 68,105,101,115,101,114,32,69,105,110,116,114,97,103,32,104,97,116,32,107,101,105,110,101,32,90,117,116,97,116,101,110,108,105,115,116,101,46,0
str_shop_full: db 68,105,101,32,69,105,110,107,97,117,102,115,108,105,115,116,101,32,105,115,116,32,118,111,108,108,46,0
str_shop_added: db 69,105,110,116,114,97,103,32,122,117,114,32,69,105,110,107,97,117,102,115,108,105,115,116,101,32,104,105,110,122,117,103,101,102,159,103,116,46,0
str_print_head: db 69,105,110,107,97,117,102,115,108,105,115,116,101,32,40,75,111,99,104,98,117,99,104,41,13,10,13,10,0
str_print_ok: db 68,114,117,99,107,100,97,116,101,105,32,71,69,79,87,79,82,75,83,92,68,79,67,85,77,69,78,84,92,75,79,67,72,69,73,78,75,46,84,88,84,32,103,101,115,99,104,114,105,101,98,101,110,32,45,32,105,109,32,71,101,111,77,97,110,97,103,101,114,32,154,102,102,110,101,110,32,117,110,100,32,100,114,117,99,107,101,110,46,0
str_print_err: db 68,114,117,99,107,100,97,116,101,105,32,107,111,110,110,116,101,32,110,105,99,104,116,32,103,101,115,99,104,114,105,101,98,101,110,32,119,101,114,100,101,110,46,0
str_no_hits: db 75,101,105,110,101,32,84,114,101,102,102,101,114,32,103,101,102,117,110,100,101,110,46,0
str_hits: db 84,114,101,102,102,101,114,32,45,32,69,105,110,103,97,98,101,32,111,100,101,114,32,75,108,105,99,107,32,154,102,102,110,101,116,32,100,101,110,32,69,105,110,116,114,97,103,44,32,69,115,99,32,122,117,114,159,99,107,46,0
str_search_empty: db 66,105,116,116,101,32,101,105,110,32,83,117,99,104,119,111,114,116,32,101,105,110,103,101,98,101,110,44,32,122,46,32,66,46,32,75,97,114,116,111,102,102,101,108,32,111,100,101,114,32,80,97,112,114,105,107,97,46,0
str_search_hint: db 83,117,99,104,119,111,114,116,32,117,110,116,101,110,32,101,105,110,103,101,98,101,110,32,117,110,100,32,69,105,110,103,97,98,101,32,100,114,159,99,107,101,110,32,40,84,105,116,101,108,32,117,110,100,32,90,117,116,97,116,101,110,41,46,0
str_bad_cat: db 75,97,116,101,103,111,114,105,101,32,98,105,116,116,101,32,97,108,115,32,90,97,104,108,32,49,32,98,105,115,32,57,32,101,105,110,103,101,98,101,110,46,0
str_missing_fields: db 66,105,116,116,101,32,84,105,116,101,108,44,32,75,97,116,101,103,111,114,105,101,44,32,90,117,116,97,116,101,110,32,117,110,100,32,65,110,108,101,105,116,117,110,103,32,97,117,115,102,159,108,108,101,110,46,0
str_saved: db 69,105,103,101,110,101,115,32,82,101,122,101,112,116,32,105,110,32,68,79,67,85,77,69,78,84,92,75,79,67,72,66,85,67,72,92,69,73,71,69,78,46,68,65,84,32,103,101,115,112,101,105,99,104,101,114,116,46,0
str_edit_start: db 70,101,108,100,101,114,32,110,97,99,104,101,105,110,97,110,100,101,114,32,97,117,115,102,159,108,108,101,110,44,32,69,105,110,103,97,98,101,32,61,32,119,101,105,116,101,114,46,0
str_edit_hint1: db 69,105,103,101,110,101,115,32,82,101,122,101,112,116,32,97,110,108,101,103,101,110,58,32,117,110,116,101,110,32,70,101,108,100,32,97,117,115,102,159,108,108,101,110,44,0
str_edit_hint2: db 69,105,110,103,97,98,101,32,103,101,104,116,32,122,117,109,32,110,138,99,104,115,116,101,110,32,70,101,108,100,46,32,90,117,116,97,116,101,110,32,117,110,100,0
str_edit_hint3: db 65,110,108,101,105,116,117,110,103,115,115,99,104,114,105,116,116,101,32,109,105,116,32,83,101,109,105,107,111,108,111,110,32,116,114,101,110,110,101,110,46,0
str_edit_hint4: db 75,97,116,101,103,111,114,105,101,58,32,49,32,75,97,108,116,101,32,75,159,99,104,101,44,32,50,32,83,117,112,112,101,110,44,32,51,32,83,97,108,97,116,101,44,32,52,32,66,101,105,108,97,103,101,110,44,0
str_edit_hint5: db 53,32,71,101,109,159,115,101,44,32,54,32,70,108,101,105,115,99,104,47,83,111,167,101,110,44,32,55,32,70,105,115,99,104,44,32,56,32,69,105,110,116,154,112,102,101,44,32,57,32,68,101,115,115,101,114,116,115,46,0
str_f_titel: db 84,105,116,101,108,58,32,0
str_f_kat: db 75,97,116,101,103,111,114,105,101,58,32,0
str_f_info: db 80,111,114,116,105,111,110,101,110,47,90,101,105,116,58,32,0
str_cat0: db 75,97,108,116,101,32,75,159,99,104,101,0
str_cat1: db 83,117,112,112,101,110,0
str_cat2: db 83,97,108,97,116,101,0
str_cat3: db 83,138,116,116,105,103,117,110,103,115,114,101,105,99,104,101,32,66,101,105,108,97,103,101,110,0
str_cat4: db 71,101,109,159,115,101,0
str_cat5: db 70,108,101,105,115,99,104,32,45,32,66,114,97,116,101,110,32,45,32,75,117,114,122,103,101,98,114,97,116,101,110,101,115,32,45,32,83,111,167,101,110,0
str_cat6: db 70,105,115,99,104,103,101,114,105,99,104,116,101,0
str_cat7: db 69,105,110,116,154,112,102,101,0
str_cat8: db 68,101,115,115,101,114,116,115,0
str_cat9: db 77,101,110,159,118,111,114,115,99,104,108,138,103,101,0
str_cat10: db 71,101,119,159,114,122,107,117,110,100,101,0
str_cat11: db 75,114,138,117,116,101,114,107,117,110,100,101,0
str_cat12: db 69,105,103,101,110,101,32,82,101,122,101,112,116,101,0
cat_names: dw str_cat0,str_cat1,str_cat2,str_cat3,str_cat4,str_cat5,str_cat6,str_cat7,str_cat8,str_cat9,str_cat10,str_cat11,str_cat12
home_names: dw str_cat0,str_cat1,str_cat2,str_cat3,str_cat4,str_cat5,str_cat6,str_cat7,str_cat8,str_cat9,str_cat10,str_cat11,str_cat12
str_field0: db 84,105,116,101,108,58,32,0
str_field1: db 75,97,116,101,103,111,114,105,101,32,49,45,57,58,32,0
str_field2: db 80,111,114,116,105,111,110,101,110,47,90,101,105,116,58,32,0
str_field3: db 90,117,116,97,116,101,110,32,40,59,41,58,32,0
str_field4: db 65,110,108,101,105,116,117,110,103,32,40,59,41,58,32,0
str_field5: db 84,105,112,112,58,32,0
field_labels: dw str_field0,str_field1,str_field2,str_field3,str_field4,str_field5
str_hint0: db 75,97,116,101,103,111,114,105,101,32,119,138,104,108,101,110,44,32,69,105,110,103,97,98,101,32,154,102,102,110,101,116,46,32,83,117,99,104,101,32,117,110,116,101,110,32,109,154,103,108,105,99,104,46,0
str_hint1: db 69,105,110,103,97,98,101,32,154,102,102,110,101,116,32,69,105,110,116,114,97,103,44,32,69,115,99,32,122,117,114,159,99,107,46,32,83,117,99,104,101,32,117,110,116,101,110,32,109,154,103,108,105,99,104,46,0
str_hint2: db 80,102,101,105,108,101,32,98,108,138,116,116,101,114,110,44,32,69,105,110,107,97,117,102,43,32,110,105,109,109,116,32,90,117,116,97,116,101,110,44,32,69,115,99,32,122,117,114,159,99,107,46,0
str_hint3: db 69,105,110,116,114,97,103,32,43,32,69,105,110,103,97,98,101,44,32,72,97,107,101,110,32,115,101,116,122,116,32,120,44,32,68,114,117,99,107,100,97,116,101,105,58,32,75,79,67,72,69,73,78,75,46,84,88,84,46,0
str_hint4: db 70,101,108,100,32,97,117,115,102,159,108,108,101,110,44,32,69,105,110,103,97,98,101,32,61,32,119,101,105,116,101,114,46,32,75,97,116,101,103,111,114,105,101,58,32,90,97,104,108,32,49,45,57,46,0
str_hint5: db 80,102,101,105,108,101,32,98,108,138,116,116,101,114,110,44,32,69,115,99,32,122,117,114,159,99,107,46,0
hint_labels: dw str_hint0,str_hint1,str_hint2,str_hint3,str_hint4,str_hint5
str_help_text: db 66,101,100,105,101,110,117,110,103,58,10,65,117,102,32,100,101,114,32,83,116,97,114,116,115,101,105,116,101,32,101,105,110,101,32,75,97,116,101,103,111,114,105,101,32,119,138,104,108,101,110,32,117,110,100,32,109,105,116,32,69,105,110,103,97,98,101,32,111,100,101,114,32,75,108,105,99,107,32,154,102,102,110,101,110,46,32,73,110,32,100,101,114,32,76,105,115,116,101,32,154,102,102,110,101,116,32,69,105,110,103,97,98,101,32,100,101,110,32,69,105,110,116,114,97,103,46,32,73,109,32,82,101,122,101,112,116,32,98,108,138,116,116,101,114,110,32,80,102,101,105,108,101,32,117,110,100,32,66,105,108,100,32,97,117,102,47,97,98,44,32,101,105,110,32,75,108,105,99,107,32,105,110,32,100,105,101,32,111,98,101,114,101,32,111,100,101,114,32,117,110,116,101,114,101,32,84,101,120,116,104,138,108,102,116,101,32,98,108,138,116,116,101,114,116,32,101,98,101,110,102,97,108,108,115,46,32,69,115,99,32,103,101,104,116,32,122,117,114,159,99,107,46,10,10,83,117,99,104,101,58,10,85,110,116,101,110,32,101,105,110,32,87,111,114,116,32,101,105,110,103,101,98,101,110,32,117,110,100,32,69,105,110,103,97,98,101,32,100,114,159,99,107,101,110,46,32,71,101,115,117,99,104,116,32,119,105,114,100,32,105,110,32,84,105,116,101,108,110,44,32,90,117,116,97,116,101,110,32,117,110,100,32,65,110,108,101,105,116,117,110,103,101,110,44,32,97,117,99,104,32,105,110,32,77,101,110,159,115,44,32,71,101,119,159,114,122,45,32,117,110,100,32,75,114,138,117,116,101,114,107,117,110,100,101,32,117,110,100,32,101,105,103,101,110,101,110,32,82,101,122,101,112,116,101,110,46,32,85,109,108,97,117,116,101,32,103,101,104,101,110,32,97,117,99,104,32,97,108,115,32,97,101,44,32,111,101,44,32,117,101,32,117,110,100,32,115,115,46,10,10,69,105,110,107,97,117,102,115,108,105,115,116,101,58,10,73,109,32,82,101,122,101,112,116,32,159,98,101,114,110,105,109,109,116,32,69,105,110,107,97,117,102,43,32,97,108,108,101,32,90,117,116,97,116,101,110,46,32,69,105,103,101,110,101,32,69,105,110,116,114,138,103,101,32,117,110,116,101,110,32,101,105,110,103,101,98,101,110,46,32,72,97,107,101,110,32,109,97,114,107,105,101,114,116,32,69,114,108,101,100,105,103,116,101,115,32,109,105,116,32,120,44,32,76,154,115,99,104,101,110,32,101,110,116,102,101,114,110,116,32,100,101,110,32,103,101,119,138,104,108,116,101,110,32,69,105,110,116,114,97,103,46,32,68,105,101,32,76,105,115,116,101,32,98,108,101,105,98,116,32,105,110,32,71,69,79,87,79,82,75,83,92,68,79,67,85,77,69,78,84,92,75,79,67,72,66,85,67,72,92,69,73,78,75,65,85,70,46,68,65,84,32,101,114,104,97,108,116,101,110,46,10,10,68,114,117,99,107,101,110,58,10,68,114,117,99,107,100,97,116,101,105,32,115,99,104,114,101,105,98,116,32,71,69,79,87,79,82,75,83,92,68,79,67,85,77,69,78,84,92,75,79,67,72,69,73,78,75,46,84,88,84,46,32,68,105,101,115,101,32,68,97,116,101,105,32,105,109,32,71,101,111,77,97,110,97,103,101,114,32,100,111,112,112,101,108,107,108,105,99,107,101,110,32,40,78,111,116,105,122,98,108,111,99,107,41,32,111,100,101,114,32,105,110,32,71,101,111,87,114,105,116,101,32,154,102,102,110,101,110,32,117,110,100,32,100,111,114,116,32,159,98,101,114,32,68,97,116,101,105,32,45,32,68,114,117,99,107,101,110,32,97,117,115,100,114,117,99,107,101,110,46,32,69,105,110,32,100,105,114,101,107,116,101,114,32,68,114,117,99,107,107,110,111,112,102,32,105,115,116,32,105,110,32,71,101,111,87,111,114,107,115,32,49,32,110,105,99,104,116,32,98,101,108,101,103,116,32,109,154,103,108,105,99,104,46,10,10,69,105,103,101,110,101,32,82,101,122,101,112,116,101,58,10,77,105,116,32,78,101,117,32,97,110,108,101,103,101,110,58,32,84,105,116,101,108,44,32,75,97,116,101,103,111,114,105,101,32,97,108,115,32,90,97,104,108,32,49,32,98,105,115,32,57,44,32,80,111,114,116,105,111,110,101,110,47,90,101,105,116,44,32,90,117,116,97,116,101,110,32,117,110,100,32,65,110,108,101,105,116,117,110,103,115,115,99,104,114,105,116,116,101,32,106,101,119,101,105,108,115,32,109,105,116,32,83,101,109,105,107,111,108,111,110,32,103,101,116,114,101,110,110,116,44,32,84,105,112,112,46,32,71,101,115,112,101,105,99,104,101,114,116,32,119,105,114,100,32,105,110,32,71,69,79,87,79,82,75,83,92,68,79,67,85,77,69,78,84,92,75,79,67,72,66,85,67,72,92,69,73,71,69,78,46,68,65,84,44,32,100,105,101,32,68,97,116,101,105,32,119,138,99,104,115,116,32,109,105,116,32,106,101,100,101,109,32,82,101,122,101,112,116,46,32,69,105,103,101,110,101,32,82,101,122,101,112,116,101,32,101,114,115,99,104,101,105,110,101,110,32,105,110,32,105,104,114,101,114,32,75,97,116,101,103,111,114,105,101,44,32,117,110,116,101,114,32,69,105,103,101,110,101,32,82,101,122,101,112,116,101,32,117,110,100,32,105,110,32,100,101,114,32,83,117,99,104,101,46,10,10,75,97,116,101,103,111,114,105,101,110,58,10,49,32,75,97,108,116,101,32,75,159,99,104,101,44,32,50,32,83,117,112,112,101,110,44,32,51,32,83,97,108,97,116,101,44,32,52,32,83,138,116,116,105,103,117,110,103,115,114,101,105,99,104,101,32,66,101,105,108,97,103,101,110,44,32,53,32,71,101,109,159,115,101,44,32,54,32,70,108,101,105,115,99,104,32,45,32,66,114,97,116,101,110,32,45,32,75,117,114,122,103,101,98,114,97,116,101,110,101,115,32,45,32,83,111,167,101,110,44,32,55,32,70,105,115,99,104,103,101,114,105,99,104,116,101,44,32,56,32,69,105,110,116,154,112,102,101,44,32,57,32,68,101,115,115,101,114,116,115,46,32,68,97,122,117,32,77,101,110,159,118,111,114,115,99,104,108,138,103,101,44,32,71,101,119,159,114,122,107,117,110,100,101,32,117,110,100,32,75,114,138,117,116,101,114,107,117,110,100,101,46,10,0
path_dir1: db 67,58,92,71,69,79,87,79,82,75,83,92,68,79,67,85,77,69,78,84,92,75,79,67,72,66,85,67,72,0
path_dir2: db 68,58,92,71,69,79,87,79,82,75,83,92,68,79,67,85,77,69,78,84,92,75,79,67,72,66,85,67,72,0
path_dir3: db 92,71,69,79,87,79,82,75,83,92,68,79,67,85,77,69,78,84,92,75,79,67,72,66,85,67,72,0
path_own1: db 67,58,92,71,69,79,87,79,82,75,83,92,68,79,67,85,77,69,78,84,92,75,79,67,72,66,85,67,72,92,69,73,71,69,78,46,68,65,84,0
path_own2: db 68,58,92,71,69,79,87,79,82,75,83,92,68,79,67,85,77,69,78,84,92,75,79,67,72,66,85,67,72,92,69,73,71,69,78,46,68,65,84,0
path_own3: db 92,71,69,79,87,79,82,75,83,92,68,79,67,85,77,69,78,84,92,75,79,67,72,66,85,67,72,92,69,73,71,69,78,46,68,65,84,0
path_own4: db 68,79,67,85,77,69,78,84,92,75,79,67,72,66,85,67,72,92,69,73,71,69,78,46,68,65,84,0
path_shop1: db 67,58,92,71,69,79,87,79,82,75,83,92,68,79,67,85,77,69,78,84,92,75,79,67,72,66,85,67,72,92,69,73,78,75,65,85,70,46,68,65,84,0
path_shop2: db 68,58,92,71,69,79,87,79,82,75,83,92,68,79,67,85,77,69,78,84,92,75,79,67,72,66,85,67,72,92,69,73,78,75,65,85,70,46,68,65,84,0
path_shop3: db 92,71,69,79,87,79,82,75,83,92,68,79,67,85,77,69,78,84,92,75,79,67,72,66,85,67,72,92,69,73,78,75,65,85,70,46,68,65,84,0
path_shop4: db 68,79,67,85,77,69,78,84,92,75,79,67,72,66,85,67,72,92,69,73,78,75,65,85,70,46,68,65,84,0
path_print1: db 67,58,92,71,69,79,87,79,82,75,83,92,68,79,67,85,77,69,78,84,92,75,79,67,72,69,73,78,75,46,84,88,84,0
path_print2: db 68,58,92,71,69,79,87,79,82,75,83,92,68,79,67,85,77,69,78,84,92,75,79,67,72,69,73,78,75,46,84,88,84,0
path_print3: db 92,71,69,79,87,79,82,75,83,92,68,79,67,85,77,69,78,84,92,75,79,67,72,69,73,78,75,46,84,88,84,0
dir_table: dw path_dir1,path_dir3,0
own_paths: dw path_own1,path_own3,path_own4,0
own_write_paths: dw path_own1,path_own3,0
shop_paths: dw path_shop1,path_shop3,path_shop4,0
shop_write_paths: dw path_shop1,path_shop3,0
print_paths: dw path_print1,path_print3,0
width_caps: db 58,53,58,58,53,49,62,58,27,31,58,49,71,58,62,53,62,58,53,49,58,58,76,58,58,49
width_lower: db 44,44,40,44,44,22,44,44,22,22,44,22,67,44,44,44,44,27,40,22,44,40,58,40,40,40
; Generierte Daten am Ende: Logo-Bitmap und komprimierte Rezepte.
%include "logo.inc"   ; JME-Logo aus dem PDF-Betrachter
%include "data.inc"
G1_FINISH
