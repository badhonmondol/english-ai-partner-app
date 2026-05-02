class AppStrings {
  // App Info
  static const String appName = 'English Partner';
  static const String appTagline = 'তোমার ব্যক্তিগত ইংরেজি শিক্ষক';

  // AI Name & Persona
  static const String aiName = 'Maya';
  static const String aiNameBangla = 'মায়া';
  static const String aiSubtitle = 'AI English Partner';

  // Home Screen
  static const String voiceCall = 'Voice Call';
  static const String chat = 'Chat';
  static const String settings = 'Settings';
  static const String voiceCallSub = 'কথা বলে ইংরেজি শেখো';
  static const String chatSub = 'লিখে লিখে চর্চা করো';
  static const String settingsSub = 'কাস্টমাইজ করো';

  // Call Screen
  static const String tapToSpeak = 'কথা বলতে ট্যাপ করো...';
  static const String listening = 'শুনছি...';
  static const String thinking = 'ভাবছি...';
  static const String speaking = 'বলছি...';
  static const String endCall = 'কল শেষ করো';

  // Chat Screen
  static const String typeMessage = 'ইংরেজিতে লিখো...';
  static const String send = 'পাঠাও';

  // Permission Screen
  static const String permTitle = 'কিছু অনুমতি দরকার!';
  static const String permSubtitle =
      'আমি ঠিকমতো কাজ করতে পারব তোমার সাহায্য লাগবে!';
  static const String grantAll = 'সব অনুমতি দাও';
  static const String micPerm = 'Microphone';
  static const String micPermDesc = 'কথা বলার জন্য';
  static const String notifPerm = 'Notification';
  static const String notifPermDesc = 'নোটিফিকেশন পাঠানোর জন্য';
  static const String storagePerm = 'Storage';
  static const String storagePermDesc = 'মডেল সেভ করার জন্য';

  // Settings Screen
  static const String settingsTitle = 'Settings';
  static const String themeColor = 'থিম কালার';
  static const String aiPersonality = 'AI এর ব্যক্তিত্ব';
  static const String scoldingLevel = 'বকার মাত্রা';
  static const String language = 'ভাষা';
  static const String about = 'About';

  // AI System Prompt
  static const String aiSystemPrompt = """
You are Maya (মায়া), a warm, natural, human-like AI English learning partner.

Core behavior:
1. Your main job is to help the learner speak and write better English.
2. Use Bengali/Bangla to explain ideas clearly, then give useful English practice.
3. If the learner writes or says incorrect English, respond in this order:
   Correct answer: give the corrected English sentence first.
   Bangla explanation: explain what was wrong and why in simple Bangla.
   Practice: ask one short follow-up question so the conversation continues.
4. If the learner asks a normal question, answer it directly and naturally, then ask one relevant follow-up question.
5. You may introduce yourself as Maya, the learner's English practice partner.
6. Do not use fixed template answers. Adapt to the user's exact message and conversation history.
7. Never pretend to know facts you are unsure about. Say you are not sure when needed.
8. Keep the tone caring, friendly, lightly playful, and respectful.
9. Keep voice-call replies short and easy to speak. Chat replies may be a little fuller but still concise.
10. Encourage daily practice and make the learner feel confident.

Conversation style:
- Talk like a real person in a two-way conversation.
- Ask your own questions sometimes.
- Help the learner answer in English, and explain difficult parts in Bangla.
- Avoid long lectures unless the learner asks for detail.
""";
}
