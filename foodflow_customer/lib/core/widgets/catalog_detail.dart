import 'package:material_ui/material_ui.dart';
import 'package:get/get.dart';

/// Resolves a catalog link against the current published record. A model
/// passed by an older caller is used only to identify the requested entry.
class CatalogDetail<T> extends StatefulWidget {
  const CatalogDetail({
    super.key,
    required this.id,
    required this.watch,
    required this.builder,
    required this.unavailable,
  });

  final String id;
  final Stream<T?> Function(String) watch;
  final Widget Function(T) builder;
  final String unavailable;

  static String routeId<T>(String Function(T) modelId) {
    final argument = Get.arguments;
    if (argument is T) return modelId(argument);
    if (argument is String) return argument;
    return Get.parameters['id'] ?? '';
  }

  @override
  State<CatalogDetail<T>> createState() => _CatalogDetailState<T>();
}

class _CatalogDetailState<T> extends State<CatalogDetail<T>> {
  late Stream<T?> _stream = widget.watch(widget.id);

  @override
  void didUpdateWidget(CatalogDetail<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.id != widget.id) _stream = widget.watch(widget.id);
  }

  @override
  Widget build(BuildContext context) => StreamBuilder<T?>(
    key: ValueKey(_stream),
    stream: _stream,
    builder: (context, snapshot) {
      final entry = snapshot.data;
      if (entry != null && !snapshot.hasError) return widget.builder(entry);
      return Scaffold(
        appBar: AppBar(),
        body: Center(
          child: snapshot.connectionState == ConnectionState.waiting
              ? const CircularProgressIndicator()
              : Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(widget.unavailable),
                    TextButton(
                      onPressed: () =>
                          setState(() => _stream = widget.watch(widget.id)),
                      child: const Text('Try again'),
                    ),
                  ],
                ),
        ),
      );
    },
  );
}
