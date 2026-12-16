import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../AccountSetting/BackEnd/AccountProvider.dart';

class VisitingCardClassicGradient extends StatelessWidget {
  const VisitingCardClassicGradient({super.key});

  @override
  Widget build(BuildContext context) {
    final user = Provider.of<UserProvider>(context).user;

    return Container(
      height: 200,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF1E3C72), // rgb(30, 60, 114)
            Color(0xFF2A5298), // rgb(42, 82, 152)
          ],
        ),
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            offset: Offset(0, 15),
            blurRadius: 30,
          ),
        ],
      ),
      child: Column(
        children: [
          // Header with name and image
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  flex: 2,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        user?.name.toUpperCase() ?? "BITTU KUMAR",
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                          letterSpacing: 1,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        user?.occupation ?? "Developer",
                        style: TextStyle(
                          color: Color(0xFFFFD700), // Gold color
                          fontWeight: FontWeight.w500,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
                CircleAvatar(
                  radius: 40,
                  backgroundColor: Colors.white,
                  backgroundImage: ResizeImage(
                    NetworkImage(
                      user?.profilePicture ?? 'https://via.placeholder.com/120',
                    ),
                    width: 240,
                  ),
                ),
              ],
            ),
          ),

          // Contact info
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Column(
              children: [
                _infoRow(Icons.phone, user?.mobile ?? "7352050520"),
                SizedBox(height: 8),
                _infoRow(Icons.email, user?.email ?? "bittudev.info@gmail.com"),
              ],
            ),
          ),

          // Footer: Address
          Spacer(),
          Container(
            width: double.infinity,
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              color: Colors.black.withOpacity(0.3),
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(15),
                bottomRight: Radius.circular(15),
              ),
            ),
            child: Row(
              children: [
                Icon(Icons.location_on, color: Colors.white, size: 16),
                SizedBox(width: 8),
                Expanded(
                  // <-- Wrap the Text here
                  child: Text(
                    user?.address ?? "New Delhi",
                    style: TextStyle(color: Colors.white, fontSize: 12),
                    overflow: TextOverflow.ellipsis, // Prevent overflow
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _infoRow(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, color: Color(0xFFFFD700), size: 18),
        SizedBox(width: 8),
        Text(
          text,
          style: TextStyle(color: Colors.white, fontSize: 12),
        ),
      ],
    );
  }
}

class VisitingCardModernGradient extends StatelessWidget {
  const VisitingCardModernGradient({super.key});

