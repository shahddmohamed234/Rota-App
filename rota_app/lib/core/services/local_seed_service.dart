import '../../features/auth/data/models/user_model.dart';
import '../../features/courses/data/models/course_model.dart';
import '../../features/courses/data/models/discussion_post_model.dart';
import '../../features/courses/data/models/note_model.dart';
import '../../features/objections/data/models/objection_model.dart';
import '../../features/profile/data/models/local_notification_model.dart';
import '../config/app_config.dart';
import '../enums/language_filter_status.dart';
import '../enums/note_file_type.dart';
import '../enums/objection_status.dart';
import '../error/exceptions.dart';
import 'hive_init_service.dart';
import 'local_perferences_service.dart';
import 'security_hash_service.dart';

/// Seeds realistic offline academic demo data into Hive on first application
/// launch so `.edu` authentication, full-text OCR search, course discussions,
/// Human-in-the-Loop OCR objections, and the Demo Account Switcher work
/// out of the box without any backend server.
class LocalSeedService {
  static const String _defaultDemoPassword = 'Rota2026!';
  static const String _demoUniversity = 'Istanbul Beykent University';

  final HiveInitService _hiveInitService;
  final LocalPreferencesService _preferencesService;
  final SecurityHashService _securityHashService;

  /// Creates a [LocalSeedService] backed by local Hive, preferences, and hashing services.
  const LocalSeedService({
    required this._hiveInitService,
    required this._preferencesService,
    required this._securityHashService,
  });

  /// Idempotently populates initial offline demo records into Hive.
  ///
  /// When [forceReseed] is `true`, clears all Hive boxes before seeding.
  Future<void> seedInitialDataIfNeeded({bool forceReseed = false}) async {
    if (!forceReseed &&
        _preferencesService.isDbSeeded &&
        _hiveInitService.usersBox.isNotEmpty) {
      return;
    }

    try {
      if (forceReseed) {
        await _hiveInitService.clearAllBoxes();
      }

      await _seedUsers();
      await _seedCourses();
      await _seedNotes();
      await _seedSavedNotes();
      await _seedDiscussions();
      await _seedObjections();
      await _seedNotifications();

      await _preferencesService.setDbSeeded(true);
    } on RotaAppException {
      rethrow;
    } catch (error) {
      throw LocalCacheException(
        'Failed to seed initial local database: $error',
      );
    }
  }

  Future<void> _seedUsers() async {
    final DateTime baseTime = DateTime.utc(2026, 10, 15, 9, 0);
    final List<UserModel> demoUsers = <UserModel>[
      UserModel(
        id: AppConfig.demoStudentAId,
        fullName: 'Salma Idrissi',
        email: 'student.a@rota.edu.tr',
        university: _demoUniversity,
        department: 'Software Engineering',
        semester: 5,
        studentNumber: '2203021094',
        createdAt: baseTime,
        passwordHash: _securityHashService.hashPassword(
          email: 'student.a@rota.edu.tr',
          plainPassword: _defaultDemoPassword,
        ),
      ),
      UserModel(
        id: AppConfig.demoStudentBId,
        fullName: 'Shahd Ragab',
        email: 'student.b@rota.edu.tr',
        university: _demoUniversity,
        department: 'Computer Engineering',
        semester: 5,
        studentNumber: '2303021122',
        createdAt: baseTime.add(const Duration(hours: 2)),
        passwordHash: _securityHashService.hashPassword(
          email: 'student.b@rota.edu.tr',
          plainPassword: _defaultDemoPassword,
        ),
      ),
      UserModel(
        id: 'user_student_c',
        fullName: 'Aziz Krouna',
        email: 'aziz.krouna@beykent.edu.tr',
        university: _demoUniversity,
        department: 'Computer Engineering',
        semester: 5,
        studentNumber: '2303021109',
        createdAt: baseTime.add(const Duration(hours: 4)),
        passwordHash: _securityHashService.hashPassword(
          email: 'aziz.krouna@beykent.edu.tr',
          plainPassword: _defaultDemoPassword,
        ),
      ),
    ];

    for (final UserModel user in demoUsers) {
      await _hiveInitService.usersBox.put(user.id, user.toMap());
    }
  }

