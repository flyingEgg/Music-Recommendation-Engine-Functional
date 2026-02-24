/*
    Specifica: scrivere un programma Prolog per implementare un sistema di raccomandazione 
    di canzoni. Il programma legge le canzoni da file, i cui dati, separati da virgole, sono
    espressi mediante quattro attributi: titolo, artista, genere musicale e punteggio. 
    Il nome del file viene acquisito da tastiera e le canzoni vengono suggerite all’utente 
    in base alle sue preferenze musicali. Tali preferenze, ottenute tramite un punteggio di 
    gradimento configurato su uno o più generi, creano una classifica ordinata secondo il 
    punteggio ponderato derivante dal gradimento dei generi.
*/

/* ================================================
   Predicati dinamici
   ================================================ */

/* Predicato che 'canzone/4' memorizza informazioni relative
   alle canzoni caricate dal file. Ogni canzone e’ rappresentata 
   dai seguenti attributi: Titolo, Artista, Genere e Punteggio. */
:- dynamic(canzone/4).

/* Predicato che 'genere_preferito/2' associa un peso preferito
   a ciascun genere musicale. Il primo parametro è il Genere,
   il secondo è il Peso associato a quel genere. */
:- dynamic(genere_preferito/2).

/* Predicato che 'stringa/1' memorizzi una riga del file 
   con le canzoni per poi operarvici di conseguenza con i
   predicati di memorizzazione delle canzoni. */
:- dynamic(stringa/1).

/* ================================================
   Predicati principali
   ================================================ */

/* Predicato che funge da punto di ingresso principale.
   Inizializza il programma e avvia il menu interattivo
   per l'utente. */
main :-
    loop_menu.

/* ================================================
   Predicati per il menu principale
   ================================================ */

/* Predicato che gestisce la selezione delle azioni da parte 
   dell'utente nel menu principale. Ogni opzione del menu chiama
   un predicato specifico per eseguire l'azione corrispondente. */
loop_menu :-
    write('\n--- Sistema di Raccomandazione Musicale ---\n'),
    write('1. Carica un file con le canzoni\n'),
    write('2. Gestisci i generi preferiti (aggiungi o modifica)\n'),
    write('3. Stampa la classifica delle canzoni\n'),
    write('4. Stampa i generi preferiti con il relativo punteggio\n'),
    write('5. Esci\n'),
    write('Seleziona un\'opzione:\n'),
    read(Scelta),
    verifica_scelta(Scelta),
    loop_menu.

/*  Predicato che gestisce la scelta dell'utente nel menu principale del programma.
    Il parametro è:
        - Scelta: Il valore inserito dall'utente per selezionare un'opzione del menu.
    Caso 1: Carica le canzoni in modalità interattiva.
    Caso 2: Gestisce i generi preferiti.
    Caso 3: Stampa la classifica delle canzoni.
    Caso 4: Mostra i generi preferiti.
    Caso 5: Termina il programma con un messaggio di saluto.
    Caso 6: Se la scelta è una stringa vuota, informa che la scelta non è valida.
    Caso 7: Se la scelta non è un numero, informa che la scelta non è valida.
    Caso 8: Se la scelta non corrisponde a nessuna opzione valida, informa che la scelta non è valida. */
verifica_scelta(1) :- carica_canzoni_interattivo.
verifica_scelta(2) :- gestisci_generi_preferiti.
verifica_scelta(3) :- stampa_classifica.
verifica_scelta(4) :- mostra_generi_preferiti.
verifica_scelta(5) :- write('Arrivederci!\n'), halt.
verifica_scelta('') :- write('Scelta non valida. Riprova.\n').
verifica_scelta(Scelta) :- \+ number(Scelta), write('Scelta non valida. Riprova.\n').
verifica_scelta(_) :- write('Scelta non valida. Riprova.\n').

/* ================================================
   Predicati per il caricamento delle canzoni
   ================================================ */

/*  Predicato che permette all'utente di inserire il nome del
    file che contiene le canzoni.
    Se il caricamento ha successo, stampa un messaggio di conferma. */
carica_canzoni_interattivo :-
    chiedi_nome_file(File),
    carica_file(File),
    write('\nFile caricato con successo!\n').

/*  Predicato che chiede all'utente mediante un messaggio il nome del file
    e di conseguenza lo acquisisce.
    Il parametro è:
        - Il percorso del file inserito dall'utente. */
chiedi_nome_file(File) :-
    write('Inserire tra apici il nome del file contenente le canzoni: '), nl,
    read(File).

