import 'package:flutter_bloc_template/data/local/enrollment_service.dart';
import 'package:flutter_bloc_template/domain/entity/course/category_entity.dart';
import 'package:flutter_bloc_template/domain/entity/course/course_entity.dart';
import 'package:flutter_bloc_template/domain/entity/course/lesson_entity.dart';
import 'package:flutter_bloc_template/domain/entity/course/mentor_entity.dart';
import 'package:flutter_bloc_template/domain/entity/course/review_entity.dart';

/// Katalog kursus bawaan aplikasi. Digabung dengan data dari API oleh
/// `CourseRepoImpl`, jadi kursus di sini tetap muncul walau server mati.
///
/// Untuk menambah kursus: tambahkan satu `_Seed` di [_seeds].
/// Id kursus otomatis berawalan `local-`.
abstract final class CourseCatalog {
  static const _idPrefix = 'local-';

  static bool isLocalId(String id) => id.startsWith(_idPrefix);

  // ---------------------------------------------------------------------------
  // Kategori & mentor
  // ---------------------------------------------------------------------------

  static const categoryNames = [
    'Programming',
    'Design',
    'Marketing',
    'Business',
    'Data Science'
  ];

  static List<CategoryEntity> get categories => categoryNames
      .map((n) => CategoryEntity(
          id: 'local-cat-${n.toLowerCase().replaceAll(' ', '-')}', name: n))
      .toList();

