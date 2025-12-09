import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import '../../../Model/Static/MenuItems.dart';
final menuItems = <MenuItem>[
  MenuItem(
    'business',
    'Manage your business listings',
    FontAwesomeIcons.building,
    const Color(0xFFE7F3FF),
  ),
  MenuItem(
    'humanResource',
    'Jobs, hiring & profiles',
    FontAwesomeIcons.userTie,
    const Color(0xFFEDE7F6),
  ),
  MenuItem(
    'digitalPoster',
    'Create and share posters',
    FontAwesomeIcons.fileImage,
    const Color(0xFFEDE7F6),
  ),
  MenuItem(
    'digitalVisitingCard',
    'Your Digital Identity', // और प्रोफेशनल लगेगा
    FontAwesomeIcons.idCard, // बेहतर visiting card icon
    const Color(0xFFE3F2FD),
  ),

  MenuItem(
    'adSet',
    'Grow with Ads', // छोटा, attractive tagline
    FontAwesomeIcons.bullhorn, // promotion/ad campaign feel
    const Color(0xFFFFEBEE),
  ),
  MenuItem(
    'referEarn',
    'Refer and Earn',
    FontAwesomeIcons.userPlus, // Invite / refer का perfect icon
    const Color(0xFFE7F3FF),
  ),



];