  @override
  Widget build(BuildContext context) {
    final user = Provider.of<UserProvider>(context).user;

    return Container(
      height: 240,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Color(0xFF8E2DE2), // rgb(142, 45, 226)
            Color(0xFF4A00E0), // rgb(74, 0, 224)
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 30,
            offset: Offset(0, 15),
          ),
        ],
      ),
      padding: EdgeInsets.all(16),
      child: Column(
        children: [
          // Header with image and name
          Row(
            children: [
              CircleAvatar(
                radius: 40,
                backgroundImage: ResizeImage(
                  NetworkImage(
                    user?.profilePicture ??
                        'https://via.placeholder.com/120', // Default profile
                  ),
                  width: 240,
                ),
                backgroundColor: Colors.white,
              ),
              SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      user?.name.toUpperCase() ?? "BITTU KUMAR",
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                        letterSpacing: 1,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      user?.occupation ?? "Developer",
                      style: TextStyle(
                        color: Color(0xFF00FFDD), // Cyan accent
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: 24),
          // Contact Info
          _infoRow(Icons.phone, user?.mobile ?? "7352050520"),
          SizedBox(height: 14),
          _infoRow(Icons.email, user?.email ?? "bittudev.info@gmail.com"),
          SizedBox(height: 14),
          Expanded(
              child: _infoRow(
                  Icons.pin_drop, user?.address ?? "Sector 10, Rohini")),
        ],
      ),
    );
  }

  Widget _infoRow(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2.5),
      child: Row(
        children: [
          Icon(icon, color: Color(0xFF00FFDD), size: 16),
          SizedBox(width: 8),
          Flexible(
            child: Text(
              text,
              style: TextStyle(color: Colors.white, fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }
}

class VisitingCardImageOverlay extends StatelessWidget {
  const VisitingCardImageOverlay({super.key});

  @override
  Widget build(BuildContext context) {
    final user = Provider.of<UserProvider>(context).user;

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF11998E), // rgb(17, 153, 142)
            Color(0xFF38EF7D), // rgb(56, 239, 125)
          ],
        ),
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 30,
            offset: Offset(0, 15),
          ),
        ],
      ),
      child: Column(
        children: [
          // Top section: Name, Role, Profile Image
          Container(
            padding: EdgeInsets.all(16),
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(
                  color: Colors.white.withOpacity(0.1),
                  width: 2,
                ),
              ),
            ),
            child: Row(
              children: [
                // Name and role
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        (user?.name ?? 'BITTU KUMAR').toUpperCase(),
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1,
                          color: Color(0xFF333333),
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        user?.occupation ?? 'Developer',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
                // Profile Image
                CircleAvatar(
                  radius: 50,
                  backgroundColor: Colors.white,
                  child: CircleAvatar(
                    radius: 45,
                    backgroundImage: ResizeImage(
                      NetworkImage(
                        user?.profilePicture ??
                            "https://srankbazaar.com//API/profilephotos/748744927_profilePicture.jpg",
                      ),
                      width: 270,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ContactRow(
                  icon: Icons.phone,
                  text: user?.mobile ?? '7352050520',
                ),
                SizedBox(height: 10),
                ContactRow(
                  icon: Icons.email,
                  text: user?.email ?? 'bittudev.info@gmail.com',
                ),
              ],
            ),
          ),

          // Bottom Section: Address
          Container(
            decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.2),
                borderRadius: BorderRadius.only(
                    bottomLeft: Radius.circular(18),
                    bottomRight: Radius.circular(18))),
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: Row(
              children: [
                Icon(Icons.location_on, color: Colors.white, size: 18),
                SizedBox(width: 10),
                Expanded(
                  child: Text(
                    maxLines: 2,
                    user?.address ?? 'New Delhi',
                    style: TextStyle(
                      fontSize: 13,
                      color: Color(0xFF333333),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class ContactRow extends StatelessWidget {
  final IconData icon;
  final String text;

  const ContactRow({super.key, required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: Colors.white, size: 20),
        SizedBox(width: 10),
        Text(
          text,
          style: TextStyle(
            color: Color(0xFF333333),
            fontSize: 13,
          ),
        ),
      ],
    );
  }
}

class VisitingCardCenteredGradient extends StatelessWidget {
  const VisitingCardCenteredGradient({super.key});

  @override
  Widget build(BuildContext context) {
    final user = Provider.of<UserProvider>(context).user;

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF333333), // rgb(51, 51, 51)
            Color(0xFFDD1818), // rgb(221, 24, 24)
          ],
        ),
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 30,
            offset: Offset(0, 15),
          ),
        ],
      ),
      child: Column(
        children: [
          // Top section: Profile image + name + subtitle centered
          Container(
            padding: EdgeInsets.all(16),
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(
                  color: Colors.white.withOpacity(0.1),
                  width: 2,
                ),
              ),
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    CircleAvatar(
                      radius: 60,
                      backgroundColor: Colors.white,
                      child: CircleAvatar(
                        radius: 55,
                        backgroundImage: ResizeImage(
                          NetworkImage(
                            user?.profilePicture ??
                                "https://srankbazaar.com//API/profilephotos/748744927_profilePicture.jpg",
                          ),
                          width: 330,
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            (user?.name ?? 'BITTU KUMAR').toUpperCase(),
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 1,
                              color: Colors.white,
                            ),
                          ),
                          SizedBox(height: 10),
                          Text(
                            user?.occupation ?? 'Developer',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                          SizedBox(height: 15),
                          ContactRow1(
                            icon: Icons.phone,
                            text: user?.mobile ?? '0123456789',
                            textColor: Colors.white,
                          ),
                        ],
                      ),
                    )
                  ],
                ),
              ],
            ),
          ),

          // Middle section: Contact Info
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
            child: Column(
              children: [
                SizedBox(height: 10),
                ContactRow1(
                  icon: Icons.email,
                  text: user?.email ?? 'bittudev.info@gmail.com',
                  textColor: Colors.white,
                ),
              ],
            ),
          ),

          // Bottom section: Address
          Container(
            padding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            color: Colors.black.withOpacity(0.3),
            child: Row(
              children: [
                Icon(Icons.location_on, color: Colors.white, size: 18),
                SizedBox(width: 10),
                Expanded(
                  child: Text(
                    maxLines: 2,
                    user?.address ?? 'New Delhi',
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class ContactRow1 extends StatelessWidget {
  final IconData icon;
  final String text;
  final Color textColor;

  const ContactRow1({super.key, 
    required this.icon,
    required this.text,
    this.textColor = Colors.black,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: textColor, size: 20),
        SizedBox(width: 10),
        Text(
          text,
          style: TextStyle(
            fontSize: 13,
            color: textColor,
          ),
        ),
      ],
    );
  }
}

// 5. Vertical Split Card (Image Left, Info Right)
class VisitingCardDiagonalGradient extends StatelessWidget {
  const VisitingCardDiagonalGradient({super.key});

  @override
  Widget build(BuildContext context) {
    final user = Provider.of<UserProvider>(context).user;

    return Container(
      height: 250,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFFFF8177),
            Color(0xFFFF867A),
            Color(0xFFFF8C7F),
            Color(0xFFF99185),
            Color(0xFFCF556C),
            Color(0xFFB12A5B),
          ],
        ),
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 30,
            offset: Offset(0, 15),
          ),
        ],
      ),
      child: Stack(
        children: [
          // Optional: Decorative bubbles (as positioned circles)
          Positioned(
            top: 10,
            left: 30,
            child: _bubble(20, 0.2),
          ),
          Positioned(
            bottom: 20,
            right: 40,
            child: _bubble(15, 0.15),
          ),
          Positioned(
            top: 60,
            right: 100,
            child: _bubble(12, 0.1),
          ),

          // Card content
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                // Top: Name & occupation with floating profile image
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Name & Title
                    Expanded(
                      flex: 3,
                      child: Padding(
                        padding: const EdgeInsets.only(top: 35.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              (user?.name ?? 'BITTU KUMAR').toUpperCase(),
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 1,
                              ),
                            ),
                            SizedBox(height: 5),
                            Text(
                              user?.occupation ?? 'Developer',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    // Profile Image
                    Expanded(
                      flex: 1,
                      child: Container(
                        alignment: Alignment.topRight,
                        child: CircleAvatar(
                          radius: 40,
                          backgroundColor: Colors.white,
                          child: CircleAvatar(
                            radius: 36,
                            backgroundImage: ResizeImage(
                              NetworkImage(
                                user?.profilePicture ??
                                    "https://srankbazaar.com//API/profilephotos/748744927_profilePicture.jpg",
                              ),
                              width: 216,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),

                SizedBox(height: 20),

                // Middle: Contact Info
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _contactRow(Icons.phone, user?.mobile ?? '7352050520'),
                    SizedBox(height: 10),
                    _contactRow(
                        Icons.email, user?.email ?? 'bittudev.info@gmail.com'),
                  ],
                ),

                Spacer(),

                // Bottom: Address
                Container(
                  padding: EdgeInsets.symmetric(vertical: 10),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.3),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.location_on, color: Colors.white, size: 18),
                      SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          user?.address ?? 'New Delhi',
                          style: TextStyle(
                            fontSize: 13,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                )
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _contactRow(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, color: Colors.white, size: 18),
        SizedBox(width: 10),
        Text(
          text,
          style: TextStyle(color: Colors.white, fontSize: 13),
        ),
      ],
    );
  }

  Widget _bubble(double size, double opacity) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(opacity),
        shape: BoxShape.circle,
      ),
    );
  }
}

