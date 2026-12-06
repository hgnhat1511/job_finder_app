import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:job_finder_app/member.dart';

class SessionHelper {
  static Future<bool> save(Member member) async {
    try {
      SharedPreferences shared = await SharedPreferences.getInstance();
      await shared.setString('memberId', member.id);
      await shared.setString('role', member.roleName ?? '');
      await shared.setString('email', member.email);
      await shared.setString('givenName', member.givenName);
      await shared.setString('surname', member.surname);
      await shared.setString('companyName', member.companyName ?? '');
      return true;
    } catch (ex) {
      debugPrint(ex.toString());
      return false;
    }
  }

  static Future<String?> get memberId async {
    SharedPreferences shared = await SharedPreferences.getInstance();
    return shared.getString('memberId');
  }

  static Future<String?> get role async {
    SharedPreferences shared = await SharedPreferences.getInstance();
    return shared.getString('role');
  }

  static Future<String?> get email async {
    SharedPreferences shared = await SharedPreferences.getInstance();
    return shared.getString('email');
  }

  static Future<String?> get givenName async {
    SharedPreferences shared = await SharedPreferences.getInstance();
    return shared.getString('givenName');
  }

  static Future<String?> get surname async {
    SharedPreferences shared = await SharedPreferences.getInstance();
    return shared.getString('surname');
  }

  static Future<String?> get companyName async {
    SharedPreferences shared = await SharedPreferences.getInstance();
    return shared.getString('companyName');
  }

  static Future<String?> get rememberedEmail async {
    SharedPreferences shared = await SharedPreferences.getInstance();
    return shared.getString('rememberedEmail');
  }

  static Future<void> setRememberedEmail(String? email) async {
    SharedPreferences shared = await SharedPreferences.getInstance();
    if (email == null || email.trim().isEmpty) {
      await shared.remove('rememberedEmail');
    } else {
      await shared.setString('rememberedEmail', email.trim());
    }
  }

  static Future<void> delete() async {
    SharedPreferences shared = await SharedPreferences.getInstance();
    await shared.remove('memberId');
    await shared.remove('role');
    await shared.remove('email');
    await shared.remove('givenName');
    await shared.remove('surname');
    await shared.remove('companyName');
  }
}