/*  Predicato che carica il file di canzoni precedentemente inserito
    dall'utente e gestisce eventuali errori nel caricamento o lettura.
    Il parametro è:
        - Il percorso del file da caricare. */
carica_file(File) :-
    catch(carica_canzoni(File), _, fallimento_caricamento).


/*  Predicato di errore del caricamento del file. */
fallimento_caricamento :-
    write('\nErrore nel caricamento del file. Riprova.\n'),
    chiedi_nome_file(NuovoFile),
    carica_file(NuovoFile).

/*  Predicato che analizza il contenuto del file e ne
    elabora il contenuto.
    L' parametro è:
        - Il percorso del file che contiene i dati delle canzoni. */
carica_canzoni(File) :-
    open(File, read, Stream),
    leggi_righe(Stream, Righe),
    close(Stream),
    elabora_righe(Righe).

/*  Predicato per leggere le righe del file
    I parametri sono:
        - Lo stream di lettura del file.
        - La lista che conterrà le righe lette.
    Caso base: Quando si raggiunge la fine del file,
               il predicato termina e la lista risultante è vuota.
    Caso generale: Se non si è ancora alla fine del file, 
                   si legge un carattere dallo stream e lo si aggiunge alla lista, 
                   continuando a leggere il resto del file ricorsivamente. */
leggi_righe(Stream,[]):-
    at_end_of_stream(Stream).
leggi_righe(Stream,[X|L]):-
    \+ at_end_of_stream(Stream),
    get_char(Stream,X),
    leggi_righe(Stream,L).

/*  Predicato che elabora e avvia il parsing delle righe.
    I parametri sono:
        - La lista delle righe (una lista di caratteri).
    Caso base: Quando la lista è vuota, il predicato termina senza fare nulla.
    Caso generale: Quando ci sono ancora righe da elaborare,
                   il predicato estrae la prima riga dalla lista,
                   la analizza, esegue il parsing della stringa risultante, 
                   e poi ricorsivamente elabora le righe rimanenti. */
elabora_righe([]) :- !.
elabora_righe([Carattere | Caratteri]) :-
    elabora_riga_singola(Caratteri, [Carattere], Stringa, CaratteriDopoLinea),
    parsing_righe(Stringa),
    elabora_righe(CaratteriDopoLinea).

/* Predicato che elabora una singola riga.
    I parametri sono:
        - La lista di caratteri che rappresenta la riga da elaborare.
        - Un accumulatore che tiene traccia dei caratteri letti finora.
        - Una variabile `Stringa` che conterrà la riga completata una volta elaborata.
        - Una lista di caratteri rimanenti dopo il trattamento della riga (questo viene usato per la ricorsione).
    Caso base 1: Quando la lista di caratteri è vuota, significa che la riga è stata interamente letta.
                 Viene quindi creato un atomo con l'accumulatore.
    Caso base 2: Quando viene trovato un carattere di nuova linea, viene completata la riga
                 e viene creato un atomo con l'accumulatore,
                 mentre la lista di caratteri rimanenti è restituita come `Caratteri`.
    Caso generale: Quando un carattere non è una nuova linea, il carattere viene
                   aggiunto all'accumulatore, e il predicato ricorsivamente elabora
                   i caratteri rimanenti fino al termine della riga. */
elabora_riga_singola([], Accumulatore, Stringa, []) :-
    atom_chars(Stringa, Accumulatore).
elabora_riga_singola(['\n' | Caratteri], Accumulatore, Stringa, Caratteri) :-
    atom_chars(Stringa, Accumulatore).
elabora_riga_singola([Carattere | Caratteri], Accumulatore, Stringa, CaratteriDopoLinea) :-
    Carattere \= '\n',
    append(Accumulatore, [Carattere], NuovoAccumulatore),
    elabora_riga_singola(Caratteri, NuovoAccumulatore, Stringa, CaratteriDopoLinea).

/*  Predicato che effettua il parsing delle righe.
    Il parametro è:
        - La riga contenente i dati della canzone da analizzare. */
parsing_righe(Riga) :-
    separa_stringa(Riga, ',', '', [Titolo, Artista, Genere, PunteggioStr]),
    rimuovi_spazi_stringa(PunteggioStr, NoSpaziPunteggioStr),
    valida_e_inserisci(Titolo, Artista, Genere, NoSpaziPunteggioStr).

