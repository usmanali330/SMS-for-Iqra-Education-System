import 'package:flutter/material.dart';
import 'dart:ui';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'dart:math' as math;
import '../themes/app_colors.dart';
import '../utils/utils.dart';
import '../providers/providers.dart';
import '../models/models.dart';
import '../services/app_bootstrap_service.dart';

class RoleSelectionScreen extends StatefulWidget {
  const RoleSelectionScreen({super.key});

  @override
  State<RoleSelectionScreen> createState() => _RoleSelectionScreenState();
}

class _RoleSelectionScreenState extends State<RoleSelectionScreen>
    with TickerProviderStateMixin {
  late AnimationController _fadeController;
  late AnimationController _slideController;
  late AnimationController _pulseController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    
    // Fade animation
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _fadeController, curve: Curves.easeInOut),
    );
    
    // Slide animation
    _slideController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.3),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(parent: _slideController, curve: Curves.easeOutCubic),
    );
    
    // Pulse animation for icon
    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 2000),
      vsync: this,
    )..repeat(reverse: true);
    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.05).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
    
    // Start animations
    _fadeController.forward();
    _slideController.forward();
  }

  @override
  void dispose() {
    _fadeController.dispose();
    _slideController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = ResponsiveSize.isMobile(context);
    final isTablet = ResponsiveSize.isTablet(context);
    
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF1E3A8A),
              Color(0xFF2563EB),
              Color(0xFF1E40AF),
              Color(0xFF1E3A8A),
            ],
            stops: [0.0, 0.3, 0.7, 1.0],
          ),
        ),
        child: Stack(
          children: [
            // Animated background particles
            _AnimatedBackground(),
            
            // Main content
            SafeArea(
              child: FadeTransition(
                opacity: _fadeAnimation,
                child: SlideTransition(
                  position: _slideAnimation,
                  child: Center(
                    child: SingleChildScrollView(
                      padding: EdgeInsets.symmetric(
                        horizontal: isMobile ? 20 : (isTablet ? 32 : 40),
                        vertical: isMobile ? 24 : 32,
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          // Header Section
                          _buildHeader(context, isMobile),
                          SizedBox(height: isMobile ? 32 : 48),
                          
                          // Portal Cards
                          _buildPortalGrid(context, isMobile, isTablet),
                          SizedBox(height: isMobile ? 32 : 48),
                          
                          // Footer
                          _buildFooter(isMobile),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
  
  Widget _buildHeader(BuildContext context, bool isMobile) {
    final settingsProvider = context.watch<SchoolSettingsProvider>();
    final schoolName = settingsProvider.schoolName.toUpperCase();
    final logoBytes = settingsProvider.schoolLogoBytes;

    return Column(
      children: [
        // Animated Logo
        AnimatedBuilder(
          animation: _pulseAnimation,
          builder: (context, child) {
            return Transform.scale(
              scale: _pulseAnimation.value,
              child: Container(
                padding: EdgeInsets.all(isMobile ? 16 : 20),
                decoration: BoxDecoration(
                  color: AppColors.white.withValues(alpha: 0.15),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: AppColors.white.withValues(alpha: 0.3),
                    width: 2,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primary.withValues(alpha: 0.3),
                      blurRadius: 30,
                      spreadRadius: 5,
                    ),
                    BoxShadow(
                      color: AppColors.white.withValues(alpha: 0.1),
                      blurRadius: 20,
                      spreadRadius: 2,
                    ),
                  ],
                ),
                child: logoBytes != null
                    ? Image.memory(
                        logoBytes,
                        width: isMobile ? 56 : 70,
                        height: isMobile ? 56 : 70,
                        fit: BoxFit.contain,
                      )
                    : Icon(
                        Icons.school_rounded,
                        size: isMobile ? 56 : 70,
                        color: AppColors.white,
                      ),
              ),
            );
          },
        ),
        SizedBox(height: isMobile ? 20 : 24),
        
        // Welcome Text
        Text(
          'Welcome to',
          style: TextStyle(
            fontSize: isMobile ? 16 : 18,
            color: AppColors.white.withValues(alpha: 0.8),
            fontWeight: FontWeight.w400,
            letterSpacing: 2,
          ),
        ),
        SizedBox(height: isMobile ? 4 : 8),
        
        // Brand Name with gradient effect
        ShaderMask(
          shaderCallback: (bounds) => const LinearGradient(
            colors: [AppColors.white, Color(0xFFBFDBFE)],
          ).createShader(bounds),
          child: Text(
            schoolName,
            style: TextStyle(
              fontSize: isMobile ? 32 : (ResponsiveSize.isTablet(context) ? 38 : 44),
              fontWeight: FontWeight.bold,
              color: AppColors.white,
              letterSpacing: 2,
              height: 1.2,
            ),
          ),
        ),
        SizedBox(height: isMobile ? 8 : 12),
        
        // Subtitle
        Consumer<SchoolSettingsProvider>(
          builder: (context, settings, _) {
            return Text(
              settings.schoolMotto.isNotEmpty 
                  ? settings.schoolMotto 
                  : 'Management and Information System',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: isMobile ? 14 : 16,
                color: AppColors.white.withValues(alpha: 0.75),
                letterSpacing: 0.5,
                fontWeight: FontWeight.w400,
              ),
            );
          },
        ),
        SizedBox(height: isMobile ? 16 : 24),
        
        // Divider with decorative elements
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: isMobile ? 40 : 60,
              height: 1,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    AppColors.white.withValues(alpha: 0.0),
                    AppColors.white.withValues(alpha: 0.5),
                  ],
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: isMobile ? 12 : 16),
              child: Icon(
                Icons.hexagon,
                size: isMobile ? 16 : 20,
                color: AppColors.white.withValues(alpha: 0.6),
              ),
            ),
            Container(
              width: isMobile ? 40 : 60,
              height: 1,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    AppColors.white.withValues(alpha: 0.5),
                    AppColors.white.withValues(alpha: 0.0),
                  ],
                ),
              ),
            ),
          ],
        ),
        SizedBox(height: isMobile ? 12 : 16),
        
        // Instruction Text
        Container(
          padding: EdgeInsets.symmetric(
            horizontal: isMobile ? 20 : 24,
            vertical: isMobile ? 10 : 12,
          ),
          decoration: BoxDecoration(
            color: AppColors.white.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(AppRadius.full),
            border: Border.all(
              color: AppColors.white.withValues(alpha: 0.2),
              width: 1,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.touch_app_rounded,
                size: isMobile ? 18 : 20,
                color: AppColors.white.withValues(alpha: 0.9),
              ),
              SizedBox(width: isMobile ? 8 : 12),
              Text(
                'Select your portal to continue',
                style: TextStyle(
                  fontSize: isMobile ? 14 : 15,
                  color: AppColors.white.withValues(alpha: 0.95),
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
  
  Widget _buildPortalGrid(BuildContext context, bool isMobile, bool isTablet) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return Wrap(
          spacing: isMobile ? 16 : 24,
          runSpacing: isMobile ? 16 : 24,
          alignment: WrapAlignment.center,
          runAlignment: WrapAlignment.center,
          children: [
            _buildAnimatedPortalCard(
              context,
              title: 'Admin Portal',
              subtitle: 'Complete Control',
              features: ['Students & Staff', 'Fees & Reports', 'Settings'],
              icon: Icons.admin_panel_settings_rounded,
              gradient: AppColors.adminGradient,
              delay: 0,
              onTap: () => _selectRole(context, 'Admin'),
            ),
            _buildAnimatedPortalCard(
              context,
              title: 'Teacher Portal',
              subtitle: 'Class Management',
              features: ['Attendance', 'Grades & Timetable', 'Notices'],
              icon: Icons.person_rounded,
              gradient: AppColors.teacherGradient,
              delay: 100,
              onTap: () => _selectRole(context, 'Teacher'),
            ),
            _buildAnimatedPortalCard(
              context,
              title: 'Student Portal',
              subtitle: 'Academic Access',
              features: ['Grades & Attendance', 'Timetable', 'Profile'],
              icon: Icons.school_rounded,
              gradient: AppColors.studentGradient,
              delay: 200,
              onTap: () => _selectRole(context, 'Student'),
            ),
            _buildAnimatedPortalCard(
              context,
              title: 'Parent Portal',
              subtitle: 'Track Progress',
              features: ['Child Updates', 'Fee Status', 'Reports'],
              icon: Icons.family_restroom_rounded,
              gradient: AppColors.parentGradient,
              delay: 300,
              onTap: () => _selectRole(context, 'Parent'),
            ),
          ],
        );
      },
    );
  }
  
  Widget _buildAnimatedPortalCard(
    BuildContext context, {
    required String title,
    required String subtitle,
    required List<String> features,
    required IconData icon,
    required Gradient gradient,
    required int delay,
    required VoidCallback onTap,
  }) {
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0.0, end: 1.0),
      duration: Duration(milliseconds: 600 + delay),
      curve: Curves.easeOutCubic,
      builder: (context, value, child) {
        return Transform.translate(
          offset: Offset(0, 30 * (1 - value)),
          child: Opacity(
            opacity: value,
            child: child,
          ),
        );
      },
      child: _EnhancedPortalCard(
        title: title,
        subtitle: subtitle,
        features: features,
        icon: icon,
        gradient: gradient,
        onTap: onTap,
      ),
    );
  }
  
  Widget _buildFooter(bool isMobile) {
    return Column(
      children: [
        // Security Badge
        Container(
          padding: EdgeInsets.symmetric(
            horizontal: isMobile ? 16 : 20,
            vertical: isMobile ? 8 : 10,
          ),
          decoration: BoxDecoration(
            color: AppColors.white.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(AppRadius.full),
            border: Border.all(
              color: AppColors.white.withValues(alpha: 0.15),
              width: 1,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.shield_rounded,
                size: isMobile ? 14 : 16,
                color: AppColors.success.withValues(alpha: 0.9),
              ),
              SizedBox(width: isMobile ? 6 : 8),
              Text(
                'Secure & Encrypted',
                style: TextStyle(
                  fontSize: isMobile ? 11 : 12,
                  color: AppColors.white.withValues(alpha: 0.8),
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: isMobile ? 16 : 24),
        
        // Copyright
        Text(
          '© ${DateTime.now().year} ${context.watch<SchoolSettingsProvider>().schoolName.toUpperCase()}. All rights reserved.',
          style: TextStyle(
            fontSize: isMobile ? 11 : 12,
            color: AppColors.white.withValues(alpha: 0.5),
            letterSpacing: 0.5,
          ),
        ),
      ],
    );
  }

  Future<void> _selectRole(BuildContext context, String role) async {
    final defaults = switch (role) {
      'Admin' => ('superadmin', 'password123'),
      'Teacher' => ('admin1', 'adminpassword1'),
      'Student' => ('admin1', 'adminpassword1'),
      'Parent' => ('admin2', 'adminpassword2'),
      _ => ('superadmin', 'password123'),
    };

    final usernameController = TextEditingController(text: defaults.$1);
    final passwordController = TextEditingController(text: defaults.$2);

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('$role Login'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: usernameController,
              decoration: const InputDecoration(labelText: 'Username'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: passwordController,
              obscureText: true,
              decoration: const InputDecoration(labelText: 'Password'),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Login')),
        ],
      ),
    );

    if (confirmed != true || !context.mounted) return;

    final userProvider = context.read<UserProvider>();
    final success = await userProvider.loginFromDatabase(
      usernameController.text.trim(),
      passwordController.text,
      portalRole: role,
    );

    if (!context.mounted) return;
    if (!success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(userProvider.error ?? 'Login failed')),
      );
      return;
    }

    final user = userProvider.currentUser!;
    
    // Refresh all data after login
    await userProvider.refreshAllData(context);
    
    if (!context.mounted) return;

    switch (role) {
      case 'Student':
        context.go('/student-dashboard');
      case 'Parent':
        context.go('/parent-dashboard');
      case 'Teacher':
        context.go('/teacher-dashboard');
      default:
        context.go('/');
    }
  }
}

