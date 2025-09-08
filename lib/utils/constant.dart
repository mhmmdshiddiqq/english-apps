Map<String, String> greetingText() {
  final hour = DateTime.now().hour;
  String message = '';
  String imageName = '';

  if (hour < 12) {
    message = 'Good Morning, ';
    imageName = 'assets/images/morning.png';
  } else if (hour < 17) {
    message = 'Good Afternoon, ';
    imageName = 'assets/images/afternoonn.png';
  } else {
    message = 'Good Evening, ';
    imageName = 'assets/images/eveningg.png';
  }

  return {'message': message, 'image': imageName};
}