  Future<void> _seedCourses() async {
    final DateTime baseTime = DateTime.utc(2026, 11, 20, 12, 0);
    final List<CourseModel> demoCourses = <CourseModel>[
      CourseModel(
        id: 'course_comp301',
        code: 'COMP301',
        title: 'Clean Architecture & Mobile Systems',
        department: 'Software Engineering',
        instructorName: 'Dr. Emre Yilmaz',
        semester: 5,
        summaryDescription:
            'Covers layered Clean Architecture, dependency inversion, BLoC/Cubit state management, and offline-first mobile persistence.',
        keyTopics: const <String>[
          'Clean Architecture Layers',
          'BLoC & Cubit State Flow',
          'Offline-First Hive Storage',
          'On-Device ML Pipelines',
        ],
        notesCount: 2,
        discussionsCount: 1,
        updatedAt: baseTime,
      ),
      CourseModel(
        id: 'course_comp302',
        code: 'COMP302',
        title: 'Operating Systems',
        department: 'Computer Engineering',
        instructorName: 'Prof. Dr. Deniz Kaya',
        semester: 5,
        summaryDescription:
            'Explores process scheduling, threads, synchronization primitives, deadlocks, virtual memory paging, and file system internals.',
        keyTopics: const <String>[
          'Process Scheduling',
          'Semaphores & Mutex Locks',
          'Deadlock Prevention',
          'Virtual Memory & Paging',
        ],
        notesCount: 1,
        discussionsCount: 1,
        updatedAt: baseTime.subtract(const Duration(days: 1)),
      ),
      CourseModel(
        id: 'course_comp305',
        code: 'COMP305',
        title: 'Artificial Intelligence & Machine Learning',
        department: 'Computer Engineering',
        instructorName: 'Assoc. Prof. Leyla Demir',
        semester: 5,
        summaryDescription:
            'Introduces supervised learning, neural networks, backpropagation, gradient descent optimization, and on-device computer vision.',
        keyTopics: const <String>[
          'Linear & Logistic Regression',
          'Neural Networks & Backpropagation',
          'Gradient Descent Optimization',
          'On-Device OCR & NLP',
        ],
        notesCount: 2,
        discussionsCount: 1,
        updatedAt: baseTime.add(const Duration(hours: 6)),
      ),
      CourseModel(
        id: 'course_math204',
        code: 'MATH204',
        title: 'Linear Algebra for Computing',
        department: 'Mathematics',
        instructorName: 'Dr. Murat Arslan',
        semester: 4,
        summaryDescription:
            'Focuses on vector spaces, matrix transformations, eigenvalues, singular value decomposition, and orthogonality.',
        keyTopics: const <String>[
          'Matrix Factorization',
          'Eigenvalues & Eigenvectors',
          'Orthogonal Projections',
          'Singular Value Decomposition',
        ],
        notesCount: 1,
        discussionsCount: 0,
        updatedAt: baseTime.subtract(const Duration(days: 3)),
      ),
    ];

    for (final CourseModel course in demoCourses) {
      await _hiveInitService.coursesBox.put(course.id, course.toMap());
    }
  }