  static final Map<String, MentorEntity> _mentors = {
    'rina': _mentor(
      'rina',
      'Rina Kartika',
      'Senior Backend Engineer',
      'https://randomuser.me/api/portraits/women/44.jpg',
      'Rina memiliki 9 tahun pengalaman membangun sistem backend berskala besar '
          'untuk perusahaan teknologi di Jakarta. Ia percaya backend yang baik '
          'adalah backend yang sederhana dan mudah dirawat.',
      ['Node.js', 'PostgreSQL', 'System Design', 'Go'],
      rating: 4.9,
      students: 12400,
      courses: 8,
      years: 9,
      location: 'Jakarta, Indonesia',
      education: 'S1 Teknik Informatika, Institut Teknologi Bandung',
      languages: ['Indonesia', 'English'],
    ),
    'dimas': _mentor(
      'dimas',
      'Dimas Prasetyo',
      'Mobile Developer',
      'https://randomuser.me/api/portraits/men/32.jpg',
      'Dimas adalah mobile developer dengan 7 tahun pengalaman membangun '
          'aplikasi Flutter dan native yang digunakan jutaan pengguna. Ia aktif '
          'berbagi di komunitas Flutter Indonesia.',
      ['Flutter', 'Dart', 'Firebase', 'CI/CD'],
      rating: 4.8,
      students: 9800,
      courses: 7,
      years: 7,
      location: 'Bandung, Indonesia',
      education: 'S1 Ilmu Komputer, Universitas Indonesia',
      languages: ['Indonesia', 'English'],
    ),
    'nadia': _mentor(
      'nadia',
      'Nadia Putri',
      'Lead UI/UX Designer',
      'https://randomuser.me/api/portraits/women/68.jpg',
      'Nadia memimpin tim desain produk digital dan telah menangani 40+ proyek '
          'aplikasi dari fase riset hingga handoff. Fokusnya: desain yang '
          'fungsional dan mudah dipakai.',
      ['Figma', 'Design System', 'User Research', 'Prototyping'],
      rating: 4.9,
      students: 8600,
      courses: 5,
      years: 8,
      location: 'Yogyakarta, Indonesia',
      education: 'S1 Desain Komunikasi Visual, Institut Seni Indonesia',
      languages: ['Indonesia', 'English'],
    ),
    'bagas': _mentor(
      'bagas',
      'Bagas Wibowo',
      'Brand Designer',
      'https://randomuser.me/api/portraits/men/75.jpg',
      'Bagas membantu startup membangun identitas visual yang kuat. Karyanya '
          'pernah meraih penghargaan desain branding tingkat nasional.',
      ['Branding', 'Logo Design', 'Illustration', 'Typography'],
      rating: 4.7,
      students: 5400,
      courses: 4,
      years: 6,
      location: 'Surabaya, Indonesia',
      education: 'S1 Desain Produk, Institut Teknologi Sepuluh Nopember',
      languages: ['Indonesia'],
    ),
    'tika': _mentor(
      'tika',
      'Tika Maharani',
      'Digital Marketing Strategist',
      'https://randomuser.me/api/portraits/women/17.jpg',
      'Tika menangani strategi pemasaran digital untuk 50+ brand. Ahli dalam '
          'performance marketing dan pertumbuhan organik berbasis data.',
      ['Meta Ads', 'SEO', 'Google Analytics', 'Content Strategy'],
      rating: 4.8,
      students: 7200,
      courses: 6,
      years: 8,
      location: 'Jakarta, Indonesia',
      education: 'S1 Manajemen, Universitas Gadjah Mada',
      languages: ['Indonesia', 'English'],
    ),
    'fajar': _mentor(
      'fajar',
      'Fajar Nugroho',
      'Startup Founder',
      'https://randomuser.me/api/portraits/men/41.jpg',
      'Fajar mendirikan dua startup dan berpengalaman membangun bisnis dari '
          'nol hingga mendapatkan pendanaan. Ia gemar berbagi praktik nyata '
          'pada calon founder.',
      ['Business Model', 'Fundraising', 'Product Management'],
      rating: 4.8,
      students: 6800,
      courses: 5,
      years: 10,
      location: 'Jakarta, Indonesia',
      education: 'MBA, Prasetiya Mulya Business School',
      languages: ['Indonesia', 'English'],
    ),
    'laras': _mentor(
      'laras',
      'Laras Anggraini',
      'Data Scientist',
      'https://randomuser.me/api/portraits/women/26.jpg',
      'Laras berpengalaman 7 tahun di bidang data science untuk industri '
          'e-commerce dan fintech. Ia berspesialisasi dalam machine learning '
          'dan analisis prediktif.',
      ['Python', 'Machine Learning', 'SQL', 'Tableau'],
      rating: 4.9,
      students: 9100,
      courses: 7,
      years: 7,
      location: 'Bandung, Indonesia',
      education: 'S2 Statistika, Institut Teknologi Bandung',
      languages: ['Indonesia', 'English'],
    ),
    'yoga': _mentor(
      'yoga',
      'Yoga Saputra',
      'Cloud & DevOps Engineer',
      'https://randomuser.me/api/portraits/men/22.jpg',
      'Yoga membantu tim engineering menerapkan praktik DevOps dan cloud '
          'infrastructure yang andal. Sertifikasi AWS Solutions Architect.',
      ['AWS', 'Docker', 'Kubernetes', 'GitHub Actions'],
      rating: 4.7,
      students: 4700,
      courses: 4,
      years: 9,
      location: 'Semarang, Indonesia',
      education: 'S1 Teknik Komputer, Universitas Diponegoro',
      languages: ['Indonesia', 'English'],
    ),
  };

  static MentorEntity _mentor(
    String id,
    String name,
    String title,
    String avatar,
    String bio,
    List<String> specialties, {
    double rating = 4.8,
    int students = 5000,
    int courses = 6,
    int years = 8,
    String location = '',
    String education = '',
    List<String> languages = const [],
  }) =>
      MentorEntity(
        id: 'local-mentor-$id',
        name: name,
        title: title,
        avatarUrl: avatar,
        bio: bio,
        rating: rating,
        students: students,
        courses: courses,
        experienceYears: years,
        specialties: specialties,
        location: location,
        education: education,
        languages: languages,
      );

  static List<MentorEntity> get mentors => _mentors.values.toList();

