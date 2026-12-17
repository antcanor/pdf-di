import 'package:file_selector/file_selector.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:pdf/pdf.dart';
import 'package:printing/printing.dart';

/// Función que construye el PDF para un formato de página.
typedef PdfBuilder = Future<Uint8List> Function(PdfPageFormat format);

/// Vista previa incrustada de un informe con barra de acciones accesible.
///
/// Los botones de acción de [PdfPreview] son iconos sin texto ni tooltip, así
/// que se desactivan (`useActions: false`) y se sustituyen por botones con
/// etiqueta visible: Imprimir, Compartir y Guardar PDF.
///
/// El PDF se regenera cuando cambia la instancia de [buildPdf]: la pantalla
/// solo crea una función nueva cuando cambian los filtros.
class ReportViewer extends StatelessWidget {
  const ReportViewer({
    super.key,
    required this.buildPdf,
    required this.fileName,
  });

  final PdfBuilder buildPdf;

  /// Nombre con el que se imprime, comparte y guarda (p. ej. informe.pdf).
  final String fileName;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _ActionBar(buildPdf: buildPdf, fileName: fileName),
        Expanded(
          child: PdfPreview(
            build: buildPdf,
            useActions: false,
            canChangePageFormat: false,
            canChangeOrientation: false,
            canDebug: false,
            initialPageFormat: PdfPageFormat.a4,
            pdfFileName: fileName,
            maxPageWidth: 820,
            scrollViewDecoration: BoxDecoration(
              color: colors.surfaceContainerHighest,
            ),
            loadingWidget: const _LoadingView(),
            onError: (context, error) => _ErrorView(error: error),
          ),
        ),
      ],
    );
  }
}

class _ActionBar extends StatefulWidget {
  const _ActionBar({required this.buildPdf, required this.fileName});

  final PdfBuilder buildPdf;
  final String fileName;

  @override
  State<_ActionBar> createState() => _ActionBarState();
}

class _ActionBarState extends State<_ActionBar> {
  bool _busy = false;

  Future<void> _run(Future<String?> Function() action) async {
    setState(() => _busy = true);
    final messenger = ScaffoldMessenger.of(context);
    try {
      final message = await action();
      if (message != null) {
        messenger.showSnackBar(SnackBar(content: Text(message)));
      }
    } catch (error) {
      messenger.showSnackBar(
        SnackBar(content: Text('No se pudo completar la acción: $error')),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<String?> _print() async {
    final done = await Printing.layoutPdf(
      onLayout: widget.buildPdf,
      name: widget.fileName,
      format: PdfPageFormat.a4,
    );
    return done ? 'Informe enviado a la impresora' : null;
  }

  Future<String?> _share() async {
    final bytes = await widget.buildPdf(PdfPageFormat.a4);
    await Printing.sharePdf(bytes: bytes, filename: widget.fileName);
    return null;
  }

  /// En escritorio abre el diálogo «Guardar como»; en web descarga el archivo
  /// y en móvil abre la hoja de compartir (que incluye «Guardar en archivos»).
  Future<String?> _save() async {
    final bytes = await widget.buildPdf(PdfPageFormat.a4);
    final isDesktop =
        !kIsWeb &&
        (defaultTargetPlatform == TargetPlatform.linux ||
            defaultTargetPlatform == TargetPlatform.windows ||
            defaultTargetPlatform == TargetPlatform.macOS);
    if (!isDesktop) {
      await Printing.sharePdf(bytes: bytes, filename: widget.fileName);
      return null;
    }
    final location = await getSaveLocation(
      suggestedName: widget.fileName,
      acceptedTypeGroups: const [
        XTypeGroup(
          label: 'PDF',
          extensions: ['pdf'],
          mimeTypes: ['application/pdf'],
          uniformTypeIdentifiers: ['com.adobe.pdf'],
        ),
      ],
    );
    if (location == null) return null; // El usuario canceló.
    await XFile.fromData(
      bytes,
      mimeType: 'application/pdf',
      name: widget.fileName,
    ).saveTo(location.path);
    return 'Informe guardado en ${location.path}';
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          FilledButton.tonalIcon(
            onPressed: _busy ? null : () => _run(_print),
            icon: const Icon(Icons.print),
            label: const Text('Imprimir'),
          ),
          FilledButton.tonalIcon(
            onPressed: _busy ? null : () => _run(_share),
            icon: const Icon(Icons.share),
            label: const Text('Compartir'),
          ),
          FilledButton.icon(
            onPressed: _busy ? null : () => _run(_save),
            icon: const Icon(Icons.save_alt),
            label: Text('Guardar PDF (${widget.fileName})'),
          ),
        ],
      ),
    );
  }
}

class _LoadingView extends StatelessWidget {
  const _LoadingView();

  @override
  Widget build(BuildContext context) {
    return Semantics(
      liveRegion: true,
      label: 'Generando el informe',
      child: const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 12),
            ExcludeSemantics(child: Text('Generando el informe…')),
          ],
        ),
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({required this.error});

  final Object error;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Semantics(
      liveRegion: true,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.error_outline, size: 48, color: colors.error),
              const SizedBox(height: 12),
              Text(
                'No se pudo generar el informe',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 4),
              Text('$error', textAlign: TextAlign.center),
            ],
          ),
        ),
      ),
    );
  }
}
