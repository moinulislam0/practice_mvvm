import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:practice/presentation/home_screen/viewModel/getPrescription_resume_provider.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key, this.onOpenDrawer});

  final VoidCallback? onOpenDrawer;

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      ref.read(getPrescriptionResumeProvider.notifier).getPreScription();
    });
  }

  @override
  Widget build(BuildContext context) {
    final suggestedState = ref.watch(getPrescriptionResumeProvider);
    

    final List  suggestedList = (suggestedState.getModel?.data as  List) ?? [];

    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(80),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: CustomeAppBarHome(
              onProfileTap: widget.onOpenDrawer,
              name: "User Name",
              email: "user@example.com",
            ),
          ),
        ),
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          await ref.read(getPrescriptionResumeProvider.notifier).getPreScription();
        },
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const RemainingProgressWidget(),
              const SizedBox(height: 20),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 16),
                child: Text(
                  "Your Prescribed Video",
                  style: TextStyle(color: Colors.black87, fontSize: 18, fontWeight: FontWeight.w600),
                ),
              ),
              const Padding(
                padding: EdgeInsets.all(16),
                child: WorkoutWidget(),
              ),
              const SizedBox(height: 15),
              Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: Colors.white,
                  border: Border.all(color: Colors.grey.withOpacity(0.2), width: 1),
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(30),
                    topRight: Radius.circular(30),
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      const SizedBox(height: 10),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: const [
                          Text(
                            "Suggested Videos",
                            style: TextStyle(color: Colors.black, fontSize: 18, fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),

                      // // --- লজিক সেকশন ---
                      // if (suggestedState.isloading)
                      //   const Center(child: Padding(padding: EdgeInsets.all(40.0), child: CircularProgressIndicator()))
                      // else if (suggestedState.erromessage != null)
                      //   Center(child: Padding(padding: EdgeInsets.all(40.0), child: Text(suggestedState.erromessage!, style: const TextStyle(color: Colors.red))))
                      // else if (suggestedList.isEmpty) // এখানে ভুল ছিল, ঠিক করা হয়েছে
                      //   const Center(child: Padding(padding: EdgeInsets.all(40.0), child: Text("No videos available.")))
                      // else
                        GridView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: suggestedList.length,
                          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            crossAxisSpacing: 12,
                            mainAxisSpacing: 15,
                            mainAxisExtent: 210,
                          ),
                          itemBuilder: (context, index) {
                            final item = suggestedList[index];
                            return SuggestionVideoWidget(
                              categoryName: item.category ?? "Gym", 
                              title: item.title ?? "No Title",
                              duration: item.duration ?? "0 min",
                              level: item.level ?? "Beginner",
                              imageUrl: item.image,
                            );
                          },
                        ),
                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// --- হেল্পার উইজেটগুলো আগের মতোই থাকবে (পরিবর্তন প্রয়োজন নেই) ---
class CustomeAppBarHome extends StatelessWidget {
  final VoidCallback? onProfileTap;
  final String? name;
  final String? email;
  const CustomeAppBarHome({super.key, this.onProfileTap, this.name, this.email});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        GestureDetector(
          onTap: onProfileTap,
          child: CircleAvatar(radius: 25, backgroundColor: Colors.grey[300], child: const Icon(Icons.person, color: Colors.white)),
        ),
        const SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(name ?? "Guest", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            Text(email ?? "", style: const TextStyle(color: Colors.grey, fontSize: 12)),
          ],
        ),
        const Spacer(),
        IconButton(onPressed: () {}, icon: const Icon(Icons.notifications_none)),
      ],
    );
  }
}

class RemainingProgressWidget extends StatelessWidget {
  const RemainingProgressWidget({super.key});
  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: Colors.blueAccent, borderRadius: BorderRadius.circular(15)),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: const [
          Text("Your Weekly Progress", style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
          CircularProgressIndicator(value: 0.7, color: Colors.white, backgroundColor: Colors.white24),
        ],
      ),
    );
  }
}

class WorkoutWidget extends StatelessWidget {
  const WorkoutWidget({super.key});
  @override
  Widget build(BuildContext context) {
    return Container(
      height: 180,
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.black12,
        borderRadius: BorderRadius.circular(15),
        image: const DecorationImage(image: NetworkImage('https://via.placeholder.com/400x200'), fit: BoxFit.cover),
      ),
      child: Stack(
        children: [
          Center(child: Icon(Icons.play_circle_fill, size: 50, color: Colors.white.withOpacity(0.8))),
          Positioned(
            bottom: 10, left: 10,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: const [
                Text("Chest Workout", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                Text("12 Mins | Pro", style: TextStyle(color: Colors.white70, fontSize: 12)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class SuggestionVideoWidget extends StatelessWidget {
  final String categoryName;
  final String title;
  final String duration;
  final String level;
  final String? imageUrl;

  const SuggestionVideoWidget({super.key, required this.categoryName, required this.title, required this.duration, required this.level, this.imageUrl});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 4)]),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 100,
            decoration: BoxDecoration(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
              image: DecorationImage(image: NetworkImage(imageUrl ?? 'https://via.placeholder.com/150'), fit: BoxFit.cover),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(categoryName, style: const TextStyle(color: Colors.blue, fontSize: 10, fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                Text(title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(duration, style: const TextStyle(fontSize: 10, color: Colors.grey)),
                    Text(level, style: const TextStyle(fontSize: 10, color: Colors.grey)),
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