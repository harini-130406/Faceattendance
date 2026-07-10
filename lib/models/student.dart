class Student {
  const Student({
    required this.studentId,
    required this.name,
    required this.regNo,
    required this.department,
    required this.section,
    this.email,
    this.password,
    this.phone,
    this.imageUrl,
    this.imagePath,
    this.imageBase64,
    this.faceEmbedding,
  });

  final String studentId;
  final String name;
  final String regNo;
  final String department;
  final String section;
  final String? email;
  final String? password;
  final String? phone;
  final String? imageUrl;
  final String? imagePath;
  final String? imageBase64;
  final List<double>? faceEmbedding;

  Map<String, dynamic> toJson() {
    return {
      'studentId': studentId,
      'name': name,
      'regNo': regNo,
      'department': department,
      'section': section,
      'email': email,
      'password': password,
      'phone': phone,
      'imageUrl': imageUrl,
      'imagePath': imagePath,
      'imageBase64': imageBase64,
      'faceEmbedding': faceEmbedding,
    };
  }

  factory Student.fromJson(Map<String, dynamic> json) {
    return Student(
      studentId: json['studentId'] as String? ?? '',
      name: json['name'] as String? ?? '',
      regNo: json['regNo'] as String? ?? '',
      department: json['department'] as String? ?? '',
      section: json['section'] as String? ?? '',
      email: json['email'] as String?,
      password: json['password'] as String?,
      phone: json['phone'] as String?,
      imageUrl: json['imageUrl'] as String?,
      imagePath: json['imagePath'] as String?,
      imageBase64: json['imageBase64'] as String?,
      faceEmbedding: json['faceEmbedding'] != null
          ? List<double>.from(json['faceEmbedding'])
          : null,
    );
  }
}
