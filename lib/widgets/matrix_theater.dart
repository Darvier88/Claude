import 'package:flutter/material.dart';

class MatrixTheater extends StatefulWidget {
  final int rows;
  final int columns;
  final int maxSelection;

  const MatrixTheater({
    super.key,
    required this.rows,
    required this.columns,
    required this.maxSelection,
  });

  @override
  State<MatrixTheater> createState() => _MatrixTheaterState();
}

class _MatrixTheaterState extends State<MatrixTheater> {
  late List<List<bool>> checkBoxState;
  int selectedCount = 0;

  @override
  void initState() {
    super.initState();
    checkBoxState = List.generate(
      widget.rows,
      (row) => List.generate(widget.columns, (col) => false),
    );
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        double boxSize = constraints.maxWidth / widget.columns;

        return SizedBox(
          height: boxSize * widget.rows,
          child: GridView.builder(
            padding: EdgeInsets.zero, // Elimina el padding del GridView
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: widget.columns,
              mainAxisSpacing: 0, // Sin espacio entre filas
              crossAxisSpacing: 0, // Sin espacio entre columnas
              childAspectRatio: 1.0,
            ),
            itemCount: widget.rows * widget.columns,
            itemBuilder: (context, index) {
              int row = index ~/ widget.columns;
              int col = index % widget.columns;

              return Checkbox(
                value: checkBoxState[row][col],
                onChanged: (value) {
                  if (value == true && selectedCount >= widget.maxSelection) {
                    return; // Do nothing if max selection is reached
                  }
                  setState(() {
                    if (checkBoxState[row][col] != value) {
                      checkBoxState[row][col] = value ?? false;
                      selectedCount += value == true ? 1 : -1;
                    }
                  });
                },
              );
            },
          ),
        );
      },
    );
  }
}