  Future<void> _seedNotes() async {
    final DateTime baseTime = DateTime.utc(2026, 11, 21, 14, 30);
    final List<NoteModel> demoNotes = <NoteModel>[
      NoteModel(
        id: 'note_comp305_01',
        courseId: 'course_comp305',
        courseCode: 'COMP305',
        title: 'Neural Networks & Backpropagation Lecture',
        weekLabel: 'Week 6',
        ownerId: AppConfig.demoStudentAId,
        ownerName: 'Salma Idrissi',
        ownerEmail: 'student.a@rota.edu.tr',
        fileType: NoteFileType.handwrittenImage,
        originalFileName: 'comp305_week6_backprop.jpg',
        originalFilePath: 'assets/images/demo_comp305_week6.jpg',
        renderedImagePaths: const <String>[
          'assets/images/demo_comp305_week6.jpg',
        ],
        fileSizeBytes: 1843200,
        ocrText:
            'Week 6: Training Multi-Layer Perceptrons.\n\n'
            'During the forward pass, each hidden layer computes a linear combination of weights and inputs followed by a non-linear activation function such as ReLU or Sigmoid.\n\n'
            'During the backward pass, the chain rule propagates loss sensitivity from the output layer to earlier weights using backpropogation gradients so stochastic gradient descent can minimize cross-entropy loss.',
        detectedLanguageCode: AppConfig.requiredLanguageCode,
        languageConfidence: 0.98,
        languageStatus: LanguageFilterStatus.validEnglish,
        appliedObjectionPatchesCount: 0,
        createdAt: baseTime,
        updatedAt: baseTime,
      ),
      NoteModel(
        id: 'note_comp305_02',
        courseId: 'course_comp305',
        courseCode: 'COMP305',
        title: 'Decision Trees & Entropy Pruning',
        weekLabel: 'Week 4',
        ownerId: AppConfig.demoStudentBId,
        ownerName: 'Shahd Ragab',
        ownerEmail: 'student.b@rota.edu.tr',
        fileType: NoteFileType.pdfDocument,
        originalFileName: 'comp305_decision_trees.pdf',
        originalFilePath: 'assets/images/demo_comp305_trees.pdf',
        renderedImagePaths: const <String>[
          'assets/images/demo_comp305_trees_p1.png',
          'assets/images/demo_comp305_trees_p2.png',
        ],
        fileSizeBytes: 3145728,
        ocrText:
            'Week 4: Decision Tree Induction.\n\n'
            'Information gain measures the reduction in Shannon entropy after partitioning training samples on a candidate attribute. Post-pruning removes branches with low validation accuracy to prevent overfitting.',
        detectedLanguageCode: AppConfig.requiredLanguageCode,
        languageConfidence: 0.97,
        languageStatus: LanguageFilterStatus.validEnglish,
        appliedObjectionPatchesCount: 0,
        createdAt: baseTime.subtract(const Duration(days: 2)),
        updatedAt: baseTime.subtract(const Duration(days: 2)),
      ),
      NoteModel(
        id: 'note_comp301_01',
        courseId: 'course_comp301',
        courseCode: 'COMP301',
        title: 'Clean Architecture Dependency Rule',
        weekLabel: 'Week 3',
        ownerId: AppConfig.demoStudentAId,
        ownerName: 'Salma Idrissi',
        ownerEmail: 'student.a@rota.edu.tr',
        fileType: NoteFileType.pdfDocument,
        originalFileName: 'comp301_clean_arch.pdf',
        originalFilePath: 'assets/images/demo_comp301_clean_arch.pdf',
        renderedImagePaths: const <String>[
          'assets/images/demo_comp301_clean_arch_p1.png',
        ],
        fileSizeBytes: 2457600,
        ocrText:
            'Week 3: Clean Architecture Boundaries.\n\n'
            'Source code dependencies must point strictly inward toward Domain Entities and UseCases. Repositories define abstract contracts in the Domain layer and implement dependency inversion inside the Data layer.',
        detectedLanguageCode: AppConfig.requiredLanguageCode,
        languageConfidence: 0.99,
        languageStatus: LanguageFilterStatus.validEnglish,
        appliedObjectionPatchesCount: 1,
        createdAt: baseTime.subtract(const Duration(days: 3)),
        updatedAt: baseTime.subtract(const Duration(days: 1)),
      ),
      NoteModel(
        id: 'note_comp301_02',
        courseId: 'course_comp301',
        courseCode: 'COMP301',
        title: 'BLoC & Cubit State Transitions',
        weekLabel: 'Week 5',
        ownerId: 'user_student_c',
        ownerName: 'Aziz Krouna',
        ownerEmail: 'aziz.krouna@beykent.edu.tr',
        fileType: NoteFileType.handwrittenImage,
        originalFileName: 'comp301_cubit_states.png',
        originalFilePath: 'assets/images/demo_comp301_cubit.png',
        renderedImagePaths: const <String>[
          'assets/images/demo_comp301_cubit.png',
        ],
        fileSizeBytes: 1536000,
        ocrText:
            'Week 5: Deterministic State Management.\n\n'
            'Each Cubit emits immutable Equatable state classes so BlocBuilder rebuilds only affected widgets and unit tests can verify exact state transition sequences.',
        detectedLanguageCode: AppConfig.requiredLanguageCode,
        languageConfidence: 0.96,
        languageStatus: LanguageFilterStatus.validEnglish,
        appliedObjectionPatchesCount: 0,
        createdAt: baseTime.subtract(const Duration(days: 1)),
        updatedAt: baseTime.subtract(const Duration(days: 1)),
      ),
      NoteModel(
        id: 'note_comp302_01',
        courseId: 'course_comp302',
        courseCode: 'COMP302',
        title: 'Concurrency, Semaphores & Deadlocks',
        weekLabel: 'Week 7',
        ownerId: AppConfig.demoStudentBId,
        ownerName: 'Shahd Ragab',
        ownerEmail: 'student.b@rota.edu.tr',
        fileType: NoteFileType.handwrittenImage,
        originalFileName: 'comp302_semaphores.jpg',
        originalFilePath: 'assets/images/demo_comp302_semaphores.jpg',
        renderedImagePaths: const <String>[
          'assets/images/demo_comp302_semaphores.jpg',
        ],
        fileSizeBytes: 1966080,
        ocrText:
            'Week 7: Critical Section Synchronization.\n\n'
            'To avoid race conditions when multiple threads access shared memory, a counting semaphor mutex lock coordinates wait and signal operations while preserving mutual exclusion.',
        detectedLanguageCode: AppConfig.requiredLanguageCode,
        languageConfidence: 0.95,
        languageStatus: LanguageFilterStatus.validEnglish,
        appliedObjectionPatchesCount: 0,
        createdAt: baseTime.subtract(const Duration(hours: 12)),
        updatedAt: baseTime.subtract(const Duration(hours: 12)),
      ),
      NoteModel(
        id: 'note_math204_01',
        courseId: 'course_math204',
        courseCode: 'MATH204',
        title: 'Eigenvalues & Diagonalization Notes',
        weekLabel: 'Week 5',
        ownerId: 'user_student_c',
        ownerName: 'Aziz Krouna',
        ownerEmail: 'aziz.krouna@beykent.edu.tr',
        fileType: NoteFileType.pdfDocument,
        originalFileName: 'math204_eigenvalues.pdf',
        originalFilePath: 'assets/images/demo_math204_eigen.pdf',
        renderedImagePaths: const <String>[
          'assets/images/demo_math204_eigen_p1.png',
        ],
        fileSizeBytes: 2097152,
        ocrText:
            'Week 5: Characteristic Polynomial & Eigenvalues.\n\n'
            'A scalar lambda is an eigenvalue of square matrix A if the determinant of A minus lambda I equals zero, yielding non-zero eigenvectors spanning the eigenspace.',
        detectedLanguageCode: AppConfig.requiredLanguageCode,
        languageConfidence: 0.97,
        languageStatus: LanguageFilterStatus.validEnglish,
        appliedObjectionPatchesCount: 0,
        createdAt: baseTime.subtract(const Duration(days: 4)),
        updatedAt: baseTime.subtract(const Duration(days: 4)),
      ),
    ];

    for (final NoteModel note in demoNotes) {
      await _hiveInitService.notesBox.put(note.id, note.toMap());
    }
  }

