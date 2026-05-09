import 'package:flutter/material.dart';
import 'package:google_nav_bar/google_nav_bar.dart';
import 'dart:ui';
import 'dart:async';
import 'dart:math' as math;
import '../db/database_helper.dart';
import '../models/company_model.dart';
import 'project_list_screen.dart';
import 'worker_list_screen.dart';
import 'settings_screen.dart';
import 'about_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  // --- SPLASH SCREEN STATE ---
  bool _showSplash = true;
  late AnimationController _splashEntranceController;
  late AnimationController _splashFluidController;
  late Animation<double> _splashFadeAnimation;
  late Animation<Offset> _splashSlideAnimation;

  // --- HOME SCREEN STATE ---
  late List<Company> companies = [];
  Map<String, dynamic> globalStats = {
    'totalProjects': 0,
    'completed': 0,
    'ongoing': 0,
    'totalKW': 0.0,
  };
  bool isLoading = true;
  int _selectedIndex = 0;
  late PageController _pageController;

  // TITLES FOR SLIDER REPRESENTATION
  final List<String> _pageTitles = [
    "EXECUTIVE DASHBOARD",
    "CORPORATE PARTNERS",
    "ENGINEERING TEAM",
  ];

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
    refreshData();

    // --- INITIALIZE SPLASH ANIMATIONS ---
    _splashEntranceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );
    _splashFadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _splashEntranceController,
        curve: const Interval(0.2, 1.0, curve: Curves.easeOut),
      ),
    );
    _splashSlideAnimation =
        Tween<Offset>(begin: const Offset(0, 0.1), end: Offset.zero).animate(
          CurvedAnimation(
            parent: _splashEntranceController,
            curve: Curves.easeOutQuart,
          ),
        );

    _splashFluidController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat(reverse: true);

    _splashEntranceController.forward();

    // Remove splash screen after 4.5 seconds
    Timer(const Duration(milliseconds: 4500), () {
      if (mounted) {
        setState(() {
          _showSplash = false;
        });
      }
    });
  }

  @override
  void dispose() {
    _splashEntranceController.dispose();
    _splashFluidController.dispose();
    _pageController.dispose();
    super.dispose();
  }

  Future refreshData() async {
    setState(() => isLoading = true);
    companies = await DatabaseHelper.instance.readAllCompanies();
    globalStats = await DatabaseHelper.instance.getGlobalStats();
    setState(() => isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 1000),
      switchInCurve: Curves.easeInOut,
      switchOutCurve: Curves.easeInOut,
      child: _showSplash ? _buildSplashScreen() : _buildMainHomeScreen(),
    );
  }

  // ==========================================
  // --- BRIGHT LIQUID GLASS SPLASH SCREEN ---
  // ==========================================
  Widget _buildSplashScreen() {
    return Scaffold(
      key: const ValueKey("SplashScreen"),
      backgroundColor: const Color(
        0xFFF0F4F8,
      ), // Soft bright daylight background
      body: Stack(
        alignment: Alignment.center,
        children: [
          // --- LIQUID BLOBS BACKGROUND ---
          AnimatedBuilder(
            animation: _splashFluidController,
            builder: (context, child) {
              return Stack(
                children: [
                  // Warm Solar Gold Blob
                  Positioned(
                    top:
                        MediaQuery.of(context).size.height * 0.05 +
                        (math.sin(_splashFluidController.value * math.pi) * 50),
                    left:
                        MediaQuery.of(context).size.width * 0.05 -
                        (math.cos(_splashFluidController.value * math.pi) * 50),
                    child: Transform.rotate(
                      angle: _splashFluidController.value * math.pi * 0.5,
                      child: Transform.scale(
                        scale: 1.0 + (_splashFluidController.value * 0.1),
                        child: Container(
                          width: MediaQuery.of(context).size.width * 0.9,
                          height: MediaQuery.of(context).size.width * 0.9,
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: LinearGradient(
                              colors: [Color(0xFFFFD54F), Color(0xFFFF9800)],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  // Soft Sky Blue Blob
                  Positioned(
                    bottom:
                        MediaQuery.of(context).size.height * 0.05 -
                        (math.sin(_splashFluidController.value * math.pi) * 60),
                    right:
                        MediaQuery.of(context).size.width * 0.05 +
                        (math.cos(_splashFluidController.value * math.pi) * 40),
                    child: Transform.rotate(
                      angle: -_splashFluidController.value * math.pi * 0.3,
                      child: Transform.scale(
                        scale: 1.0 + ((1 - _splashFluidController.value) * 0.1),
                        child: Container(
                          width: MediaQuery.of(context).size.width * 0.8,
                          height: MediaQuery.of(context).size.width * 0.8,
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: LinearGradient(
                              colors: [Color(0xFF4FC3F7), Color(0xFF0288D1)],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),

          // Massive Blur over the blobs to create the smooth liquid blend
          Positioned.fill(
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 80, sigmaY: 80),
              child: Container(color: Colors.transparent),
            ),
          ),

          // --- CENTER BRIGHT GLASS CARD ---
          FadeTransition(
            opacity: _splashFadeAnimation,
            child: SlideTransition(
              position: _splashSlideAnimation,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(40),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
                  child: Container(
                    width: MediaQuery.of(context).size.width * 0.85,
                    padding: const EdgeInsets.symmetric(
                      vertical: 60,
                      horizontal: 30,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.4), // Frosted white
                      borderRadius: BorderRadius.circular(40),
                      border: Border.all(
                        color: Colors.white.withOpacity(0.8),
                        width: 1.5,
                      ), // Specular highlight
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          blurRadius: 60,
                          offset: const Offset(0, 30),
                        ),
                      ],
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Animated Icon Wrapper
                        AnimatedBuilder(
                          animation: _splashFluidController,
                          builder: (context, child) {
                            return Container(
                              width: 110,
                              height: 110,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(
                                  30 +
                                      (math.sin(
                                            _splashFluidController.value *
                                                math.pi,
                                          ) *
                                          10),
                                ),
                                gradient: LinearGradient(
                                  colors: [
                                    Colors.white,
                                    Colors.white.withOpacity(0.4),
                                  ],
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                ),
                                border: Border.all(
                                  color: Colors.white,
                                  width: 2,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: const Color(
                                      0xFFFF9800,
                                    ).withOpacity(0.2),
                                    blurRadius: 25,
                                    offset: const Offset(0, 10),
                                  ),
                                ],
                              ),
                              child: const Icon(
                                Icons.solar_power_rounded,
                                size: 60,
                                color: Color(0xFFFF9800),
                              ),
                            );
                          },
                        ),
                        const SizedBox(height: 20),

                        // Main Titles
                        const Text(
                          "LUMEN GRID",
                          style: TextStyle(
                            fontSize: 34,
                            fontWeight: FontWeight.w900,
                            color: Color(0xFF1A2630),
                            letterSpacing: 4,
                          ),
                        ),
                        const SizedBox(height: 5),
                        const Text(
                          "ENTERPRISE ERP SYSTEM",
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFFFF9800),
                            letterSpacing: 3,
                          ),
                        ),
                        const SizedBox(height: 50),

                        // Animated Liquid Loading Bar
                        Container(
                          width: double.infinity,
                          height: 8,
                          decoration: BoxDecoration(
                            color: const Color(0xFF1A2630).withOpacity(0.05),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: Colors.white.withOpacity(0.6),
                            ),
                          ),
                          child: Stack(
                            children: [
                              AnimatedBuilder(
                                animation: _splashFluidController,
                                builder: (context, child) {
                                  return Positioned(
                                    left:
                                        -150 +
                                        (_splashFluidController.value *
                                            400), // Simulates the fluid sweep
                                    child: Container(
                                      width: 150,
                                      height: 8,
                                      decoration: BoxDecoration(
                                        gradient: const LinearGradient(
                                          colors: [
                                            Color(0xFFFFD54F),
                                            Color(0xFFFF9800),
                                          ],
                                        ),
                                        borderRadius: BorderRadius.circular(20),
                                        boxShadow: [
                                          BoxShadow(
                                            color: const Color(
                                              0xFFFF9800,
                                            ).withOpacity(0.4),
                                            blurRadius: 10,
                                          ),
                                        ],
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 15),
                        const Text(
                          "Warming up systems...",
                          style: TextStyle(
                            color: Color(0xFF546E7A),
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1,
                          ),
                        ),

                        const SizedBox(height: 40),

                        // Developer Signature inside the card
                        const Column(
                          children: [
                            Text(
                              "SYSTEM DEVELOPER",
                              style: TextStyle(
                                fontSize: 9,
                                color: Color(0xFF78909C),
                                letterSpacing: 2,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            SizedBox(height: 3),
                            Text(
                              "DANIAL MALIK",
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w900,
                                color: Color(0xFF1A2630),
                                letterSpacing: 2,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // --- MAIN HOME SCREEN UI ---
  // ==========================================
  Widget _buildMainHomeScreen() {
    return Scaffold(
      key: const ValueKey("MainScreen"),
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        elevation: 0,
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF0F2027), Color(0xFF203A43), Color(0xFF2C5364)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
        title: const Text(
          'LUMEN GRID',
          style: TextStyle(
            fontWeight: FontWeight.w900,
            letterSpacing: 2.5,
            color: Colors.white,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.info_outline, color: Colors.amber),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const AboutScreen()),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.settings, color: Colors.white),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const SettingsScreen()),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 20),
            decoration: BoxDecoration(
              color: const Color(0xFF2C5364),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  _pageTitles[_selectedIndex],
                  style: const TextStyle(
                    color: Colors.amber,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.2,
                    fontSize: 13,
                  ),
                ),
                Row(
                  children: List.generate(
                    3,
                    (index) => Container(
                      margin: const EdgeInsets.only(left: 4),
                      width: _selectedIndex == index ? 20 : 6,
                      height: 6,
                      decoration: BoxDecoration(
                        color: _selectedIndex == index
                            ? Colors.amber
                            : Colors.white30,
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: PageView(
              controller: _pageController,
              onPageChanged: (index) => setState(() => _selectedIndex = index),
              children: [
                _buildModernDashboard(),
                _buildModernCompanies(),
                const WorkerListScreen(),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(blurRadius: 20, color: Colors.black.withOpacity(.1)),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 15.0, vertical: 8),
          child: GNav(
            rippleColor: Colors.grey[300]!,
            hoverColor: Colors.grey[100]!,
            gap: 8,
            activeColor: Colors.orangeAccent,
            iconSize: 24,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            duration: const Duration(milliseconds: 400),
            tabBackgroundColor: Colors.orangeAccent.withOpacity(0.1),
            color: Colors.black54,
            tabs: const [
              GButton(icon: Icons.grid_view_rounded, text: 'Dashboard'),
              GButton(icon: Icons.business_rounded, text: 'Companies'),
              GButton(icon: Icons.group_rounded, text: 'Team'),
            ],
            selectedIndex: _selectedIndex,
            onTabChange: (index) {
              _pageController.animateToPage(
                index,
                duration: const Duration(milliseconds: 500),
                curve: Curves.easeOutQuart,
              );
            },
          ),
        ),
      ),
    );
  }

  // --- DASHBOARD (TAB 1) ---
  Widget _buildModernDashboard() {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          _buildWelcomeHeader(),
          const SizedBox(height: 25),
          _buildPowerCard(),
          const SizedBox(height: 20),
          Row(
            children: [
              _buildSmallStatCard(
                "Ongoing",
                globalStats['ongoing'].toString(),
                Icons.pending_actions,
                Colors.blue,
              ),
              const SizedBox(width: 15),
              _buildSmallStatCard(
                "Done",
                globalStats['completed'].toString(),
                Icons.task_alt,
                Colors.green,
              ),
            ],
          ),
          const SizedBox(height: 25),
          _buildSectionHeader("Quick Summary"),
          const SizedBox(height: 15),
          _buildSummaryList(),
        ],
      ),
    );
  }

  Widget _buildWelcomeHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Welcome, Dear User",
              style: TextStyle(color: Colors.grey[600], fontSize: 16),
            ),
            const Text(
              "System Overview",
              style: TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.bold,
                color: Color(0xFF2C5364),
              ),
            ),
          ],
        ),
        const CircleAvatar(
          backgroundColor: Colors.orange,
          child: Icon(Icons.bolt, color: Colors.white),
        ),
      ],
    );
  }

  Widget _buildPowerCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(25),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFFFA726), Color(0xFFFF7043)],
        ),
        borderRadius: BorderRadius.circular(30),
        boxShadow: [
          BoxShadow(
            color: Colors.orange.withOpacity(0.3),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Total Solar Delivered",
            style: TextStyle(color: Colors.white70, fontSize: 16),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Text(
                "${globalStats['totalKW'].toStringAsFixed(1)}",
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 45,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(width: 10),
              const Text(
                "kW",
                style: TextStyle(color: Colors.white, fontSize: 20),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              "Projects: ${globalStats['totalProjects']}",
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSmallStatCard(
    String title,
    String val,
    IconData icon,
    Color color,
  ) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(25),
          boxShadow: [
            BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10),
          ],
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 30),
            const SizedBox(height: 10),
            Text(
              val,
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            Text(title, style: TextStyle(color: Colors.grey[500])),
          ],
        ),
      ),
    );
  }

  // --- COMPANIES (TAB 2) ---
  Widget _buildModernCompanies() {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: ListView.builder(
        padding: const EdgeInsets.all(20),
        itemCount: companies.length,
        itemBuilder: (context, index) {
          return TweenAnimationBuilder(
            tween: Tween<double>(begin: 0, end: 1),
            duration: Duration(milliseconds: 300 + (index * 100)),
            builder: (context, double value, child) {
              return Opacity(
                opacity: value,
                child: Transform.translate(
                  offset: Offset(0, 30 * (1 - value)),
                  child: child,
                ),
              );
            },
            child: Card(
              margin: const EdgeInsets.only(bottom: 15),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              elevation: 0,
              child: ListTile(
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 10,
                ),
                leading: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.orange.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.business, color: Colors.orange),
                ),
                title: Text(
                  companies[index].name,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                ),
                trailing: const Icon(Icons.chevron_right, color: Colors.grey),
                onTap: () async {
                  await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) =>
                          ProjectListScreen(company: companies[index]),
                    ),
                  );
                  refreshData();
                },
              ),
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showAddCompanyDialog,
        backgroundColor: const Color(0xFF2C5364),
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text("New Company", style: TextStyle(color: Colors.white)),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.blueGrey,
          ),
        ),
        const Text(
          "View All",
          style: TextStyle(color: Colors.orange, fontWeight: FontWeight.bold),
        ),
      ],
    );
  }

  Widget _buildSummaryList() {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(25),
      ),
      child: Column(
        children: [
          _summaryRow("Active Sites", "${globalStats['ongoing']}"),
          const Divider(),
          _summaryRow("Deliveries", "${globalStats['completed']}"),
        ],
      ),
    );
  }

  Widget _summaryRow(String label, String val) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Colors.black54)),
          Text(
            val,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
        ],
      ),
    );
  }

  void _showAddCompanyDialog() {
    final TextEditingController nameController = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text("Create Company"),
        content: TextField(
          controller: nameController,
          decoration: const InputDecoration(hintText: "Enter Name"),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            onPressed: () async {
              if (nameController.text.isNotEmpty) {
                await DatabaseHelper.instance.createCompany(
                  Company(name: nameController.text),
                );
                Navigator.pop(context);
                refreshData();
              }
            },
            child: const Text("Add"),
          ),
        ],
      ),
    );
  }
}
