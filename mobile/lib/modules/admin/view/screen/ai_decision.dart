import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:sifonet/modules/admin/core/class/crud.dart';
import 'package:sifonet/modules/admin/core/services/services.dart';
import 'package:sifonet/modules/admin/core/class/statusrequest.dart';
import 'package:sifonet/modules/admin/data/datasource/remote/ai_decision_data.dart';

class AiDecisionPage extends StatefulWidget {
  const AiDecisionPage({super.key});

  @override
  State<AiDecisionPage> createState() => _AiDecisionPageState();
}

class _AiDecisionPageState extends State<AiDecisionPage> {
  final TextEditingController _inputController = TextEditingController();
  final TextEditingController _ollamaUrlController = TextEditingController();
  final Crud _crud = Crud();
  late final AiDecisionData _data;
  final MyServices _services = Get.find<MyServices>();
  String _result = '';
  bool _isSuccess = false;
  bool _loading = false;
  bool _ollamaConfigured = false;
  // État des insights (analyses IA)
  String _insightsPeriod = '30d';
  bool _insightsLoading = false;
  String _insightsSummary = '';
  List<Map<String, dynamic>> _insightsRecommendations = [];
  List<Map<String, dynamic>> _insightsDecisions = [];
  List<Map<String, dynamic>> _insightsForecast = [];
  List<Map<String, dynamic>> _insightsStockRisk = [];
  List<Map<String, dynamic>> _insightsAnomalies = [];
  Map<String, dynamic>? _insightsOllamaResponse;
  String _insightsOllamaStatus = '';
  String _insightsOllamaMessage = '';

  static const String _ollamaBaseUrlKey = 'admin_ollama_base_url';
  static const String _defaultOllamaBaseUrl = 'http://192.168.1.186:11434';

  @override
  void initState() {
    super.initState();
    _data = AiDecisionData(_crud);
    _loadOllamaUrl();
  }

  Future<void> _loadOllamaUrl() async {
    final savedUrl = _services.sharedPreferences.getString(_ollamaBaseUrlKey);
    _ollamaUrlController.text = _normalizeOllamaBaseUrl(
      savedUrl?.trim().isNotEmpty == true
          ? savedUrl!.trim()
          : _defaultOllamaBaseUrl,
    );
    _ollamaConfigured = savedUrl?.trim().isNotEmpty == true;
    if (mounted) {
      setState(() {});
    }
  }

  Future<void> _saveOllamaUrl() async {
    final url = _normalizeOllamaBaseUrl(_ollamaUrlController.text);
    if (url.isEmpty) return;

    await _services.sharedPreferences.setString(_ollamaBaseUrlKey, url);
    if (!mounted) return;
    setState(() {
      _ollamaUrlController.text = url;
      _result = '${"ollama_address".tr}: $url';
      _isSuccess = true;
      _ollamaConfigured = true;
    });
  }

  Future<void> _resetOllamaUrl() async {
    await _services.sharedPreferences.remove(_ollamaBaseUrlKey);
    if (!mounted) return;
    setState(() {
      _ollamaUrlController.text = _defaultOllamaBaseUrl;
      _result = '${"ollama_address".tr} ${"reset".tr.toLowerCase()}.';
      _isSuccess = true;
      _ollamaConfigured = false;
    });
  }

