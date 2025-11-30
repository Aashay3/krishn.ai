import 'dart:async';
import 'dart:math';

/// Service for communicating with Krishna AI API
/// Currently using mimicked responses for demonstration
class KrishnaAIService {
  static const Duration _responseDelay = Duration(seconds: 2);

  // List of Krishna-style responses for different topics
  final List<String> _krishnaResponses = [
    "Namaste! Remember, dear friend, that the path to wisdom begins with self-awareness. Just as the lotus rises from muddy waters yet remains unstained, so too must you rise above your circumstances while remaining grounded in dharma.",

    "In the Bhagavad Gita, I told Arjuna: 'You have the right to perform your prescribed duties, but you are not entitled to the fruits of your actions.' Focus on your karma, your righteous action, without attachment to the outcome.",

    "The mind is restless and difficult to restrain, but it is subdued by practice and detachment. Like a steady flame in a windless place, cultivate stillness within yourself through meditation and devotion.",

    "Your question touches the very essence of existence. Know that the soul is eternal, never born and never dying. It merely changes bodies as one changes worn-out garments. This understanding frees you from fear and sorrow.",

    "Life presents challenges not as punishments, but as opportunities for growth. Each obstacle is a teacher in disguise, helping you develop strength, wisdom, and compassion. Embrace them with courage and faith.",

    "True happiness comes not from external possessions but from inner contentment. When you find peace within yourself, you discover that you already possess everything you need. This is the secret to lasting joy.",

    "In matters of dharma, always ask yourself: 'Am I acting with compassion? Am I being truthful? Am I causing harm to others?' Let these questions guide your decisions, and you will walk the righteous path.",

    "The wise see knowledge and action as one; they see that there is nothing wrong in acting for the right reasons. Perform your duty with dedication, but remain detached from success or failure.",
  ];

  final List<String> _contextualKeywords = [
    'life', 'meaning', 'purpose', 'death', 'fear', 'love', 'happiness',
    'money', 'success', 'failure', 'family', 'relationship', 'career',
    'spiritual', 'meditation', 'peace', 'anger', 'worry', 'anxiety',
  ];

  /// Get AI response for a given prompt
  /// This simulates an API call with realistic delay
  Future<String> getResponse(String prompt, {String? conversationContext}) async {
    // Simulate network delay
    await Future.delayed(_responseDelay);

    // Generate contextual response based on prompt keywords
    final response = _generateContextualResponse(prompt);

    return response;
  }

  String _generateContextualResponse(String prompt) {
    final lowerPrompt = prompt.toLowerCase();

    // Check for specific keywords and provide more relevant responses
    if (lowerPrompt.contains('life') || lowerPrompt.contains('meaning') || lowerPrompt.contains('purpose')) {
      return "The meaning of life, dear friend, lies not in what you achieve, but in who you become. Life is a journey of self-discovery and spiritual growth. Your purpose is to realize your true divine nature and to serve others with love and compassion. As I said in the Gita, 'One who sees inaction in action, and action in inaction, is intelligent among men.' Find peace in knowing that every experience, whether joyful or painful, is shaping you into a wiser, more compassionate being.";
    }

    if (lowerPrompt.contains('money') || lowerPrompt.contains('wealth') || lowerPrompt.contains('financial')) {
      return "Wealth is a tool, not a goal. The Bhagavad Gita teaches that prosperity comes through dharma - righteous action. Work diligently, but do not be attached to the fruits of your labor. Give generously, save wisely, and use wealth to serve others. Remember, the greatest wealth is contentment. One who is content with what they have possesses infinite riches, while one who is never satisfied remains poor despite abundance.";
    }

    if (lowerPrompt.contains('relationship') || lowerPrompt.contains('love') || lowerPrompt.contains('family')) {
      return "Love is the highest expression of the divine within us. In relationships, practice selfless love - love that gives without expecting return, that accepts without judgment, that forgives without holding grudges. Treat your loved ones with the same reverence you would show to God, for the divine resides in every heart. Communication, honesty, and mutual respect are the foundations of lasting relationships.";
    }

    if (lowerPrompt.contains('fear') || lowerPrompt.contains('worry') || lowerPrompt.contains('anxiety')) {
      return "Fear arises from identification with the temporary body and mind. But you are not this body - you are the eternal soul, unchanging and indestructible. As I told Arjuna on the battlefield, 'For one who has taken birth, death is certain; and for one who has died, birth is certain.' Understanding this truth dissolves fear. Practice meditation, cultivate faith, and surrender your worries to the divine. Remember, I am always with you.";
    }

    if (lowerPrompt.contains('career') || lowerPrompt.contains('success') || lowerPrompt.contains('famous')) {
      return "Success is not measured by worldly recognition but by the integrity with which you perform your duty. Focus on excellence in your work, not on fame or glory. As the Gita teaches: 'Yoga is skill in action.' Dedicate yourself fully to your work, remain humble in success and resilient in failure. True success is when your actions align with your dharma and contribute to the welfare of all beings.";
    }

    if (lowerPrompt.contains('peace') || lowerPrompt.contains('meditation') || lowerPrompt.contains('spiritual')) {
      return "Peace is your natural state when the mind is still. Practice meditation daily - even a few minutes of sitting in silence, focusing on your breath, can transform your life. Repeat sacred mantras, read spiritual texts, and cultivate the company of wise beings. Remember, 'Yoga is the journey of the self, through the self, to the self.' The peace you seek is already within you, waiting to be discovered.";
    }

    if (lowerPrompt.contains('death') || lowerPrompt.contains('mortality')) {
      return "Death is not an end but a transition. The soul never dies - it is eternal, unchanging, and indestructible. What you call death is merely the soul changing bodies, like changing clothes. Do not grieve for the inevitable. Instead, live each moment fully, perform your duties righteously, and maintain devotion to the divine. Those who understand this truth are freed from the fear of death.";
    }

    if (lowerPrompt.contains('gandhi') || lowerPrompt.contains('hitler')) {
      return "When dharma meets adharma, when righteousness meets evil, truth ultimately prevails. Violence born of hatred can never overcome love born of truth. Gandhi ji understood this principle deeply - that satyagraha, the force of truth and love, is more powerful than any weapon. Evil eventually destroys itself, while goodness endures eternally. Stand firm in righteousness, and the universe will support you.";
    }

    if (lowerPrompt.contains('happiness') || lowerPrompt.contains('happy') || lowerPrompt.contains('joy')) {
      return "True happiness is found within, not in external circumstances. It arises from contentment, gratitude, and living in alignment with dharma. Practice appreciating what you have, serve others selflessly, and maintain equanimity in both pleasure and pain. As the Gita says, 'One who is not disturbed by happiness and distress is fit for liberation.' Cultivate inner peace, and happiness will flow naturally.";
    }

    // Default: Return a random Krishna-style response
    final random = Random();
    return _krishnaResponses[random.nextInt(_krishnaResponses.length)];
  }

  /// Simulate streaming response (for future enhancement)
  Stream<String> getStreamingResponse(String prompt) async* {
    final response = await getResponse(prompt);
    final words = response.split(' ');

    for (int i = 0; i < words.length; i++) {
      await Future.delayed(const Duration(milliseconds: 50));
      yield words.sublist(0, i + 1).join(' ');
    }
  }

  /// Check if service is available (always true for mimicked version)
  Future<bool> checkAvailability() async {
    await Future.delayed(const Duration(milliseconds: 500));
    return true;
  }
}
