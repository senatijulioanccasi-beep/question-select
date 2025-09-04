import 'package:flutter/material.dart';
import '../models/question.dart';

class QuestionSelect extends FormField<List<dynamic>> {
  final Widget Function(dynamic item)? selectedItemBuilder;

  QuestionSelect({
    Key? key,
    required QuestionJSON question,
    List<dynamic>? initialValue,
    FormFieldValidator<List<dynamic>>? validator,
    ValueChanged<List<dynamic>>? onChanged,
    this.selectedItemBuilder,
  }) : super(
    key: key,
    initialValue: initialValue ?? [],
    validator: validator,
    builder: (FormFieldState<List<dynamic>> state) {
      final options = question.settings?["options"] ?? [];
      final multiple = question.variant == "multiple";
      final clearable = question.settings?["clearable"] ?? true;

      /// ---------------- SINGLE SELECT ----------------
      if (!multiple) {
        return DropdownButtonFormField<dynamic>(
          value: state.value!.isNotEmpty ? state.value!.first : null,
          decoration: InputDecoration(
            labelText: question.statementValue,
            errorText: state.errorText,
            border: const OutlineInputBorder(),
            suffixIcon: clearable && state.value!.isNotEmpty
                ? IconButton(
                    icon: const Icon(Icons.cancel, color: Colors.grey),
                    onPressed: () {
                      state.didChange([]);
                      if (onChanged != null) onChanged([]);
                    },
                  )
                : null,
          ),
          items: options.map<DropdownMenuItem<dynamic>>((opt) {
            if (opt is String) {
              return DropdownMenuItem(value: opt, child: Text(opt));
            } else if (opt is Map<String, dynamic>) {
              return DropdownMenuItem(
                value: opt["value"],
                child: Text(opt["label"] ?? opt["value"].toString()),
              );
            }
            return const DropdownMenuItem(
              value: null,
              child: Text("Opción inválida"),
            );
          }).toList(),
          onChanged: (val) {
            state.didChange(val != null ? [val] : []);
            if (onChanged != null) onChanged(val != null ? [val] : []);
          },
        );
      }

      /// ---------------- MULTIPLE SELECT ----------------
      return _MultipleSelectDropdown(
        label: question.statementValue,
        errorText: state.errorText,
        clearable: clearable,
        value: state.value ?? const [],
        options: options,
        // si quieres customizar cómo se ve cada seleccionado (tu TODO del builder):
        // selectedItemBuilder: (item) => Chip(label: Text(_displayText(item))),
        onChanged: (next) {
          state.didChange(next);
          if (onChanged != null) onChanged(next);
        },
        selectedItemBuilder: selectedItemBuilder,
      );
    },
  );
}

class _MultipleSelectDropdown extends StatefulWidget {
  final String label;
  final String? errorText;
  final bool clearable;
  final List<dynamic> value;
  final List<dynamic> options;
  final ValueChanged<List<dynamic>> onChanged;

  // Builder opcional para cómo mostrar los seleccionados (chips, etc).
  final Widget Function(dynamic item)? selectedItemBuilder;

  const _MultipleSelectDropdown({
    Key? key,
    required this.label,
    this.errorText,
    required this.clearable,
    required this.value,
    required this.options,
    required this.onChanged,
    this.selectedItemBuilder,
  }) : super(key: key);

  @override
  State<_MultipleSelectDropdown> createState() => _MultipleSelectDropdownState();
}

class _MultipleSelectDropdownState extends State<_MultipleSelectDropdown> {
  final LayerLink _link = LayerLink();
  final GlobalKey _fieldKey = GlobalKey();
  OverlayEntry? _entry;
  bool _isOpen = false;

  void _rebuildOverlay() {
  _entry?.markNeedsBuild();
  }

  void _openOrClose() {
    if (_isOpen) {
      _close();
    } else {
      _open();
    }
  }

