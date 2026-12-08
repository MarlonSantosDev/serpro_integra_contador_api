import 'dart:convert';

import 'package:serpro_integra_contador_api/serpro_integra_contador_api.dart';
import 'package:test/test.dart';

/// Regressão (produção, 2026-12-08): o SERPRO rejeita o ponteiroPagina da primeira página com
/// `EntradaIncorreta-CAIXAPOSTAL-0C` ("deve conter somente dígitos e ter tamanho igual a 24").
/// A biblioteca enviava 14 zeros. O envio com 24 zeros foi aceito (HTTP 200).
class _ApiClientCapturando extends ApiClient {
  BaseRequest? capturado;

  @override
  Future<Map<String, dynamic>> post(
    String endpoint,
    BaseRequest request, {
    String? contratanteNumero,
    String? autorPedidoDadosNumero,
    String? procuradorToken,
  }) async {
    capturado = request;
    throw StateError('requisição capturada');
  }
}

Map<String, dynamic> _dadosEnviados(BaseRequest request) =>
    jsonDecode(request.pedidoDados.dados) as Map<String, dynamic>;

void main() {
  group('CaixaPostalService ponteiroPagina', () {
    late _ApiClientCapturando apiClient;
    late CaixaPostalService service;

    setUp(() {
      apiClient = _ApiClientCapturando();
      service = CaixaPostalService(apiClient);
    });

    Future<void> consultarPrimeiraPagina({String? ponteiroPagina}) async {
      try {
        await service.obterListaMensagensPorContribuinte(
          '49519956000193',
          indicadorPagina: 0,
          ponteiroPagina: ponteiroPagina,
        );
      } on StateError {
        // esperado: o fake interrompe a chamada depois de capturar a requisição
      }
    }

    test('primeira página sem ponteiro envia 24 dígitos', () async {
      await consultarPrimeiraPagina();

      final dados = _dadosEnviados(apiClient.capturado!);
      expect(dados['ponteiroPagina'], '000000000000000000000000');
      expect((dados['ponteiroPagina'] as String).length, 24);
    });

    test('ponteiro informado é enviado sem alteração', () async {
      await consultarPrimeiraPagina(ponteiroPagina: '202412081200000000000000');

      final dados = _dadosEnviados(apiClient.capturado!);
      expect(dados['ponteiroPagina'], '202412081200000000000000');
    });
  });
}
