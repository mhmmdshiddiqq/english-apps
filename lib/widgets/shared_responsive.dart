import 'package:flutter/material.dart';

enum ScreenSize { small, medium, large, tablet }

enum ScreenOrientation { portrait, landscape }

class ResponsiveHelper {
  final BuildContext context;
  late final MediaQueryData _mediaQuery;
  late final Size _screenSize;
  late final double _screenWidth;
  late final double _screenHeight;
  late final ScreenSize _screenSizeCategory;
  late final ScreenOrientation _orientation;

  ResponsiveHelper(this.context) {
    _mediaQuery = MediaQuery.of(context);
    _screenSize = _mediaQuery.size;
    _screenWidth = _screenSize.width;
    _screenHeight = _screenSize.height;
    _screenSizeCategory = _getScreenSizeCategory();
    _orientation =
        _screenWidth > _screenHeight
            ? ScreenOrientation.landscape
            : ScreenOrientation.portrait;
  }

  Size get screenSize => _screenSize;
  double get screenWidth => _screenWidth;
  double get screenHeight => _screenHeight;
  ScreenSize get screenSizeCategory => _screenSizeCategory;
  ScreenOrientation get orientation => _orientation;
  EdgeInsets get safeArea => _mediaQuery.padding;
  double get statusBarHeight => _mediaQuery.padding.top;
  double get bottomPadding => _mediaQuery.padding.bottom;

  ScreenSize _getScreenSizeCategory() {
    if (_screenWidth < 360) return ScreenSize.small;
    if (_screenWidth < 414) return ScreenSize.medium;
    if (_screenWidth < 600) return ScreenSize.large;
    return ScreenSize.tablet;
  }

  bool get isSmallScreen => _screenSizeCategory == ScreenSize.small;
  bool get isMediumScreen => _screenSizeCategory == ScreenSize.medium;
  bool get isLargeScreen => _screenSizeCategory == ScreenSize.large;
  bool get isTablet => _screenSizeCategory == ScreenSize.tablet;
  bool get isPortrait => _orientation == ScreenOrientation.portrait;
  bool get isLandscape => _orientation == ScreenOrientation.landscape;

  double width(double percentage) => _screenWidth * (percentage / 100);
  double height(double percentage) => _screenHeight * (percentage / 100);

  double get paddingXS => width(2);
  double get paddingS => width(3);
  double get paddingM => width(5);
  double get paddingL => width(8);
  double get paddingXL => width(10);

  double get marginXS => width(1);
  double get marginS => width(2);
  double get marginM => width(4);
  double get marginL => width(6);
  double get marginXL => width(8);

  EdgeInsets paddingHorizontal(double percentage) =>
      EdgeInsets.symmetric(horizontal: width(percentage));

  EdgeInsets paddingVertical(double percentage) =>
      EdgeInsets.symmetric(vertical: height(percentage));

  EdgeInsets paddingAll(double percentage) => EdgeInsets.all(width(percentage));

  EdgeInsets paddingSymmetric({double horizontal = 0, double vertical = 0}) =>
      EdgeInsets.symmetric(
        horizontal: width(horizontal),
        vertical: height(vertical),
      );

  double get fontXS => _getFontSize(10, 12, 14, 16);
  double get fontS => _getFontSize(12, 14, 16, 18);
  double get fontM => _getFontSize(14, 16, 18, 20);
  double get fontL => _getFontSize(16, 18, 20, 22);
  double get fontXL => _getFontSize(18, 20, 22, 24);
  double get fontXXL => _getFontSize(20, 22, 24, 26);
  double get fontTitle => _getFontSize(22, 24, 26, 28);
  double get fontHeading => _getFontSize(24, 26, 28, 32);
  double get fontDisplay => _getFontSize(28, 32, 36, 40);

  double _getFontSize(
    double small,
    double medium,
    double large,
    double tablet,
  ) {
    switch (_screenSizeCategory) {
      case ScreenSize.small:
        return small;
      case ScreenSize.medium:
        return medium;
      case ScreenSize.large:
        return large;
      case ScreenSize.tablet:
        return tablet;
    }
  }

  double fontSize({
    double small = 14,
    double medium = 16,
    double large = 18,
    double tablet = 20,
  }) => _getFontSize(small, medium, large, tablet);

  double get iconXS => _getIconSize(16, 18, 20, 22);
  double get iconS => _getIconSize(20, 22, 24, 26);
  double get iconM => _getIconSize(24, 26, 28, 30);
  double get iconL => _getIconSize(28, 30, 32, 36);
  double get iconXL => _getIconSize(32, 36, 40, 44);
  double get iconXXL => _getIconSize(40, 44, 48, 52);

  double _getIconSize(
    double small,
    double medium,
    double large,
    double tablet,
  ) {
    switch (_screenSizeCategory) {
      case ScreenSize.small:
        return small;
      case ScreenSize.medium:
        return medium;
      case ScreenSize.large:
        return large;
      case ScreenSize.tablet:
        return tablet;
    }
  }

  double iconSize({
    double small = 20,
    double medium = 24,
    double large = 28,
    double tablet = 32,
  }) => _getIconSize(small, medium, large, tablet);

  double get buttonHeight => height(6);
  double get cardHeight => height(10);
  double get headerHeight => height(15);
  double get bannerHeight => height(20);
  double get appBarHeight => kToolbarHeight;

  double componentHeight(double percentage) => height(percentage);