/*  Predicato che valida il punteggio della canzone e la salva
    in un nuovo record se la validazine ha esito positivo o
    lancia un errore con relativo messaggio altrimenti.
    I parametri sono:
        - Titolo, artista e genere musicale della canzone
        - Una stringa contenente il punteggio privata da spaziature,
          tabulazioni e ritorni a capo. */
valida_e_inserisci(Titolo, Artista, Genere, NoSpaziPunteggioStr) :-
    numero_stringa(Punteggio, NoSpaziPunteggioStr),
    assertz(canzone(Titolo, Artista, Genere, Punteggio)).
valida_e_inserisci(_, _, _, PunteggioStr) :-
    format('Errore nella conversione del punteggio: ~w\n', [PunteggioStr]),
    fail.

    
/* ================================================
   Predicati ausiliari per la gestione delle stringhe
   ================================================ */

/*  Predicato che permette di creare un numero a partire da una stringa.
    Viene utilizzato quando il primo parametro (Number) è una variabile
    e il predicato tenta di inferire il valore della variabile a partire dalla stringa.
    I parametri sono:
        - Il numero da ottenere o assegnare alla variabile.
        - La stringa contenente la rappresentazione del numero.
    Caso 1: Quando `Number` è una variabile, il predicato tenta di inferire il valore della variabile
                 a partire dalla stringa `Stringa` utilizzando il predicato `atom_codes` per convertire la stringa
                 in una lista di codici e poi `number_codes` per ottenere il numero corrispondente.
    Caso 2: Quando `Number` è già un numero, il predicato converte il numero in una lista di codici
                 e poi utilizza `atom_codes` per ottenere la stringa corrispondente al numero. */
numero_stringa(Numero, Stringa) :-
    var(Numero), !,
    atom_codes(Stringa, Codici),
    catch(number_codes(Numero, Codici), _, fail).
numero_stringa(Numero, Stringa) :-
    number(Numero), !,
    number_codes(Numero, Codici),
    atom_codes(Stringa, Codici).

/*  Predicato rimuove gli spazi da una stringa.
    I parametri sono:
        - La stringa di input dalla quale si vogliono rimuovere gli spazi.
        - La stringa risultante, senza spazi bianchi, tabulazioni, nuove linee e ritorni a capo. */
rimuovi_spazi_stringa(Stringa, Risultante) :-
    separa_stringa(Stringa, '', ' \t\n\r', [Risultante|_]).

/*  Predicato che divide una stringa in sottostringhe in base a un separatore e a un padding.
    I parametri sono:
        - La stringa di input da suddividere in sottostringhe.
        - I caratteri che fungono da separatori tra le sottostringhe.
        - I caratteri da ignorare all'inizio e alla fine delle sottostringhe.
        - La lista delle sottostringhe risultanti dalla suddivisione. */
separa_stringa(Stringa, Separatore, Padding, Sottostringhe) :-
    atom_codes(Stringa, CodiciStringa),
    atom_codes(Separatore, CodiciSeparatori),
    atom_codes(Padding, CodiciPadding),
    separa_codici_stringa(CodiciStringa, CodiciSeparatori, CodiciPadding, Sottostringhe).

/*  Predicato che suddivide una stringa in sottostringhe, eliminando il padding
    e utilizzando il separatore specificato.
    Restituisce la lista di sottostringhe una alla volta.
    I parametri sono:
        - La lista dei codici di caratteri della stringa di input.
        - La lista dei codici di caratteri che fungono da separatori.
        - La lista dei codici di caratteri che devono essere ignorati (padding).
        - La lista risultante di sottostringhe (ogni sottostringa è una lista di codici di caratteri).
    Caso base: Se la stringa di input è vuota, la lista di sottostringhe risultante è vuota.
    Caso generale: Il predicato chiama il predicato ausiliario `separa_codici_stringa_aux`
                   per separare la stringa in sottostringhe, 
                   rimuovendo il padding e utilizzando il separatore specificato. 
                   Ogni sottostringa viene poi convertita da una lista di codici di caratteri 
                   in un atomo e aggiunta alla lista risultante.
                   La funzione continua a chiamarsi ricorsivamente per il resto della stringa. */
separa_codici_stringa([], _, _, []) :- !.
separa_codici_stringa(CodiciStringa, CodiciSeparatori, CodiciPadding, [Sottostringa|Sottostringhe]) :-
    separa_codici_stringa_aux(CodiciStringa, CodiciSeparatori, CodiciPadding, CodiciSottostringa, CodiciRimanenti),
    atom_codes(Sottostringa, CodiciSottostringa),
    separa_codici_stringa(CodiciRimanenti, CodiciSeparatori, CodiciPadding, Sottostringhe).

