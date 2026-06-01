import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart'; // Importante para FilteringTextInputFormatter
import 'package:image_picker/image_picker.dart';
import 'package:nailuxe/data/models/servi_model.dart';
import 'package:nailuxe/data/services/servi_service.dart';

class ServiceDialog extends StatefulWidget {
  final ServiModel? service;
  final VoidCallback onSuccess;

  const ServiceDialog({super.key, this.service, required this.onSuccess});

  @override
  State<ServiceDialog> createState() => _ServiceDialogState();
}

class _ServiceDialogState extends State<ServiceDialog> {
  final _formKey = GlobalKey<FormState>();
  final ServiService _service = ServiService();

  late TextEditingController nameCtrl;
  late TextEditingController descCtrl;
  late TextEditingController durationCtrl;
  late TextEditingController priceCtrl;

  File? selectedImage;
  bool loading = false;

  @override
  void initState() {
    super.initState();
    nameCtrl = TextEditingController(text: widget.service?.name ?? "");
    descCtrl = TextEditingController(text: widget.service?.description ?? "");
    durationCtrl = TextEditingController(
      text: widget.service?.durationMinutes.toString() ?? "",
    );
    priceCtrl = TextEditingController(
      text: widget.service?.basePrice.toString() ?? "",
    );
  }

  @override
  void dispose() {
    nameCtrl.dispose();
    descCtrl.dispose();
    durationCtrl.dispose();
    priceCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final image = await picker.pickImage(source: ImageSource.gallery);

    if (image != null) {
      setState(() {
        selectedImage = File(image.path);
      });
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      loading = true;
    });

    try {
      if (widget.service == null) {
        await _service.createService(
          name: nameCtrl.text,
          description: descCtrl.text,
          durationMinutes: int.parse(durationCtrl.text),
          basePrice: double.parse(priceCtrl.text),
          image: selectedImage,
        );
      } else {
        await _service.updateService(
          id: widget.service!.id!,
          name: nameCtrl.text,
          description: descCtrl.text,
          durationMinutes: int.parse(durationCtrl.text),
          basePrice: double.parse(priceCtrl.text),
          image: selectedImage,
        );
      }

      widget.onSuccess();
      if (!mounted) return;
      Navigator.pop(context);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          content: Text(
            widget.service == null
                ? "Servicio creado exitosamente"
                : "Servicio actualizado exitosamente",
          ),
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: Theme.of(context).colorScheme.error,
          content: Text(e.toString()),
        ),
      );
    }

    setState(() {
      loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isEdit = widget.service != null;

    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      titlePadding: const EdgeInsets.fromLTRB(24, 24, 24, 8),
      contentPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
      actionsPadding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
      title: Row(
        children: [
          Icon(
            isEdit ? Icons.edit_note_rounded : Icons.add_business_rounded,
            color: theme.colorScheme.primary,
            size: 28,
          ),
          const SizedBox(width: 12),
          Text(
            isEdit ? "Editar Servicio" : "Nuevo Servicio",
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ],
      ),
      content: SizedBox(
        width: 420,
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 8),

                // Campo Nombre
                TextFormField(
                  controller: nameCtrl,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: InputDecoration(
                    labelText: "Nombre del servicio",
                    prefixIcon: const Icon(Icons.style_rounded),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  validator: (value) => (value == null || value.trim().isEmpty)
                      ? "El nombre es obligatorio"
                      : null,
                ),
                const SizedBox(height: 18),

                // Campo Descripción
                TextFormField(
                  controller: descCtrl,
                  maxLines: 3,
                  minLines: 1,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: InputDecoration(
                    labelText: "Descripción",
                    prefixIcon: const Icon(Icons.description_rounded),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  validator: (value) => (value == null || value.trim().isEmpty)
                      ? "La descripción es obligatoria"
                      : null,
                ),
                const SizedBox(height: 18),

                // Fila de Duración y Precio
                Row(
                  children: [
                    // Duración
                    Expanded(
                      child: TextFormField(
                        controller: durationCtrl,
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        decoration: InputDecoration(
                          labelText: "Duración",
                          suffixText: "min",
                          prefixIcon: const Icon(Icons.timer_rounded),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty)
                            return "Requerido";
                          if (int.tryParse(value) == null ||
                              int.parse(value) <= 0)
                            return "Invalido";
                          return null;
                        },
                      ),
                    ),
                    const SizedBox(width: 14),

                    // Precio
                    Expanded(
                      child: TextFormField(
                        controller: priceCtrl,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        inputFormatters: [
                          FilteringTextInputFormatter.allow(
                            RegExp(r'^\d+\.?\d{0,2}'),
                          ),
                        ],
                        decoration: InputDecoration(
                          labelText: "Precio",
                          prefixIcon: const Icon(Icons.attach_money_rounded),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty)
                            return "Requerido";
                          if (double.tryParse(value) == null ||
                              double.parse(value) <= 0)
                            return "Invalido";
                          return null;
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                // Selector de Imagen Profesional
                Card(
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    side: BorderSide(color: theme.dividerColor),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: InkWell(
                    onTap: _pickImage,
                    borderRadius: BorderRadius.circular(14),
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        children: [
                          if (selectedImage == null) ...[
                            Icon(
                              Icons.add_a_photo_rounded,
                              size: 36,
                              color: theme.colorScheme.secondary,
                            ),
                            const SizedBox(height: 8),
                            const Text(
                              "Añadir foto del servicio",
                              style: TextStyle(fontWeight: FontWeight.w500),
                            ),
                            Text(
                              "Formatos aceptados: JPG, PNG",
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: theme.disabledColor,
                              ),
                            ),
                          ] else ...[
                            ClipRRect(
                              borderRadius: BorderRadius.circular(10),
                              child: Image.file(
                                selectedImage!,
                                height: 160,
                                width: double.infinity,
                                fit: BoxFit.cover,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.refresh_rounded,
                                  size: 16,
                                  color: theme.colorScheme.primary,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  "Cambiar imagen",
                                  style: TextStyle(
                                    color: theme.colorScheme.primary,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: loading ? null : () => Navigator.pop(context),
          style: TextButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          ),
          child: const Text("Cancelar"),
        ),
        ElevatedButton(
          onPressed: loading ? null : _save,
          style: ElevatedButton.styleFrom(
            elevation: 0,
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          child: loading
              ? const SizedBox(
                  height: 20,
                  width: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
              : const Text(
                  "Guardar",
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
        ),
      ],
    );
  }
}