  Future<void> _openOllamaSettingsDialog() async {
    final tempController = TextEditingController(
      text: _normalizeOllamaBaseUrl(
        _ollamaUrlController.text.trim().isNotEmpty
            ? _ollamaUrlController.text.trim()
            : _defaultOllamaBaseUrl,
      ),
    );

    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text('configure_ollama'.tr),
          content: SingleChildScrollView(
            child: TextField(
              controller: tempController,
              keyboardType: TextInputType.url,
              decoration: InputDecoration(
                labelText: 'ollama_address'.tr,
                hintText: 'http://192.168.1.186:11434',
                border: OutlineInputBorder(),
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: Text('dialog_cancel'.tr),
            ),
            TextButton(
              onPressed: () async {
                await _services.sharedPreferences.remove(_ollamaBaseUrlKey);
                if (mounted) {
                  setState(() {
                    _ollamaUrlController.text = _defaultOllamaBaseUrl;
                    _result =
                        '${"ollama_address".tr} ${"reset".tr.toLowerCase()}.';
                    _isSuccess = true;
                    _ollamaConfigured = false;
                  });
                }
                if (dialogContext.mounted) {
                  Navigator.of(dialogContext).pop();
                }
              },
              child: Text('reset'.tr),
            ),
            ElevatedButton(
              onPressed: () async {
                final url = _normalizeOllamaBaseUrl(tempController.text);
                if (url.isEmpty) return;
                await _services.sharedPreferences.setString(
                  _ollamaBaseUrlKey,
                  url,
                );
                if (mounted) {
                  setState(() {
                    _ollamaUrlController.text = url;
                    _result = '${"ollama_address".tr}: $url';
                    _isSuccess = true;
                    _ollamaConfigured = true;
                  });
                }
                if (dialogContext.mounted) {
                  Navigator.of(dialogContext).pop();
                }
              },
              child: Text('register'.tr),
            ),
          ],
        );
      },
    );
  }

  Future<void> _submit() async {
    final input = _inputController.text.trim();
    if (input.isEmpty) return;
    final ollamaBaseUrl = _ollamaUrlController.text.trim();
    setState(() {
      _loading = true;
      _result = '';
      _isSuccess = false;
    });
    final res = await _data.callDecision(
      input,
      ollamaBaseUrl: ollamaBaseUrl.isEmpty ? null : ollamaBaseUrl,
    );
    setState(() {
      _loading = false;
      if (res is Map && res.containsKey('result')) {
        _result = res['result'].toString();
        _isSuccess = true;
      } else if (res is Map && res.containsKey('message')) {
        final message = res['message'].toString();
        final error = res['error']?.toString();
        final httpCode = res['http_code']?.toString();
        final baseUrl = res['ollama_base_url']?.toString();
        _result = [
          message,
          if (httpCode != null && httpCode.isNotEmpty) 'HTTP: $httpCode',
          if (error != null && error.isNotEmpty) 'Erreur: $error',
          if (baseUrl != null && baseUrl.isNotEmpty) 'Ollama: $baseUrl',
        ].join('\n');
        _isSuccess = false;
      } else if (res is StatusRequest) {
        _result = switch (res) {
          StatusRequest.offline => 'Aucune connexion Internet.',
          StatusRequest.server =>
            'Erreur serveur PHP ou endpoint indisponible.',
          StatusRequest.serverfailure => 'Échec du serveur.',
          StatusRequest.offlinefailure => 'Erreur réseau.',
          _ => res.toString(),
        };
        _isSuccess = false;
      } else {
        _result = res.toString();
        _isSuccess = false;
      }
    });
  }

  Future<void> _runInsights({bool forceSample = false}) async {
    setState(() {
      _insightsLoading = true;
      _insightsSummary = '';
      _insightsRecommendations = [];
      _insightsDecisions = [];
      _insightsForecast = [];
      _insightsStockRisk = [];
      _insightsAnomalies = [];
      _insightsOllamaResponse = null;
      _insightsOllamaStatus = '';
      _insightsOllamaMessage = '';
    });

    try {
      final ollamaBaseUrl = _ollamaUrlController.text.trim();
      final res = await _data.getInsights(
        period: _insightsPeriod,
        useOllama: true,
        ollamaBaseUrl: ollamaBaseUrl.isEmpty ? null : ollamaBaseUrl,
        forceSample: forceSample,
      );

      if (res is Map) {
        if (res['status'] == 'success') {
          final dynamic ollamaValue = res['ollama'];
          if (ollamaValue is Map) {
            final ollama = Map<String, dynamic>.from(ollamaValue);
            final insights = ollama['insights'];
            if (insights is Map) {
              final structured = Map<String, dynamic>.from(insights);
              setState(() {
                _insightsOllamaResponse = ollama;
                _insightsOllamaStatus = (ollama['status'] ?? '').toString();
                _insightsOllamaMessage = _friendlyOllamaMessage(
                  (ollama['message'] ?? '').toString(),
                );

                final summaryText = structured['summary'];
                _insightsSummary =
                    summaryText is String && summaryText.isNotEmpty
                    ? summaryText
                    : '';

                _insightsRecommendations = structured['recommendations'] is List
                    ? (structured['recommendations'] as List)
                          .whereType<Map>()
                          .map((e) => Map<String, dynamic>.from(e))
                          .toList()
                    : [];

                _insightsDecisions = structured['decisions'] is List
                    ? (structured['decisions'] as List)
                          .whereType<Map>()
                          .map((e) => Map<String, dynamic>.from(e))
                          .toList()
                    : [];

                _insightsForecast = structured['forecast'] is List
                    ? (structured['forecast'] as List)
                          .whereType<Map>()
                          .map((e) => Map<String, dynamic>.from(e))
                          .toList()
                    : [];

                _insightsStockRisk = structured['stock_risk'] is List
                    ? (structured['stock_risk'] as List)
                          .whereType<Map>()
                          .map((e) => Map<String, dynamic>.from(e))
                          .toList()
                    : [];

                _insightsAnomalies = structured['anomalies'] is List
                    ? (structured['anomalies'] as List)
                          .whereType<Map>()
                          .map((e) => Map<String, dynamic>.from(e))
                          .toList()
                    : [];
              });
            } else {
              final serverRes = await _data.getInsights(
                period: _insightsPeriod,
                useOllama: false,
                ollamaBaseUrl: ollamaBaseUrl.isEmpty ? null : ollamaBaseUrl,
                forceSample: forceSample,
              );

              if (serverRes is Map) {
                _applyServerInsightsFallback(
                  Map<String, dynamic>.from(serverRes),
                  message:
                      'Ollama a répondu sans insights structurés, affichage des données serveur.',
                );
              } else {
                setState(() {
                  _insightsOllamaResponse = ollama;
                  _insightsOllamaStatus = (ollama['status'] ?? '').toString();
                  _insightsOllamaMessage = _friendlyOllamaMessage(
                    (ollama['message'] ?? '').toString(),
                  );
                  _insightsSummary = 'ollama_structured_unavailable'.tr;
                });
              }
            }
          } else {
            final serverRes = await _data.getInsights(
              period: _insightsPeriod,
              useOllama: false,
              ollamaBaseUrl: ollamaBaseUrl.isEmpty ? null : ollamaBaseUrl,
              forceSample: forceSample,
            );

            if (serverRes is Map) {
              _applyServerInsightsFallback(
                Map<String, dynamic>.from(serverRes),
                message: 'server_data_loaded_fallback'.tr,
              );
            } else {
              setState(() {
                _insightsSummary = 'ollama_unavailable'.tr;
              });
            }
          }
        } else {
          setState(() {
            _insightsSummary =
                res['message']?.toString() ?? 'insights_error'.tr;
          });
        }
      } else if (res is StatusRequest) {
        final serverRes = await _data.getInsights(
          period: _insightsPeriod,
          useOllama: false,
          ollamaBaseUrl: _ollamaUrlController.text.trim().isEmpty
              ? null
              : _ollamaUrlController.text.trim(),
          forceSample: forceSample,
        );

        if (serverRes is Map) {
          _applyServerInsightsFallback(
            Map<String, dynamic>.from(serverRes),
            message: 'server_data_loaded_fallback'.tr,
          );
        } else {
          setState(() {
            _insightsSummary = 'network_or_server_error'.tr;
          });
        }
      } else {
        setState(() {
          _insightsSummary = res.toString();
        });
      }
    } catch (e) {
      setState(() {
        _insightsSummary = '${"error".tr}: ${e.toString()}';
      });
    }

    setState(() {
      _insightsLoading = false;
    });
  }

  String _normalizeOllamaBaseUrl(String url) {
    var value = url.trim();
    if (value.isEmpty) return _defaultOllamaBaseUrl;

    value = value.replaceFirst(RegExp(r'^https?\s+'), 'http://');

    final ipPortMatch = RegExp(
      r'^(https?://)?((?:\d{1,3}\.){3}\d{1,3})\.(\d+)$',
    ).firstMatch(value);
    if (ipPortMatch != null) {
      final scheme = ipPortMatch.group(1) ?? 'http://';
      final host = ipPortMatch.group(2)!;
      final port = ipPortMatch.group(3)!;
      return '$scheme$host:$port';
    }

    if (!value.contains('://') &&
        (RegExp(r'^((?:\d{1,3}\.){3}\d{1,3})(:\d+)?$').hasMatch(value) ||
            RegExp(r'^[a-zA-Z0-9.-]+:\d+$').hasMatch(value))) {
      return 'http://$value';
    }

    return value;
  }

  String _friendlyOllamaMessage(String message) {
    final lowered = message.toLowerCase();
    if (lowered.contains('timed out') ||
        lowered.contains('timeout') ||
        lowered.contains('non structurée') ||
        lowered.contains('non structuree') ||
        lowered.contains('non structured') ||
        lowered.contains('available false') ||
        lowered.contains('http code 0') ||
        lowered.contains('code 0')) {
      return 'ollama_unavailable'.tr;
    }
    return message;
  }

  List<Map<String, dynamic>> _mapList(dynamic value) {
    if (value is! List) return [];
    return value
        .whereType<Map>()
        .map((e) => Map<String, dynamic>.from(e))
        .toList();
  }

  void _applyServerInsightsFallback(
    Map<String, dynamic> res, {
    String? message,
  }) {
    setState(() {
      final dynamic ollamaValue = res['ollama'];
      if (ollamaValue is Map) {
        final ollama = Map<String, dynamic>.from(ollamaValue);
        _insightsOllamaResponse = ollama;
        _insightsOllamaStatus = (ollama['status'] ?? '').toString();
        _insightsOllamaMessage = _friendlyOllamaMessage(
          (ollama['message'] ?? message ?? 'Ollama indisponible').toString(),
        );
      } else {
        _insightsOllamaMessage = message ?? 'ollama_unavailable'.tr;
      }

      final summary = res['summary'];
      if (summary is Map) {
        _insightsSummary = [
          '${"consultations".tr}: ${summary['consultations'] ?? 0}',
          '${"purchases".tr}: ${summary['purchases'] ?? 0}',
          '${"conversion".tr}: ${summary['conversion_rate'] ?? 0}%',
        ].join(' • ');
      } else {
        _insightsSummary = message ?? 'server_data_loaded'.tr;
      }

      _insightsRecommendations = _mapList(res['recommendations']);
      _insightsDecisions = _mapList(res['decisions']);
      _insightsForecast = _mapList(res['forecast']);
      _insightsStockRisk = _mapList(res['stock_risk']);
      _insightsAnomalies = _mapList(res['anomalies']);
    });
  }

  @override
  void dispose() {
    _inputController.dispose();
    _ollamaUrlController.dispose();
    super.dispose();
  }

  Color _badgeColor(BuildContext context) {
    if (_loading) {
      return Colors.orange;
    }
    if (_ollamaConfigured) {
      return Colors.green;
    }

    if (_result.isEmpty) {
      return Colors.blueGrey;
    }
    return _isSuccess ? Colors.green : Colors.red;
  }

  String _badgeText() {
    if (_loading) return 'analysis_in_progress'.tr;
    if (_ollamaConfigured) {
      return '${"ai_decision".tr} — ${"ollama_configured".tr}';
    }
    if (_result.isEmpty) return 'waiting'.tr;
    return _isSuccess ? 'ai_decision'.tr : 'ai_error'.tr;
  }

  Widget _buildInsightCard(
    BuildContext context, {
    required String title,
    required List<Map<String, dynamic>> items,
    required String emptyLabel,
    required Widget Function(Map<String, dynamic> item) itemBuilder,
  }) {
    return Card(
      elevation: 1,
      margin: const EdgeInsets.symmetric(vertical: 6),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: Theme.of(context).textTheme.titleSmall),
            const SizedBox(height: 8),
            if (items.isEmpty)
              Text(emptyLabel, style: Theme.of(context).textTheme.bodyMedium)
            else
              ...items.map(itemBuilder),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text('ai_decision'.tr, maxLines: 1),
              ),
            ),
            const SizedBox(width: 8),
            Container(
              width: 12,
              height: 12,
              decoration: BoxDecoration(
                color: _ollamaConfigured ? Colors.green : Colors.grey,
                shape: BoxShape.circle,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            onPressed: _openOllamaSettingsDialog,
            icon: const Icon(Icons.settings_outlined),
            tooltip: 'configure_ollama'.tr,
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: ListView(
          children: [
            Card(
              elevation: 0,
              color: Theme.of(context).colorScheme.surfaceContainerHighest,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Ollama',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            _ollamaUrlController.text.trim().isNotEmpty
                                ? _ollamaUrlController.text.trim()
                                : _defaultOllamaBaseUrl,
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    OutlinedButton.icon(
                      onPressed: _openOllamaSettingsDialog,
                      icon: const Icon(Icons.edit_outlined),
                      label: Text('edit'.tr),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            Card(
              elevation: 0,
              color: Theme.of(context).colorScheme.surfaceContainerHighest,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Row(
                  children: [
                    Container(
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(
                        color: _badgeColor(context),
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        _badgeText(),
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _inputController,
              maxLines: 6,
              textInputAction: TextInputAction.newline,
              decoration: InputDecoration(
                labelText: 'context_instructions'.tr,
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: _loading ? null : _submit,
                    child: _loading
                        ? const SizedBox(
                            height: 18,
                            width: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : Text('send'.tr),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Card(
              elevation: 1,
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 180),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(16.0),
                  child: Text(
                    _result.isEmpty ? 'result_placeholder'.tr : _result,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                      height: 1.35,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Card(
              elevation: 0,
              child: Padding(
                padding: const EdgeInsets.all(12.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'ai_decision'.tr,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(width: 8),
                        Container(
                          width: 12,
                          height: 12,
                          decoration: BoxDecoration(
                            color: _ollamaConfigured
                                ? Colors.green
                                : Colors.grey,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      children: [
                        ChoiceChip(
                          label: const Text('24h'),
                          selected: _insightsPeriod == '1d',
                          onSelected: (_) =>
                              setState(() => _insightsPeriod = '1d'),
                          selectedColor: Theme.of(context).colorScheme.primary,
                          backgroundColor: Theme.of(
                            context,
                          ).colorScheme.surfaceVariant,
                          labelStyle: TextStyle(
                            color: _insightsPeriod == '1d'
                                ? Colors.white
                                : null,
                          ),
                        ),
                        ChoiceChip(
                          label: const Text('7j'),
                          selected: _insightsPeriod == '7d',
                          onSelected: (_) =>
                              setState(() => _insightsPeriod = '7d'),
                          selectedColor: Theme.of(context).colorScheme.primary,
                          backgroundColor: Theme.of(
                            context,
                          ).colorScheme.surfaceVariant,
                          labelStyle: TextStyle(
                            color: _insightsPeriod == '7d'
                                ? Colors.white
                                : null,
                          ),
                        ),
                        ChoiceChip(
                          label: const Text('30j'),
                          selected: _insightsPeriod == '30d',
                          onSelected: (_) =>
                              setState(() => _insightsPeriod = '30d'),
                          selectedColor: Theme.of(context).colorScheme.primary,
                          backgroundColor: Theme.of(
                            context,
                          ).colorScheme.surfaceVariant,
                          labelStyle: TextStyle(
                            color: _insightsPeriod == '30d'
                                ? Colors.white
                                : null,
                          ),
                        ),
                        ChoiceChip(
                          label: const Text('90j'),
                          selected: _insightsPeriod == '90d',
                          onSelected: (_) =>
                              setState(() => _insightsPeriod = '90d'),
                          selectedColor: Theme.of(context).colorScheme.primary,
                          backgroundColor: Theme.of(
                            context,
                          ).colorScheme.surfaceVariant,
                          labelStyle: TextStyle(
                            color: _insightsPeriod == '90d'
                                ? Colors.white
                                : null,
                          ),
                        ),
                        ElevatedButton.icon(
                          onPressed: _insightsLoading ? null : _runInsights,
                          icon: _insightsLoading
                              ? const SizedBox(
                                  width: 14,
                                  height: 14,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : const Icon(Icons.refresh_outlined),
                          label: Text('refresh_ollama'.tr),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    _buildInsightCard(
                      context,
                      title: 'recommendations'.tr,
                      items: _insightsRecommendations,
                      emptyLabel: 'no_recommendations'.tr,
                      itemBuilder: (r) => ListTile(
                        dense: true,
                        title: Text(r['title'] ?? r['type'] ?? ''),
                        subtitle: Text(r['detail'] ?? ''),
                      ),
                    ),
                    _buildInsightCard(
                      context,
                      title: 'priority_decisions'.tr,
                      items: _insightsDecisions,
                      emptyLabel: 'no_priority_decisions'.tr,
                      itemBuilder: (d) => ListTile(
                        dense: true,
                        title: Text(d['title'] ?? d['name'] ?? ''),
                        subtitle: Text(d['detail'] ?? ''),
                      ),
                    ),
                    _buildInsightCard(
                      context,
                      title: 'forecasts'.tr,
                      items: _insightsForecast,
                      emptyLabel: 'no_forecasts'.tr,
                      itemBuilder: (f) => ListTile(
                        dense: true,
                        title: Text(f['title'] ?? f['name'] ?? ''),
                        subtitle: Text(f['detail'] ?? ''),
                      ),
                    ),
                    _buildInsightCard(
                      context,
                      title: 'at_risk_products'.tr,
                      items: _insightsStockRisk,
                      emptyLabel: 'no_at_risk_products'.tr,
                      itemBuilder: (s) => ListTile(
                        dense: true,
                        title: Text(s['item_name'] ?? ''),
                        subtitle: Text(
                          'Stock: ${s['stock'] ?? 0} • ${s['risk_level'] ?? ''}',
                        ),
                      ),
                    ),
                    _buildInsightCard(
                      context,
                      title: 'anomalies'.tr,
                      items: _insightsAnomalies,
                      emptyLabel: 'no_anomalies'.tr,
                      itemBuilder: (a) => ListTile(
                        dense: true,
                        title: Text(a['item_name'] ?? a['type'] ?? ''),
                        subtitle: Text(
                          'Variation: ${a['variation_pct'] ?? a['variation'] ?? ''}%',
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
