#!/usr/bin/perl
# Nachbearbeitung fuer Kochbuch 1.4.3 (GeoWorks 1, Ensemble-1.2-Profil des
# pcgeos-1-sdk-v2). Das SDK baut nur ein minimales Fenster (Primary, Titel,
# View). Dieses Skript ersetzt danach die Ressource 3 (den Interface-Block)
# durch einen erweiterten, echten Objektbaum der Oberflaeche:
#
#   * Datei-Menue mit "Neues eigenes Rezept", Einkaufsliste,
#     Druckdatei schreiben und eigener Untergruppe "Verlassen"
#     (F3) wie in Net. Das Motif-Datei-Menue per Hinweis 0x4047
#     (PDF-Betrachter, ueber den Backbuch-1.1-Umbau uebernommen)
#     klappte hier in Basebox auf Bildschirmhoehe auf, darum
#     das Net-Muster (siehe unten bei den Datei-Knoepfen).
#   * Kochbuch-Menue mit Startseite, Menuevorschlaegen, Gewuerz- und
#     Kraeuterkunde und den eigenen Rezepten - die Bereiche, die in 1.0
#     nur ueber die gezeichneten Schaltflaechen erreichbar waren.
#   * Hilfe-Menue mit echtem Hilfefenster (Dialog mit GenTextDisplay,
#     formatierter Text aus out/help_*.bin, erzeugt von
#     tools/gen_helptext.py aus tools/help_de.txt) und den Knoepfen
#     Seite hoch / Seite runter / Schliessen. Herkunft: GeoZeit und
#     Net (geoworks-1-net-game/tools/postbuild.pl), deren Hilfefenster
#     wiederum dem der "Nacht der Amateure" (AMATEUR.GEO, GeoWorks 1.2)
#     nachgebaut ist.
#   * "Info ueber Kochbuch" als GenSummons-Dialog in einer unsichtbaren
#     Gruppe, wie in der BeispielApp 2.4 (ueber Net und Backbuch
#     uebernommen): innen eine GenView fester Groesse, deren Ausgabe der
#     Prozess zeichnet, darunter eine Leiste mit OK-Knopf.
#   * Die Haupt-View bekommt die echten Rollbalken der Oberflaeche
#     (Attribute 0xF830 / 0x8080 wie die Seiten-View des PDF-Betrachters,
#     dort von GeoDraw abgeschaut) und waechst mit dem Fenster
#     (Expand-Hinweise 0x4015/0x4014, Hoechstgroesse 10000 wie bei den
#     Ordner-Views des GeoManagers). Die Primary-Hinweise stammen aus
#     Tetris.GEO (ueber Net uebernommen), damit sich das Fenster
#     vergroessern und maximieren laesst.
#
# Alle anderen Ressourcen (Code, DGROUP, Application-Block mit Icon-Liste,
# die sechs Icon-Moniker) bleiben unveraendert aus dem SDK-Build. Es wird
# also nichts neu erfunden, sondern nur der Interface-Block ausgetauscht.
# Nichts hier ist selbst gezeichnet und als echt verkauft: Menues,
# Rollbalken, Hilfefenster und Info-Dialog sind echte Objekte der
# Oberflaeche, nur der Inhalt der Views zeichnet weiterhin der Prozess.
#
# Aufruf: perl tools/postbuild.pl eingabe.geo ausgabe.geo [hilfe-ordner]
# Der Hilfe-Ordner enthaelt help_txt.bin usw. und ist ohne Angabe "out"
# (relativ zum Arbeitsverzeichnis, build.sh ruft aus dem Projektordner).
use strict;
use warnings;
use lib (($ENV{SDK} || "../pcgeos-1-sdk-v2") . "/tools/lib");
use PCGEOS::Geos1::Format qw(from_bytes);
use PCGEOS::Geos1::Writer qw(build_geode);
use PCGEOS::Ensemble12::Objects qw(object_block build_objects text_moniker SAME_BLOCK);

my ($in, $out, $help_dir) = @ARGV;
die "Aufruf: postbuild.pl eingabe.geo ausgabe.geo [hilfe-ordner]\n" unless $out;
$help_dir //= 'out';

# Kleine Helfer wie in Net/PDF-Betrachter:
# slurp liest eine Datei roh ein, set16 schreibt ein 16-Bit-Wort (little
# endian) an eine bestimmte Stelle in einem Byte-String.
sub slurp { open my $f, '<:raw', $_[0] or die "$_[0]: $!"; local $/; <$f> }
sub set16 { my ($r, $at, $v) = @_; substr($$r, $at, 2) = pack('v', $v) }

