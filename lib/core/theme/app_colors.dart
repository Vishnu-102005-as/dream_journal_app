import 'package:flutter/material.dart';

abstract final class AppColors {
  static const backgroundTop = Color(0xFF1D1458);
  static const backgroundMiddle = Color(0xFF2A1C6E);
  static const backgroundBottom = Color(0xFF1A1048);
  static const navigationBar = Color(0xE6120A3E); // ~90% opacity
  static const canvasDim = Color(0x8C0A0528); // 55% opacity

  static const darkBackgroundGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [
      backgroundTop,
      backgroundMiddle,
      backgroundBottom,
    ],
  );

  static const panel = Color(0xFFECE6FF);
  static const row = Color(0xFFF8F5FF);
  static const field = Color(0xFFF6F2FF);
  static const photoFrame = Color(0xFFF3EEFF);
  static const stickyNote = Color(0xFFE6DCFF);
  static const editButton = Color(0xFFD9CEFF);

  static const primary = Color(0xFF6F4FD8);
  static const addButton = Color(0xFF8B6FF0);
  static const activeTab = Color(0xFFA58BFF);
  static const pin = Color(0xFFA58BFF);
  static const passcodeDot = Color(0xFFB69CFF);
  static const calendarDot = Color(0xFFB69CFF);

  static const homeTile1 = Color(0xFF5A3DC4);
  static const homeTile2 = Color(0xFF7C5FD8);
  static const homeTile3 = Color(0xFFA98FF0);
  static const homeTile4 = Color(0xFF6A4FC8);
  static const homeTile5 = Color(0xFF3D2A8A);

  static const voiceRing = Color(0xFF8B6FF0);
  static const voiceCircle = Color(0xFF6A4FC8);
  static const recordButton = Color(0xFFC9A8FF);
  static const stopButton = Color(0xFFA56EE8);
  static const dottedLine = Color(0xFF8F7AD8);

  static const darkText = Color(0xFFEFEAFF);
  static const darkIcon = Color(0xFFE9DEFE);
  static const darkMuted = Color(0xFFCFC5F7);
  static const darkMuted2 = Color(0xFFC4B8F4);
  static const darkMuted3 = Color(0xFFBFB2F2);
  static const darkMuted4 = Color(0xFFD3C8F8);

  static const lightText = Color(0xFF2A1D5E);
  static const lightBody = Color(0xFF3A2D70);
  static const lightBody2 = Color(0xFF4A3A8C);
  static const lightButtonText = Color(0xFF3A2A86);
  static const lightMuted = Color(0xFF5B4A99);
  static const placeholder = Color(0xFF6A5AA6);
  static const white = Color(0xFFFFFFFF);

  static const border = Color(0xFFCDBFF5);
  static const borderStrong = Color(0xFFB9ACF0);

  static const violetOceanGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFF5B3FB0),
      Color(0xFFC79BD8),
      Color(0xFF3D2A8A),
    ],
  );

  static const cityCloudsGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFF8C6BD0),
      Color(0xFFE0B6E8),
      Color(0xFF6A4FB8),
    ],
  );

  static const quietGardenGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFF2A2A6E),
      Color(0xFF4B8C9A),
      Color(0xFF2B1F6A),
    ],
  );

  static const storyHeroGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFF5A3FB0),
      Color(0xFFA77BD2),
      Color(0xFFF0C4E4),
      Color(0xFFD9A9DD),
    ],
  );

  static const storyCastle = Color(0xFF3A2A86);
  static const storyClouds = Color(0xFFF6E3F4);
}