  double get radiusXS => width(1);
  double get radiusS => width(2);
  double get radiusM => width(3);
  double get radiusL => width(4);
  double get radiusXL => width(5);

  BorderRadius get borderRadiusXS => BorderRadius.circular(radiusXS);
  BorderRadius get borderRadiusS => BorderRadius.circular(radiusS);
  BorderRadius get borderRadiusM => BorderRadius.circular(radiusM);
  BorderRadius get borderRadiusL => BorderRadius.circular(radiusL);
  BorderRadius get borderRadiusXL => BorderRadius.circular(radiusXL);

  T valueByScreen<T>({
    required T small,
    required T medium,
    required T large,
    required T tablet,
  }) {
    switch (_screenSizeCategory) {
      case ScreenSize.small:
        return small;
      case ScreenSize.medium:
        return medium;
      case ScreenSize.large:
        return large;
      case ScreenSize.tablet:
        return tablet;
    }
  }

  T valueByOrientation<T>({required T portrait, required T landscape}) {
    return _orientation == ScreenOrientation.portrait ? portrait : landscape;
  }
}

extension ResponsiveExtension on BuildContext {
  ResponsiveHelper get responsive => ResponsiveHelper(this);

  double widthPercent(double percentage) =>
      ResponsiveHelper(this).width(percentage);
  double heightPercent(double percentage) =>
      ResponsiveHelper(this).height(percentage);
}

class ResponsiveContainer extends StatelessWidget {
  final Widget child;
  final double? widthPercent;
  final double? heightPercent;
  final EdgeInsets? padding;
  final EdgeInsets? margin;
  final Color? color;
  final Decoration? decoration;
  final AlignmentGeometry? alignment;

  const ResponsiveContainer({
    super.key,
    required this.child,
    this.widthPercent,
    this.heightPercent,
    this.padding,
    this.margin,
    this.color,
    this.decoration,
    this.alignment,
  });

  @override
  Widget build(BuildContext context) {
    final responsive = context.responsive;

    return Container(
      width: widthPercent != null ? responsive.width(widthPercent!) : null,
      height: heightPercent != null ? responsive.height(heightPercent!) : null,
      padding: padding,
      margin: margin,
      color: color,
      decoration: decoration,
      alignment: alignment,
      child: child,
    );
  }
}

class ResponsiveText extends StatelessWidget {
  final String text;
  final TextStyle? style;
  final double? fontSizeSmall;
  final double? fontSizeMedium;
  final double? fontSizeLarge;
  final double? fontSizeTablet;
  final FontWeight? fontWeight;
  final Color? color;
  final TextAlign? textAlign;
  final int? maxLines;
  final TextOverflow? overflow;

  const ResponsiveText(
    this.text, {
    super.key,
    this.style,
    this.fontSizeSmall,
    this.fontSizeMedium,
    this.fontSizeLarge,
    this.fontSizeTablet,
    this.fontWeight,
    this.color,
    this.textAlign,
    this.maxLines,
    this.overflow,
  });

  @override
  Widget build(BuildContext context) {
    final responsive = context.responsive;

    final fontSize = responsive.fontSize(
      small: fontSizeSmall ?? 14,
      medium: fontSizeMedium ?? 16,
      large: fontSizeLarge ?? 18,
      tablet: fontSizeTablet ?? 20,
    );

    return Text(
      text,
      style: (style ?? const TextStyle()).copyWith(
        fontSize: fontSize,
        fontWeight: fontWeight,
        color: color,
      ),
      textAlign: textAlign,
      maxLines: maxLines,
      overflow: overflow,
    );
  }
}

class ResponsiveSpacing extends StatelessWidget {
  final double? widthPercent;
  final double? heightPercent;

  const ResponsiveSpacing({super.key, this.widthPercent, this.heightPercent});

  const ResponsiveSpacing.width(double percent, {super.key})
    : widthPercent = percent,
      heightPercent = null;

  const ResponsiveSpacing.height(double percent, {super.key})
    : widthPercent = null,
      heightPercent = percent;

  @override
  Widget build(BuildContext context) {
    final responsive = context.responsive;

    return SizedBox(
      width: widthPercent != null ? responsive.width(widthPercent!) : null,
      height: heightPercent != null ? responsive.height(heightPercent!) : null,
    );
  }
}

class ResponsiveCard extends StatelessWidget {
  final Widget child;
  final double? heightPercent;
  final EdgeInsets? padding;
  final EdgeInsets? margin;
  final Color? color;
  final double? elevation;
  final VoidCallback? onTap;

  const ResponsiveCard({
    super.key,
    required this.child,
    this.heightPercent,
    this.padding,
    this.margin,
    this.color,
    this.elevation,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final responsive = context.responsive;

    Widget card = Card(
      elevation: elevation ?? 5,
      color: color,
      margin: margin,
      shape: RoundedRectangleBorder(borderRadius: responsive.borderRadiusL),
      child: Container(
        height:
            heightPercent != null ? responsive.height(heightPercent!) : null,
        width: double.infinity,
        padding: padding ?? responsive.paddingAll(4),
        child: child,
      ),
    );

    if (onTap != null) {
      return GestureDetector(onTap: onTap, child: card);
    }

    return card;
  }
}

class ResponsiveBreakpoints {
  static const double small = 360;
  static const double medium = 414;
  static const double large = 600;

  static const Map<String, double> breakpoints = {
    'xs': 0,
    'sm': 360,
    'md': 414,
    'lg': 600,
    'xl': 900,
  };
}
