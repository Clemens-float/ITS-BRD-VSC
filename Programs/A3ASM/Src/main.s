;************************************************
;* Beginn der globalen Daten *
;************************************************
                   AREA MyData, DATA, align = 2     ; Datenbereich MyData mit 2-Byte-Ausrichtung definieren
Base                                                ; Anfangsadresse des Datenbereichs markieren
VariableA          DCW 0x1234                       ; 16-Bit-Wert 0x1234 reservieren und mit VariableA benennen
VariableB          DCW 0x4711                       ; 16-Bit-Wert 0x4711 reservieren und mit VariableB benennen

VariableC          DCD  0                           ; 32-Bit-Wert 0 reservieren und mit VariableC benennen

MeinHalbwortFeld   DCW 0x22 , 0x3e , -52, 78 , 0x27 , 0x45 ; Sechs 16-Bit-Werte als Halbwortfeld ablegen

MeinWortFeld       DCD 0x12345678 , 0x9dca5986      ; Erste zwei 32-Bit-Werte des Wortfelds ablegen
                   DCD -872415232 , 1308622848      ; Zwei weitere 32-Bit-Werte ablegen
                   DCD 0x27000000                   ; Fuenften 32-Bit-Wert des Wortfelds ablegen
                   DCD 0x45000000                   ; Sechsten 32-Bit-Wert des Wortfelds ablegen

MeinTextFeld       DCB "ABab0123",0                 ; Text als Bytes inklusive abschliessendem Nullbyte ablegen

                   EXPORT VariableA                 ; VariableA fuer andere Module sichtbar machen
                   EXPORT VariableB                 ; VariableB fuer andere Module sichtbar machen
                   EXPORT VariableC                 ; VariableC fuer andere Module sichtbar machen
                   EXPORT MeinHalbwortFeld          ; Halbwortfeld fuer andere Module sichtbar machen
                   EXPORT MeinWortFeld              ; Wortfeld fuer andere Module sichtbar machen
                   EXPORT MeinTextFeld              ; Textfeld fuer andere Module sichtbar machen

;***********************************************
;* Beginn des Programms *
;************************************************
    AREA |.text|, CODE, READONLY, ALIGN = 3         ; Schreibgeschuetzten Codebereich mit 8-Byte-Ausrichtung definieren
; ----- S t a r t des Hauptprogramms -----
                EXPORT main                         ; main fuer andere Module sichtbar machen
                EXTERN initITSboard                 ; initITSboard aus einem anderen Modul verwenden
main            PROC                                ; Beginn der Prozedur main
                bl    initITSboard                 ; HW Initialisieren; Unterprogramm zur Initialisierung des ITS-Boards aufrufen

; Laden von Konstanten in Register
                mov   r0,#0x12                      ; Anw-01: Konstante 0x12 in r0 laden
                mov   r1,#-128                      ; Anw-02: Konstante -128 in r1 laden
                ldr   r2,=0x12345678                ; Anw-03: Konstante 0x12345678 in r2 laden

; Zugriff auf Variable
                ldr   r0,=VariableA                 ; Anw-04: Adresse von VariableA in r0 laden
                ldrh  r1,[r0]                       ; Anw-05: Halbwort an der Adresse in r0 laden (ohne Vorzeichen)
                ldr   r2,[r0]                       ; Anw-06: Wort an der Adresse in r0 laden
                str   r2,[r0,#VariableC-VariableA]  ; Anw-07: Wort aus r2 an der Adresse von VariableC speichern

; Zugriff auf Felder (Speicherzellen)
                ldr   r0,=MeinHalbwortFeld          ; Anw-08: Adresse des Halbwortfelds in r0 laden
                ldrh  r1,[r0]                       ; Anw-09: Erstes Halbwort des Felds nach r1 laden
                ldrh  r2,[r0,#2]                    ; Anw-10: Halbwort mit Byte-Offset 2 nach r2 laden
                mov   r3,#10                        ; Anw-11: Byte-Offset 10 in r3 laden
                ldrh  r4,[r0,r3]                    ; Anw-12: Halbwort an der um r3 versetzten Adresse nach r4 laden

                ldrh  r5,[r0,#2]!                   ; Anw-13: r0 um 2 Byte erhöhen und dortiges Halbwort nach r5 laden
                ldrh  r6,[r0,#2]!                   ; Anw-14: r0 erneut um 2 Byte erhöhen und dortiges Halbwort nach r6 laden
                strh  r6,[r0,#2]!                   ; Anw-15: r0 um 2 Byte erhöhen und Halbwort aus r6 dort speichern

; Addition und Subtraktion von unsigned / signed Integer-Werten
                ldr  r0,=MeinWortFeld               ; Anw-16: Adresse des Wortfelds in r0 laden
                ldr  r1,[r0]                        ; Anw-17: Erstes Wort des Felds nach r1 laden
                ldr  r2,[r0,#4]                     ; Anw-18: Zweites Wort (Byte-Offset 4) nach r2 laden
                adds r3,r1,r2                       ; Anw-19: r1 und r2 addieren, Ergebnis nach r3 und Statusflags aktualisieren

                ldr  r4,[r0,#8]                     ; Anw-20: Drittes Wort (Byte-Offset 8) nach r4 laden
                ldr  r5,[r0,#12]                    ; Anw-21: Viertes Wort (Byte-Offset 12) nach r5 laden
                subs r6,r4,r5                       ; Anw-22: r5 von r4 abziehen, Ergebnis nach r6 und Statusflags aktualisieren

                ldr  r7,[r0,#16]                    ; Anw-23: Fünftes Wort (Byte-Offset 16) nach r7 laden
                ldr  r8,[r0,#20]                    ; Anw-24: Sechstes Wort (Byte-Offset 20) nach r8 laden
                subs r9,r7,r8                       ; Anw-25: r8 von r7 abziehen, Ergebnis nach r9 und Statusflags aktualisieren

forever         b   forever                         ; Anw-26: Endlosschleife durch Sprung zurück zu forever
                ENDP                                ; Ende der Prozedur main
                END                                 ; Ende der Assembler-Quelldatei