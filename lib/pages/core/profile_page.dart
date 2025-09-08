import 'package:aplikasi_bahasa_inggris/models/profile.dart';
import 'package:aplikasi_bahasa_inggris/pages/auth/login/login_page.dart';
import 'package:aplikasi_bahasa_inggris/services/authentications_services.dart';
import 'package:aplikasi_bahasa_inggris/widgets/shared_appbar.dart';
import 'package:aplikasi_bahasa_inggris/widgets/shared_responsive.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final _authServices = AuthenticationsServices();
  Profile? _profile;

  @override
  void initState() {
    super.initState();
    _fetchUserProfile();
  }

  void _fetchUserProfile() async {
    final profile = await _authServices.getUserProfile();
    setState(() {
      _profile = profile;
    });
  }

  Future<void> _logout() async {
    await _authServices.signOut().then((value) {
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (context) => const LoginPage()),
        (route) => false,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final responsive = context.responsive;

    return Scaffold(
      appBar: SharedAppbar(title: Text('Profile')),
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

          SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                return SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: constraints.maxHeight,
                    ),
                    child: Padding(
                      padding: responsive.paddingSymmetric(horizontal: 4),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          ResponsiveSpacing.height(2),

                          _buildProfilePictureSection(responsive),

                          ResponsiveSpacing.height(2),

                          _buildNameSection(responsive),

                          ResponsiveSpacing.height(1),

                          _buildJoinDateSection(responsive),

                          ResponsiveSpacing.height(3),

                          ResponsiveSpacing.height(2),

                          _buildProfileInformationSection(responsive),

                          SizedBox(height: responsive.height(4)),

                          _buildLogoutButtonSection(responsive),

                          ResponsiveSpacing.height(2),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProfilePictureSection(ResponsiveHelper responsive) {
    final pictureSize = responsive.valueByScreen(
      small: 70.0,
      medium: 80.0,
      large: 90.0,
      tablet: 100.0,
    );

    final borderWidth = responsive.valueByScreen(
      small: 2.0,
      medium: 2.5,
      large: 3.0,
      tablet: 3.5,
    );

    return Center(
      child: Container(
        width: pictureSize + (borderWidth * 2),
        height: pictureSize + (borderWidth * 2),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: Colors.blue[800]!, width: borderWidth),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              spreadRadius: 1,
              blurRadius: 6,
              offset: Offset(0, 3),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(pictureSize / 2),
          child: Image.network(
            _profile?.imageUrl ?? '',
            width: pictureSize,
            height: pictureSize,
            fit: BoxFit.cover,
            loadingBuilder: (context, child, loadingProgress) {
              if (loadingProgress == null) return child;

              return Container(
                width: pictureSize,
                height: pictureSize,
                color: Colors.grey[200],
                child: Center(
                  child: SizedBox(
                    width: pictureSize * 0.25,
                    height: pictureSize * 0.25,
                    child: CircularProgressIndicator(
                      color: Colors.blue[800],
                      strokeWidth: 2,
                    ),
                  ),
                ),
              );
            },
            errorBuilder: (context, error, stackTrace) {
              return Container(
                width: pictureSize,
                height: pictureSize,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.person,
                  size: pictureSize * 0.4,
                  color: Colors.grey[600],
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildNameSection(ResponsiveHelper responsive) {
    return Center(
      child: ResponsiveContainer(
        widthPercent: 90,
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: ResponsiveText(
            _profile?.name ?? 'Loading...',
            fontSizeSmall: 20,
            fontSizeMedium: 22,
            fontSizeLarge: 24,
            fontSizeTablet: 28,
            fontWeight: FontWeight.bold,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ),
    );
  }

  Widget _buildJoinDateSection(ResponsiveHelper responsive) {
    return Center(
      child: ResponsiveContainer(
        widthPercent: 85,
        child: RichText(
          textAlign: TextAlign.center,
          text: TextSpan(
            text: 'Joined Since ',
            style: TextStyle(
              fontSize: responsive.fontSize(
                small: 11,
                medium: 12,
                large: 13,
                tablet: 15,
              ),
              color: Colors.grey[600],
            ),
            children: [
              TextSpan(
                text:
                    _profile?.joineedAt != null
                        ? DateFormat(
                          'dd MMMM yyyy',
                        ).format(_profile?.joineedAt ?? DateTime.now())
                        : 'Date not available',
                style: TextStyle(
                  fontSize: responsive.fontSize(
                    small: 11,
                    medium: 12,
                    large: 13,
                    tablet: 15,
                  ),
                  color: Colors.black87,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProfileInformationSection(ResponsiveHelper responsive) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ResponsiveText(
          'Profile Information',
          fontSizeSmall: 18,
          fontSizeMedium: 20,
          fontSizeLarge: 22,
          fontSizeTablet: 24,
          fontWeight: FontWeight.bold,
        ),

        ResponsiveSpacing.height(1.5),

        _buildInfoCard(
          responsive: responsive,
          icon: Icons.email_outlined,
          label: 'Email',
          value: _profile?.email ?? 'Not available',
        ),

        ResponsiveSpacing.height(1.5),

        _buildInfoCard(
          responsive: responsive,
          icon: Icons.phone_outlined,
          label: 'Phone Number',
          value: _profile?.phoneNumber ?? 'Not available',
        ),
      ],
    );
  }

  Widget _buildInfoCard({
    required ResponsiveHelper responsive,
    required IconData icon,
    required String label,
    required String value,
  }) {
    return ResponsiveCard(
      color: Colors.white,
      elevation: 1.5,
      padding: responsive.paddingAll(3),
      margin: EdgeInsets.zero,
      child: Row(
        children: [
          Container(
            width: responsive.valueByScreen(
              small: 38.0,
              medium: 42.0,
              large: 46.0,
              tablet: 50.0,
            ),
            height: responsive.valueByScreen(
              small: 38.0,
              medium: 42.0,
              large: 46.0,
              tablet: 50.0,
            ),
            decoration: BoxDecoration(
              color: Colors.blue[800],
              borderRadius: responsive.borderRadiusM,
            ),
            child: Icon(
              icon,
              color: Colors.white,
              size: responsive.valueByScreen(
                small: 20.0,
                medium: 22.0,
                large: 24.0,
                tablet: 26.0,
              ),
            ),
          ),

          ResponsiveSpacing.width(3),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ResponsiveText(
                  label,
                  fontSizeSmall: 12,
                  fontSizeMedium: 13,
                  fontSizeLarge: 14,
                  fontSizeTablet: 16,
                  fontWeight: FontWeight.w600,
                  color: Colors.grey[700],
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),

                SizedBox(height: responsive.height(0.3)),

                ResponsiveText(
                  value,
                  fontSizeSmall: 14,
                  fontSizeMedium: 15,
                  fontSizeLarge: 16,
                  fontSizeTablet: 18,
                  fontWeight: FontWeight.w500,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLogoutButtonSection(ResponsiveHelper responsive) {
    return ResponsiveContainer(
      widthPercent: 100,
      child: Padding(
        padding: responsive.paddingSymmetric(horizontal: 6),
        child: SizedBox(
          width: double.infinity,
          height: responsive.valueByScreen(
            small: 45.0,
            medium: 48.0,
            large: 52.0,
            tablet: 56.0,
          ),
          child: ElevatedButton(
            onPressed: () => _showLogoutDialog(responsive),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red[600],
              foregroundColor: Colors.white,
              elevation: 2,
              shadowColor: Colors.red.withOpacity(0.3),
              shape: RoundedRectangleBorder(
                borderRadius: responsive.borderRadiusL,
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.logout,
                  size: responsive.valueByScreen(
                    small: 18.0,
                    medium: 20.0,
                    large: 22.0,
                    tablet: 24.0,
                  ),
                ),
                ResponsiveSpacing.width(2),
                ResponsiveText(
                  'LOGOUT',
                  fontSizeSmall: 14,
                  fontSizeMedium: 16,
                  fontSizeLarge: 18,
                  fontSizeTablet: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showLogoutDialog(ResponsiveHelper responsive) {
    showDialog(
      context: context,
      barrierDismissible: true,
      builder:
          (BuildContext context) => AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: responsive.borderRadiusL,
            ),
            contentPadding: responsive.paddingAll(4),
            title: ResponsiveText(
              'Logout Confirmation',
              fontSizeSmall: 16,
              fontSizeMedium: 17,
              fontSizeLarge: 18,
              fontSizeTablet: 20,
              fontWeight: FontWeight.bold,
            ),
            content: ResponsiveText(
              'Are you sure you want to logout from your account?',
              fontSizeSmall: 13,
              fontSizeMedium: 14,
              fontSizeLarge: 15,
              fontSizeTablet: 17,
              color: Colors.grey[700],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                style: TextButton.styleFrom(
                  padding: responsive.paddingSymmetric(
                    horizontal: 3,
                    vertical: 1,
                  ),
                ),
                child: ResponsiveText(
                  'Cancel',
                  fontSizeSmall: 13,
                  fontSizeMedium: 14,
                  fontSizeLarge: 15,
                  fontSizeTablet: 17,
                  color: Colors.grey[600],
                ),
              ),
              ElevatedButton(
                onPressed: () {
                  Navigator.pop(context);
                  _logout();
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red[600],
                  foregroundColor: Colors.white,
                  padding: responsive.paddingSymmetric(
                    horizontal: 3,
                    vertical: 1,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: responsive.borderRadiusM,
                  ),
                ),
                child: ResponsiveText(
                  'Logout',
                  fontSizeSmall: 13,
                  fontSizeMedium: 14,
                  fontSizeLarge: 15,
                  fontSizeTablet: 17,
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
    );
  }
}
