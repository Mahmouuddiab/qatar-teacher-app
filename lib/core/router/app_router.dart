import 'package:flutter/material.dart';
import 'package:qatar_teachers/core/screens/student_navigation_screen.dart';
import 'package:qatar_teachers/core/screens/teacher_navigation_screen.dart';
import 'package:qatar_teachers/features/auth/presentation/screens/change_password_screen.dart';
import 'package:qatar_teachers/features/auth/presentation/screens/forgot_password_screen.dart';
import 'package:qatar_teachers/features/auth/presentation/screens/login_screen.dart';
import 'package:qatar_teachers/features/auth/presentation/screens/register_screen.dart';
import 'package:qatar_teachers/features/auth/presentation/screens/verify_reset_otp_screen.dart';
import 'package:qatar_teachers/features/chat/presentation/screens/teacher_chat_screen.dart';
import 'package:qatar_teachers/features/chat/presentation/screens/teacher_conversations_screen.dart';
import 'package:qatar_teachers/features/splash/screen/splash_screen.dart';
import '../../features/chat/presentation/screens/student_chat_screen.dart';
import '../../features/chat/presentation/screens/student_conversation_screen.dart';
import '../../features/on boarding/screen/onboarding_screen.dart';
import '../../features/student side/booking/presentation/screens/student_booking_details_screen.dart';
import '../../features/student side/notifications/presentation/screen/student_notifications_screen.dart';
import '../../features/teacher side/booking/presentation/screens/teacher_booking_details_screen.dart';
import '../../features/teacher side/home/domain/entities/course_entity.dart';
import '../../features/teacher side/home/presentation/screens/add_course_screen.dart';
import '../../features/teacher side/home/presentation/screens/all_courses_screen.dart';
import '../../features/teacher side/home/presentation/screens/course_details_screen.dart';
import '../../features/teacher side/home/presentation/screens/edit_course_screen.dart';
import '../../features/teacher side/notifications/presentation/screens/teacher_notifications_screen.dart';
import 'app_routes.dart';

class AppRouter {
  AppRouter._();

  static Route<dynamic> generateRoute(RouteSettings settings) {
    final args = settings.arguments;

    switch (settings.name) {
    // ───────────── General ─────────────
      case AppRoutes.splash:
        return _page(const SplashScreen());

      case AppRoutes.onBoarding:
        return _page(OnboardingScreen());

    // ───────────── Auth ─────────────
      case AppRoutes.register:
        return _page(RegisterScreen());

      case AppRoutes.login:
        return _page(LoginScreen());

      case AppRoutes.changePassword:
        return _page(const ChangePasswordScreen());

      case AppRoutes.forgotPassword:
        return _page(const ForgotPasswordScreen());

      case AppRoutes.verifyResetOtp:
        if (args is! String) return _notFound();
        return _page(VerifyResetOtpScreen(email: args));

    // ───────────── Navigation ─────────────
      case AppRoutes.studentNavigation:
        return _page(StudentNavigationScreen());

      case AppRoutes.teacherNavigation:
        return _page(TeacherNavigationScreen());

    // ───────────── Teacher: courses ─────────────
      case AppRoutes.addCourse:
        return _page(const AddCourseScreen());

      case AppRoutes.allCourses:
        return _page(const AllCoursesScreen());

      case AppRoutes.courseDetails:
        if (args is! int) return _notFound();
        return _page(CourseDetailsScreen(courseId: args));

      case AppRoutes.editCourse:
        if (args is! CourseEntity) return _notFound();
        return _page(EditCourseScreen(course: args));

    // ───────────── Bookings ─────────────
      case AppRoutes.teacherBookingDetails:
        if (args is! int) return _notFound();
        return _page(TeacherBookingDetailsScreen(bookingId: args));

      case AppRoutes.studentBookingDetails:
        if (args is! int) return _notFound();
        return _page(StudentBookingDetailsScreen(bookingId: args));

    // ───────────── Notifications ─────────────
      case AppRoutes.teacherNotifications:
        return _page(const TeacherNotificationsScreen());

      case AppRoutes.studentNotifications:
        return _page(const StudentNotificationsScreen());

    // ───────────── Chat ─────────────
      case AppRoutes.teacherConversations:
        return _page(const TeacherConversationsScreen());

      case AppRoutes.studentConversations:
        return _page(const StudentConversationsScreen());

      case AppRoutes.teacherChatScreen:
        if (args is! TeacherChatArgs) return _notFound();
        return _page(
          TeacherChatScreen(
            teacherId: args.teacherId,
            teacherName: args.teacherName,
          ),
        );

      case AppRoutes.studentChat:
        if (args is! StudentChatArgs) return _notFound();
        return _page(
          StudentChatScreen(
            studentId: args.studentId,
            studentName: args.studentName,
          ),
        );

      default:
        return _notFound();
    }
  }

  static MaterialPageRoute<dynamic> _page(Widget screen) {
    return MaterialPageRoute(builder: (_) => screen);
  }

  static Route<dynamic> _notFound() {
    return MaterialPageRoute(
      builder: (_) => const Scaffold(body: Center(child: Text("Not Found"))),
    );
  }
}