class VisitingCardColorBlocks extends StatelessWidget {
  const VisitingCardColorBlocks({super.key});

  @override
  Widget build(BuildContext context) {
    final user = Provider.of<UserProvider>(context).user;

    return Container(
      height: 200,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF000046), Color(0xFF1CB5E0)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: Colors.black26,
            blurRadius: 15,
            offset: Offset(0, 10),
          ),
        ],
      ),
      child: Stack(
        children: [
          // Profile Image
          Positioned(
            right: 10,
            top: 15,
            child: Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                image: DecorationImage(
                  image: ResizeImage(
                    NetworkImage(user?.profilePicture ??
                        'https://via.placeholder.com/100'),
                    width: 300,
                  ),
                  fit: BoxFit.cover,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black38,
                    blurRadius: 10,
                    offset: Offset(0, 6),
                  ),
                ],
              ),
            ),
          ),

          // Text content
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                SizedBox(height: 10),
                Text(
                  user?.name.toUpperCase() ?? "BLOCK CORP",
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.2,
                    color: Colors.white,
                  ),
                ),
                Text(
                  user?.occupation ?? "Developer",
                  style: TextStyle(
                    color: Colors.orangeAccent,
                    fontSize: 14,
                  ),
                ),
                SizedBox(height: 8),
                Row(
                  children: [
                    Icon(Icons.phone, color: Colors.orangeAccent, size: 18),
                    SizedBox(width: 8),
                    Text(
                      user?.mobile ?? "0000000000",
                      style: TextStyle(color: Colors.white),
                    ),
                  ],
                ),
                SizedBox(height: 6),
                Row(
                  children: [
                    Icon(Icons.email, color: Colors.orangeAccent, size: 18),
                    SizedBox(width: 8),
                    Text(
                      user?.email ?? "contact@blockcorp.com",
                      style: TextStyle(color: Colors.white),
                    ),
                  ],
                ),
                SizedBox(height: 6),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.location_on,
                        color: Colors.orangeAccent, size: 18),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        user?.address ?? "New Delhi",
                        style: const TextStyle(color: Colors.white),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        softWrap: true,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class VisitingCardSunsetBottom extends StatelessWidget {
  const VisitingCardSunsetBottom({super.key});

  @override
  Widget build(BuildContext context) {
    final user = Provider.of<UserProvider>(context).user;

    return Container(
      height: 200,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFFF12711), Color(0xFFF5AF19)], // Sunset gradient
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: Colors.black26,
            blurRadius: 15,
            offset: Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        children: [
          // Top: Name + Image
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              children: [
                // Name + Title
                Expanded(
                  flex: 2,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        user?.name.toUpperCase() ?? "BITTU KUMAR",
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                          letterSpacing: 1.2,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        user?.occupation ?? "Developer",
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
                // Profile Image
                CircleAvatar(
                  radius: 40,
                  backgroundColor: Colors.white,
                  backgroundImage: ResizeImage(
                    NetworkImage(user?.profilePicture ??
                        'https://via.placeholder.com/100'),
                    width: 240,
                  ),
                ),
              ],
            ),
          ),

          // Middle: Phone & Email
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Column(
              children: [
                _infoRow(Icons.phone, user?.mobile ?? "7352050520"),
                SizedBox(height: 8),
                _infoRow(Icons.email, user?.email ?? "bittudev.info@gmail.com"),
              ],
            ),
          ),

          // Bottom: Address footer
          Spacer(),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            color: Colors.black.withOpacity(0.3),
            child: Row(
              children: [
                Icon(Icons.location_on, color: Colors.white, size: 16),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    user?.address ?? "New Delhi",
                    style: TextStyle(color: Colors.white, fontSize: 12),
                    overflow:
                        TextOverflow.ellipsis, // add this to avoid overflow
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _infoRow(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, color: Colors.white, size: 18),
        SizedBox(width: 8),
        Text(text, style: TextStyle(color: Colors.white)),
      ],
    );
  }
}

