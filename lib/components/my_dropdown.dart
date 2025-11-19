import 'package:flutter/material.dart';

class MyDropdown extends StatelessWidget {
  final String textoLabel;
  final String? valor;
  final List<String> itens;
  final String? textoErro;
  final IconData icone;
  final void Function(String?)? aoMudar;

  MyDropdown({
    super.key,
    required this.textoLabel,
    required this.valor,
    required this.itens,
    required this.icone,
    this.textoErro,
    this.aoMudar,
  });

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<String>(
      value: valor,
      onChanged: aoMudar,
      isExpanded: true,
      style: TextStyle(color: Colors.white),
      dropdownColor: Colors.blueGrey[800],
      decoration: InputDecoration(
        labelText: textoLabel,
        labelStyle: TextStyle(color: Colors.grey[400]),
        errorText: textoErro,
        prefixIcon: Icon(icone, color: Colors.grey[400]),
        filled: true,
        fillColor: Colors.blueGrey[800],
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: Colors.blueAccent),
        ),
      ),
      items: itens.map<DropdownMenuItem<String>>((String valorItem) {
        return DropdownMenuItem<String>(
          value: valorItem,
          child: Text(valorItem),
        );
      }).toList(),
    );
  }
}
