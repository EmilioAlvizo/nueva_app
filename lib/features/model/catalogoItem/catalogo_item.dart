// lib/features/animales/model/catalogoItem/catalogo_item.dart

/// Item simple de un catálogo (id + nombre). Reutilizable para
/// `cat_proposito_animal`, `cat_tipo_adquisicion`, etc.
class CatalogoItem {
  final String id;
  final String nombre;
  final String? calculationCode;
  final bool? generatesIncome;

  const CatalogoItem({
    required this.id,
    required this.nombre,
    this.calculationCode,
    this.generatesIncome,
  });

  factory CatalogoItem.fromJson(Map<String, dynamic> json) {
    return CatalogoItem(
      id: json['id'] as String,
      nombre: json['nombre'] as String,
      calculationCode: json['codigo_calculo'] as String?,
      generatesIncome: json['genera_ingreso'] as bool?,
    );
  }
}