class VisitingCardModernBlue extends StatelessWidget {
  const VisitingCardModernBlue({super.key});

  @override
  Widget build(BuildContext context) {
    final user = Provider.of<UserProvider>(context).user;

    return Container(
      height: 230,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF4B6CB7), Color(0xFF182848)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: Colors.black26,
            blurRadius: 15,
            offset: Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        children: [
          // Top Section: Image + Name
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              children: [
                // Left: Profile Picture
                CircleAvatar(
                  radius: 45,
                  backgroundColor: Colors.white,
                  backgroundImage: NetworkImage(
                    user?.profilePicture ?? 'https://via.placeholder.com/100',
                  ),
                ),
                SizedBox(width: 16),
                // Right: Name and Title
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        user?.name.toUpperCase() ?? "BITTU KUMAR",
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1,
                          color: Colors.white,
                        ),
                        textAlign: TextAlign.right,
                      ),
                      SizedBox(height: 4),
                      Text(
                        user?.occupation ?? "Developer",
                        style: TextStyle(
                          fontSize: 14,
                          color: Color(0xFFFF9800),
                        ),
                        textAlign: TextAlign.right,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Middle Section: Contact Info
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Column(
              children: [
                _infoRow(Icons.phone, user?.mobile ?? "7352050520"),
                SizedBox(height: 8),
                _infoRow(Icons.email, user?.email ?? "bittudev.info@gmail.com"),
              ],
            ),
          ),

          // Footer: Address
          Spacer(),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            color: Colors.black.withOpacity(0.3),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.location_on, color: Colors.orangeAccent, size: 18),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    user?.address ?? "New Delhi",
                    style: const TextStyle(color: Colors.white),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    softWrap: true,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _infoRow(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, color: Color(0xFFFF9800), size: 18),
        SizedBox(width: 8),
        Text(text, style: TextStyle(color: Colors.white)),
      ],
    );
  }
}

class VisitingCardMinimalGradient extends StatelessWidget {
  const VisitingCardMinimalGradient({super.key});