/*  Predicato ausiliario che rileva un separatore all'inizio della stringa.
    Quando viene trovato un separatore, termina l'estrazione della sottostringa corrente
    e restituisce i caratteri rimanenti per l'elaborazione successiva.
    I parametri sono:
        - La lista dei codici di caratteri della stringa da elaborare.
        - La lista dei codici di caratteri che fungono da separatori.
        - La lista dei codici di caratteri da ignorare (padding).
        - La lista di codici di caratteri che costituiscono la sottostringa estratta.
        - La lista di codici di caratteri rimanenti da elaborare.

    Caso base 1: Se la lista di codici di caratteri è vuota,
                 restituisce una lista vuota per la sottostringa
                 e una lista vuota per i caratteri rimanenti.
    Caso base 2: Se viene trovato un separatore all'inizio della stringa,
                 la sottostringa viene completata (lista vuota) e il
                 resto della stringa (senza il separatore) viene restituito.
    Caso generale 1: Se il carattere non è né un separatore né un padding,
                     viene aggiunto alla sottostringa e il predicato
                     continua a elaborare i caratteri successivi.
    Caso generale 2: Se il carattere è un padding, viene ignorato e
                     il predicato continua a elaborare i caratteri successivi. */
separa_codici_stringa_aux([], _, _, [], []) :- !.
separa_codici_stringa_aux([C|Cs], CodiciSeparatori, _, [], Cs) :-
    member(C, CodiciSeparatori), !.
separa_codici_stringa_aux([C|Cs], CodiciSeparatori, CodiciPadding, [C|CodiciSottostringa], CodiciRimanenti) :-
    \+ member(C, CodiciSeparatori),
    \+ member(C, CodiciPadding), !,
    separa_codici_stringa_aux(Cs, CodiciSeparatori, CodiciPadding, CodiciSottostringa, CodiciRimanenti).
separa_codici_stringa_aux([C|Cs], CodiciSeparatori, CodiciPadding, CodiciSottostringa, CodiciRimanenti) :-
    member(C, CodiciPadding), !,
    separa_codici_stringa_aux(Cs, CodiciSeparatori, CodiciPadding, CodiciSottostringa, CodiciRimanenti).

/* ================================================
   Predicati per la gestione dei generi preferiti
   ================================================ */

/*  Predicato che permette all'utente di selezionare e gestire i generi musicali preferiti. */
gestisci_generi_preferiti :- 
    ottieni_generi_disponibili(GeneriDisponibili),
    controllo_generi_disponibili(GeneriDisponibili).

/*  Predicato che controlla se ci sono generi disponibili
    e gestisce l'inserimento delle preferenze dell'utente.
    Il parametro è:
        - La lista dei generi musicali disponibili
    Caso 1: Se la lista dei generi è vuota, stampa un messaggio di errore.
    Caso 2: Se ci sono generi disponibili, li mostra e chiede all'utente
            di inserire i propri generi preferiti uno per volta. */
controllo_generi_disponibili([]) :-
    write('Non ci sono generi disponibili. Impossibile inserire preferenze.\n').
controllo_generi_disponibili(GeneriDisponibili) :-
    mostra_generi_disponibili(GeneriDisponibili),
    write('Inserire tra apici (es: \'HipHop\'.) i generi preferiti, uno per volta. Scrivere "fine." per terminare.\n'),
    chiedi_generi_preferiti([]).

/*  Predicato che raccoglie i generi preferiti inseriti dall'utente e li aggiunge alla lista di preferiti.
    Il parametro è:
        - GeneriPreferiti: una lista che contiene i generi musicali preferiti dall'utente. */
chiedi_generi_preferiti(GeneriPreferiti) :- 
    ottieni_generi_disponibili(GeneriDisponibili),
    write('Inserire un genere preferito: '),
    read(Genere),
    verifica_fine_inserimento(Genere, GeneriDisponibili, GeneriPreferiti).

/*  Predicato che verifica se l'utente ha terminato l'inserimento dei generi
    e gestisce l'aggiornamento dei pesi.
    I parametri sono:
        - Il genere musicale inserito dall'utente
        - La lista dei generi disponibili
        - La lista dei generi preferiti dell'utente
    Caso 1: Se l'utente scrive 'fine', chiede se vuole aggiornare
            i pesi e gestisce la risposta.
    Caso 2: Se l'utente non ha scritto 'fine', normalizza il genere
            e verifica se è tra i generi disponibili. */
