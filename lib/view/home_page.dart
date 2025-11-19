import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:jogosfirebase/model/jogo_model.dart';
import 'package:jogosfirebase/service/firestore_service.dart';
import 'package:jogosfirebase/view/detalhes_jogo_page.dart';
import 'package:jogosfirebase/view/jogo_page.dart';

enum OpcoesOrdenacao { orderAZ, orderZA }

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final FirestoreService _service = FirestoreService(); 
  final _controladorBusca = TextEditingController();
  String _textoBusca = "";
  OpcoesOrdenacao _ordemAtual = OpcoesOrdenacao.orderAZ;

  @override
  void initState() {
    super.initState();
    _controladorBusca.addListener(() {
      setState(() {
        _textoBusca = _controladorBusca.text;
      });
    });
  }

  @override
  void dispose() {
    _controladorBusca.dispose();
    super.dispose();
  }

  // desloga do firebase 
  void _sairDoApp() {
    FirebaseAuth.instance.signOut();
  }

  Future<bool?> _confirmarExcluir({
    required BuildContext context,
    required String tituloJogo,
  }) {
    return showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: Colors.blueGrey[800],
          titleTextStyle: TextStyle(color: Colors.white, fontSize: 20),
          contentTextStyle: TextStyle(color: Colors.white),
          title: Text('Excluir Jogo?'),
          content: Text(
            'Tem certeza que deseja excluir o jogo "$tituloJogo"?\n\nEsta ação não pode ser desfeita.',
          ),
          actions: <Widget>[
            TextButton(
              child: Text('Cancelar', style: TextStyle(color: Colors.white70)),
              onPressed: () => Navigator.of(context).pop(false),
            ),
            TextButton(
              style: TextButton.styleFrom(foregroundColor: Colors.redAccent),
              child: Text('Excluir'),
              onPressed: () => Navigator.of(context).pop(true),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.blueGrey[900],
      appBar: AppBar(
        backgroundColor: Colors.grey[900],
        title: Text("Biblioteca"),
        centerTitle: true,
        titleTextStyle: TextStyle(
          color: Colors.white,
          fontSize: 20,
          fontWeight: FontWeight.bold,
        ),
        leading: IconButton(   // botão de sair no canto esquerdo
          icon: Icon(Icons.logout, color: Colors.white), 
          onPressed: _sairDoApp, 
          tooltip: "Sair / Logout",
        ),

        actions: [
          PopupMenuButton<OpcoesOrdenacao>(
            icon: Icon(Icons.sort, color: Colors.white),
            itemBuilder: (context) => <PopupMenuEntry<OpcoesOrdenacao>>[
              PopupMenuItem(
                value: OpcoesOrdenacao.orderAZ,
                child: Text("Ordernar de A-Z"),
              ),
              PopupMenuItem(
                value: OpcoesOrdenacao.orderZA,
                child: Text("Ordernar de Z-A"),
              ),
            ],
            color: Colors.white,
            onSelected: (result) {
              setState(() {
                _ordemAtual = result;
              });
            },
          ),
          // icone perfil
          Padding(
            padding: EdgeInsets.only(right: 12.0),
            child: CircleAvatar(
              backgroundColor: Colors.green,
              radius: 16,
              child: Icon(Icons.person, size: 20, color: Colors.white),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          _mostrarPaginaJogo(); 
        },
        backgroundColor: Colors.blueAccent,
        child: Icon(Icons.add, color: Colors.white),
      ),
      body: Column(
        children: [
          Padding(
            padding: EdgeInsets.all(10.0),
            child: TextField(
              controller: _controladorBusca,
              style: TextStyle(color: Colors.white),
              decoration: InputDecoration(
                hintText: "Buscar na biblioteca...",
                hintStyle: TextStyle(color: Colors.grey[400]),
                prefixIcon: Icon(Icons.search, color: Colors.grey[400]),
                suffixIcon: IconButton(
                  icon: Icon(Icons.clear, color: Colors.grey[400]),
                  onPressed: () => _controladorBusca.clear(),
                ),
                filled: true,
                fillColor: Colors.blueGrey[800],
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10.0),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
          Expanded(
            child: StreamBuilder<List<Jogo>>(
              stream: _service.getJogosStream(),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return Center(child: Text("Erro ao carregar", style: TextStyle(color: Colors.white)));
                }
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return Center(child: CircularProgressIndicator(color: Colors.blueAccent));
                }

                List<Jogo> listaJogos = snapshot.data ?? [];

                //aplica filtro de busca se houver texto
                if (_textoBusca.isNotEmpty) {
                  listaJogos = listaJogos.where((jogo) {
                    return jogo.titulo.toLowerCase().contains(
                      _textoBusca.toLowerCase(),
                    );
                  }).toList();
                }
                if (_ordemAtual == OpcoesOrdenacao.orderAZ) {
                  listaJogos.sort((a, b) => a.titulo.toLowerCase().compareTo(b.titulo.toLowerCase()));
                } else {
                  listaJogos.sort((a, b) => b.titulo.toLowerCase().compareTo(a.titulo.toLowerCase()));
                }
                return GridView.builder(   //grade dos jogos
                  padding: EdgeInsets.fromLTRB(10.0, 0, 10.0, 10.0),
                  itemCount: listaJogos.length,
                  itemBuilder: (context, index) {
                    return _cartaoJogo(context, listaJogos[index]);
                  },
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 10.0,
                    mainAxisSpacing: 10.0,
                    childAspectRatio: 0.7,
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _cartaoJogo(BuildContext context, Jogo jogo) {
    Widget imagemWidget;
    if (jogo.urlImagem.startsWith('http')) {
      imagemWidget = Image.network(
        jogo.urlImagem,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) {
          return Container(
            color: Colors.grey[800],
            child: Icon(Icons.image_not_supported, color: Colors.grey[600], size: 50),
          );
        },
        loadingBuilder: (context, child, loadingProgress) {
          if (loadingProgress == null) return child;
          return Center(
            child: CircularProgressIndicator(
              color: Colors.blueAccent,
              value: loadingProgress.expectedTotalBytes != null
                  ? loadingProgress.cumulativeBytesLoaded / loadingProgress.expectedTotalBytes!
                  : null,
            ),
          );
        },
      );
    } else {
      imagemWidget = Container(
        color: Colors.grey[800],
        child: Icon(Icons.broken_image, color: Colors.grey[600], size: 50),
      );
    }

    return GestureDetector(
      onTap: () {
        _mostrarOpcoes(context, jogo);
      },
      child: Card(
        clipBehavior: Clip.antiAlias,
        color: Colors.blueGrey[800],
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Expanded(child: imagemWidget),
            Padding(
              padding: EdgeInsets.all(8.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    jogo.titulo,
                    style: TextStyle(
                      fontSize: 16.0,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  SizedBox(height: 4),
                  Text(
                    jogo.status,
                    style: TextStyle(fontSize: 12.0, color: Colors.blueAccent),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _mostrarOpcoes(BuildContext context, Jogo jogo) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return Dialog(
          backgroundColor: Colors.blueGrey[800],
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10.0),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Padding(
                padding: EdgeInsets.all(16.0),
                child: Text(
                  jogo.titulo,
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 20,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
              Divider(color: Colors.blueGrey[600], height: 1),
              ListTile(
                title: Text("Ver Detalhes", style: TextStyle(color: Colors.white)),
                leading: Icon(Icons.info_outline, color: Colors.blueAccent),
                onTap: () {
                  Navigator.pop(context);
                  _mostrarPaginaDetalhes(jogo: jogo);
                },
              ),
              ListTile(
                title: Text("Editar", style: TextStyle(color: Colors.white)),
                leading: Icon(Icons.edit, color: Colors.blueAccent),
                onTap: () {
                  Navigator.pop(context);
                  _mostrarPaginaJogo(jogo: jogo);
                },
              ),
              ListTile(
                title: Text("Excluir", style: TextStyle(color: Colors.white)),
                leading: Icon(Icons.delete_outline, color: Colors.redAccent),
                onTap: () async {
                  Navigator.pop(context);
                  final bool? shouldDelete = await _confirmarExcluir(
                    context: context,
                    tituloJogo: jogo.titulo,
                  );
                  if (shouldDelete == true && jogo.id != null) {
                    await _service.deletarJogo(jogo.id!); 
                  }
                },
              ),
            ],
          ),
        );
      },
    );
  }

  void _mostrarPaginaJogo({Jogo? jogo}) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => JogoPage(jogo: jogo)),
    );
  }

  void _mostrarPaginaDetalhes({required Jogo jogo}) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => DetalhesJogoPage(jogo: jogo)),
    );
  }
}