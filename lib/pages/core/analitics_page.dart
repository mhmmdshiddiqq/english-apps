import 'package:aplikasi_bahasa_inggris/services/analytics_services.dart';
import 'package:aplikasi_bahasa_inggris/widgets/shared_appbar.dart';
import 'package:aplikasi_bahasa_inggris/widgets/shared_responsive.dart';
import 'package:dashed_circular_progress_bar/dashed_circular_progress_bar.dart';
import 'package:flutter/material.dart';
import 'package:heroicons/heroicons.dart';

class AnaliticsPage extends StatefulWidget {
  const AnaliticsPage({super.key});

  @override
  State<AnaliticsPage> createState() => _AnaliticsPageState();
}

class _AnaliticsPageState extends State<AnaliticsPage> {
  final ValueNotifier<double> _valueNotifier = ValueNotifier(0);
  late AnalyticsService _analyticsService;
  Map<String, dynamic> _userAnalytics = {
    'averageScore': 0.0,
    'averageGrammar': 0.0,
    'averageSimilarity': 0.0,
    'practiceCount': 0,
  };

  @override
  void initState() {
    super.initState();
    _analyticsService = AnalyticsService();
    _loadAnalytics();
  }

  Future<void> _loadAnalytics() async {
    try {
      final analytics = await _analyticsService.getUserAnalytics();
      setState(() {
        _userAnalytics = analytics;
        _valueNotifier.value = analytics['averageScore'];
      });
    } catch (e) {
      print('Error loading analytics: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final responsive = context.responsive;

    return Scaffold(
      resizeToAvoidBottomInset: false,
      appBar: SharedAppbar(
        title: Text('TALKSMART'),
        leading: Image.asset('assets/images/Black-Only.png', fit: BoxFit.cover),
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
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ResponsiveSpacing.height(2),

                Padding(
                  padding: responsive.paddingSymmetric(horizontal: 5),
                  child: ResponsiveText(
                    'Scores',
                    fontSizeSmall: 20,
                    fontSizeMedium: 22,
                    fontSizeLarge: 24,
                    fontSizeTablet: 26,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                ResponsiveContainer(
                  widthPercent: 90,
                  heightPercent: responsive.isSmallScreen ? 22 : 20,
                  margin: responsive.paddingAll(5),
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.blue[800],
                      borderRadius: responsive.borderRadiusL,
                    ),
                    child: _buildCircularProgress(responsive),
                  ),
                ),

                ResponsiveSpacing.height(3),

                Padding(
                  padding: responsive.paddingSymmetric(horizontal: 5),
                  child: ResponsiveText(
                    'Details Score',
                    fontSizeSmall: 20,
                    fontSizeMedium: 22,
                    fontSizeLarge: 24,
                    fontSizeTablet: 26,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                ResponsiveSpacing.height(2),

                Padding(
                  padding: responsive.paddingSymmetric(
                    horizontal: 5,
                    vertical: 2,
                  ),
                  child: Column(
                    children: [
                      _buildDetailScoreCard(
                        responsive: responsive,
                        title: "Grammar",
                        icon: HeroIcon(HeroIcons.square3Stack3d),
                        value:
                            "${_userAnalytics['averageGrammar'].toStringAsFixed(1)}%",
                      ),

                      ResponsiveSpacing.height(2),

                      _buildDetailScoreCard(
                        responsive: responsive,
                        title: "Similarity",
                        icon: HeroIcon(HeroIcons.academicCap),
                        value:
                            "${_userAnalytics['averageSimilarity'].toStringAsFixed(1)}%",
                      ),
                    ],
                  ),
                ),

                ResponsiveSpacing.height(3),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCircularProgress(ResponsiveHelper responsive) {
    return Padding(
      padding: responsive.paddingAll(2),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final size =
              constraints.maxHeight < constraints.maxWidth
                  ? constraints.maxHeight * 0.8
                  : constraints.maxWidth * 0.6;

          return Center(
            child: SizedBox(
              width: size,
              height: size,
              child: DashedCircularProgressBar.aspectRatio(
                aspectRatio: 1,
                progress: _userAnalytics['averageScore'],
                startAngle: 225,
                sweepAngle: 270,
                valueNotifier: _valueNotifier,
                foregroundColor: Colors.yellow[700]!,
                backgroundColor: Color(0xffeeeeee),
                foregroundStrokeWidth: responsive.valueByScreen(
                  small: 10.0,
                  medium: 12.0,
                  large: 15.0,
                  tablet: 18.0,
                ),
                backgroundStrokeWidth: responsive.valueByScreen(
                  small: 10.0,
                  medium: 12.0,
                  large: 15.0,
                  tablet: 18.0,
                ),
                animation: true,
                seekSize: responsive.valueByScreen(
                  small: 4.0,
                  medium: 5.0,
                  large: 6.0,
                  tablet: 8.0,
                ),
                seekColor: const Color(0xffeeeeee),
                child: Center(
                  child: ValueListenableBuilder(
                    valueListenable: _valueNotifier,
                    builder:
                        (_, double value, __) => Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            ResponsiveText(
                              '${value.toInt()}%',
                              fontSizeSmall: 24,
                              fontSizeMedium: 28,
                              fontSizeLarge: 32,
                              fontSizeTablet: 36,
                              color: Colors.white,
                              fontWeight: FontWeight.w300,
                            ),
                            ResponsiveSpacing.height(0.5),
                            ResponsiveText(
                              'Your Score',
                              fontSizeSmall: 12,
                              fontSizeMedium: 13,
                              fontSizeLarge: 14,
                              fontSizeTablet: 16,
                              color: Color(0xffeeeeee),
                              fontWeight: FontWeight.w400,
                            ),
                            ResponsiveSpacing.height(0.3),
                            ResponsiveText(
                              '${_userAnalytics['practiceCount']} practices',
                              fontSizeSmall: 10,
                              fontSizeMedium: 11,
                              fontSizeLarge: 12,
                              fontSizeTablet: 14,
                              color: Color(0xffeeeeee),
                            ),
                          ],
                        ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildDetailScoreCard({
    required ResponsiveHelper responsive,
    required String title,
    required HeroIcon icon,
    required String value,
  }) {
    return ResponsiveCard(
      heightPercent: responsive.isSmallScreen ? 12 : 10,
      color: Colors.grey[200],
      padding: responsive.paddingAll(4),
      child: Row(
        children: [
          Container(
            width: responsive.valueByScreen(
              small: 50.0,
              medium: 55.0,
              large: 60.0,
              tablet: 70.0,
            ),
            height: responsive.valueByScreen(
              small: 50.0,
              medium: 55.0,
              large: 60.0,
              tablet: 70.0,
            ),
            decoration: BoxDecoration(
              color: Colors.blue[800],
              borderRadius: responsive.borderRadiusM,
            ),
            child: Center(
              child: HeroIcon(
                icon.icon,
                size: responsive.iconL,
                color: Colors.white,
              ),
            ),
          ),

          ResponsiveSpacing.width(4),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ResponsiveText(
                  title,
                  fontSizeSmall: 16,
                  fontSizeMedium: 18,
                  fontSizeLarge: 20,
                  fontSizeTablet: 22,
                  fontWeight: FontWeight.w600,
                ),
                ResponsiveSpacing.height(0.5),
                ResponsiveText(
                  'Average Score',
                  fontSizeSmall: 12,
                  fontSizeMedium: 13,
                  fontSizeLarge: 14,
                  fontSizeTablet: 16,
                  color: Colors.grey[600],
                ),
              ],
            ),
          ),

          Container(
            padding: responsive.paddingSymmetric(horizontal: 3, vertical: 1),
            decoration: BoxDecoration(
              color: Colors.blue[800],
              borderRadius: responsive.borderRadiusM,
            ),
            child: ResponsiveText(
              value,
              fontSizeSmall: 16,
              fontSizeMedium: 18,
              fontSizeLarge: 20,
              fontSizeTablet: 22,
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}

class ResponsiveSharedContainer extends StatelessWidget {
  final String title;
  final HeroIcon icons;
  final Widget value;

  const ResponsiveSharedContainer({
    super.key,
    required this.title,
    required this.icons,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    final responsive = context.responsive;

    return ResponsiveCard(
      heightPercent: responsive.isSmallScreen ? 12 : 10,
      color: Colors.grey[200],
      padding: responsive.paddingAll(4),
      child: Row(
        children: [
          Container(
            width: responsive.valueByScreen(
              small: 50.0,
              medium: 55.0,
              large: 60.0,
              tablet: 70.0,
            ),
            height: responsive.valueByScreen(
              small: 50.0,
              medium: 55.0,
              large: 60.0,
              tablet: 70.0,
            ),
            decoration: BoxDecoration(
              color: Colors.blue[800],
              borderRadius: responsive.borderRadiusM,
            ),
            child: Center(
              child: HeroIcon(
                icons.icon,
                size: responsive.iconL,
                color: Colors.white,
              ),
            ),
          ),
          ResponsiveSpacing.width(4),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ResponsiveText(
                  title,
                  fontSizeSmall: 16,
                  fontSizeMedium: 18,
                  fontSizeLarge: 20,
                  fontSizeTablet: 22,
                  fontWeight: FontWeight.w600,
                ),
                ResponsiveSpacing.height(0.5),
                ResponsiveText(
                  'Average Score',
                  fontSizeSmall: 12,
                  fontSizeMedium: 13,
                  fontSizeLarge: 14,
                  fontSizeTablet: 16,
                  color: Colors.grey[600],
                ),
              ],
            ),
          ),
          Container(
            padding: responsive.paddingSymmetric(horizontal: 3, vertical: 1),
            decoration: BoxDecoration(
              color: Colors.blue[800],
              borderRadius: responsive.borderRadiusM,
            ),
            child: value,
          ),
        ],
      ),
    );
  }
}