class _EnhancedPortalCard extends StatefulWidget {
  final String title;
  final String subtitle;
  final List<String> features;
  final IconData icon;
  final Gradient gradient;
  final VoidCallback onTap;

  const _EnhancedPortalCard({
    required this.title,
    required this.subtitle,
    required this.features,
    required this.icon,
    required this.gradient,
    required this.onTap,
  });

  @override
  State<_EnhancedPortalCard> createState() => _EnhancedPortalCardState();
}

class _EnhancedPortalCardState extends State<_EnhancedPortalCard>
    with SingleTickerProviderStateMixin {
  bool _isHovered = false;
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  late Animation<double> _shadowAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 1.03).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic),
    );
    _shadowAnimation = Tween<double>(begin: 0.15, end: 0.35).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = ResponsiveSize.isMobile(context);
    
    return MouseRegion(
      onEnter: (_) {
        setState(() => _isHovered = true);
        _controller.forward();
      },
      onExit: (_) {
        setState(() => _isHovered = false);
        _controller.reverse();
      },
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedBuilder(
          animation: _scaleAnimation,
          builder: (context, child) {
            return Transform.scale(
              scale: _scaleAnimation.value,
              child: Container(
                width: isMobile ? double.infinity : 280.0,
                constraints: BoxConstraints(
                  maxWidth: isMobile ? double.infinity : 280,
                ),
                decoration: BoxDecoration(
                  gradient: widget.gradient,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(
                        alpha: _shadowAnimation.value,
                      ),
                      blurRadius: _isHovered ? 40 : 25,
                      offset: Offset(0, _isHovered ? 20 : 10),
                      spreadRadius: _isHovered ? 3 : 0,
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(24),
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                    child: Container(
                      decoration: BoxDecoration(
                        gradient: widget.gradient,
                        border: Border.all(
                          color: AppColors.white.withValues(
                            alpha: _isHovered ? 0.4 : 0.2,
                          ),
                          width: 1.5,
                        ),
                      ),
                      child: Padding(
                        padding: EdgeInsets.all(isMobile ? 20 : 24),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Header with Icon
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // Icon Container
                                AnimatedContainer(
                                  duration: const Duration(milliseconds: 300),
                                  padding: EdgeInsets.all(
                                    _isHovered ? 14 : 12,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.white.withValues(
                                      alpha: _isHovered ? 0.3 : 0.2,
                                    ),
                                    borderRadius: BorderRadius.circular(16),
                                    border: Border.all(
                                      color: AppColors.white.withValues(
                                        alpha: _isHovered ? 0.5 : 0.3,
                                      ),
                                      width: 1.5,
                                    ),
                                  ),
                                  child: Icon(
                                    widget.icon,
                                    size: isMobile ? 32 : 36,
                                    color: AppColors.white,
                                  ),
                                ),
                                const SizedBox(width: 16),
                                
                                // Title & Subtitle
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        widget.title,
                                        style: TextStyle(
                                          fontSize: isMobile ? 18 : 20,
                                          fontWeight: FontWeight.bold,
                                          color: AppColors.white,
                                          letterSpacing: 0.3,
                                          height: 1.2,
                                        ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      SizedBox(height: isMobile ? 4 : 6),
                                      Text(
                                        widget.subtitle,
                                        style: TextStyle(
                                          fontSize: isMobile ? 12 : 13,
                                          color: AppColors.white.withValues(
                                            alpha: 0.85,
                                          ),
                                          fontWeight: FontWeight.w500,
                                          letterSpacing: 0.2,
                                        ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            
                            SizedBox(height: isMobile ? 16 : 20),
                            
                            // Divider
                            Container(
                              height: 1,
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [
                                    AppColors.white.withValues(alpha: 0.0),
                                    AppColors.white.withValues(alpha: 0.3),
                                    AppColors.white.withValues(alpha: 0.0),
                                  ],
                                ),
                              ),
                            ),
                            
                            SizedBox(height: isMobile ? 16 : 20),
                            
                            // Feature Chips
                            Wrap(
                              spacing: 6,
                              runSpacing: 6,
                              children: widget.features.map((feature) {
                                return Container(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: isMobile ? 8 : 10,
                                    vertical: isMobile ? 5 : 6,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.white.withValues(
                                      alpha: _isHovered ? 0.25 : 0.15,
                                    ),
                                    borderRadius: BorderRadius.circular(
                                      AppRadius.full,
                                    ),
                                    border: Border.all(
                                      color: AppColors.white.withValues(
                                        alpha: _isHovered ? 0.4 : 0.25,
                                      ),
                                      width: 1,
                                    ),
                                  ),
                                  child: Text(
                                    feature,
                                    style: TextStyle(
                                      fontSize: isMobile ? 10 : 11,
                                      color: AppColors.white.withValues(
                                        alpha: 0.9,
                                      ),
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                );
                              }).toList(),
                            ),
                            
                            SizedBox(height: isMobile ? 16 : 20),
                            
                            // CTA Button
                            AnimatedContainer(
                              duration: const Duration(milliseconds: 300),
                              width: double.infinity,
                              padding: EdgeInsets.symmetric(
                                vertical: isMobile ? 12 : 14,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.white.withValues(
                                  alpha: _isHovered ? 0.3 : 0.2,
                                ),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: AppColors.white.withValues(
                                    alpha: _isHovered ? 0.5 : 0.3,
                                  ),
                                  width: 1.5,
                                ),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    'Get Started',
                                    style: TextStyle(
                                      fontSize: isMobile ? 13 : 14,
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.white,
                                      letterSpacing: 0.5,
                                    ),
                                  ),
                                  SizedBox(width: 8),
                                  AnimatedContainer(
                                    duration: const Duration(milliseconds: 300),
                                    padding: EdgeInsets.all(
                                      _isHovered ? 7 : 6,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppColors.white.withValues(
                                        alpha: 0.3,
                                      ),
                                      shape: BoxShape.circle,
                                    ),
                                    child: Icon(
                                      Icons.arrow_forward_rounded,
                                      size: isMobile ? 14 : 16,
                                      color: AppColors.white,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

// Animated Background with Floating Particles
class _AnimatedBackground extends StatefulWidget {
  @override
  State<_AnimatedBackground> createState() => _AnimatedBackgroundState();
}

class _AnimatedBackgroundState extends State<_AnimatedBackground>
    with TickerProviderStateMixin {
  late AnimationController _particleController;
  final List<_Particle> _particles = [];

  @override
  void initState() {
    super.initState();
    _particleController = AnimationController(
      duration: const Duration(seconds: 20),
      vsync: this,
    )..repeat();
    
    // Initialize particles
    final random = math.Random();
    for (int i = 0; i < 20; i++) {
      _particles.add(_Particle(
        position: Offset(
          random.nextDouble(),
          random.nextDouble(),
        ),
        size: random.nextDouble() * 4 + 2,
        speed: random.nextDouble() * 0.3 + 0.1,
        opacity: random.nextDouble() * 0.3 + 0.1,
      ));
    }
  }

  @override
  void dispose() {
    _particleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _particleController,
      builder: (context, child) {
        return CustomPaint(
          painter: _ParticlePainter(
            particles: _particles,
            animation: _particleController,
          ),
          size: Size.infinite,
        );
      },
    );
  }
}

class _Particle {
  Offset position;
  final double size;
  final double speed;
  final double opacity;

  _Particle({
    required this.position,
    required this.size,
    required this.speed,
    required this.opacity,
  });
}

class _ParticlePainter extends CustomPainter {
  final List<_Particle> particles;
  final Animation<double> animation;

  _ParticlePainter({
    required this.particles,
    required this.animation,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;

    for (var particle in particles) {
      // Update position
      particle.position = Offset(
        particle.position.dx,
        (particle.position.dy - particle.speed * animation.value) % 1.0,
      );

      final position = Offset(
        particle.position.dx * size.width,
        particle.position.dy * size.height,
      );

      paint.color = Colors.white.withValues(alpha: particle.opacity);
      canvas.drawCircle(position, particle.size, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _ParticlePainter oldDelegate) {
    return true;
  }
}
