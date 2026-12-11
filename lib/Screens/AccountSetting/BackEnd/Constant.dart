import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import '../../../Model/Static/MenuItems.dart';

final menuItems = <MenuItem>[
  MenuItem(
    'business',
    'manage_business_listings',
    FontAwesomeIcons.building.data,
    const Color(0xFFE7F3FF),
  ),
  MenuItem(
    'humanResource',
    'jobs_hiring_profiles',
    FontAwesomeIcons.userTie.data,
    const Color(0xFFEDE7F6),
  ),
  MenuItem(
    'digitalPoster',
    'create_share_posters',
    FontAwesomeIcons.fileImage.data,
    const Color(0xFFEDE7F6),
  ),
  MenuItem(
    'digitalVisitingCard',
    'your_digital_identity', // और प्रोफेशनल लगेगा
    FontAwesomeIcons.idCard.data, // बेहतर visiting card icon
    const Color(0xFFE3F2FD),
  ),
  MenuItem(
    'adSet',
    'grow_with_ads', // छोटा, attractive tagline
    FontAwesomeIcons.bullhorn.data, // promotion/ad campaign feel
    const Color(0xFFFFEBEE),
  ),
  MenuItem(
    'referEarn',
    'refer_and_earn',
    FontAwesomeIcons.userPlus.data, // Invite / refer का perfect icon
    const Color(0xFFE7F3FF),
  ),
];