  Future<void> _seedSavedNotes() async {
    await _hiveInitService.savedNotesBox.put(
      AppConfig.demoStudentAId,
      <String>['note_comp301_01', 'note_comp305_02'],
    );
    await _hiveInitService.savedNotesBox.put(
      AppConfig.demoStudentBId,
      <String>['note_comp305_01', 'note_math204_01'],
    );
  }

  Future<void> _seedDiscussions() async {
    final DateTime baseTime = DateTime.utc(2026, 11, 22, 16, 0);
    final List<DiscussionPostModel> demoPosts = <DiscussionPostModel>[
      DiscussionPostModel(
        id: 'disc_001',
        courseId: 'course_comp305',
        authorId: AppConfig.demoStudentBId,
        authorName: 'Shahd Ragab',
        authorEmail: 'student.b@rota.edu.tr',
        content:
            'Quick heads-up: I submitted an OCR spelling objection on Week 6 Backpropagation notes so search indexing finds it cleanly.',
        createdAt: baseTime,
      ),
      DiscussionPostModel(
        id: 'disc_002',
        courseId: 'course_comp301',
        authorId: AppConfig.demoStudentAId,
        authorName: 'Salma Idrissi',
        authorEmail: 'student.a@rota.edu.tr',
        content:
            'Does the midterm cover Repository implementation mapping or only Domain UseCases?',
        createdAt: baseTime.subtract(const Duration(hours: 8)),
      ),
      DiscussionPostModel(
        id: 'disc_003',
        courseId: 'course_comp302',
        authorId: 'user_student_c',
        authorName: 'Aziz Krouna',
        authorEmail: 'aziz.krouna@beykent.edu.tr',
        content:
            'Check Week 7 notes for the Banker algorithm deadlock avoidance example before Friday lab.',
        createdAt: baseTime.subtract(const Duration(days: 1)),
      ),
    ];

    for (final DiscussionPostModel post in demoPosts) {
      await _hiveInitService.discussionsBox.put(post.id, post.toMap());
    }
  }

