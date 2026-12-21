import '../../../../utils/app_imports.dart';
import '../dashboard_screen/widgets/add_property_floating.dart';
import 'my_projects_screen_controller.dart';

class MyProjectsScreen extends StatefulWidget {
  const MyProjectsScreen({super.key});

  @override
  State<MyProjectsScreen> createState() => _MyProjectsScreenState();
}

class _MyProjectsScreenState extends State<MyProjectsScreen> {
  final _con = Get.put(MyProjectsScreenController());
  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      floatingActionButton: CustomFloating(text: 'Add Project'),
    );
  }
}
