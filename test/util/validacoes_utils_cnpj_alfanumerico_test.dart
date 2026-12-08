import 'package:serpro_integra_contador_api/src/util/validacoes_utils.dart';
import 'package:test/test.dart';

/// CNPJ alfanumérico (Receita Federal, vigência jul/2026).
///
/// Nos 12 primeiros caracteres aceita letras A-Z além de dígitos; os 2 últimos seguem numéricos.
/// Valor de cada caractere = código ASCII - 48. Pesos iguais aos do CNPJ numérico.
void main() {
  const cnpjsAlfanumericos = [
    '6RPBZ3SG000146',
    '930P6HZC000147',
    '930P6HZCD60C92',
    '930P6HZCZLRY64',
    '0GKVHHZ1000193',
    'SRC7RNA9000181',
    'J8R7EZ08000155',
    '2X40PK8X000168',
    '2X40PK8XET6E71',
    'ZHGWK9W5000152',
  ];

  const cnpjsNumericos = [
    '19387925000165',
    '04550497000172',
    '04550497228602',
    '84412501000175',
  ];

  group('limpeza de documento preserva letras do CNPJ alfanumérico', () {
    test('remove máscara e mantém letras em maiúsculas', () {
      expect(
        ValidacoesUtils.cleanDocumentNumber('6R.PBZ.3SG/0001-46'),
        '6RPBZ3SG000146',
      );
      expect(
        ValidacoesUtils.cleanDocumentNumber('93.0P6.HZC/D60C-92'),
        '930P6HZCD60C92',
      );
    });

    test('converte letras minúsculas para maiúsculas', () {
      expect(
        ValidacoesUtils.cleanDocumentNumber('6rpbz3sg000146'),
        '6RPBZ3SG000146',
      );
    });

    test('CPF e CNPJ numérico continuam apenas com dígitos', () {
      expect(
        ValidacoesUtils.cleanDocumentNumber('123.456.789-09'),
        '12345678909',
      );
      expect(
        ValidacoesUtils.cleanDocumentNumber('19.387.925/0001-65'),
        '19387925000165',
      );
    });
  });

  group('tipo de documento', () {
    test('CNPJ alfanumérico é detectado como CNPJ (tipo 2)', () {
      for (final cnpj in cnpjsAlfanumericos) {
        expect(
          ValidacoesUtils.detectDocumentType(cnpj),
          ValidacoesUtils.tipoCnpj,
          reason: cnpj,
        );
      }
    });

    test('CNPJ alfanumérico formatado é detectado como CNPJ (tipo 2)', () {
      expect(
        ValidacoesUtils.detectDocumentType('6R.PBZ.3SG/0001-46'),
        ValidacoesUtils.tipoCnpj,
      );
    });

    test('CPF numérico continua como CPF (tipo 1)', () {
      expect(
        ValidacoesUtils.detectDocumentType('12345678909'),
        ValidacoesUtils.tipoCpf,
      );
    });
  });

  group('validação de dígitos verificadores', () {
    test('aceita CNPJs alfanuméricos com DV válido', () {
      for (final cnpj in cnpjsAlfanumericos) {
        expect(ValidacoesUtils.isValidCnpj(cnpj), isTrue, reason: cnpj);
        expect(ValidacoesUtils.isValidDocument(cnpj), isTrue, reason: cnpj);
      }
    });

    test('aceita CNPJ alfanumérico já formatado', () {
      expect(ValidacoesUtils.isValidCnpj('6R.PBZ.3SG/0001-46'), isTrue);
      expect(ValidacoesUtils.isValidCnpj('2X.40P.K8X/ET6E-71'), isTrue);
    });

    test('rejeita CNPJ alfanumérico com DV alterado', () {
      expect(ValidacoesUtils.isValidCnpj('6RPBZ3SG000147'), isFalse);
      expect(ValidacoesUtils.isValidCnpj('2X40PK8XET6E72'), isFalse);
    });

    test('mantém CNPJs numéricos válidos e rejeita DV incorreto', () {
      for (final cnpj in cnpjsNumericos) {
        expect(ValidacoesUtils.isValidCnpj(cnpj), isTrue, reason: cnpj);
      }
      expect(ValidacoesUtils.isValidCnpj('19387925000166'), isFalse);
    });

    test('rejeita CNPJ com caractere fora de A-Z e 0-9', () {
      expect(ValidacoesUtils.isValidCnpj('6RPBZ3SG00014#'), isFalse);
    });
  });
}
