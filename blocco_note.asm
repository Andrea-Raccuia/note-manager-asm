section .data ;qui salviamo le variabili inizializzate, tipo le stringhe da stampare
    messaggio1 db "ciao, siamo felici che tu stia usando la nostra applicazione, cosa vuoi fare?", 10, 0 
    len1 equ $ - messaggio1 ;trucchetto per trovare la lunghezza di una stringa
    messaggio2 db "1 aggiugni nota, 2 guarda nota, 3 elimina nota, 4 modifica nota e qualsiasi altro valore esci dal programma", 10, 0
    len2 equ $ - messaggio2
    msg_nome_file db "Inserisci il nome del file (es: nota.txt): ", 0
    len_nome_file equ $ - msg_nome_file
    msg_testo     db "Scrivi il contenuto della nota: ", 0
    len_testo     equ $ - msg_testo
    msg_successo  db "Nota creata con successo!", 10, 0
    len_successo  equ $ - msg_successo
    msg_leggi_nome db "Quale nota vuoi leggere? (Inserisci il nome file): ", 0
    len_leggi_nome equ $ - msg_leggi_nome
    msg_errore_apri db "Errore: Impossibile aprire il file. Esiste?", 10, 0
    len_errore_apri equ $ - msg_errore_apri
    A_capo          db 10, 0 ; Un semplice vado a capo da stampare alla fine della nota
    msg_elimina_nome db "Quale nota vuoi eliminare? (Inserisci il nome file): ", 0
    len_elimina_nome equ $ - msg_elimina_nome
    msg_elimina_ok   db "Nota eliminata con successo!", 10, 0
    len_elimina_ok   equ $ - msg_elimina_ok
    msg_errore_del   db "Errore: Impossibile eliminare il file. Esiste davvero?", 10, 0
    len_errore_del   equ $ - msg_errore_del
    msg_modifica_nome db "Quale nota vuoi modificare? (Inserisci il nome file): ", 0
    len_modifica_nome equ $ - msg_modifica_nome
    msg_nuovo_testo   db "Inserisci il testo da aggiungere alla nota: ", 0
    len_nuovo_testo   equ $ - msg_nuovo_testo
    msg_modifica_ok   db "Nota aggiornata con successo!", 10, 0
    len_modifica_ok   equ $ - msg_modifica_ok

section .bss ;qui mettiamo spazio per le variabili non inizializzate
    input1 resb 2 ;questo sarà il numero messo dall'utente (1,2,3 o 4)
    nome_file_buf resb 64    ; Spazio per il nome del file (max 64 caratteri)
    testo_buf     resb 512   ; Spazio per il contenuto della nota (max 512 caratteri)
    fd_file       resq 1     ; Variabile a 64-bit per salvare il File Descriptor
    