verifica_fine_inserimento(fine, _, GeneriPreferiti) :-
    write('\nVuoi aggiornare i pesi? (s/n)\n'),
    read(Risposta),
    controlla_risposta(Risposta, GeneriPreferiti).
verifica_fine_inserimento(Genere, GeneriDisponibili, GeneriPreferiti) :-
    normalizza_genere(Genere, GenereNormalizzato),
    maplist(normalizza_genere, GeneriDisponibili, GeneriDisponibiliNormalizzati),
    verifica_genere_disponibile(GenereNormalizzato, GeneriDisponibiliNormalizzati, GeneriPreferiti).

/*  Predicato che verifica se un genere normalizzato è disponibile
     e lo aggiunge alle preferenze dell'utente.
     I parametri sono:
        - Il genere musicali normalizzato inserito dall'utente
        - La lista dei generi disponibili normalizzati
        - La lista dei generi musicali preferiti dell'utente
     Caso 1: Se il genere è disponibile tra quelli normalizzati,
             viene verificato se è già un genere preferito.
     Caso 2: Se il genere non è disponibile, viene stampato un messaggio
             di errore e l'utente può riprovare a inserire un genere preferito. */
verifica_genere_disponibile(GenereNormalizzato, GeneriDisponibiliNormalizzati, GeneriPreferiti) :-
    member(GenereNormalizzato, GeneriDisponibiliNormalizzati),
    verifica_genere_preferito(GenereNormalizzato, GeneriPreferiti).
verifica_genere_disponibile(GenereNormalizzato, GeneriDisponibiliNormalizzati, GeneriPreferiti) :-
    \+ member(GenereNormalizzato, GeneriDisponibiliNormalizzati),
    write('Genere non valido. Riprova.\n'),
    chiedi_generi_preferiti(GeneriPreferiti).

/*  Predicato che verifica se un genere normalizzato è già presente
    tra i preferiti dell'utente e, in caso contrario, lo aggiunge.
    I parametri sono:
        - GenereNormalizzato: il genere musicale normalizzato da verificare
        - GeneriPreferiti: la lista dei generi musicali preferiti dell'utente
    Caso 1: Se il genere è già presente tra i preferiti, viene stampato un
            messaggio di avviso e l'utente può riprovare.
    Caso 2: Se il genere non è presente, viene aggiunto alla lista dei preferiti
            e l'utente può continuare a inserire altri generi. */
verifica_genere_preferito(GenereNormalizzato, GeneriPreferiti) :-
    member(GenereNormalizzato, GeneriPreferiti),
    write('Questo genere è già presente tra i tuoi preferiti.\n'),
    chiedi_generi_preferiti(GeneriPreferiti).
verifica_genere_preferito(GenereNormalizzato, GeneriPreferiti) :-
    \+ member(GenereNormalizzato, GeneriPreferiti),
    append(GeneriPreferiti, [GenereNormalizzato], NuoviGeneri),
    chiedi_generi_preferiti(NuoviGeneri).

/*  Predicato che gestisce la risposta dell'utente riguardo
    all'aggiornamento dei pesi dei generi preferiti.
        I parametri sono:
            - La risposta dell'utente ('s' per aggiornare, 'n' per mantenere invariato)
            - La lista dei generi preferiti dell'utente
        Caso 1: Se la risposta è 's', chiede all'utente di inserire i pesi per i generi preferiti.
        Caso 2: Se la risposta è 'n', stampa un messaggio che indica che il peso rimane invariato.
        Caso 3: Se la risposta è diversa da 's' o 'n',
                stampa un messaggio di errore e ripete la richiesta. */
controlla_risposta('s', GeneriPreferiti) :-
    chiedi_peso_generi(GeneriPreferiti).
controlla_risposta('n', _) :-
    write('\nPeso invariato\n').
controlla_risposta(_, GeneriPreferiti) :-
    write('\nRisposta non valida. Riprovare\n'),
    verifica_fine_inserimento(fine, _, GeneriPreferiti).

/*  Predicato che chiede all'utente di inserire
    un peso per ciascun genere musicale preferito.
    Il parametro è:
        - La lista dei generi preferiti.
    Caso base: Quando la lista dei generi è vuota, il predicato termina senza fare nulla.
    Caso generale: Quando ci sono ancora generi da elaborare,
                   il predicato chiede il peso per ogni genere, lo valida,
                   aggiorna la conoscenza e poi ricorsivamente gestisce il prossimo genere. */
