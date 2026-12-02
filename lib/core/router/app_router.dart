import 'package:flutter/material.dart';
import 'package:qatar_teachers/core/screens/student_navigation_screen.dart';
import 'package:qatar_teachers/core/screens/teacher_navigation_screen.dart';
import 'package:qatar_teachers/features/auth/presentation/screens/change_password_screen.dart';
import 'package:qatar_teachers/features/auth/presentation/screens/login_screen.dart';
import 'package:qatar_teachers/features/auth/presentation/screens/register_screen.dart';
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
  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case AppRoutes.splash:
        return MaterialPageRoute(builder: (_) => const SplashScreen());
      case AppRoutes.onBoarding:
        return MaterialPageRoute(builder: (_) => OnboardingScreen());
      case AppRoutes.register:
        return MaterialPageRoute(builder: (_) => RegisterScreen());
      case AppRoutes.login:
        return MaterialPageRoute(builder: (_) => LoginScreen());
      case AppRoutes.studentNavigation:
        return MaterialPageRoute(builder: (_) => StudentNavigationScreen());
      case AppRoutes.teacherNavigation:
        return MaterialPageRoute(builder: (_) => TeacherNavigationScreen());
      case AppRoutes.changePassword:
        return MaterialPageRoute(builder: (_) => const ChangePasswordScreen());
      case AppRoutes.studentBookingDetails:
        final id = settings.arguments as int;
        return MaterialPageRoute(
          builder: (_) => StudentBookingDetailsScreen(bookingId: id),
        );
      case AppRoutes.teacherNotifications:
        return MaterialPageRoute(
          builder: (_) => const TeacherNotificationsScreen(),
        );
      case AppRoutes.teacherChatScreen:
        final args = settings.arguments as TeacherChatArgs;
        return MaterialPageRoute(
          builder: (_) => TeacherChatScreen(
            teacherId: args.teacherId,
            teacherName: args.teacherName,
          ),
        );
      case AppRoutes.addCourse:
        return MaterialPageRoute(builder: (_) => const AddCourseScreen());
      case AppRoutes.allCourses:
        return MaterialPageRoute(builder: (_) => const AllCoursesScreen());
      case AppRoutes.studentNotifications:
        return MaterialPageRoute(
          builder: (_) => const StudentNotificationsScreen(),
        );
      case AppRoutes.courseDetails:
        final courseId = settings.arguments as int;
        return MaterialPageRoute(
          builder: (_) => CourseDetailsScreen(courseId: courseId),
        );
      case AppRoutes.editCourse:
        final course = settings.arguments as CourseEntity;
        return MaterialPageRoute(
          builder: (_) => EditCourseScreen(course: course),
        );

      case AppRoutes.teacherBookingDetails:
        final bookingId = settings.arguments as int;
        return MaterialPageRoute(
          builder: (_) => TeacherBookingDetailsScreen(bookingId: bookingId),
        );

      case AppRoutes.teacherConversations:
        return MaterialPageRoute(
          builder: (_) => const TeacherConversationsScreen(),
        );

      case AppRoutes.studentConversations:
        return MaterialPageRoute(
          builder: (_) => const StudentConversationsScreen(),
        );
      case AppRoutes.studentChat:
        final args = settings.arguments as StudentChatArgs;
        return MaterialPageRoute(
          builder: (_) => StudentChatScreen(
            studentId: args.studentId,
            studentName: args.studentName,
          ),
        );

      default:
        return MaterialPageRoute(
          builder: (_) =>
              const Scaffold(body: Center(child: Text("Not Found"))),
        );
    }
  }
}
