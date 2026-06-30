# 📝 Blocco Note

Un semplice ma completo **gestore di note testuali** scritto interamente in **Assembly x86-64** per Linux, senza usare la libc.

![License](https://img.shields.io/badge/license-MIT-blue.svg)
![Assembly](https://img.shields.io/badge/assembly-x86--64-red?logo=assembly)
![Linux](https://img.shields.io/badge/platform-Linux-blue?logo=linux)

## ✨ Funzionalità

- ✅ **Aggiungi nota** – Crea un nuovo file di testo
- ✅ **Leggi nota** – Visualizza il contenuto di una nota esistente
- ✅ **Elimina nota** – Cancella un file di nota
- ✅ **Modifica nota** – Aggiunge testo in fondo a una nota esistente (append)
- ✅ Interfaccia testuale semplice e chiara
- ✅ Tutto in puro Assembly (nessuna dipendenza esterna)

## 🛠️ Requisiti

- Sistema operativo **Linux** (x86-64)
- **NASM** (Netwide Assembler) ≥ 2.14
- **ld** (linker GNU)

Per installare NASM su Ubuntu/Debian:

```bash
sudo apt update
sudo apt install nasm
```

Su Arch:

```bash
sudo pacman -S nasm
```

## 📦 Installazione e Compilazione

```bash
# Clona il repository
git clone https://github.com/tuo-username/blocco_note.git
cd blocco_note

# Compila con il Makefile
make

# Oppure manualmente
nasm -f elf64 blocco_note.asm -o blocco_note.o
ld -o blocco_note blocco_note.o
```

## 🚀 Utilizzo

Avvia il programma:

```bash
./blocco_note
```

Verrà mostrato il menu:

```
ciao, siamo felici che tu stia usando la nostra applicazione, cosa vuoi fare?
1 aggiuggi nota, 2 guarda nota, 3 elimina nota, 4 modifica nota e qualsiasi altro valore esci dal programma
```

Scegli un'opzione:

| Opzione | Azione                          |
|---------|---------------------------------|
| `1`     | Aggiungi una nuova nota         |
| `2`     | Leggi una nota esistente        |
| `3`     | Elimina una nota                |
| `4`     | Aggiungi testo a una nota esistente |
| altro   | Esci dal programma              |

**Esempio di utilizzo:**

```
1
Inserisci il nome del file (es: nota.txt): promemoria.txt
Scrivi il contenuto della nota: Ricordati di comprare il latte!
Nota creata con successo!
```

Le note vengono salvate come normali file di testo nella cartella corrente.

## 📁 Struttura del progetto

```
blocco_note/
├── README.md           # Questo file
├── blocco_note.asm     # Codice sorgente Assembly
├── Makefile            # Per compilare facilmente
├── .gitignore
└── LICENSE
```

## 🧠 Note tecniche

Il programma usa **direttamente le syscall Linux** (senza libc):

- `sys_write` (1)
- `sys_read` (0)
- `sys_open` (2)
- `sys_close` (3)
- `sys_unlink` (87)
- `sys_exit` (60)

È un ottimo esempio didattico per chi vuole imparare l'Assembly x86-64 su Linux a basso livello.

## 🤝 Come contribuire

1. Fai un fork del repository
2. Crea un branch (`git checkout -b feature/nome-funzionalita`)
3. Apporta le tue modifiche
4. Committa (`git commit -m 'Descrizione delle modifiche'`)
5. Fai push (`git push origin feature/nome-funzionalita`)
6. Apri una Pull Request

## 📄 Licenza

Distribuito sotto licenza **MIT**.  
Vedi il file [LICENSE](LICENSE) per i dettagli completi.

---

**Sviluppato con ❤️ in Assembly puro**

Se ti piace il progetto, lascia una ⭐ su GitHub!
