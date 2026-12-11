//classe che rappresenta un'attività, contiene informazioni sull'attività, tempo e durata, design
import 'package:intl/intl.dart';

import 'package:agenda/Models/DataGiorno.dart';
import 'package:agenda/Services/DBManager.dart';
import 'package:agenda/Services/Notifiche.dart';

class Attivita {
  // Lista di tutte le attività e contatore per gli id (appartengono alla classe)
  static final List<Attivita> _lista = []; //da inizializzare vuota

  static List<Attivita> get lista => _lista;

  static final Map<int, Attivita> _attivitaPerId = {};

  static Map<int, Attivita> get attivitaPerId => _attivitaPerId;

  // Dati di esempio, da chiamare una volta (es. in main)
  static Future<void> caricaDati() async {
    _lista.clear();
    _attivitaPerId.clear();

    List<Map<String, dynamic>> dati = await DBManager.leggiAttivita();

    for (var elemento in dati) {
      Attivita attivita = Attivita(
        id: elemento['id'],
        titolo: elemento['nome'],
        descrizione: elemento['descrizione'] ?? '',
        luogo: elemento['luogo'] ?? '',
        data: DateTime.parse(elemento['dataInizio']),
        durata: elemento['durata'],
        colore: elemento['colore'] ?? '#000000',
      );

      _lista.add(attivita);
      _attivitaPerId[attivita.id] = attivita;
    }

    sort();
  }

  static int _ultimoId = 0;

  static int _generaId() => ++_ultimoId;

  // Campi privati
  int _id;
  String _titolo;
  String _descrizione;
  String _luogo;
  DateTime _data;
  int _durata;
  String _colore;

  // Costruttore
  Attivita({
    int? id,
    required String titolo,
    required DateTime data,
    String descrizione = '',
    String luogo = '',
    int durata = 0,
    String colore = '#000000',
  }) : _id = id ?? _generaId(),
       _titolo = titolo,
       _data = data,
       _descrizione = descrizione,
       _luogo = luogo,
       _durata = durata,
       _colore = colore {
    if (id != null && id > _ultimoId) {
      _ultimoId = id;
    }
  }

  // Costruttore alternativo: la data arriva come stringa
  factory Attivita.daStringa({
    required String titolo,
    required String data,
    String descrizione = '',
    String luogo = '',
    int durata = 0,
    String colore = '#000000',
  }) {
    final parsed = DateTime.parse(data);
    return Attivita(
      titolo: titolo,
      data: parsed,
      descrizione: descrizione,
      luogo: luogo,
      durata: durata,
      colore: colore,
    );
  }

  Future<void> salva() async {
    final dati = {
      'nome': _titolo,
      'descrizione': _descrizione,
      'luogo': _luogo,
      'dataInizio': _data.toIso8601String(),
      'durata': _durata,
      'colore': _colore,
    };

    if (_lista.contains(this)) {
      final risultato = await DBManager.aggiornaAttivita(_id, dati);

      print('ID aggiornato: $_id');
      print('Righe modificate: $risultato');
    } else {
      _id = await DBManager.aggiungiAttivita(dati);

      _lista.add(this);
      _attivitaPerId[id] = this;
    }

    await Notifiche.programmaNotifiche(this);
    sort();
  }

  Future<void> elimina() async {
    await DBManager.rimuoviAttivita({'id': _id});

    _lista.removeWhere((elemento) => elemento.id == _id);
    _attivitaPerId.remove(_id);

    await Notifiche.eliminaNotifiche(this.id);
  }

  // Getter e setter
  int get id => _id; // solo lettura: l'id non si cambia

  String get titolo => _titolo;
  set titolo(String valore) => _titolo = valore;

  String get descrizione => _descrizione;
  set descrizione(String valore) => _descrizione = valore;

  String get luogo => _luogo;
  set luogo(String valore) => _luogo = valore;

  DateTime get data => _data;
  set data(DateTime valore) => _data = valore;

  int get durata => _durata;
  set durata(int valore) {
    if (valore < 0) {
      throw ArgumentError('La durata non può essere negativa');
    }
    _durata = valore;
  }

  String get colore => _colore;
  set colore(String valore) => _colore = valore;

  DataGiorno orarioFine() {
    DataGiorno fine = DataGiorno(_data.add(Duration(minutes: durata)));
    return fine;
  }

  bool confrontaGiorno(DateTime date) {
    if (data.year == date.year &&
        data.month == date.month &&
        data.day == date.day) {
      return true;
    }

    return false;
  }

  static void sort() {
    Attivita.lista.sort((a, b) => a.data.compareTo(b.data));
  }

  static List<Attivita> attivitaInGiorno(DateTime date) {
    List<Attivita> attivita = [];

    for (int i = 0; i < lista.length; i++) {
      if (lista[i].data.year == date.year &&
          lista[i].data.month == date.month &&
          lista[i].data.day == date.day) {
        attivita.add(lista[i]);
      }
    }

    return attivita;
  }

  String get oraInizio => DateFormat('HH:mm').format(_data);
  String get oraFine => DateFormat('HH:mm').format(orarioFine().data);
}