section .text ;qui mettiamo il codice che verrà eseguito
    global _start 

    print: ;funzione per print
        mov rax, 1 ;usiamo la syscall 1
        mov rdi, 1 ;altro dato necessario, significa che vogliamo stampare a terminale
        syscall ;chiamamo il sistema, le altre informazioni nei registri rsi e rdx le dovremmo mettere prima di chiamare la funzione
        ret

    input: ;funzione per prendere l'input dall'utente
        mov rax, 0 ;usiamo la syscall 0
        mov rdi, 0 ;prendiamo l'input dalla tastiera
        syscall ;dovremmo mettere manualmente prima della chiamata i valori di rsi e rdx
        ret

    aggiungi:
        mov rsi, msg_nome_file 
        mov rdx, len_nome_file
        call print ;stampiamo un'altro testo
        mov rsi, nome_file_buf
        mov rdx, 64
        call input ;prendiamo dalla tastiera il nome della nota
        dec rax
        mov byte [nome_file_buf + rax], 0 ;sostituiamo l'ultimo carattere della stringa con uno 0
        
        mov rax, 2 ;useremo la syscall 2 (sys_open)
        mov rdi, nome_file_buf ;creiamo la nota con il nome dell'utente
        ; Flags: O_CREAT (64) + O_WRONLY (1) = 65
        mov rsi, 65
        mov rdx, 0644o ;mettiamo permessi 644 (configurazione ottale)
        syscall
        cmp rax, 0
        jl errore_apertura
        mov [fd_file], rax
        
        mov rsi, msg_testo
        mov rdx, len_testo
        call print ;chiediamo ora il testo della nota
        mov rsi, testo_buf
        mov rdx, 512
        call input
        
        mov rbx, rax ; <--- CORRETTO: Salva la lunghezza del testo in rbx
        mov rax, 1   ; Syscall 1: sys_write
        mov rdi, [fd_file]
        mov rsi, testo_buf
        mov rdx, rbx ; <--- CORRETTO: Usa rbx per la lunghezza
        syscall 
        
        mov rax, 3 ; Syscall 3: sys_close
        mov rdi, [fd_file]
        syscall

        mov rsi, msg_successo
        mov rdx, len_successo
        call print ;diciamo all'utente che è andato tutto bene

        jmp _start ;torniamo a start

    errore_apertura:
        mov rsi, msg_errore_apri
        mov rdx, len_errore_apri
        call print ;stampa i messaggi di errore e torna a start
        jmp _start
    
    errore_eliminazione:
        mov rsi, msg_errore_del
        mov rdx, len_errore_del
        call print
        jmp _start

    guarda:
        mov rsi, msg_leggi_nome
        mov rdx, len_leggi_nome
        call print ;stampa i messaggi necessari
        mov rsi, nome_file_buf
        mov rdx, 64
        call input ;otteniamo il nome del file da leggere
        dec rax
        mov byte [nome_file_buf + rax], 0 ;togliamo l'elemento finale della stringa e mettiamo 0
        mov rax, 2
        mov rdi, nome_file_buf
        mov rsi, 0 ; O_RDONLY
        mov rdx, 0
        syscall ;usiamo la syscall openfile in sola lettura
        cmp rax, 0
        jl errore_apertura ;se c'è stato un errore torna allo start
        mov [fd_file], rax 
        
        mov rax, 0             
        mov rdi, [fd_file]      
        mov rsi, testo_buf      
        mov rdx, 512            
        syscall ;legge dal file
        mov rbx, rax ;metto in rbx la lunghezza in byte
        
        mov rax, 3              ; sys_close, chiudo il file
        mov rdi, [fd_file]
        syscall
        
        mov rax, 1              ; Syscall 1: sys_write
        mov rdi, 1              
        mov rsi, testo_buf     
        mov rdx, rbx            ; Usa il numero di byte reali salvato in rbx
        syscall ;stampiamo la nota

        ; Stampa un ultimo 'a capo' per formattare bene il terminale
        mov rsi, A_capo
        mov rdx, 1
        call print

        jmp _start ;torniamo a start

    elimina:
        mov rsi, msg_elimina_nome
        mov rdx, len_elimina_nome
        call print
        mov rsi, nome_file_buf  
        mov rdx, 64
        call input
        dec rax
        mov byte [nome_file_buf + rax], 0 
        mov rax, 87             ; Syscall 87: sys_unlink
        mov rdi, nome_file_buf  ; Puntatore al nome del file da eliminare
        syscall                 ; Chiedi al Kernel di cancellarlo
        cmp rax, 0
        jl errore_eliminazione ;verifichiamo se ci sono stati problemi

        mov rsi, msg_elimina_ok
        mov rdx, len_elimina_ok
        call print ;se tutto è andato bene stampiamo il messaggio di successo
        jmp _start
            
    modifica:
        mov rsi, msg_modifica_nome
        mov rdx, len_modifica_nome
        call print
        mov rsi, nome_file_buf  
        mov rdx, 64 
        call input 
        dec rax
        mov byte [nome_file_buf + rax], 0 
        mov rax, 2              ; Syscall 2: sys_open
        mov rdi, nome_file_buf  
        ; Flags: O_WRONLY (1) + O_APPEND (1024) = 1025
        mov rsi, 1025           ; Dice al Kernel di scrivere accodando il testo
        mov rdx, 0              ; Il file esiste gia
        syscall
        cmp rax, 0
        jl errore_apertura
        mov [fd_file], rax
        
        mov rsi, msg_nuovo_testo
        mov rdx, len_nuovo_testo
        call print ;chiedo il testo da aggiungere
        mov rsi, testo_buf      
        mov rdx, 512
        call input ;lo prendiamo
        mov rbx, rax
        
        mov rax, 1              ; Syscall 1: sys_write
        mov rdi, [fd_file]      
        mov rsi, testo_buf      
        mov rdx, rbx            ; Numero di byte del nuovo testo
        syscall

        mov rax, 3              ; sys_close
        mov rdi, [fd_file]
        syscall

        mov rsi, msg_modifica_ok
        mov rdx, len_modifica_ok
        call print ;stampiamo messaggio di successo

        jmp _start ;torna a start


_start: ;funzione principale, tipo un main
    mov rsi, messaggio1
    mov rdx, len1
    call print
    mov rsi, messaggio2
    mov rdx, len2
    call print ;stampiamo il messaggio iniziale
    mov rsi, input1
    mov rdx, 2
    call input ;prendiamo il numero
    mov al, [input1] ;in base al valore uscito decidiamo cosa fare
    cmp al, '1'
    je aggiungi
    cmp al, '2'
    je guarda
    cmp al, '3'
    je elimina
    cmp al, '4'
    je modifica
    
    ; Exit syscall (0)
    mov rax, 60
    mov rdi, 0
    syscall
