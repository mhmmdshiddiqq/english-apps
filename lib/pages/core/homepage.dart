import 'package:aplikasi_bahasa_inggris/models/profile.dart';
import 'package:aplikasi_bahasa_inggris/pages/core/chat_with_bot_page.dart';
import 'package:aplikasi_bahasa_inggris/pages/core/profile_page.dart';
import 'package:aplikasi_bahasa_inggris/pages/core/quiz_page.dart';
import 'package:aplikasi_bahasa_inggris/services/authentications_services.dart';
import 'package:aplikasi_bahasa_inggris/services/words_services.dart';
import 'package:aplikasi_bahasa_inggris/utils/api_words.dart';
import 'package:aplikasi_bahasa_inggris/utils/constant.dart';
import 'package:aplikasi_bahasa_inggris/widgets/shared_appbar.dart';
import 'package:flutter/material.dart';
import 'package:heroicons/heroicons.dart';

class MainPage extends StatefulWidget {
  const MainPage({super.key});

  @override
  State<MainPage> createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> {
  final _speakWords = WordsServices();
  final _authServices = AuthenticationsServices();
  Profile? _profile;

  final greeting = greetingText();

  String? word;
  String? texts;
  String? partOfSpeech;

  @override
  void initState() {
    _fetchUserProfile();
    super.initState();
    _speakWords.flutterTts.setLanguage('en-US');
    _fetchWords();
  }

  void _fetchUserProfile() async {
    final profile = await _authServices.getUserProfile();
    setState(() {
      _profile = profile;
    });
  }

  bool _isLoading = false;

  void _fetchWords() async {
    if (!mounted || _isLoading) return;

    _isLoading = true;

    try {
      final result = await fetchWord();

      if (!mounted) return;

      setState(() {
        word = result.words;
        texts = result.texts;
        partOfSpeech = result.partOfSpeech;
      });
    } catch (e) {
      if (mounted) {
        setState(() {});
      }
    } finally {
      if (mounted) {
        _isLoading = false;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.of(context).size;
    final screenWidth = screenSize.width;
    final screenHeight = screenSize.height;
    final isSmallScreen = screenWidth < 360;
    final isMediumScreen = screenWidth >= 360 && screenWidth < 414;

    final horizontalPadding = screenWidth * 0.05;
    final verticalPadding = screenHeight * 0.02;

    final titleFontSize =
        isSmallScreen
            ? 18.0
            : isMediumScreen
            ? 20.0
            : 24.0;
    final subtitleFontSize =
        isSmallScreen
            ? 12.0
            : isMediumScreen
            ? 14.0
            : 16.0;
    final bodyFontSize =
        isSmallScreen
            ? 16.0
            : isMediumScreen
            ? 18.0
            : 20.0;
    final wordFontSize =
        isSmallScreen
            ? 24.0
            : isMediumScreen
            ? 28.0
            : 32.0;

    return Scaffold(
      resizeToAvoidBottomInset: false,
      appBar: SharedAppbar(
        title: Text('TALKSMART'),
        leading: Image.asset('assets/images/Black-Only.png', fit: BoxFit.cover),
        actions: [
          Padding(
            padding: EdgeInsets.only(right: horizontalPadding),
            child: GestureDetector(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => ProfilePage()),
                );
              },
              child: ClipRRect(
                borderRadius: BorderRadius.circular(50),
                child: Image.network(
                  _profile?.imageUrl ?? '',
                  height: isSmallScreen ? 40 : 50,
                  width: isSmallScreen ? 40 : 50,
                  fit: BoxFit.cover,
                  loadingBuilder: (context, child, loadingProgress) {
                    if (loadingProgress == null) return child;
                    return const CircularProgressIndicator();
                  },
                  errorBuilder: (context, error, stackTrace) {
                    return HeroIcon(
                      HeroIcons.userCircle,
                      size: isSmallScreen ? 40 : 50,
                    );
                  },
                ),
              ),
            ),
          ),
        ],
      ),
      body: Stack(
        children: [
          Container(
            decoration: BoxDecoration(
              image: DecorationImage(
                image: AssetImage('assets/images/pattern_bg.png'),
                repeat: ImageRepeat.repeat,
                opacity: 0.5,
              ),
            ),
          ),
          SingleChildScrollView(
            child: Column(
              children: [
                Padding(
                  padding: EdgeInsets.all(horizontalPadding),
                  child: Container(
                    height: screenHeight * 0.18,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: Colors.blue[800],
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Padding(
                      padding: EdgeInsets.all(horizontalPadding * 0.8),
                      child: Row(
                        children: [
                          Expanded(
                            flex: isSmallScreen ? 2 : 3,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Text(
                                    greeting['message']!,
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: subtitleFontSize,
                                    ),
                                  ),
                                ),
                                SizedBox(height: screenHeight * 0.005),
                                FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Text(
                                    _profile?.name ?? '',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: bodyFontSize,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                                SizedBox(height: screenHeight * 0.005),
                                FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Text(
                                    'Ready to Practice your English?',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: subtitleFontSize,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          SizedBox(width: screenWidth * 0.02),
                          Flexible(
                            flex: 1,
                            child: Image.asset(
                              greeting['image']!,
                              height: screenHeight * 0.1,
                              width: screenHeight * 0.1,
                              fit: BoxFit.contain,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                Padding(
                  padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
                  child: Column(
                    children: [
                      Text(
                        'Learning',
                        style: TextStyle(
                          fontSize: titleFontSize,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Divider(thickness: 2),
                      SizedBox(height: verticalPadding),

                      _buildFeatureCard(
                        context: context,
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder:
                                  (context) =>
                                      ChatWithBotPage(topic: 'introduction'),
                            ),
                          );
                        },
                        icon: Icons.mic,
                        title: 'Speak With Bot',
                        screenHeight: screenHeight,
                        bodyFontSize: bodyFontSize,
                        isSmallScreen: isSmallScreen,
                      ),

                      SizedBox(height: verticalPadding),

                      _buildFeatureCard(
                        context: context,
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => QuizScreen(),
                            ),
                          );
                        },
                        icon: Icons.question_answer_outlined,
                        title: 'Quiz',
                        screenHeight: screenHeight,
                        bodyFontSize: bodyFontSize,
                        isSmallScreen: isSmallScreen,
                      ),

                      SizedBox(height: verticalPadding * 2),

                      Text(
                        'Word of the Day',
                        style: TextStyle(
                          fontSize: titleFontSize,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: verticalPadding),
                      Divider(thickness: 2),
                      SizedBox(height: verticalPadding),

                      Card(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Container(
                          constraints: BoxConstraints(
                            minHeight: screenHeight * 0.2,
                            maxHeight: screenHeight * 0.3,
                          ),
                          width: double.infinity,
                          decoration: BoxDecoration(
                            color: Colors.grey[200],
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Padding(
                            padding: EdgeInsets.all(horizontalPadding),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      FittedBox(
                                        fit: BoxFit.scaleDown,
                                        child: Text(
                                          word ?? 'Loading...',
                                          style: TextStyle(
                                            fontSize: wordFontSize,
                                            color: Colors.black,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                      SizedBox(height: screenHeight * 0.01),
                                      Text(
                                        partOfSpeech ?? 'Loading...',
                                        style: TextStyle(
                                          fontSize: bodyFontSize,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      SizedBox(height: screenHeight * 0.005),
                                      Flexible(
                                        child: Text(
                                          texts ?? 'Loading...',
                                          softWrap: true,
                                          overflow: TextOverflow.visible,
                                          style: TextStyle(
                                            fontSize: subtitleFontSize,
                                            fontStyle: FontStyle.italic,
                                            color: Colors.black87,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                SizedBox(width: horizontalPadding * 0.5),
                                GestureDetector(
                                  onTap: () {
                                    if (word != null) {
                                      _speakWords.speakWord(word!);
                                    }
                                  },
                                  child: Container(
                                    padding: EdgeInsets.all(8),
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: Colors.blue[100],
                                    ),
                                    child: HeroIcon(
                                      HeroIcons.play,
                                      style: HeroIconStyle.solid,
                                      size: isSmallScreen ? 30 : 40,
                                      color: Colors.blue[800],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      SizedBox(height: verticalPadding * 2),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFeatureCard({
    required BuildContext context,
    required VoidCallback onTap,
    required IconData icon,
    required String title,
    required double screenHeight,
    required double bodyFontSize,
    required bool isSmallScreen,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Card(
        elevation: 5,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Container(
          height: screenHeight * 0.1,
          width: double.infinity,
          decoration: BoxDecoration(
            color: Colors.grey[200],
            borderRadius: BorderRadius.circular(20),
          ),
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: MediaQuery.of(context).size.width * 0.04,
              vertical: 8.0,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                Icon(
                  icon,
                  size: isSmallScreen ? 30 : 40,
                  color: Colors.blue[800],
                ),
                SizedBox(width: MediaQuery.of(context).size.width * 0.05),
                Expanded(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      title,
                      style: TextStyle(
                        fontSize: bodyFontSize,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
