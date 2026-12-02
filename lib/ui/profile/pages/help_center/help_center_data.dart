/// Satu pertanyaan umum beserta jawabannya.
class FaqItem {
  const FaqItem(
      {required this.category, required this.question, required this.answer});

  final String category;
  final String question;
  final String answer;
}

const faqCategories = ['Account', 'Courses', 'Payments', 'Technical'];

const faqItems = <FaqItem>[
  // --- Account ---
  FaqItem(
    category: 'Account',
    question: 'How do I create an account?',
    answer:
        'Open the app and tap Sign up. Enter your name, email, and a password, accept the terms, then tap Sign up. '
        'You can also continue with your Google account.',
  ),
  FaqItem(
    category: 'Account',
    question: 'I forgot my password. What should I do?',
    answer:
        'On the login screen tap "Forgot the password?" and enter your email. We will send a reset link to that address. '
        'If you do not see it, check your spam folder.',
  ),
  FaqItem(
    category: 'Account',
    question: 'How do I change my password?',
    answer:
        'Go to Profile > Security > Change password. You need to enter your current password first. '
        'If you signed in with Google, your password is managed by your Google account.',
  ),
  FaqItem(
    category: 'Account',
    question: 'How do I verify my email?',
    answer:
        'Go to Profile > Security. Under Email verification tap Send email, open the link we send you, '
        'then come back and tap "I have verified".',
  ),
  FaqItem(
    category: 'Account',
    question: 'How do I delete my account?',
    answer:
        'Go to Profile > Security > Delete account and confirm. This permanently deletes your account and your '
        'learning progress, and it cannot be undone.',
  ),

  // --- Courses ---
  FaqItem(
    category: 'Courses',
    question: 'How do I enroll in a course?',
    answer:
        'Open any course from Home and tap the Enroll button at the bottom of the course page. '
        'The course then appears in the My Course tab.',
  ),
  FaqItem(
    category: 'Courses',
    question: 'How is my progress tracked?',
    answer:
        'A lesson is marked as done when you finish watching it. Your progress is shown as a percentage in My Course. '
        'When every lesson is done, the course moves to the Completed tab.',
  ),
  FaqItem(
    category: 'Courses',
    question: 'What is the learning streak?',
    answer:
        'The streak counts how many days in a row you finished at least one lesson. '
        'It stays alive if you learned yesterday, so you still have all of today to keep it going.',
  ),
  FaqItem(
    category: 'Courses',
    question: 'Can I learn without an internet connection?',
    answer:
        'Not yet. Lessons are streamed, so you need an internet connection to watch them.',
  ),

  // --- Payments ---
  FaqItem(
    category: 'Payments',
    question: 'How do I add a payment method?',
    answer:
        'Go to Profile > Payment and tap "Add new payment method". You can add a card or an e-wallet. '
        'We only keep the card brand and the last 4 digits.',
  ),
  FaqItem(
    category: 'Payments',
    question: 'Where can I find my receipts?',
    answer:
        'Open the Transaction tab and tap a course to see its E-Receipt. You can copy the order ID from there.',
  ),

  // --- Technical ---
  FaqItem(
    category: 'Technical',
    question: 'The courses are not loading. What can I do?',
    answer:
        'Check your internet connection and reopen the app. If the problem continues, '
        'contact support from the Contact us tab.',
  ),
  FaqItem(
    category: 'Technical',
    question: 'How do I switch to dark mode?',
    answer:
        'Go to Profile > Appearance and choose Light, Dark, or System default.',
  ),
  FaqItem(
    category: 'Technical',
    question: 'How do I change the app language?',
    answer: 'Go to Profile > Language and pick the language you want.',
  ),
];