chiedi_peso_generi([]).
chiedi_peso_generi([Genere | Altri]) :- 
    format('Inserire il peso per il genere ~w (1.0 per lasciare genere invariato): ', [Genere]),
    read(Peso),
    controllo_peso(Peso, Genere, Altri).

/*  Predicato che verifica se il peso inserito è valido (un numero maggiore di 0).
    I parametri sono:
        - Il peso assegnato al genere (deve essere un numero maggiore di 0).
        - Il genere a cui assegnare il peso.
        - La lista degli altri generi da elaborare.
     Caso 1: Se il peso è valido, gestisce il genere e prosegue con gli altri generi.
     Caso 2: Se il peso non è valido, informa l'utente e richiede di reinserire il peso. */
controllo_peso(Peso, Genere, Altri) :-
    number(Peso), Peso > 0.0,
    gestisci_genere(Genere, Peso),
    chiedi_peso_generi(Altri).
controllo_peso(Peso, Genere, Altri) :-
    \+ (number(Peso), Peso > 0.0),
    write('Peso non valido. Riprovare.\n'),
    chiedi_peso_generi([Genere | Altri]).

/*  Predicato che aggiorna o aggiunge un genere preferito con il relativo peso.
    I parametri sono:
        - Il genere da gestire (aggiungere o aggiornare).
        - Il peso da associare al genere.
    Caso 1: Se il genere è già presente, il peso viene aggiornato.
    Caso 2: Se il genere non è presente, viene aggiunto con il peso specificato. */
gestisci_genere(Genere, Peso) :-
    retract(genere_preferito(Genere, _)),
    assertz(genere_preferito(Genere, Peso)).
gestisci_genere(Genere, Peso) :-
    assertz(genere_preferito(Genere, Peso)).

    
/* ================================================
   Predicati per la raccomandazione e la classifica
   ================================================ */

/*  Predicato che stampa le canzoni ordinate in base al punteggio
    ponderato, elencandole con la posizione, il titolo,
    l'artista e il punteggio ponderato.
    I parametri sono:
        - La lista delle canzoni ordinate (una lista di coppie formato
          (PunteggioPonderato, Titolo)).
        - La posizione corrente nella lista da stampare.
    Caso base: Quando la lista è vuota, il predicato termina senza fare nulla.
    Caso generale: Quando ci sono ancora canzoni da stampare,
                   il predicato estrae la prima canzone dalla lista,
                   recupera i suoi dettagli (titolo, artista, genere),
                   e poi ricorsivamente stampa le canzoni rimanenti. */
stampa_canzoni_ordinate([], _).
stampa_canzoni_ordinate([PunteggioPonderato-Titolo | Rest], Posizione) :- 
    canzone(Titolo, Artista, Genere, _),
    format('~d# ~w (Artista: ~w, Genere: ~w, Punteggio ponderato: ~2f)\n',
            [Posizione, Titolo, Artista, Genere, PunteggioPonderato]),
    stampa_canzoni_ordinate(Rest, Posizione + 1).

/*  Predicato che calcola il punteggio ponderato per ogni canzone
    in base al suo genere e al suo punteggio originale.
    Poi stampa la classifica ordinata delle canzoni. */
stampa_classifica :-
    findall(PunteggioPonderato-Titolo, calcola_punteggio_ponderato(Titolo, PunteggioPonderato), PunteggiModificati),
    findall(Punteggio-Titolo, (canzone(Titolo, _, _, Punteggio), \+ member(_-Titolo, PunteggiModificati)), PunteggiInvariati),
    append(PunteggiModificati, PunteggiInvariati, PunteggiTotaliNonUniformi),
    converti_in_float(PunteggiTotaliNonUniformi, PunteggiTotali),
    sort(PunteggiTotali, PunteggiOrdinatiAsc),
    reverse(PunteggiOrdinatiAsc, PunteggiOrdinati),
    controllo_punteggi_totali(PunteggiTotali, PunteggiOrdinati).

/*  Predicato che ordina una lista di punteggi
    in ordine decrescente per fare apparire cima alla lista le canzoni
    di punteggio più alto
    I parametri sono:
        - La lista di punteggi da ordinare.
        - La lista di punteggi ordinata in ordine decrescente. */