# base baut den gemeinsamen Anfang jedes Oberflaechen-Objekts (28 Byte):
# Klassenzeiger-Platzhalter 0x3000, Klassen-Ordinalzahl, dann Geschwister-
# und Kind-Verweis (Chunknummer + Block, SAME_BLOCK = derselbe Block),
# Moniker-, Beschleuniger- (Tastaturkuerzel), Hinweise-Chunk und die
# Zustandsbits. Die einzelnen Objekte haengen ihre eigenen Felder an.
sub base {
    my ($ord, %o) = @_;
    pack('v14', 0x3000, $ord, 0, 8, 0, 0, @{$o{sibling} // [0, 0]},
      @{$o{child} // [0, 0]}, $o{moniker} // 0, $o{accel} // 0,
      $o{hints} // 0, $o{states} // 0xc000)
}

# moniker baut einen Text-Moniker (die Beschriftung eines Objekts):
# Kopf (1, 0, 0, Mnemonic-Byte) + Text + Nullbyte. Das Mnemonic-Byte ist
# die Position des unterstrichenen Buchstabens, 0xFF = keiner, 0xFE =
# Abbruch-Knopf (Esc loest ihn aus). Die Texte stehen im GEOS-Zeichensatz:
# 0x80 = A-Umlaut gross, 0x85 = O-Umlaut gross, 0x86 = U-Umlaut gross,
# 0x8A = a-Umlaut, 0x9A = o-Umlaut, 0x9F = u-Umlaut, 0xA7 = scharfes S.
sub moniker { my ($text, $mn) = @_; pack('vvCC', 1, 0, 0, $mn // 0xff) . $text . "\0" }

# Eingabe einlesen und alle Ressourcen unveraendert uebernehmen (Daten,
# Flags und Relokationen). Kochbuch hat 11 Ressourcen: 0 leer, 1 DGROUP
# (256 Byte), 2 Code, 3 Interface-Block, 4 Application-Block mit
# Icon-Liste, 5 bis 10 die sechs Icon-Moniker.
my $g = from_bytes(slurp($in), $in);
my @res = map {{ data => $_->{data}, flags => $_->{flags},
    relocations => [map {[$_->{info}, $_->{extra}, $_->{offset}]} @{$_->{relocations}}] }}
    @{$g->{resources}};
die "11 Ressourcen erwartet, gefunden: " . scalar(@res) . "\n" unless @res == 11;

# Schutzpruefung: Die Methodentabelle des Prozesses steht in der DGROUP
# ab Offset 0x52, 6 Byte je Methode; ihre Anzahl steht in Byte 0x46.
# Die Variablen des Programms beginnen bei 0x88 (ST_WIN in kochbuch.nasm),
# die Tabelle muss also davor enden, sonst wuerde sie Variablen
# ueberschreiben. Das laesst hoechstens 9 Methoden zu; 1.0 nutzt 8, die
# neunte ist fuer die Menue-Nachricht 0x0C10 vorgesehen.
my $nm = ord(substr($res[1]{data}, 0x46, 1));
die "Methodentabelle ($nm Methoden) ragt in die Variablen ab 0x88\n"
    if 0x52 + 6 * $nm > 0x88;

# Sicherheitsnetz wie in Net/PDF-Betrachter/Backbuch: Erst wird der
# Interface-Block genau so nachgebaut, wie das SDK ihn aus project.json
# erzeugt, und mit der tatsaechlichen SDK-Ausgabe verglichen. Stimmt er
# nicht ueberein, stimmt unsere Annahme ueber den Aufbau nicht mehr, und
# wir brechen ab, statt still ein kaputtes Fenster zu bauen.
# Wichtig: project.json hat seit 1.1 KEIN window_hint mehr (in 1.0 stand
# dort [7, 2]). build_objects wuerde daraus einen Hinweise-Chunk 0x2A an
# der Primary machen (0x4041 mit den Werten 7 und 2); der neue Objektbaum
# braucht Chunk 0x2A aber fuer die Expand-Hinweise der View und gibt der
# Primary ihre eigenen, groesseren Hinweise in Chunk 0x9E (Tetris-Muster,
# siehe unten). Der alte window_hint wuerde also nur mit dem neuen Baum
# kollidieren und ist darum wie beim Backbuch entfernt. Die View ist
# 640x460 gross (SDK-Grenze 640x480), ihre Hoechstgroesse kommt aus
# max_width/max_height
# (2048/1536) in die Felder 0x36/0x38 - genau diese Werte ueberschreibt
# der neue Objektbaum unten wieder mit 10000, der Check muss sie aber
# kennen, weil sie in der SDK-Ausgabe stehen. build_objects ist dieselbe
# SDK-Funktion, die auch der SDK-Build selbst benutzt
# (Ensemble12/Build.pm).
my $token = pack('H*', substr($g->{token_hex}, 0, 8));
my ($sdk_interface) = build_objects($g->{long_name}, $token,
    width => 640, height => 460, max_width => 2048, max_height => 1536);
die "Interface-Block weicht von der SDK-Ausgabe ab - Annahme gebrochen\n"
    unless $sdk_interface eq $res[3]{data};

# ---------------------------------------------------------------------
# Neuer Objektbaum fuer Ressource 3. Die Chunk-Nummern sind verbindlich
# vereinbart, der NASM-Teil des Programms spricht die Objekte ueber sie
# an. Alle Menue-Knoepfe und der Info-OK-Knopf schicken Nachricht 0x0C10
# an den Prozess (Ziel [0, 0x1000]); welcher Knopf es war, erkennt der
# Prozess am ausloesenden Chunk in DX (Muster: PDF-Betrachter tool_btn).
#
# Chunk-Tabelle (verbindlich fuer die NASM-Seite):
#   0x24 Primary (Hauptfenster)        0x26 Titel-Moniker "Kochbuch"
#   0x28 Haupt-View (echte Rollbalken) 0x2A Expand-Hinweise der View
#   0x2C Datei-Menue                   0x2E leerer Moniker (Name von der
#                                            Oberflaeche)  0x30 Hinweise
#   0x32 Datei: Neues eigenes Rezept   0x34 Moniker dazu
#   0x36 Untergruppe (Trennlinie) im Datei-Menue
#   0x3A Datei: Einkaufsliste          0x3C Moniker dazu
#   0x3E Datei: Druckdatei schreiben   0x40 Moniker dazu
#   0x42 Kochbuch-Menue                0x44 Moniker "Kochbuch"
#   0x46 Hinweise des Kochbuch-Menues
#   0x48 Kochbuch: Startseite          0x4A Moniker dazu
#   0x4C Kochbuch: Menuevorschlaege    0x4E Moniker dazu
#   0x50 Kochbuch: Gewuerzkunde        0x52 Moniker dazu
#   0x54 Kochbuch: Kraeuterkunde       0x56 Moniker dazu
#   0x58 Kochbuch: Eigene Rezepte      0x5A Moniker dazu
#   0x5C Hilfe-Menue                   0x5E Moniker "Hilfe"
#   0x60 Hinweise des Hilfe-Menues
#   0x62 Hilfe-Dialog "Hilfe zum Kochbuch" (oeffnet sich selbst, F1)
#   0x64 Moniker dazu                  0x66 Hinweise dazu
#   0x68 GenTextDisplay (Hilfetext)    0x6A Hinweise (Rollbalken)
#   0x6C Hilfetext                     0x6E Zeichenlaeufe
#   0x70 Zeichen-Attribut-Tabelle      0x72 Absatzlaeufe
#   0x74 Absatz-Attribut-Tabelle
#   0x76 Antwortleiste des Hilfefensters  0x78 Hinweise dazu
#   0x7A Seite hoch                    0x7C Moniker dazu
#   0x7E Seite runter                  0x80 Moniker dazu
#   0x82 Schliessen (Esc)              0x84 Moniker dazu
#   0x86 Hilfe: Info ueber Kochbuch    0x88 Moniker dazu
#   0x8A unsichtbare Gruppe fuer den Info-Dialog
#   0x8C Info-Dialog (GenSummons)      0x8E Moniker dazu
#   0x90 Hinweise des Info-Dialogs
#   0x92 Info-View 420x270 (Ausgabe an den Prozess; seit 1.4.1
#        18 Pixel hoeher fuer die KI-Zeile in der Infobox)
#   0x94 Antwortleiste des Info-Dialogs   0x96 Hinweise dazu
#   0x98 OK-Knopf (0x0C10 an Prozess)  0x9A Moniker "OK"
#   0x9C Hinweise des OK-Knopfs (Standard-Knopf)
#   0x9E Primary-Hinweise (Tetris-Muster)
# Frei bleiben u. a. 0x38, 0x6B ist kein Chunk (ungerade), 0xA0 aufwaerts.
#
# Zu den Chunk-Flags (zweites Element je Chunk): 3 = Objekt, 7 = Objekt
# mit Relokation (sein Zielverweis zeigt in eine andere Ressource, z. B.
# auf den Prozess 0x1000, und muss beim Laden angepasst werden - darum
# sind Menue-Knoepfe und Views 7, die Hilfe-Knoepfe mit Ziel im selben
# Block dagegen 3, genau wie in Net und PDF-Betrachter), 2 = Moniker,
# Hinweise oder reine Daten.
#
# Kinderlisten der Primary: View (0x28) -> Datei-Menue (0x2C) ->
# Kochbuch-Menue (0x42) -> Hilfe-Menue (0x5C) -> unsichtbare Info-Gruppe
# (0x8A) -> Ende (0x25 = Primary|1). So stehen die Menues in dieser
# Reihenfolge in der Menueleiste.
# ---------------------------------------------------------------------
my %chunks;

# Primary (Hauptfenster, Ordinal 88): Geschwister ist das Ende der
# Application-Kinderliste ([0x25, 0x1004] = Primary|1 in Ressource 4),
# Kind ist die View, Titel-Moniker 0x26, Hinweise in Chunk 0x9E.
# Die 5 Nullbytes und die Felder 0x1C/0x1E uebernimmt das SDK genauso.
my $primary = base(88, sibling => [0x25, 0x1004], child => [0x28, SAME_BLOCK],
                   moniker => 0x26, hints => 0x9e) . "\0" x 5;
set16(\$primary, 0x1c, 0x22);
set16(\$primary, 0x1e, 0x80);
$chunks{0x24} = [$primary, 3];
$chunks{0x26} = [text_moniker($g->{long_name}), 2];

# Haupt-View (GenView, Ordinal 75), bevorzugt 720x500 (seit 1.4;
# das SDK laesst in project.json nur 640x480 zu, der neue Baum hier
# darf groesser sein, die Primary startet per 0x4041-Verhaeltnis):
# Geschwister ist das
# Datei-Menue, Hinweise in 0x2A. Die Felder entsprechen der SDK-View,
# aber mit den Rollbalken-Attributen des PDF-Betrachters (0x2E=0xF830,
# 0x30=0x8080), Hoechstgroesse 10000x10000 (waechst mit dem Fenster),
# Schrittweiten 10 (waagerecht) und 22 (senkrecht), Raendern 20/15 und
# Ausgabe an den Prozess (0x44=0x1000), der den Inhalt zeichnet und die
# Dokumentgroesse setzt.
# Schrittweite senkrecht: eine Textzeile des Kochbuchs. Anders als beim
# Backbuch (17) ist die Zeilenhoehe hier seit 1.3 Schriftgroesse + 6
# (ST_LH in kochbuch.nasm); bei der Startbreite 720 ist die Schrift
# 12 Punkt, die Zeile also 18 hoch. Darum 18 statt 17 (1.2: 22).
{
    my $v = base(75, sibling => [0xa6, SAME_BLOCK], hints => 0x2a);
    $v .= "\0" x (71 - length($v));
    my %f = (0x20 => 1, 0x24 => 1, 0x2a => 7, 0x2e => 0xf830, 0x30 => 0x8080,
             0x32 => 0x8000, 0x34 => 0x8000, 0x36 => 10000, 0x38 => 10000, 0x42 => 0x22,
             0x3a => 10, 0x3c => 18, 0x3e => 20, 0x40 => 15, 0x44 => 0x1000);
    set16(\$v, $_, $f{$_}) for keys %f;
    substr($v, 0x46, 1) = pack('C', 1);
    $chunks{0x28} = [$v, 7];
}
# Expand-Hinweise der View (0x4015/0x4014 wie PDF-Betrachter): Die View
# fuellt das Fenster auch maximiert aus, statt auf 720x500 stehenzubleiben.
$chunks{0x2a} = [pack('v4', 0x4015, 4, 0x4014, 4), 2];

# Datei-Menue: Gruppe (GenInteraction, Ordinal 80, Attribut 2 = Menue),
# Geschwister ist das Kochbuch-Menue, erstes Kind der erste Knopf,
# eigener Moniker "Datei", Hinweis 0x4005 = Menue (Net-Muster).
$chunks{0x2c} = [base(80, sibling => [0x42, SAME_BLOCK], child => [0x32, SAME_BLOCK],
                      moniker => 0x2e, hints => 0x30) . pack('C', 2), 3];
$chunks{0x2e} = [moniker('Datei', 0), 2];
$chunks{0x30} = [pack('vv', 0x4005, 4), 2];

# Die Knoepfe (GenTrigger, Ordinal 68, Zustandsbits 0xC004) der Menues.
# Jeder schickt Nachricht 0x0C10 an den Prozess (Ziel [0, 0x1000]);
# welcher Knopf es war, erkennt der Prozess am Chunk in DX. Der Moniker
# steht jeweils im Chunk dahinter (+2), der naechste Knopf ist das
# Geschwister. Mnemonic = unterstrichener Buchstabe (Position im Text,
# Umlaute zaehlen als ein Byte); innerhalb eines Menues kollidiert keiner.
sub menue_knopf {
    my ($chunk, $text, $mn, $sib) = @_;
    $chunks{$chunk} = [base(68, sibling => [$sib, SAME_BLOCK], moniker => $chunk + 2,
                            states => 0xc004) . pack('vvv', 0, 0x1000, 0x0c10), 7];
    $chunks{$chunk + 2} = [moniker($text, $mn), 2];
}

# Datei-Menue: Punkte direkt in der Gruppe plus eigene
# Untergruppe mit "Verlassen" wie in Net. Zuerst war es das
# Motif-Datei-Menue per Hinweis 0x4047 (wie PDF-Betrachter);
# das klappte hier in Basebox auf Bildschirmhoehe auf und
# "Verlassen" war nicht sichtbar - vermutlich, weil kein
# PrintControl als zweite 0x4047-Gruppe dazukommt. Darum das
# in Net bewaehrte Muster: eigenes Menue "Datei", Verlassen
# als GenTrigger (F3, MSG_META_QUIT an das Application-Objekt).
menue_knopf(0x32, 'Neues eigenes Rezept', 0, 0x10c);  # N
menue_knopf(0x10c, 'Rezept speichern', 0, 0x3a);  # R, nur im Editor
menue_knopf(0x3a, 'Einkaufsliste',        0, 0x3e);  # E
menue_knopf(0x3e, 'Druckdatei schreiben', 0, 0x86);  # D, dann Info
# "Info ueber Kochbuch" im Datei-Menue wie beim PDF-Betrachter
# (Datei > Info), danach die Verlassen-Untergruppe 0xa0.
menue_knopf(0x86, "Info \x9fber Kochbuch", 0, 0xa0);  # I
$chunks{0xa0} = [base(80, sibling => [0x2d, SAME_BLOCK], child => [0xa2, SAME_BLOCK])
                 . pack('C', 2), 3];
$chunks{0xa2} = [base(68, sibling => [0xa1, SAME_BLOCK], moniker => 0xa4,
                      accel => 0x0f82) . pack('vvv', 0x24, 0x1004, 0x001a), 7];
$chunks{0xa4} = [moniker('Verlassen', 0), 2];

# Kochbuch-Menue: eigene Menue-Gruppe zwischen Datei- und Hilfe-Menue,
# Hinweis 0x4005 = Menue, Attribut 2, Mnemonic K im Titel.
$chunks{0x42} = [base(80, sibling => [0x5c, SAME_BLOCK], child => [0x48, SAME_BLOCK],
                      moniker => 0x44, hints => 0x46) . pack('C', 2), 3];
$chunks{0x44} = [moniker('Kochbuch', 0), 2];
$chunks{0x46} = [pack('vv', 0x4005, 4), 2];

# Die fuenf Bereiche des Kochbuchs. Umlaute als GEOS-Bytes (siehe moniker
# oben): Menuevorschlaege mit u- und a-Umlaut, Gewuerzkunde mit
# u-Umlaut, Kraeuterkunde mit a-Umlaut. Mnemonics S/M/G/K/E, keine
# Kollision innerhalb des Menues.
menue_knopf(0x48, 'Startseite',            0, 0x4c);  # S
menue_knopf(0x4c, "Men\x9fvorschl\x8age",  0, 0x50);  # M
menue_knopf(0x50, "Gew\x9frzkunde",        0, 0x54);  # G
menue_knopf(0x54, "Kr\x8auterkunde",       0, 0x58);  # K
menue_knopf(0x58, 'Eigene Rezepte',        0, 0x110);  # E
menue_knopf(0x110, 'Haken setzen/entfernen', 0, 0x114);  # H, nur Einkaufsliste
menue_knopf(0x114, "Eintrag l\x9aschen",    0, 0x43);  # E, nur Einkaufsliste

# Hilfe-Menue: eigene Menue-Gruppe hinter dem Kochbuch-Menue,
# Geschwister ist die unsichtbare Info-Gruppe. Hinweis 0x4005 = Menue,
# Attribut 2.
$chunks{0x5c} = [base(80, sibling => [0x8a, SAME_BLOCK], child => [0x62, SAME_BLOCK],
                      moniker => 0x5e, hints => 0x60) . pack('C', 2), 3];
$chunks{0x5e} = [moniker('Hilfe', 0), 2];
$chunks{0x60} = [pack('vv', 0x4005, 4), 2];

# "Hilfe zum Kochbuch": ein Dialog (Attribut 0x42) im Hilfe-Menue, der
# sich von selbst oeffnet, wie in GeoZeit/Net/AMATEUR.GEO. Beschleuniger
# 0x0F80 ist der Versuch, F1 als Hilfe-Taste zu bekommen. Die Hinweise
# (Fenstergroesse 0x4041 usw.) stammen unveraendert aus Net.
$chunks{0x62} = [base(80, sibling => [0x5d, SAME_BLOCK], child => [0x68, SAME_BLOCK],
                      moniker => 0x64, hints => 0x66, accel => 0x0f80)
                 . pack('C', 0x42), 3];
$chunks{0x64} = [moniker('Hilfe zum Kochbuch', 0), 2];
$chunks{0x66} = [pack('v8', 0x4041, 0x10, 0x10c7, 0x1081, 0, 0, 0x8300, 0x8300), 2];

# Der Hilfetext selbst: GenTextDisplay (Ordinal 85) mit Verweisen auf
# Text (0x6C), Zeichenlaeufe (0x6E), Absatzlaeufe (0x72) und die
# Attribut-Tabellen dazu (0x70/0x74, in den Lauf-Koepfen genannt - darum
# ruft build.sh gen_helptext.py mit den Argumenten 70 74 auf).
# Die fuenf Daten-Chunks kommen aus out/help_*.bin (gen_helptext.py).
# Hinweise 0x4200/0x600F geben dem Text seine Rollbalken.
$chunks{0x68} = [base(85, sibling => [0x76, SAME_BLOCK], hints => 0x6a)
                 . pack('v10', 0x6c, 0x6e, 0x72, 0, 0, 0x00c2, 0xffff, 0, 0x01c0, 16)
                 . pack('CC', 0x22, 0xc2), 3];
$chunks{0x6a} = [pack('v4', 0x4200, 8, 0x600f, 0), 2];
$chunks{0x6c} = [slurp("$help_dir/help_txt.bin"),  2];
$chunks{0x6e} = [slurp("$help_dir/help_crun.bin"), 2];
$chunks{0x70} = [slurp("$help_dir/help_cel.bin"),  2];
$chunks{0x72} = [slurp("$help_dir/help_prun.bin"), 2];
$chunks{0x74} = [slurp("$help_dir/help_pel.bin"), 2];

# Antwortleiste des Hilfefensters (Attribut 0x82, Hinweis 0x4042 =
# Antwortleiste), Geschwister ist das Ende der Dialog-Kinderliste
# (0x63 = Hilfe-Dialog|1). Darin Seite hoch / Seite runter, die dem
# Textobjekt direkt die Nachrichten 0x226B/0x226C schicken, und
# Schliessen als Abbruch-Knopf (Moniker-Byte 0xFE, Beschleuniger
# 0x0F1B = Esc, Zustandsbits 0xC080 schliessen den Dialog, kein Ziel).
$chunks{0x76} = [base(80, sibling => [0x63, SAME_BLOCK], child => [0x7a, SAME_BLOCK],
                      hints => 0x78) . pack('C', 0x82), 3];
$chunks{0x78} = [pack('vv', 0x4042, 4), 2];
$chunks{0x7a} = [base(68, sibling => [0x7e, SAME_BLOCK], moniker => 0x7c)
                 . pack('vvv', 0x68, SAME_BLOCK, 0x226b), 3];
$chunks{0x7c} = [moniker('Seite hoch', 0xff), 2];
$chunks{0x7e} = [base(68, sibling => [0x82, SAME_BLOCK], moniker => 0x80)
                 . pack('vvv', 0x68, SAME_BLOCK, 0x226c), 3];
$chunks{0x80} = [moniker('Seite runter', 0xff), 2];
$chunks{0x82} = [base(68, sibling => [0x77, SAME_BLOCK], moniker => 0x84,
                      accel => 0x0f1b, states => 0xc080)
                 . pack('vvv', 0, 0, 0), 3];
$chunks{0x84} = [moniker("Schlie\xa7en", 0xfe), 2];

# Info-Dialog wie in der BeispielApp 2.4 (ueber Net/Backbuch): GenSummons
# (Ordinal 84) in einer unsichtbaren Gruppe (Attribut 0x0C) unter der
# Primary; die Gruppe ist letztes Kind der Primary (Geschwister
# 0x25 = Primary|1). Innen eine GenView fester Groesse 420x270
# (bis 1.4: 420x252; 1.4.1 braucht 18 Pixel mehr Hoehe fuer die
# zusaetzliche KI-Zeile unter Copyright/Autor, damit sie bei
# 640x480 vollstaendig sichtbar bleibt), deren
# Ausgabe der Prozess zeichnet (Name, Version, Text), darunter die
# Antwortleiste mit OK als Standard-Knopf (Hinweis 0x4003, Moniker-
# Byte 0xFE = Abbruch-Knopf, damit Esc schliesst, Beschleuniger
# 0x0F1B, Zustandsbits 0xC080, Nachricht 0x0C10 an den Prozess, damit
# er den Dialog auch selbst schliessen/aufraeumen kann).
$chunks{0x8a} = [base(80, sibling => [0x25, SAME_BLOCK], child => [0x8c, SAME_BLOCK])
                 . pack('C', 0x0c), 3];
$chunks{0x8c} = [base(84, sibling => [0x8b, SAME_BLOCK], child => [0x92, SAME_BLOCK],
                      moniker => 0x8e, hints => 0x90)
                 . pack('C12', 0x62, (0) x 10, 0x80), 3];
$chunks{0x8e} = [moniker("Info \x9fber Kochbuch", 0xff), 2];
$chunks{0x90} = [pack('v4', 0x401d, 4, 0x402a, 4), 2];
{
    # SDK-View-Felder mit fester Groesse: Hoechstgroesse = Startgroesse,
    # damit das Info-Fenster nicht waechst.
    my $v = base(75, sibling => [0x94, SAME_BLOCK]);
    $v .= "\0" x (71 - length($v));
    my %f = (0x20 => 1, 0x24 => 1, 0x2a => 7, 0x2e => 0x8000,
             0x32 => 420, 0x34 => 270, 0x36 => 420, 0x38 => 270,
             0x3a => 10, 0x3c => 10, 0x3e => 20, 0x40 => 15, 0x44 => 0x1000);
    set16(\$v, $_, $f{$_}) for keys %f;
    substr($v, 0x46, 1) = pack('C', 1);
    $chunks{0x92} = [$v, 7];
}
$chunks{0x94} = [base(80, sibling => [0x8d, SAME_BLOCK], child => [0x98, SAME_BLOCK],
                      hints => 0x96) . pack('C', 2), 3];
$chunks{0x96} = [pack('vv', 0x4042, 4), 2];
$chunks{0x98} = [base(68, sibling => [0x95, SAME_BLOCK], moniker => 0x9a,
                      accel => 0x0f1b, hints => 0x9c, states => 0xc080)
                 . pack('vvv', 0, 0x1000, 0x0c10), 7];
$chunks{0x9a} = [moniker('OK', 0xfe), 2];
$chunks{0x9c} = [pack('vv', 0x4003, 4), 2];


# Echte Knopfleiste unter der View (Net/PDF-Betrachter-Muster):
# GenInteraction (80, Attribut 2), Hinweis 0x402B = Kinder
# nebeneinander, Geschwister ist das Datei-Menue (Menues zieht die
# Oberflaeche in die Menueleiste). Sieben GenTrigger (68, 0xaa bis
# 0xc2) mit fester Beschriftung wie bei PDF-Betrachter und Net;
# jeder schickt 0x0C10 an den Prozess, DX = Chunk. Ein Wechsel der
# Beschriftung je Modus ist in GeoWorks 1 nicht belegt moeglich
# (MSG_GEN_USE_VIS_MONIKER-Kandidaten 0x4108-0x4110 in Basebox
# wirkungslos), darum feste Knoepfe plus Modus-Aktionen in den
# Menues (Haken/Loeschen/Speichern) und auf der Tastatur.
my @btn_labels = ("Zur\x9fck", 'Suche', 'Einkauf', 'Einkauf+',
                  'Neu', 'Auf', 'Ab');
$chunks{0xa6} = [base(80, sibling => [0x2c, SAME_BLOCK],
                      child => [0xaa, SAME_BLOCK], hints => 0xa8)
                 . pack('C', 2), 3];
$chunks{0xa8} = [pack('v4', 0x402b, 4, 0x4014, 4), 2];
for my $i (0..6) {
    my $th = 0xaa + 4*$i;
    my $sib = $i < 6 ? $th + 4 : 0xa7;   # 0xa7 = Leiste|1
    $chunks{$th} = [base(68, sibling => [$sib, SAME_BLOCK],
                         moniker => $th + 2, states => 0xc000)
                    . pack('vvv', 0, 0x1000, 0x0c10), 7];
    $chunks{$th + 2} = [moniker($btn_labels[$i], 0xff), 2];
}

# Primary-Hinweise wie in Tetris.GEO (ueber Net): Expandieren in Breite
# und Hoehe (0x4014/0x4015), 0x4037, 0x402C und der Fenstergroessen-
# Hinweis 0x4041. Damit laesst sich das Hauptfenster vergroessern und
# maximieren, und die View waechst mit. Sie ersetzen den window_hint
# [7, 2] aus project.json von 1.0 (siehe Sicherheitsnetz oben).
# Die letzten beiden Werte des 0x4041-Hinweises sind SpecWinSizeSpec-
# Verhaeltnisse (SWSS_RATIO 0x8000 | PCT_x, PCT_100 = 0x3FF) fuer
# Breite und Hoehe der Arbeitsflaeche: 0x8266 = 60%. Johannes meldete
# zu 1.3, das Fenster starte etwas zu klein (Hinweiszeile rechts
# abgeschnitten, Anzahlen eng an der Roll-Leiste); richtig sei die
# von ihm groesser gezogene Groesse (ca. 70% breit auf seiner
# 1024er-Arbeitsflaeche). Darum seit 1.4: 0x82CC = 70% Breite
# (PCT_70 = 0x2CC) und 70% Hoehe - die Hoehe ebenfalls 70, damit
# auch auf 800x600 alle 13 Startzeilen sichtbar sind (65% zeigte
# in Basebox nur 12). Als
# Verhaeltnis waechst/schrumpft das Startfenster mit dem Bildschirm
# und ragt nie ueber ihn hinaus; Schriftgroessen-Schwellen in
# kochbuch.nasm bleiben wie 1.3, bei Johannes bleibt es 12 Punkt.
$chunks{0x9e} = [pack('v16', 0x4014, 4, 0x4015, 4, 0x4037, 4, 0x402c, 4,
                      0x4041, 16, 0x0007, 0, 0, 0, 0x82cc, 0x82cc), 2];

# Blockgroesse aus dem letzten Chunk 0xA4: Die Chunk-Tabelle beginnt bei
# 0x20, jeder Chunk belegt einen Eintrag; die Anzahl muss gerade sein
# (object_block verlangt das), darum ggf. aufrunden.
my $last_chunk = 0x116;  # letzter Menue-Moniker (Loeschen)
my $chunk_count = ($last_chunk + 2 - 0x20) / 2;
$chunk_count++ if $chunk_count % 2;
$res[3]{data} = object_block(3, \%chunks, $chunk_count);

# Neue Geode schreiben: Alle Kopfdaten (Name, Erweiterung, Langname,
# Token, Attribute, Dateityp, Release, Protokolle, UData-Groesse) und
# die Importe kommen aus der Eingabe, nur Ressource 3 ist ersetzt.
# Prozess-Klasse [1, 0x40], Application-Objekt [4, 0x24], keine Exporte.
my $new = build_geode(
    name => $g->{name}, extension => $g->{extension},
    long_name => $g->{long_name}, token => $token,
    attributes => $g->{attributes}, file_type => $g->{file_type},
    release => $g->{release}, protocol => $g->{protocol},
    kernel_protocol => $g->{kernel_protocol}, udata_size => $g->{udata_size},
    resources => \@res,
    imports => [map {{ name => $_->{name}, attributes => $_->{attributes},
                       protocol => $_->{protocol} }} @{$g->{imports}}],
    process_class => [1, 0x40], application_object => [4, 0x24], exports => [],
);
open my $f, '>:raw', $out or die "$out: $!";
print $f $new->{raw};
close $f;
printf "%s: %d Byte, %d Ressourcen, Menues, echte Knopfleiste und Info-Dialog eingebaut\n",
    $out, length($new->{raw}), scalar @res;