  @override
  Widget build(BuildContext context) {
    final user = Provider.of<UserProvider>(context).user;

    return Container(
      height: 240,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF43CEA2), Color(0xFF185A9D)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: Colors.black26,
            blurRadius: 15,
            offset: Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        children: [
          // Top Section: Name + Profile
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                // Left Side: Name + Title
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        user?.name.toUpperCase() ?? "BITTU KUMAR",
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                          letterSpacing: 1,
                        ),
                      ),
                      SizedBox(height: 6),
                      Text(
                        user?.occupation ?? "Developer",
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.white,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
                // Right Side: Profile Picture
                CircleAvatar(
                  radius: 45,
                  backgroundColor: Colors.white,
                  backgroundImage: ResizeImage(
                    NetworkImage(
                      user?.profilePicture ?? 'https://via.placeholder.com/100',
                    ),
                    width: 270,
                  ),
                ),
              ],
            ),
          ),

          // Middle Section: Contact Info
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              children: [
                _infoRow(Icons.phone, user?.mobile ?? "7352050520"),
                SizedBox(height: 10),
                _infoRow(Icons.email, user?.email ?? "bittudev.info@gmail.com"),
              ],
            ),
          ),

          // Footer: Address
          // Footer: Address
          Spacer(),
          Container(
            width: double.infinity,
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              color: Colors.black.withOpacity(0.3),
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(15),
                bottomRight: Radius.circular(15),
              ),
            ),
            child: Row(
              children: [
                Icon(Icons.location_on, color: Colors.white, size: 16),
                SizedBox(width: 8),
                Expanded(
                  // <-- Wrap the Text here
                  child: Text(
                    maxLines: 2,
                    user?.address ?? "New Delhi",
                    style: TextStyle(color: Colors.white, fontSize: 12),
                    overflow: TextOverflow.ellipsis, // Prevent overflow
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _infoRow(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, color: Colors.white, size: 18),
        SizedBox(width: 8),
        Text(text, style: TextStyle(color: Colors.white)),
      ],
    );
  }
}

class VisitingCardDiagonalGradient10 extends StatelessWidget {
  const VisitingCardDiagonalGradient10({super.key});

  @override
  Widget build(BuildContext context) {
    final user = Provider.of<UserProvider>(context).user;

    return Center(
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          // Background bubbles (optional)
          Positioned(
            top: 20,
            left: 30,
            child: _bubble(40, Colors.white.withOpacity(0.05)),
          ),
          Positioned(
            bottom: 40,
            right: 60,
            child: _bubble(30, Colors.white.withOpacity(0.08)),
          ),
          Positioned(
            top: 60,
            right: 30,
            child: _bubble(20, Colors.white.withOpacity(0.04)),
          ),
          Positioned(
            bottom: 10,
            left: 10,
            child: _bubble(15, Colors.white.withOpacity(0.06)),
          ),

          // Card Body
          Container(
            height: 230,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Color(0xFF3A1C71),
                  Color(0xFFD76D77),
                  Color(0xFFFFAF7B),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(15),
              boxShadow: [
                BoxShadow(
                  color: Colors.black26,
                  blurRadius: 15,
                  offset: Offset(0, 10),
                ),
              ],
            ),
            child: Column(
              children: [
                // Top Section
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 48, 16, 16),
                  child: Row(
                    children: [
                      // Name and Title
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              user!.name.toUpperCase(),
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                                letterSpacing: 1,
                              ),
                            ),
                            SizedBox(height: 6),
                            Text(
                              user.occupation,
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.white,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                // Middle Section
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Column(
                    children: [
                      _infoRow(Icons.phone, user.mobile),
                      SizedBox(height: 10),
                      _infoRow(Icons.email, user.email),
                    ],
                  ),
                ),
// Footer: Address
                Spacer(),
                Container(
                  width: double.infinity,
                  padding: EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.3),
                    borderRadius: BorderRadius.only(
                      bottomLeft: Radius.circular(15),
                      bottomRight: Radius.circular(15),
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.location_on, color: Colors.white, size: 16),
                      SizedBox(width: 8),
                      Expanded(
                        // <-- Wrap the Text here
                        child: Text(
                          maxLines: 2,

                          user.address,
                          style: TextStyle(color: Colors.white, fontSize: 12),
                          overflow: TextOverflow.ellipsis, // Prevent overflow
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Floating Image
          Positioned(
            right: 10,
            bottom: 50,
            child: CircleAvatar(
              radius: 60,
              backgroundColor: Colors.white,
              backgroundImage: ResizeImage(
                NetworkImage(user.profilePicture),
                width: 360,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _infoRow(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, color: Colors.white, size: 18),
        SizedBox(width: 8),
        Text(text, style: TextStyle(color: Colors.white)),
      ],
    );
  }

  Widget _bubble(double size, Color color) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );
  }
}