ordina_punteggi(PunteggiTotali, PunteggiOrdinati) :-
    msort(PunteggiTotali, PunteggiOrdinatiAsc),
    reverse(PunteggiOrdinatiAsc, PunteggiOrdinati).

/*  Predicato che gestisce la visualizzazione dei punteggi ponderati delle canzoni.
    I parametri sono:
        - La lista dei punteggi ponderati delle canzoni.
        - La lista dei punteggi ordinati in ordine decrescente.
     Caso 1: Se la lista dei punteggi è vuota, informa che nessuna canzone è stata trovata.
     Caso 2: Se la lista dei punteggi non è vuota, stampa la classifica delle canzoni ordinate per punteggio. */
controllo_punteggi_totali([], _) :-
    write('Nessuna canzone trovata con punteggio ponderato.\n').
controllo_punteggi_totali(_, PunteggiOrdinati) :-
    write('\nClassifica delle canzoni ordinate per punteggio:\n'),
    stampa_canzoni_ordinate(PunteggiOrdinati, 1).

/*  Predicato che calcola il punteggio ponderato
    di una canzone in base al suo genere (e al peso preferito associato)
    moltiplicato per il punteggio originale della canzone.
    I parametri sono:
        - Il titolo della canzone.
        - Il punteggio della canzone dopo l'applicazione del peso. */
calcola_punteggio_ponderato(Titolo, PunteggioPonderato) :- 
    canzone(Titolo, _, Genere, Punteggio),
    normalizza_genere(Genere, GenereNormalizzato),
    peso_genere(GenereNormalizzato, Peso),
    Peso \= 1.0,
    PunteggioPonderato is Punteggio * Peso.
    
/* ================================================
   Predicati ausiliari
   ================================================ */

/*  Predicato che mostra i generi preferiti associati
    con il rispettivo peso. */
mostra_generi_preferiti :- 
    findall(Genere-Peso, genere_preferito(Genere, Peso), Generi),
    controllo_generi(Generi).

/*  Predicato che verifica se sono stati definiti generi preferiti.
    I parametri sono:
        - La lista dei generi preferiti con i relativi pesi.
    Caso 1: Se la lista dei generi è vuota, informa che
            non è stato definito alcun genere preferito.
    Caso 2: Se la lista dei generi non è vuota,
            stampa i generi preferiti e i loro pesi. */
controllo_generi([]) :-
    write('Non è stato definito alcun genere preferito.\n').
controllo_generi(Generi) :-
    write('I tuoi generi preferiti e i loro pesi:\n'),
    stampa_generi(Generi).

/*  Predicato che restituisce i generi disponibili
    Il parametro è:
        - La lista dei generi musicali disponibili senza duplicati, da ordinare. */
ottieni_generi_disponibili(GeneriDisponibili):-
    findall(Genere, canzone(_, _, Genere, _), Generi),
    sort(Generi, GeneriOrdinati),
    GeneriDisponibili = GeneriOrdinati.

/*  Predicato che stampa a video una lista dei generi musicali
    univoci presenti nel database delle canzoni.
    Il parametro è:
        - La lista di generi disponibili, ordinati e senza duplicati. */
mostra_generi_disponibili(GeneriOrdinati):-
    format('Generi disponibili: ~w\n', [GeneriOrdinati]).
    
/*  Predicato che stampa la lista dei generi preferiti.
    Il parametro è:
        - La lista di generi musicali con il peso associato (Lista dei preferiti).
    Caso base: Quando la lista è vuota, il predicato termina senza fare nulla.
    Caso generale: Quando ci sono ancora generi nella lista,
                   il predicato stampa il genere e il suo peso,
                   quindi chiama ricorsivamente se stesso per stampare i restanti. */
stampa_generi([]).
stampa_generi([Genere-Peso | Rimanenti]) :- 
    format('~w: ~w\n', [Genere, Peso]),
    stampa_generi(Rimanenti).


/*  Predicato che normalizza un genere convertendolo in un formato standard.
    I parametri sono:
        - Il genere da normalizzare (può essere un atomo, una stringa o un altro formato).
        - Il genere risultante in formato normalizzato (senza spazi e in atomo). */
normalizza_genere(Genere, GenereNormalizzato) :-
    normalizza_genere_aux(Genere, GenereAtomo),
    atom_codes(GenereAtomo, Codici),
    rimuovi_spazi(Codici, CodiciNormalizzati),
    atom_codes(GenereNormalizzato, CodiciNormalizzati).

