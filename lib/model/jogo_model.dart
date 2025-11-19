// Definições de constantes para chaves (opcional, mas bom para manter padrão)
String colunaTitulo = "titulo";
String colunaDesenvolvedora = "desenvolvedora";
String colunaUrlImagem = "urlImagem";
String colunaAnoLancamento = "anoLancamento";
String colunaDescricao = "descricao";
String colunaStatus = "status";
String colunaPlataforma = "plataforma";

class Jogo {
  String? id; // MUDOU DE INT PARA STRING
  String titulo;
  String desenvolvedora;
  String urlImagem;
  int anoLancamento;
  String descricao;
  String status;
  String plataforma;

  Jogo({
    this.id,
    required this.titulo,
    required this.desenvolvedora,
    required this.urlImagem,
    required this.anoLancamento,
    required this.descricao,
    required this.status,
    required this.plataforma,
  });

  // Converte DO Firebase PARA o Objeto
  // O ID vem separado do Map no Firebase, por isso passamos 'documentId'
  factory Jogo.fromMap(Map<String, dynamic> map, String documentId) {
    return Jogo(
      id: documentId,
      titulo: map[colunaTitulo] ?? '',
      desenvolvedora: map[colunaDesenvolvedora] ?? '',
      urlImagem: map[colunaUrlImagem] ?? '',
      anoLancamento: map[colunaAnoLancamento]?.toInt() ?? 0,
      descricao: map[colunaDescricao] ?? '',
      status: map[colunaStatus] ?? '',
      plataforma: map[colunaPlataforma] ?? '',
    );
  }

  // Converte DO Objeto PARA o Firebase
  Map<String, dynamic> toMap() {
    return {
      colunaTitulo: titulo,
      colunaDesenvolvedora: desenvolvedora,
      colunaUrlImagem: urlImagem,
      colunaAnoLancamento: anoLancamento,
      colunaDescricao: descricao,
      colunaStatus: status,
      colunaPlataforma: plataforma,
    };
  }

  @override
  String toString() {
    return "Jogo(id: $id, titulo: $titulo, status: $status)";
  }
}