  /// Profil tambahan untuk mentor dari API yang datanya hanya nama, jabatan,
  /// dan foto. Kuncinya nama mentor (huruf kecil).
  static const _apiMentorProfiles = <String,
      ({
    String bio,
    List<String> specialties,
    int students,
    int courses,
    int years,
    String location,
    String education,
    List<String> languages,
  })>{
    'andi pratama': (
      bio: 'Andi adalah Senior Flutter Developer yang telah membangun puluhan '
          'aplikasi mobile untuk startup dan perusahaan di Indonesia. Ia '
          'berfokus pada arsitektur aplikasi yang rapi, performa, dan '
          'integrasi Firebase, serta gemar membimbing pemula dari nol sampai '
          'mampu merilis aplikasi sendiri.',
      specialties: ['Flutter', 'Dart', 'Firebase', 'State Management'],
      students: 8200,
      courses: 5,
      years: 6,
      location: 'Jakarta, Indonesia',
      education: 'S1 Teknik Informatika, Universitas Gadjah Mada',
      languages: ['Indonesia', 'English'],
    ),
    'sari wulandari': (
      bio: 'Sari adalah UI/UX Designer dengan pengalaman merancang produk '
          'digital dari riset pengguna sampai prototype siap develop. Ia '
          'percaya desain yang baik harus enak dilihat sekaligus mudah '
          'dipakai, dan senang membagikan proses kerjanya lewat studi kasus '
          'nyata.',
      specialties: ['Figma', 'UI Design', 'User Research', 'Prototyping'],
      students: 6400,
      courses: 4,
      years: 5,
      location: 'Bandung, Indonesia',
      education: 'S1 Desain Komunikasi Visual, Institut Teknologi Bandung',
      languages: ['Indonesia', 'English'],
    ),
  };

  /// Melengkapi data mentor yang kosong (bio, keahlian, pendidikan, dll.)
  /// supaya sheet biodata tidak kosong. Mentor yang sudah punya bio
  /// dikembalikan apa adanya.
  static MentorEntity enrich(MentorEntity m) {
    if (m.bio.isNotEmpty) return m;
    final p = _apiMentorProfiles[m.name.trim().toLowerCase()];
    if (p == null) {
      return MentorEntity(
        id: m.id,
        name: m.name,
        title: m.title,
        avatarUrl: m.avatarUrl,
        bio: '${m.name} adalah ${m.title} berpengalaman yang aktif '
            'membimbing peserta belajar di platform ini, dengan fokus pada '
            'praktik nyata dan materi yang mudah diikuti.',
        rating: m.rating,
        students: m.students,
        courses: m.courses,
        experienceYears: m.experienceYears,
        specialties: m.specialties,
        location: m.location,
        education: m.education,
        languages: m.languages,
      );
    }
    return MentorEntity(
      id: m.id,
      name: m.name,
      title: m.title,
      avatarUrl: m.avatarUrl,
      bio: p.bio,
      rating: m.rating,
      students: p.students,
      courses: p.courses,
      experienceYears: p.years,
      specialties: p.specialties,
      location: p.location,
      education: p.education,
      languages: p.languages,
    );
  }

  // ---------------------------------------------------------------------------
  // Kursus
  // ---------------------------------------------------------------------------

  static List<CourseEntity> get courses => _seeds.map(_toCourse).toList();

  static CourseEntity? courseById(String id) {
    for (final seed in _seeds) {
      if ('$_idPrefix${seed.slug}' == id) return _toCourse(seed);
    }
    return null;
  }

  static List<LessonEntity>? lessonsFor(String courseId) {
    final seed = _seedById(courseId);
    if (seed == null) return null;
    return List<LessonEntity>.generate(seed.lessons.length, (i) {
      return LessonEntity(
        id: '${seed.slug}-l${i + 1}',
        title: seed.lessons[i],
        duration: 6 + ((i * 7 + seed.slug.length) % 15),
        videoUrl: EnrollmentService.sampleVideoUrl,
        isFree: i == 0,
      );
    });
  }

  static const _reviewers = [
    ('Andini Rahma', 'https://randomuser.me/api/portraits/women/12.jpg'),
    ('Budi Santoso', 'https://randomuser.me/api/portraits/men/36.jpg'),
    ('Citra Lestari', 'https://randomuser.me/api/portraits/women/33.jpg'),
    ('Dedi Kurniawan', 'https://randomuser.me/api/portraits/men/54.jpg'),
    ('Eka Puspita', 'https://randomuser.me/api/portraits/women/57.jpg'),
    ('Farhan Hidayat', 'https://randomuser.me/api/portraits/men/29.jpg'),
  ];