/*  Predicato che converte un genere in formato atomo, se non lo è già.
    Questo predicato è un'utilità ausiliaria per normalizzare i generi,
    utilizzata dal predicato normalizza_genere/2.
    I parametri sono:
        - Il genere da normalizzare (può essere un atomo o una stringa).
        - Il genere convertito in formato atomo.
    Caso 1: Se il genere è già un atomo, viene restituito direttamente.
    Caso 2: Se il genere non è un atomo, viene convertito in atomo. */
normalizza_genere_aux(Genere, Genere) :-
    atom(Genere), !.
normalizza_genere_aux(Genere, GenereAtomo) :-
    atom_codes(Genere, GenereAtomo).

/*  Predicato che rimuove gli spazi da una stringa o da una lista di codici.
    I parametri sono:
        - L'input da cui rimuovere gli spazi (può essere un atomo o una lista di codici).
        - L'output senza spazi.
    Caso 1: Se l'input è vuoto, il predicato termina senza fare nulla.
    Caso 2: Se l'input è un atomo, lo converte in caratteri,
            rimuove gli spazi e lo riconverte in atomo.
    Caso 3: Se l'input è una lista di codici, rimuove direttamente gli spazi dalla lista. */
rimuovi_spazi([], _) :- !.
rimuovi_spazi(Stringa, StringaRimossa) :-
    atom(Stringa) ,
    atom_chars(Stringa, Caratteri),
    rimuovi_spazi_caratteri(Caratteri, CaratteriRimossi),
    atom_chars(StringaRimossa, CaratteriRimossi).
rimuovi_spazi(Codici, CodiciRimossi) :-
    rimuovi_spazi_caratteri(Codici, CodiciRimossi).

/*  Predicato che rimuove gli spazi da una lista di caratteri o codici.
    I parametri sono:
        - La lista di caratteri o codici da cui rimuovere gli spazi.
        - La lista risultante senza spazi.
    Caso 1: Se la lista è vuota, il risultato è una lista vuota.
    Caso 2: Se il primo elemento è uno spazio,
            viene ignorato e si procede con il resto della lista.
    Caso 3: Se il primo elemento non è uno spazio,
                viene incluso nel risultato e si procede con il resto della lista. */
rimuovi_spazi_caratteri([], []).
rimuovi_spazi_caratteri([H|T], R) :-
    spazio(H),
    rimuovi_spazi_caratteri(T, R).
rimuovi_spazi_caratteri([H|T], [H|R]) :-
    \+ spazio(H),
    rimuovi_spazi_caratteri(T, R).

/*  Predicato che definisce i caratteri considerati come "spazi" nel programma.
    I parametri sono:
        - Il carattere da verificare se è uno spazio.
    Caso 1: Il carattere è uno spazio vuoto.
    Caso 2: Il carattere è una tabulazione.
    Caso 3: Il carattere è un newline.
    Caso 4: Il carattere è un carriage return. */
spazio(' ').
spazio('\t').
spazio('\n').
spazio('\r').

/*  Predicato che restituisce il peso associato a un genere preferito.
    I parametri sono:
        - Il genere di cui si vuole conoscere il peso.
        - Il peso associato al genere (se presente) o 1 (se non presente).
    Caso 1: Se il genere è presente nella lista dei generi preferiti,
            restituisce il peso associato.
    Caso 2: Se il genere non è presente, restituisce il peso predefinito 1. */
peso_genere(Genere, Peso) :-
    genere_preferito(Genere, Peso), !.
peso_genere(_, 1.0).

/*  Predicato che converte una lista di coppie Punteggio-Titolo, in cui il punteggio
    potrebbe essere un intero, in una lista in cui ogni punteggio viene forzato a essere un float.
    I parametri sono:
        - La lista di coppie (Punteggio-Titolo) in ingresso, dove Punteggio è un numero (intero o float).
        - La lista risultante in cui ogni punteggio è convertito in un float, mantenendo il Titolo invariato.
    Caso base: Se la lista in ingresso è vuota, anche la lista risultante è vuota.
    Caso generale: Se la lista non è vuota, il predicato calcola il FloatPunteggio forzando Punteggio a diventare
                   un float (calcolato come Punteggio + 0.0) e ricorsivamente converte il resto della lista. */
converti_in_float([], []).
converti_in_float([Punteggio-Titolo|Rimanenti], [FloatPunteggio-Titolo|RimanentiFloat]) :-
    FloatPunteggio is Punteggio + 0.0,
    converti_in_float(Rimanenti, RimanentiFloat).