  void _open() {
  if (_entry != null) return;

  final overlay = Overlay.of(context);
  if (overlay == null) return;

  final box = _fieldKey.currentContext!.findRenderObject() as RenderBox;
  final overlayBox = overlay.context.findRenderObject() as RenderBox;

  final fieldSize = box.size;
  final fieldOffset = box.localToGlobal(Offset.zero, ancestor: overlayBox);

  // Calcula espacio arriba/abajo para decidir dirección
  final spaceBelow = overlayBox.size.height - (fieldOffset.dy + fieldSize.height);
  final spaceAbove = fieldOffset.dy;

  // Altura deseada del dropdown
  const desiredHeight = 280.0;
  final openUp = spaceBelow < desiredHeight && spaceAbove > spaceBelow;
  final maxHeight = openUp ? (spaceAbove - 12) : (spaceBelow - 12);
  final dropdownHeight = maxHeight.clamp(120.0, desiredHeight);

  // **Estado local del overlay**: copia inicial desde widget.value
  List<dynamic> tempSelected = List<dynamic>.from(widget.value);

  _entry = OverlayEntry(
    builder: (context) {
      return Stack(
        children: [
          // Capa para cerrar al hacer tap fuera
          Positioned.fill(
            child: GestureDetector(
              behavior: HitTestBehavior.translucent,
              onTap: _close,
              child: const SizedBox.expand(),
            ),
          ),
          // Contenido del dropdown anclado al input
          Positioned(
            left: fieldOffset.dx,
            width: fieldSize.width, // 100% del ancho del input
            top: openUp
                ? (fieldOffset.dy - dropdownHeight) // arriba
                : (fieldOffset.dy + fieldSize.height), // abajo
            child: CompositedTransformFollower(
              link: _link,
              showWhenUnlinked: false,
              offset: Offset(0, openUp ? -dropdownHeight : 0),
              child: Material(
                elevation: 6,
                borderRadius: BorderRadius.circular(8),
                clipBehavior: Clip.antiAlias,
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxHeight: dropdownHeight,
                    minWidth: fieldSize.width,
                  ),
                  child: StatefulBuilder(
                    builder: (context, setInnerState) {
                      return ListView.separated(
                        padding: EdgeInsets.zero,
                        shrinkWrap: true,
                        itemCount: widget.options.length,
                        separatorBuilder: (_, __) => const Divider(height: 1),
                        itemBuilder: (context, index) {
                          final opt = widget.options[index];
                          final label = displayText(opt);
                          final isSelected = tempSelected.contains(opt);

                          return CheckboxListTile(
                            dense: true,
                            value: isSelected,
                            title: Text(label),
                            controlAffinity: ListTileControlAffinity.leading,
                            onChanged: (checked) {
                              // Actualiza estado local del overlay (inmediato)
                              if (checked == true) {
                                if (!tempSelected.contains(opt)) tempSelected.add(opt);
                              } else {
                                tempSelected.remove(opt);
                              }

                              // Notifica al padre (tu FormField) con copia
                              widget.onChanged(List<dynamic>.from(tempSelected));

                              // Refresca chips en el input (estado del widget)
                              if (mounted) setState(() {});

                              // Refresca el overlay (checkboxes) inmediatamente
                              setInnerState(() {});

                              // (Opcional) fuerza rebuild del overlay si lo necesitas:
                              _entry?.markNeedsBuild();
                            },
                          );
                        },
                      );
                    },
                  ),
                ),
              ),
            ),
          ),
        ],
      );
    },
  );

  overlay.insert(_entry!);
  if (mounted) setState(() => _isOpen = true);
}


  void _close() {
    _entry?.remove();
    _entry = null;
    if (mounted) {
      setState(() => _isOpen = false);
    }
  }

  @override
  void dispose() {
    _entry?.remove();
    _entry = null;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return CompositedTransformTarget(
      link: _link,
      child: GestureDetector(
        onTap: _openOrClose,
        child: InputDecorator(
          key: _fieldKey,
          decoration: InputDecoration(
            labelText: widget.label,
            errorText: widget.errorText,
            border: const OutlineInputBorder(),
            suffixIcon: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (widget.clearable && widget.value.isNotEmpty)
                  IconButton(
                    tooltip: 'Limpiar',
                    icon: const Icon(Icons.cancel, color: Colors.grey),
                    onPressed: () {
                      widget.onChanged(const []);
                      // no cierres el overlay; que el usuario decida
                    },
                  ),
                IconButton(
                  tooltip: _isOpen ? 'Cerrar' : 'Abrir',
                  icon: const Icon(Icons.arrow_drop_down),
                  onPressed: _openOrClose, // ✅ flecha fija a la derecha
                ),
              ],
            ),
          ),
          isEmpty: widget.value.isEmpty,
          child: Wrap(
            spacing: 6,
            runSpacing: -8,
            children: widget.value.isNotEmpty
                ? widget.value.map((val) {
                    if (widget.selectedItemBuilder != null) {
                      return widget.selectedItemBuilder!(val);
                    }
                    return Chip(
                      label: Text(displayText(val)),
                      onDeleted: () {
                        final next = List<dynamic>.from(widget.value)..remove(val);
                        widget.onChanged(next);
                        setState(() {});
                      },
                    );
                  }).toList()
                : [const SizedBox()],
          ),
        ),
      ),
    );
  }
}


/// Diálogo para selección (usa checkboxes en multiple, radios en single si lo quisieras reutilizar)
class _SelectDialog extends StatefulWidget {
  final List<dynamic> options;
  final List<dynamic> selected;
  final bool multiple;

  const _SelectDialog({
    Key? key,
    required this.options,
    required this.selected,
    required this.multiple,
  }) : super(key: key);

  @override
  State<_SelectDialog> createState() => _SelectDialogState();
}

class _SelectDialogState extends State<_SelectDialog> {
  late List<dynamic> tempSelected;

  @override
  void initState() {
    super.initState();
    tempSelected = List<dynamic>.from(widget.selected);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text("Seleccionar"),
      content: SizedBox(
        width: double.maxFinite,
        child: ListView.separated(
          shrinkWrap: true,
          itemCount: widget.options.length,
          separatorBuilder: (_, __) => const Divider(height: 1),
          itemBuilder: (context, index) {
            final opt = widget.options[index];
            final display = displayText(opt);
            final isSelected = tempSelected.contains(opt);

            return widget.multiple
                ? CheckboxListTile(
                    value: isSelected,
                    title: Text(display),
                    onChanged: (checked) {
                      setState(() {
                        if (checked == true) {
                          if (!tempSelected.contains(opt)) {
                            tempSelected.add(opt); // evita duplicados
                          }
                        } else {
                          tempSelected.remove(opt);
                        }
                      });
                    },
                  )
                : RadioListTile(
                    value: opt,
                    groupValue:
                        tempSelected.isNotEmpty ? tempSelected.first : null,
                    title: Text(display),
                    onChanged: (val) {
                      setState(() {
                        tempSelected = [val];
                      });
                    },
                  );
          },
        ),
      ),
      actions: [
        TextButton(
          child: const Text("Cancelar"),
          onPressed: () => Navigator.pop(context),
        ),
        TextButton(
          child: const Text("Aceptar"),
          onPressed: () => Navigator.pop(context, tempSelected),
        ),
      ],
    );
  }
}

/// Helper para mostrar texto tanto de String como Map
String displayText(dynamic val) {
  if (val is String) return val;
  if (val is Map<String, dynamic>) {
    return val["label"] ?? val["value"]?.toString() ?? "???";
  }
  return val.toString();
}
