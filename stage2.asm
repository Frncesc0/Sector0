bits 16
org 0x0000           ; <-- Modificato da 0x7E00 a 0x0000

start: 
    cli
    mov ax, 0x07E0
    mov ds, ax
    mov es, ax
    mov ss, ax
    mov sp, 0xFFFE
    sti
    call clearscreen
    mov si, msg         ; Carica l'indirizzo della stringa in SI
    call print
; piccolo stop prima di ripuliire lo schermo per verificare che funzioni
    mov ah, 0x86
    mov cx, 0x000F    ; Parte alta dei microsecondi (0x0003)
    mov dx, 0x4240      ; Parte bassa dei microsecondi (0xD090 -> totale ~250ms)
    int 0x15     

call clearscreen
mov si, strt
call print
    ; 3. Loop infinito di arresto

  read: 
    mov ah, 0x00
    int 0x16            ; Legge il tasto
   
    cmp al, 0x0D        ; È l'Invio?
    je handle_enter
    
    cmp al, 0x08        ; È il Backspace?
    je handle_bsp
    
    cmp al, 0x00        ; È un tasto speciale/esteso?
    jnz stampa_normale  ; Se NON è zero, è un tasto normale, saltiamo i controlli speciali
    
    ; Qui sappiamo che AL è 0x00, quindi AH contiene lo scancode speciale!
    cmp ah, 0x4b        ; 0x4b è la freccia sinistra?
    je handle_freccia_left

     cmp ah, 0x4D       ; 0x4b è la freccia deatra?
    je handle_freccia_right
    
    




stampa_normale:
    mov ah, 0x0E
    xor bx, bx
    mov bl, [buffer_index]
cmp bl, 0x40
jnz salva_buffer 
xor bx, bx
mov [buffer_index], bl
mov [buffer + bx], al
inc bl
mov [buffer_index], bl
int 0x10
jmp read


salva_buffer:

mov bl, [buffer_index]

mov [buffer + bx], al

inc bl

mov [buffer_index], bl

int 0x10 ;

jmp read
    
    handle_enter:
        mov ah, 0x0E
        mov al, 0x0D
        int 0x10
        mov al, 0x0A
        int 0x10
        xor bx, bx
        mov bl, [buffer_index]   ; lunghezza attuale dell'input
        mov byte [buffer + bx], 0
        xor bx, bx
        mov [buffer_index], bl
        call check_cmd
	mov ah, 0x0E
	mov al, 0x0D
	int 0x10
	mov al, 0x0A
	int 0x10
	mov si, strt
	call print
        jmp read



    handle_bsp:
    mov ah, 0x0E
    mov al, 0x08    ; 1. Torna indietro di una posizione
    int 0x10
    mov al, 0x20    ; 2. Stampa uno spazio per cancellare il carattere
    int 0x10
    mov al, 0x08    ; 3. Torna indietro di nuovo per posizionarsi sul vuoto
    int 0x10
    jmp read


    handle_freccia_left:
        mov ah, 0x03
        int 0x10
        dec dl
        mov ah, 0x02
        mov bh, 0x00
        int 0x10
        jmp read

clearscreen:
    pusha
    mov ah, 0x07        ; Scroll down / pulizia finestra
    mov al, 0x00        ; Linee da scrollare (0 = pulisce tutto)
    mov bh, 0x0A        ; Attributo colore (testo bianco su sfondo nero)
    xor cx, cx          ; Angolo in alto a sinistra (CX = 0000h)
    mov dx, 0x184F      ; Angolo in basso a destra (24 righe, 79 colonne)
    int 0x10
    popa
    ret

    handle_freccia_right:
        mov ah, 0x03
        xor bh, bh
        int 0x10
        inc dl
        mov ah, 0x02
        int 0x10
        jmp read
    
.halt:
    cli
    hlt
    jmp .halt

print:                      ; stampa la stringa puntata da SI
    pusha
    mov ah, 0x0E            ; BIOS Teletype output
.char:
    lodsb
    or al, al
    jz .return
    int 0x10
    jmp .char
.return:
    popa
    ret

check_cmd:                  ; confronta buffer con cmd_help
    pusha
    mov si, cmd_help
    xor bx, bx
.next:
    lodsb
    cmp al, [buffer + bx]
    jne .clear              ; se non è "help", prova "clear"
    inc bx
    or al, al               ; terminatore raggiunto?
    jnz .next
    mov si, help
    call print
    jmp .done

.clear:                     ; locale a check_cmd: confronta con cmd_clear
    mov si, cmd_clear
    xor bx, bx
.next_clear:
    lodsb
    cmp al, [buffer + bx]
    jne .done               ; non è nemmeno "clear", esce pulito
    inc bx
    or al, al               ; terminatore raggiunto?
    jnz .next_clear
    call clearscreen


.done:
    popa
    ret

buffer: resb 64 ; riserviamo 64 byte per la creazioine del buffer in RAM
buffer_index: resb 1 ; riservato 1 byte per definire l'indice della posizione nel buffer
msg: db "prova stage 2!!!", 0
strt: db "> ", 0
cmd_help: db "help", 0
cmd_clear: db "clear", 0
help: db "hi, this is Sector0 help!", 0