  static List<ReviewEntity>? reviewsFor(String courseId) {
    final seed = _seedById(courseId);
    if (seed == null) return null;
    final start = seed.slug.length % _reviewPool.length;
    return List<ReviewEntity>.generate(6, (i) {
      final text = _reviewPool[(start + i) % _reviewPool.length];
      final reviewer = _reviewers[(start + i) % _reviewers.length];
      return ReviewEntity(
        id: '${seed.slug}-r${i + 1}',
        courseId: courseId,
        userId: 'local-user-${i + 1}',
        rating: i == 4 ? 4.0 : (i == 5 ? 3.0 : 5.0),
        comment: text,
        createdAt: DateTime(2026, 10, 20 - i * 3).toIso8601String(),
        reviewerName: reviewer.$1,
        reviewerAvatar: reviewer.$2,
      );
    });
  }

  static _Seed? _seedById(String id) {
    for (final seed in _seeds) {
      if ('$_idPrefix${seed.slug}' == id) return seed;
    }
    return null;
  }

  static CourseEntity _toCourse(_Seed s) {
    return CourseEntity(
      id: '$_idPrefix${s.slug}',
      title: s.title,
      category: s.category,
      image: 'https://picsum.photos/seed/${s.slug}/640/420',
      price: s.price,
      originalPrice: s.originalPrice,
      rating: s.rating,
      reviewsCount: s.reviews,
      students: s.students,
      duration: s.hours,
      certificate: true,
      mentor: _mentors[s.mentor]!,
      tools: const [],
      about: s.about,
      isFavourite: false,
    );
  }

  static const _reviewPool = [
    'Materinya runtut dan mudah diikuti, cocok untuk pemula. Contoh kasusnya terasa dekat dengan kerjaan sehari-hari.',
    'Penjelasan mentor jelas banget. Setelah selesai saya langsung bisa praktik di proyek sendiri.',
    'Harga sebanding dengan isi kursusnya. Latihannya banyak dan bikin paham, bukan cuma nonton.',
    'Awalnya ragu, tapi ternyata kursusnya padat dan tidak bertele-tele. Rekomendasi buat yang mau mulai dari nol.',
    'Struktur pelajarannya rapi. Bagian studi kasus di akhir paling membantu buat portofolio.',
    'Mentornya sabar menjelaskan hal-hal dasar. Saya jadi lebih percaya diri.',
  ];

