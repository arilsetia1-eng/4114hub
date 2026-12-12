
Future<void> load() async {
  setState(() {
    loading = true;
    error = null;
  });

  try {
    final result = widget.ministry
        ? await api.ministry()
        : await api.community();

    List<dynamic> data = [];

    if (result is List) {
      data = List<dynamic>.from(result);
    } else if (result is Map) {
      final rawItems = result['items'];

      if (rawItems is List) {
        data = List<dynamic>.from(rawItems);
      }
    }

    if (mounted) {
      setState(() => items = data);
    }
  } catch (e) {
    if (mounted) {
      setState(() {
        error = e.toString().replaceFirst('Exception: ', '');
      });
    }
  } finally {
    if (mounted) {
      setState(() => loading = false);
    }
  }
}
