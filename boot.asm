bits 16
org 0x7C00

start:
    mov [boot_drive], dl
    ; Inizializzazione sicura dei segmenti e dello stack
    cli                 ; Disabilita temporaneamente gli interrupt
    xor ax, ax
    mov ds, ax          ; DS = 0
    mov es, ax          ; ES = 0
    mov ss, ax          ; SS = 0
    mov sp, 0x7C00      ; Imposta lo stack appena sotto il bootloader
    sti                 ; Riabilita gli interrupt

    ; 1. Pulisce lo schermo
    call clearscreen

    ; 2. Stampa la stringa
    mov si, msg         ; Carica direttamente l'indirizzo della stringa in SI
    call print

    xor bx, bx
mov ax, 0x7E0
mov es, ax
mov al, 0x02
mov ah, 0x02
mov cl, 0x02
xor ch, ch
xor dh, dh
mov dl, [boot_drive]
int 0x13

mov ah, 0x86
    mov cx, 0x000F    ; Parte alta dei microsecondi (0x0003)
    mov dx, 0x4240      ; Parte bassa dei microsecondi (0xD090 -> totale ~250ms)
    int 0x15            ; Chiama il BIOS per il delay

jmp 0x7E0:0x0000


    ; 3. Loop infinito di arresto
.halt:
    cli
    hlt
    jmp .halt


clearscreen:
    pusha
    mov ah, 0x07        ; Scroll down / pulizia finestra
    mov al, 0x00        ; Linee da scrollare (0 = pulisce tutto)
    mov bh, 0x07        ; Attributo colore (testo bianco su sfondo nero)
    xor cx, cx          ; Angolo in alto a sinistra (CX = 0000h)
    mov dx, 0x184F      ; Angolo in basso a destra (24 righe, 79 colonne)
    int 0x10
    popa
    ret


print:
    pusha
    mov ah, 0x0E        ; BIOS Teletype output

.char:
    lodsb               ; Carica il byte da [SI] in AL e incrementa SI
    or al, al           ; Controlla se il carattere è zero (fine stringa)
    jz .return          ; Se è zero, esce
    int 0x10            ; Stampa il carattere
    jmp .char

.return:
    popa
    ret


msg: db "prova bootloader!!!", 0
boot_drive: db 0
; Riempimento fino a 510 byte e firma di boot standard

times 510-($-$$) db 0
dw 0xAA55