  static const List<_Seed> _seeds = [
    // --- Programming ---
    _Seed(
      slug: 'python-pemula',
      title: 'Python untuk Pemula: Dari Nol sampai Bisa',
      category: 'Programming',
      mentor: 'rina',
      price: 129000,
      originalPrice: 259000,
      rating: 4.8,
      reviews: 980,
      students: 5400,
      hours: 14,
      about:
          'Belajar dasar pemrograman dengan Python: variabel, fungsi, struktur data, sampai membuat proyek kecil pertamamu.',
      lessons: [
        'Pengenalan Python dan setup',
        'Variabel dan tipe data',
        'Percabangan dan perulangan',
        'List, tuple, dan dictionary',
        'Fungsi dan modul',
        'Membaca dan menulis file',
        'Proyek: aplikasi catatan keuangan',
      ],
    ),
    _Seed(
      slug: 'javascript-modern',
      title: 'JavaScript Modern (ES6+) untuk Web',
      category: 'Programming',
      mentor: 'dimas',
      price: 149000,
      originalPrice: 299000,
      rating: 4.7,
      reviews: 860,
      students: 4700,
      hours: 16,
      about:
          'Kuasai JavaScript modern: arrow function, async/await, modul, DOM, dan fetch API lewat proyek nyata.',
      lessons: [
        'Dasar JavaScript dan console',
        'Fungsi, scope, dan closure',
        'Array methods: map, filter, reduce',
        'Manipulasi DOM',
        'Promise dan async/await',
        'Mengambil data dengan fetch API',
        'Proyek: aplikasi cuaca',
      ],
    ),
    _Seed(
      slug: 'react-dari-dasar',
      title: 'React dari Dasar: Bangun Aplikasi Web Interaktif',
      category: 'Programming',
      mentor: 'dimas',
      price: 179000,
      originalPrice: 349000,
      rating: 4.8,
      reviews: 720,
      students: 3900,
      hours: 18,
      about:
          'Pahami komponen, state, props, dan hooks di React, lalu bangun aplikasi lengkap dengan routing.',
      lessons: [
        'Kenapa React dan cara setup',
        'Komponen dan JSX',
        'Props dan state',
        'useEffect dan data fetching',
        'Routing dengan React Router',
        'Manajemen state sederhana',
        'Proyek: dashboard produk',
      ],
    ),
    _Seed(
      slug: 'sql-database',
      title: 'SQL dan Desain Database untuk Pemula',
      category: 'Programming',
      mentor: 'rina',
      price: 119000,
      originalPrice: 239000,
      rating: 4.6,
      reviews: 610,
      students: 3300,
      hours: 10,
      about:
          'Belajar query SQL, join, agregasi, serta cara merancang tabel yang rapi untuk aplikasi nyata.',
      lessons: [
        'Apa itu database relasional',
        'SELECT, WHERE, dan ORDER BY',
        'JOIN antar tabel',
        'GROUP BY dan fungsi agregat',
        'Desain tabel dan relasi',
        'Indeks dan performa dasar',
      ],
    ),
    _Seed(
      slug: 'git-github',
      title: 'Git dan GitHub untuk Kolaborasi Tim',
      category: 'Programming',
      mentor: 'yoga',
      price: 89000,
      originalPrice: 179000,
      rating: 4.7,
      reviews: 540,
      students: 4100,
      hours: 6,
      about:
          'Kuasai alur kerja Git: commit, branch, merge, pull request, dan cara menyelesaikan konflik.',
      lessons: [
        'Konsep version control',
        'Commit dan riwayat perubahan',
        'Branch dan merge',
        'Remote dan GitHub',
        'Pull request dan code review',
        'Menyelesaikan merge conflict',
      ],
    ),
    _Seed(
      slug: 'docker-devops',
      title: 'Docker dan Dasar DevOps',
      category: 'Programming',
      mentor: 'yoga',
      price: 199000,
      originalPrice: 399000,
      rating: 4.7,
      reviews: 430,
      students: 2600,
      hours: 12,
      about:
          'Kemas aplikasi dengan Docker, jalankan banyak layanan dengan Compose, dan pahami dasar CI/CD.',
      lessons: [
        'Container vs virtual machine',
        'Image dan Dockerfile',
        'Volume dan network',
        'Docker Compose',
        'Dasar CI/CD dengan GitHub Actions',
        'Deploy ke server',
      ],
    ),

    // --- Design ---
    _Seed(
      slug: 'ui-ux-fundamental',
      title: 'UI/UX Design Fundamental dengan Figma',
      category: 'Design',
      mentor: 'nadia',
      price: 159000,
      originalPrice: 319000,
      rating: 4.9,
      reviews: 1120,
      students: 6200,
      hours: 15,
      about:
          'Dari riset pengguna, wireframe, sampai prototype interaktif di Figma, lengkap dengan studi kasus aplikasi mobile.',
      lessons: [
        'Dasar UI vs UX',
        'Riset pengguna dan persona',
        'Wireframe dan alur pengguna',
        'Tipografi, warna, dan grid',
        'Komponen dan auto layout di Figma',
        'Prototype dan uji kegunaan',
        'Proyek: desain aplikasi belajar',
      ],
    ),
    _Seed(
      slug: 'desain-grafis-canva',
      title: 'Desain Grafis Praktis dengan Canva',
      category: 'Design',
      mentor: 'bagas',
      price: 79000,
      originalPrice: 159000,
      rating: 4.6,
      reviews: 790,
      students: 5100,
      hours: 7,
      about:
          'Buat poster, feed Instagram, dan materi presentasi yang rapi tanpa perlu keahlian desain.',
      lessons: [
        'Prinsip dasar tata letak',
        'Memilih font dan warna',
        'Membuat konten media sosial',
        'Poster dan brosur',
        'Presentasi yang menarik',
      ],
    ),
    _Seed(
      slug: 'branding-logo',
      title: 'Branding dan Desain Logo untuk Bisnis Kecil',
      category: 'Design',
      mentor: 'bagas',
      price: 139000,
      originalPrice: 279000,
      rating: 4.7,
      reviews: 480,
      students: 2900,
      hours: 9,
      about:
          'Bangun identitas merek yang konsisten: logo, palet warna, tipografi, dan panduan brand.',
      lessons: [
        'Apa itu brand identity',
        'Riset kompetitor',
        'Sketsa dan konsep logo',
        'Palet warna dan tipografi',
        'Brand guideline',
        'Mockup dan presentasi ke klien',
      ],
    ),
    _Seed(
      slug: 'ilustrasi-digital',
      title: 'Ilustrasi Digital untuk Pemula',
      category: 'Design',
      mentor: 'nadia',
      price: 119000,
      originalPrice: 239000,
      rating: 4.5,
      reviews: 350,
      students: 2100,
      hours: 8,
      about:
          'Mulai menggambar digital: alat dasar, bentuk, pencahayaan, dan menyelesaikan karya pertamamu.',
      lessons: [
        'Mengenal tablet dan kuas digital',
        'Bentuk dasar dan proporsi',
        'Warna dan pencahayaan',
        'Karakter sederhana',
        'Menyelesaikan satu karya utuh',
      ],
    ),

    // --- Marketing ---
    _Seed(
      slug: 'digital-marketing-dasar',
      title: 'Digital Marketing Dasar: Dari Strategi sampai Eksekusi',
      category: 'Marketing',
      mentor: 'tika',
      price: 139000,
      originalPrice: 279000,
      rating: 4.7,
      reviews: 930,
      students: 5600,
      hours: 11,
      about:
          'Pahami funnel pemasaran, kanal digital, dan cara mengukur hasil kampanye dengan data.',
      lessons: [
        'Peta pemasaran digital',
        'Mengenal target audiens',
        'Funnel: awareness sampai konversi',
        'Memilih kanal yang tepat',
        'Menyusun anggaran dan target',
        'Mengukur hasil dengan metrik',
      ],
    ),
    _Seed(
      slug: 'seo-pemula',
      title: 'SEO untuk Pemula: Tampil di Halaman Pertama Google',
      category: 'Marketing',
      mentor: 'tika',
      price: 129000,
      originalPrice: 259000,
      rating: 4.6,
      reviews: 570,
      students: 3400,
      hours: 8,
      about:
          'Riset kata kunci, optimasi halaman, dan membangun tautan agar situsmu lebih mudah ditemukan.',
      lessons: [
        'Cara kerja mesin pencari',
        'Riset kata kunci',
        'Optimasi on-page',
        'Menulis konten yang dicari orang',
        'Backlink dan otoritas situs',
        'Memantau dengan Search Console',
      ],
    ),
    _Seed(
      slug: 'social-media-marketing',
      title: 'Social Media Marketing untuk UMKM',
      category: 'Marketing',
      mentor: 'tika',
      price: 99000,
      originalPrice: 199000,
      rating: 4.5,
      reviews: 690,
      students: 4300,
      hours: 7,
      about:
          'Rencanakan konten, bangun komunitas, dan jalankan iklan media sosial dengan anggaran kecil.',
      lessons: [
        'Menentukan tujuan akun bisnis',
        'Kalender dan ide konten',
        'Membuat konten video pendek',
        'Berinteraksi dengan komunitas',
        'Dasar iklan berbayar',
      ],
    ),
    _Seed(
      slug: 'copywriting-menjual',
      title: 'Copywriting yang Menjual',
      category: 'Marketing',
      mentor: 'fajar',
      price: 109000,
      originalPrice: 219000,
      rating: 4.6,
      reviews: 410,
      students: 2700,
      hours: 6,
      about:
          'Tulis judul, deskripsi produk, dan halaman penawaran yang membuat orang mau bertindak.',
      lessons: [
        'Prinsip persuasi dalam tulisan',
        'Menulis headline yang menarik',
        'Deskripsi produk yang jelas',
        'Struktur halaman penawaran',
        'Edit dan uji variasi tulisan',
      ],
    ),

    // --- Business ---
    _Seed(
      slug: 'memulai-bisnis-online',
      title: 'Memulai Bisnis Online dari Nol',
      category: 'Business',
      mentor: 'fajar',
      price: 149000,
      originalPrice: 299000,
      rating: 4.7,
      reviews: 840,
      students: 4800,
      hours: 10,
      about:
          'Validasi ide, pilih produk, siapkan toko online, dan dapatkan pelanggan pertamamu.',
      lessons: [
        'Mencari dan memvalidasi ide',
        'Riset pasar dan kompetitor',
        'Menentukan harga dan margin',
        'Membuka toko di marketplace',
        'Strategi pelanggan pertama',
        'Mengatur operasional harian',
      ],
    ),
    _Seed(
      slug: 'manajemen-keuangan-pribadi',
      title: 'Manajemen Keuangan Pribadi dan Dana Darurat',
      category: 'Business',
      mentor: 'fajar',
      price: 89000,
      originalPrice: 179000,
      rating: 4.8,
      reviews: 1050,
      students: 6800,
      hours: 5,
      about:
          'Atur penghasilan, buat anggaran bulanan, siapkan dana darurat, dan pahami dasar investasi.',
      lessons: [
        'Mengenal arus kas pribadi',
        'Menyusun anggaran bulanan',
        'Dana darurat: berapa dan di mana',
        'Mengelola utang dengan bijak',
        'Dasar investasi untuk pemula',
      ],
    ),
    _Seed(
      slug: 'public-speaking',
      title: 'Public Speaking dan Presentasi Percaya Diri',
      category: 'Business',
      mentor: 'tika',
      price: 99000,
      originalPrice: 199000,
      rating: 4.6,
      reviews: 520,
      students: 3500,
      hours: 6,
      about:
          'Kelola rasa gugup, susun alur bicara, dan sampaikan ide dengan jelas di depan banyak orang.',
      lessons: [
        'Mengatasi rasa gugup',
        'Menyusun alur presentasi',
        'Bahasa tubuh dan suara',
        'Bercerita dengan data',
        'Menjawab pertanyaan dengan tenang',
      ],
    ),

    // --- Data Science ---
    _Seed(
      slug: 'analisis-data-excel',
      title: 'Analisis Data dengan Excel untuk Pekerjaan',
      category: 'Data Science',
      mentor: 'laras',
      price: 99000,
      originalPrice: 199000,
      rating: 4.7,
      reviews: 880,
      students: 5900,
      hours: 8,
      about:
          'Rumus penting, pivot table, dan visualisasi untuk mengolah data kerja dengan cepat.',
      lessons: [
        'Merapikan data mentah',
        'Rumus: VLOOKUP, IF, SUMIFS',
        'Pivot table',
        'Grafik dan dashboard sederhana',
        'Otomatisasi tugas berulang',
      ],
    ),
    _Seed(
      slug: 'data-science-python',
      title: 'Data Science dengan Python: Pandas dan Visualisasi',
      category: 'Data Science',
      mentor: 'laras',
      price: 189000,
      originalPrice: 379000,
      rating: 4.8,
      reviews: 640,
      students: 3200,
      hours: 17,
      about:
          'Olah dan analisis data dengan Pandas, buat grafik dengan Matplotlib, dan ceritakan temuanmu.',
      lessons: [
        'Notebook dan alur kerja data',
        'Pandas: DataFrame dan seleksi data',
        'Membersihkan data',
        'Agregasi dan penggabungan tabel',
        'Visualisasi dengan Matplotlib',
        'Proyek: analisis penjualan toko',
      ],
    ),
    _Seed(
      slug: 'machine-learning-dasar',
      title: 'Machine Learning Dasar untuk Pemula',
      category: 'Data Science',
      mentor: 'laras',
      price: 219000,
      originalPrice: 439000,
      rating: 4.7,
      reviews: 390,
      students: 2300,
      hours: 15,
      about:
          'Pahami konsep regresi, klasifikasi, dan evaluasi model, lalu latih model pertamamu.',
      lessons: [
        'Apa itu machine learning',
        'Regresi linear',
        'Klasifikasi dan evaluasi model',
        'Overfitting dan validasi',
        'Memilih fitur',
        'Proyek: prediksi harga rumah',
      ],
    ),
  ];
}

class _Seed {
  const _Seed({
    required this.slug,
    required this.title,
    required this.category,
    required this.mentor,
    required this.price,
    required this.originalPrice,
    required this.rating,
    required this.reviews,
    required this.students,
    required this.hours,
    required this.about,
    required this.lessons,
  });

  final String slug;
  final String title;
  final String category;
  final String mentor;
  final int price;
  final int originalPrice;
  final double rating;
  final int reviews;
  final int students;
  final int hours;
  final String about;
  final List<String> lessons;
}