  Future<void> _seedObjections() async {
    final DateTime baseTime = DateTime.utc(2026, 11, 23, 11, 0);
    final List<ObjectionModel> demoObjections = <ObjectionModel>[
      ObjectionModel(
        id: 'obj_001',
        noteId: 'note_comp305_01',
        noteTitle: 'Neural Networks & Backpropagation Lecture',
        courseId: 'course_comp305',
        courseCode: 'COMP305',
        noteOwnerId: AppConfig.demoStudentAId,
        noteOwnerName: 'Salma Idrissi',
        submitterId: AppConfig.demoStudentBId,
        submitterName: 'Shahd Ragab',
        submitterEmail: 'student.b@rota.edu.tr',
        erroneousSnippet: 'backpropogation gradients',
        proposedCorrection: 'backpropagation gradients',
        explanation:
            'OCR misread the second "a" as an "o" in backpropagation; searching the corrected term misses this section until patched.',
        status: ObjectionStatus.inReview,
        createdAt: baseTime,
      ),
      ObjectionModel(
        id: 'obj_002',
        noteId: 'note_comp302_01',
        noteTitle: 'Concurrency, Semaphores & Deadlocks',
        courseId: 'course_comp302',
        courseCode: 'COMP302',
        noteOwnerId: AppConfig.demoStudentBId,
        noteOwnerName: 'Shahd Ragab',
        submitterId: AppConfig.demoStudentAId,
        submitterName: 'Salma Idrissi',
        submitterEmail: 'student.a@rota.edu.tr',
        erroneousSnippet: 'semaphor mutex lock',
        proposedCorrection: 'semaphore mutex lock',
        explanation: null,
        status: ObjectionStatus.inReview,
        createdAt: baseTime.subtract(const Duration(hours: 3)),
      ),
      ObjectionModel(
        id: 'obj_003',
        noteId: 'note_comp301_01',
        noteTitle: 'Clean Architecture Dependency Rule',
        courseId: 'course_comp301',
        courseCode: 'COMP301',
        noteOwnerId: AppConfig.demoStudentAId,
        noteOwnerName: 'Salma Idrissi',
        submitterId: AppConfig.demoStudentBId,
        submitterName: 'Shahd Ragab',
        submitterEmail: 'student.b@rota.edu.tr',
        erroneousSnippet: 'dependancy inversion',
        proposedCorrection: 'dependency inversion',
        explanation:
            'Handwritten "e" in "dependency" was scanned as an "a" during OCR extraction.',
        status: ObjectionStatus.resolved,
        ownerReviewComment:
            'Approved fix — OCR misread the handwritten e as an a.',
        createdAt: baseTime.subtract(const Duration(days: 2)),
        reviewedAt: baseTime.subtract(const Duration(days: 1)),
      ),
    ];

    for (final ObjectionModel objection in demoObjections) {
      await _hiveInitService.objectionsBox.put(objection.id, objection.toMap());
    }
  }

  Future<void> _seedNotifications() async {
    final DateTime baseTime = DateTime.utc(2026, 11, 23, 11, 5);
    final List<LocalNotificationModel> demoNotifications =
        <LocalNotificationModel>[
          LocalNotificationModel(
            id: 'notif_001',
            recipientUserId: AppConfig.demoStudentAId,
            title: 'New OCR Objection on COMP305',
            body:
                'Shahd Ragab suggested replacing "backpropogation gradients" with "backpropagation gradients".',
            relatedNoteId: 'note_comp305_01',
            relatedObjectionId: 'obj_001',
            isRead: false,
            createdAt: baseTime,
          ),
          LocalNotificationModel(
            id: 'notif_002',
            recipientUserId: AppConfig.demoStudentBId,
            title: 'New OCR Objection on COMP302',
            body:
                'Salma Idrissi suggested replacing "semaphor mutex lock" with "semaphore mutex lock".',
            relatedNoteId: 'note_comp302_01',
            relatedObjectionId: 'obj_002',
            isRead: false,
            createdAt: baseTime.subtract(const Duration(hours: 3)),
          ),
          LocalNotificationModel(
            id: 'notif_003',
            recipientUserId: AppConfig.demoStudentBId,
            title: 'OCR Objection Approved',
            body:
                'Salma Idrissi approved your correction on "Clean Architecture Dependency Rule".',
            relatedNoteId: 'note_comp301_01',
            relatedObjectionId: 'obj_003',
            isRead: true,
            createdAt: baseTime.subtract(const Duration(days: 1)),
          ),
        ];

    for (final LocalNotificationModel notification in demoNotifications) {
      await _hiveInitService.notificationsBox.put(
        notification.id,
        notification.toMap(),
      );
    }
  }
}
