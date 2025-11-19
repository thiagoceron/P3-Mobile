import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:jogosfirebase/components/my_dropdown.dart';
import 'package:jogosfirebase/components/my_text.dart';
import 'package:jogosfirebase/model/jogo_model.dart';
import 'package:jogosfirebase/service/firestore_service.dart';

List<String> opcoesStatus = [
  "Jogando", "Concluído", "Na Fila (Backlog)", "Platinado", "Desinstalado",
];
List<String> opcoesPlataforma = [
  "PC (Steam)", "PC (Epic)", "PlayStation 5", "Xbox Series X", "Nintendo Switch", "Mobile",
];

class JogoPage extends StatefulWidget {
  final Jogo? jogo; 
  const JogoPage({Key? key, this.jogo}) : super(key: key);

  @override
  State<JogoPage> createState() => _JogoPageState();
}

class _JogoPageState extends State<JogoPage> {
  final FirestoreService _service = FirestoreService();
  final _controladorTitulo = TextEditingController();
  final _controladorDesenvolvedora = TextEditingController();
  final _controladorUrlImagem = TextEditingController();
  final _controladorAnoLancamento = TextEditingController();
  final _controladorDescricao = TextEditingController();
  String? _statusSelecionado;
  String? _plataformaSelecionada;
  bool _carregando = false; 
  String? _erroTitulo;
  String? _erroDesenvolvedora;
  String? _erroUrlImagem;
  String? _erroAnoLancamento;
  String? _erroDescricao;
  String? _erroStatus;
  String? _erroPlataforma;
  String? _jogoId; 

  @override
  void initState() {
    super.initState();
    if (widget.jogo != null) {
      _jogoId = widget.jogo!.id;
      _controladorTitulo.text = widget.jogo!.titulo;
      _controladorDesenvolvedora.text = widget.jogo!.desenvolvedora;
      _controladorUrlImagem.text = widget.jogo!.urlImagem;
      _controladorAnoLancamento.text = widget.jogo!.anoLancamento.toString();
      _controladorDescricao.text = widget.jogo!.descricao;
      _statusSelecionado = widget.jogo!.status;
      _plataformaSelecionada = widget.jogo!.plataforma;
    } else {
      _statusSelecionado = opcoesStatus.first;
      _plataformaSelecionada = opcoesPlataforma.first;
    }
  }

  void _limparErros() {
    setState(() {
      _erroTitulo = null; _erroDesenvolvedora = null; _erroUrlImagem = null;
      _erroAnoLancamento = null; _erroDescricao = null; _erroStatus = null; _erroPlataforma = null;
    });
  }

  bool _validarCampos() {
    _limparErros();
    bool temErro = false;
    if (_controladorTitulo.text.isEmpty) {
      setState(() => _erroTitulo = "O Título é obrigatório.");
      temErro = true;
    }
    if (_controladorDesenvolvedora.text.isEmpty) {
      setState(() => _erroDesenvolvedora = "A Desenvolvedora é obrigatória.");
      temErro = true;
    }
    if (_controladorUrlImagem.text.isEmpty) {
      setState(() => _erroUrlImagem = "A URL da Imagem é obrigatória.");
      temErro = true;
    }
    if (_controladorDescricao.text.isEmpty) {
      setState(() => _erroDescricao = "A Descrição é obrigatória.");
      temErro = true;
    }
    if (_statusSelecionado == null) {
      setState(() => _erroStatus = "Selecione um status.");
      temErro = true;
    }
    if (_plataformaSelecionada == null) {
      setState(() => _erroPlataforma = "Selecione uma plataforma.");
      temErro = true;
    }

    final anoTexto = _controladorAnoLancamento.text;
    if (anoTexto.isEmpty) {
      setState(() => _erroAnoLancamento = "O Ano é obrigatório.");
      temErro = true;
    } else {
      final ano = int.tryParse(anoTexto);
      if (ano == null || anoTexto.length != 4 || ano < 1950 || ano > 2025) {
        setState(() => _erroAnoLancamento = "Insira um ano válido (Até o ano Atual)");
        temErro = true;
      }
    }
    return !temErro;
  }

  Future<void> _salvarJogo() async {
    if (!_validarCampos()) return;

    setState(() => _carregando = true);
    Jogo jogoParaSalvar = Jogo(
      id: _jogoId,
      titulo: _controladorTitulo.text,
      desenvolvedora: _controladorDesenvolvedora.text,
      urlImagem: _controladorUrlImagem.text,
      anoLancamento: int.parse(_controladorAnoLancamento.text),
      descricao: _controladorDescricao.text,
      status: _statusSelecionado!,
      plataforma: _plataformaSelecionada!,
    );

    try {
      if (_jogoId != null) {
        await _service.atualizarJogo(jogoParaSalvar);
      } else {
        await _service.adicionarJogo(jogoParaSalvar);
      }

      if (mounted) Navigator.pop(context); 
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Erro ao salvar: $e"),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _carregando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.blueGrey[900],
      appBar: AppBar(
        backgroundColor: Colors.grey[900],
        title: Text(_jogoId == null ? "Novo Jogo" : "Editar Jogo"),
        centerTitle: true,
        titleTextStyle: TextStyle(
          color: Colors.white,
          fontSize: 20,
          fontWeight: FontWeight.bold,
        ),
        iconTheme: IconThemeData(color: Colors.white),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _carregando ? null : _salvarJogo,
        backgroundColor: _carregando ? Colors.grey : Colors.blueAccent,
        child: _carregando
            ? CircularProgressIndicator(color: Colors.white)
            : Icon(Icons.save, color: Colors.white),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(15.0),
        child: Column(
          children: <Widget>[
            MyText(
              controller: _controladorTitulo,
              textoLabel: "Título",
              textoErro: _erroTitulo,
              icone: Icons.title,
            ),
            SizedBox(height: 10),
            MyText(
              controller: _controladorDesenvolvedora,
              textoLabel: "Desenvolvedora",
              textoErro: _erroDesenvolvedora,
              icone: Icons.business_center,
            ),
            SizedBox(height: 10),
            MyText(
              controller: _controladorUrlImagem,
              textoLabel: "URL da Imagem (Capa)",
              textoErro: _erroUrlImagem,
              icone: Icons.image,
            ),
            SizedBox(height: 10),
            MyText(
              controller: _controladorAnoLancamento,
              textoLabel: "Ano de Lançamento",
              textoErro: _erroAnoLancamento,
              icone: Icons.calendar_today,
              tipoTeclado: TextInputType.number,
              formatadoresEntrada: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(4),
              ],
            ),
            SizedBox(height: 10),
            MyText(
              controller: _controladorDescricao,
              textoLabel: "Descrição",
              textoErro: _erroDescricao,
              icone: Icons.description,
              maxLinhas: 3,
            ),
            SizedBox(height: 20),
            MyDropdown(
              textoLabel: "Status",
              valor: _statusSelecionado,
              itens: opcoesStatus,
              textoErro: _erroStatus,
              icone: Icons.flag,
              aoMudar: (v) => setState(() => _statusSelecionado = v),
            ),
            SizedBox(height: 10),
            MyDropdown(
              textoLabel: "Plataforma",
              valor: _plataformaSelecionada,
              itens: opcoesPlataforma,
              textoErro: _erroPlataforma,
              icone: Icons.gamepad,
              aoMudar: (v) => setState(() => _plataformaSelecionada = v),
            ),
            SizedBox(height: 80),
          ],
        ),
      ),
    );
  }
}