/// Model data satu foto dokumentasi lapangan.
class FotoDokumentasi {
  final String id;
  final String pathFoto;
  final String? pathPermanen;
  final String judul;
  final String keterangan;
  final DateTime waktuAmbil;

  const FotoDokumentasi({
    required this.id,
    required this.pathFoto,
    this.pathPermanen,
    required this.judul,
    this.keterangan = '',
    required this.waktuAmbil,
  });

  /// Path yang ditampilkan UI: utamakan berkas permanen.
  String get pathTampil => pathPermanen ?? pathFoto;

  factory FotoDokumentasi.dariPath(String pathFoto, {String? judul, String keterangan = ''}) {
    final sekarang = DateTime.now();
    final id = sekarang.microsecondsSinceEpoch.toString();
    return FotoDokumentasi(
      id: id,
      pathFoto: pathFoto,
      judul: judul ?? 'Foto ${sekarang.day}-${sekarang.month}-${sekarang.year}',
      keterangan: keterangan,
      waktuAmbil: sekarang,
    );
  }

  FotoDokumentasi copyWith({
    String? pathPermanen,
    String? judul,
    String? keterangan,
  }) {
    return FotoDokumentasi(
      id: id,
      pathFoto: pathFoto,
      pathPermanen: pathPermanen ?? this.pathPermanen,
      judul: judul ?? this.judul,
      keterangan: keterangan ?? this.keterangan,
      waktuAmbil: waktuAmbil,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'pathFoto': pathFoto,
        'pathPermanen': pathPermanen,
        'judul': judul,
        'keterangan': keterangan,
        'waktuAmbil': waktuAmbil.toIso8601String(),
      };

  factory FotoDokumentasi.fromJson(Map<String, dynamic> json) {
    return FotoDokumentasi(
      id: json['id'] as String,
      pathFoto: json['pathFoto'] as String,
      pathPermanen: json['pathPermanen'] as String?,
      judul: json['judul'] as String,
      keterangan: (json['keterangan'] as String?) ?? '',
      waktuAmbil: DateTime.parse(json['waktuAmbil'] as String),
    );
  }
}
