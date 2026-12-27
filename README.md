# Sector0

Sistema operativo sperimentale per x86 a **16 bit in real mode**, scritto da zero in assembly (NASM).

> 🚧 **In pieno sviluppo.** Sector0 è un progetto per imparare come funziona un computer dal boot in poi. Le funzionalità sono poche, incomplete e possono cambiare.

## Cosa fa oggi

- Boot sector da 512 byte che carica il secondo stage da floppy
- Schermo in modalità testo, gestito tramite BIOS
- Prompt `> ` con input da tastiera (buffer da 64 byte)
- Comando `help`
- Gestione di base di Invio, Backspace e frecce sinistra/destra

## Struttura

| File | Descrizione |
|---|---|
| `boot.asm` | Stage 1: caricato dal BIOS a `0x7C00`, legge 2 settori e salta allo stage 2 |
| `stage2.asm` | Stage 2: prompt e comandi, eseguito a `07E0:0000` (fisico `0x7E00`) |
| `bochsrc.txt` | Configurazione di Bochs |

## Build

Servono [NASM](https://www.nasm.us/) e un emulatore: [QEMU](https://www.qemu.org/) o [Bochs](https://bochs.sourceforge.io/).

```bash
nasm -f bin boot.asm -o boot.bin
nasm -f bin stage2.asm -o stage2.bin
cat boot.bin stage2.bin > os.img
truncate -s 1440k os.img      # dimensione di un floppy da 1,44 MB
```

## Esecuzione

Con QEMU:

```bash
qemu-system-i386 -drive format=raw,file=os.img,if=floppy
```

Con Bochs:

```bash
bochs -q -f bochsrc.txt
```

I percorsi delle ROM in `bochsrc.txt` dipendono dalla distribuzione: controllali con `ls /usr/share/bochs/`.

## Limiti noti

- [ ] Backspace cancella a schermo ma non dal buffer, e può cancellare anche il prompt
- [ ] Le frecce muovono solo il cursore, senza aggiornare la posizione nel buffer
- [ ] Gli altri tasti speciali inseriscono un byte `0` nel buffer
- [ ] Dopo 64 caratteri il buffer ricomincia da capo
- [ ] Dopo la risposta di `help` mancano il ritorno a capo e il nuovo prompt
- [ ] La lettura da disco non controlla gli errori
- [ ] `boot_drive` viene salvato prima di inizializzare `DS`
- [ ] Lo stage 2 non può superare 1024 byte senza modificare il bootloader
