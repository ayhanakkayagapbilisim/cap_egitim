import 'package:cap_egitim/app_config.dart';
import 'package:cap_egitim/api_client.dart';
import 'package:flutter/material.dart';

void main() {
  runApp(const CapApp());
}

const capBlue = Color(0xFF2563EB);
const capDark = Color(0xFF0F172A);
const capGreen = Color(0xFF22C55E);
const capAmber = Color(0xFFF59E0B);
const capRed = Color(0xFFEF4444);
const capText = Color(0xFF334155);
const capMuted = Color(0xFF64748B);
const capLine = Color(0xFFE2E8F0);
const capBg = Color(0xFFF8FAFC);

void showAppMessage(BuildContext context, String message) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        backgroundColor: capDark,
      ),
    );
}

enum UserRole { owner, teacher, student, parent }

String roleKey(UserRole role) => switch (role) {
  UserRole.owner => 'owner',
  UserRole.teacher => 'teacher',
  UserRole.student => 'student',
  UserRole.parent => 'parent',
};

class RoleProfile {
  const RoleProfile({
    required this.role,
    required this.title,
    required this.subtitle,
    required this.person,
    required this.icon,
    required this.color,
  });

  final UserRole role;
  final String title;
  final String subtitle;
  final String person;
  final IconData icon;
  final Color color;
}

class DemoAccount {
  const DemoAccount({required this.email, required this.password});

  final String email;
  final String password;
}

const demoAccounts = <UserRole, DemoAccount>{
  UserRole.owner: DemoAccount(
    email: 'sahip@capdemo.com',
    password: 'Sahip2026',
  ),
  UserRole.teacher: DemoAccount(
    email: 'ogretmen@capdemo.com',
    password: 'Ogretmen2026',
  ),
  UserRole.student: DemoAccount(
    email: 'ogrenci@capdemo.com',
    password: 'Ogrenci2026',
  ),
  UserRole.parent: DemoAccount(email: 'veli@capdemo.com', password: 'Veli2026'),
};

DemoAccount demoAccountFor(UserRole role) => demoAccounts[role]!;

const roleProfiles = [
  RoleProfile(
    role: UserRole.owner,
    title: 'Kurum Sahibi',
    subtitle: 'Satis, finans, operasyon ve genel performans',
    person: 'Elif Yonetici',
    icon: Icons.admin_panel_settings_outlined,
    color: capBlue,
  ),
  RoleProfile(
    role: UserRole.teacher,
    title: 'Ogretmen',
    subtitle: 'Dersler, yoklama, odevler ve ogrenci gelisimi',
    person: 'Mehmet Hoca',
    icon: Icons.co_present_outlined,
    color: capGreen,
  ),
  RoleProfile(
    role: UserRole.student,
    title: 'Ogrenci',
    subtitle: 'Program, hedef, deneme analizi ve gorevler',
    person: 'Ayse Demir',
    icon: Icons.school_outlined,
    color: capAmber,
  ),
  RoleProfile(
    role: UserRole.parent,
    title: 'Veli',
    subtitle: 'Devamsizlik, odeme, rapor ve kurum iletisimi',
    person: 'Zeynep Demir',
    icon: Icons.family_restroom_outlined,
    color: Color(0xFF14B8A6),
  ),
];

class CapApp extends StatefulWidget {
  const CapApp({super.key});

  @override
  State<CapApp> createState() => _CapAppState();
}

class _CapAppState extends State<CapApp> {
  RoleProfile? activeProfile;
  final List<String> parentNotifications = [];

  void sendParentNotification(String message) {
    setState(() {
      parentNotifications.insert(0, message);
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: AppConfig.appFullName,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: capBg,
        colorScheme: ColorScheme.fromSeed(
          seedColor: capBlue,
          primary: capBlue,
          secondary: capGreen,
          surface: Colors.white,
        ),
        fontFamily: 'Arial',
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.white,
          foregroundColor: capDark,
          elevation: 0,
          centerTitle: false,
        ),
        filledButtonTheme: FilledButtonThemeData(
          style: FilledButton.styleFrom(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
            minimumSize: const Size(0, 48),
            textStyle: const TextStyle(fontWeight: FontWeight.w800),
          ),
        ),
        outlinedButtonTheme: OutlinedButtonThemeData(
          style: OutlinedButton.styleFrom(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
            minimumSize: const Size(0, 48),
            textStyle: const TextStyle(fontWeight: FontWeight.w800),
          ),
        ),
      ),
      home: activeProfile == null
          ? LoginPage(
              onLogin: (profile) => setState(() => activeProfile = profile),
            )
          : RoleShell(
              profile: activeProfile!,
              onLogout: () => setState(() => activeProfile = null),
              parentNotifications: parentNotifications,
              onParentNotification: sendParentNotification,
            ),
    );
  }
}

class LoginPage extends StatefulWidget {
  const LoginPage({super.key, required this.onLogin});

  final ValueChanged<RoleProfile> onLogin;

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  RoleProfile selected = roleProfiles.first;
  final api = CapApiClient();
  final emailController = TextEditingController(
    text: AppConfig.demoMode
        ? demoAccountFor(roleProfiles.first.role).email
        : '',
  );
  final passwordController = TextEditingController(
    text: AppConfig.demoMode
        ? demoAccountFor(roleProfiles.first.role).password
        : '',
  );
  bool showPassword = false;
  bool loginLoading = false;
  String? loginError;

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  void selectRole(RoleProfile profile) {
    setState(() {
      selected = profile;
      if (AppConfig.demoMode) {
        final account = demoAccountFor(profile.role);
        emailController.text = account.email;
        passwordController.text = account.password;
      } else {
        emailController.clear();
        passwordController.clear();
      }
      loginError = null;
    });
  }

  Future<void> attemptLogin() async {
    if (loginLoading) return;

    final email = emailController.text.trim().toLowerCase();
    final password = passwordController.text;

    if (email.isEmpty || password.isEmpty) {
      setState(() {
        loginError = 'Devam etmek icin e-posta ve sifre gir.';
      });
      return;
    }

    setState(() {
      loginLoading = true;
      loginError = null;
    });

    if (AppConfig.demoMode) {
      final demoAccount = demoAccountFor(selected.role);
      final validDemoEmail = email == demoAccount.email.toLowerCase();
      final validDemoPassword = password == demoAccount.password;

      if (validDemoEmail && validDemoPassword) {
        try {
          await api.login(
            role: roleKey(selected.role),
            email: demoAccount.email,
            password: demoAccount.password,
          );
        } catch (_) {
          if (mounted) {
            showAppMessage(
              context,
              'Backend kapaliysa demo lokal modda devam eder.',
            );
          }
        }
        if (mounted) {
          widget.onLogin(selected);
        }
        return;
      }

      setState(() {
        loginLoading = false;
        loginError =
            'Giris bilgileri hatali. ${selected.title} icin ornek hesap bilgilerini kontrol et.';
      });
      return;
    }

    try {
      final result = await api.login(
        role: roleKey(selected.role),
        email: email,
        password: password,
      );
      final serverRole = (result['user'] as Map?)?['role']?.toString();
      final profile = roleProfiles.firstWhere(
        (item) => roleKey(item.role) == serverRole,
        orElse: () => selected,
      );
      if (mounted) {
        widget.onLogin(profile);
      }
    } on CapApiException catch (error) {
      if (mounted) {
        setState(() {
          loginError = error.message;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          loginError =
              'Sunucuya ulasilamadi. Internet baglantini veya kurum API ayarini kontrol et.';
        });
      }
    } finally {
      if (mounted) {
        setState(() => loginLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(18, 18, 18, 26),
          children: [
            const BrandHeader(showBadge: true),
            const SizedBox(height: 18),
            const LoginHero(),
            const SizedBox(height: 18),
            const SectionTitle(title: 'Giris tipini sec'),
            const SizedBox(height: 10),
            LayoutBuilder(
              builder: (context, constraints) {
                final wide = constraints.maxWidth >= 760;
                return GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: roleProfiles.length,
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: wide ? 4 : 2,
                    mainAxisExtent: wide ? 156 : 172,
                    crossAxisSpacing: 10,
                    mainAxisSpacing: 10,
                  ),
                  itemBuilder: (context, index) {
                    final profile = roleProfiles[index];
                    return RoleLoginCard(
                      profile: profile,
                      selected: selected.role == profile.role,
                      onTap: () => selectRole(profile),
                    );
                  },
                );
              },
            ),
            const SizedBox(height: 16),
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(selected.icon, color: selected.color),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          '${selected.title} hesabi',
                          style: const TextStyle(
                            fontWeight: FontWeight.w900,
                            fontSize: 18,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  AppTextField(
                    controller: emailController,
                    label: 'E-posta',
                    icon: Icons.mail_outline,
                    errorText: loginError == null
                        ? null
                        : 'E-posta veya rol uyusmuyor',
                  ),
                  const SizedBox(height: 10),
                  AppTextField(
                    controller: passwordController,
                    label: 'Sifre',
                    icon: Icons.lock_outline,
                    obscure: !showPassword,
                    errorText: loginError == null ? null : 'Sifre hatali',
                    suffixIcon: IconButton(
                      tooltip: showPassword
                          ? 'Sifreyi gizle'
                          : 'Sifreyi goster',
                      onPressed: () =>
                          setState(() => showPassword = !showPassword),
                      icon: Icon(
                        showPassword
                            ? Icons.visibility_off_outlined
                            : Icons.visibility_outlined,
                      ),
                    ),
                  ),
                  if (AppConfig.demoMode) ...[
                    const SizedBox(height: 10),
                    DemoCredentialsCard(
                      profile: selected,
                      account: demoAccountFor(selected.role),
                    ),
                    const SizedBox(height: 10),
                    OutlinedButton.icon(
                      onPressed: () {
                        final account = demoAccountFor(selected.role);
                        setState(() {
                          emailController.text = account.email;
                          passwordController.text = account.password;
                          loginError = null;
                        });
                        showAppMessage(
                          context,
                          '${selected.title} demo bilgileri forma dolduruldu.',
                        );
                      },
                      icon: const Icon(Icons.content_paste_go_outlined),
                      label: const Text('Demo bilgilerini doldur'),
                    ),
                  ],
                  if (loginError != null) ...[
                    const SizedBox(height: 10),
                    ErrorBanner(message: loginError!),
                  ],
                  const SizedBox(height: 12),
                  const SessionSafetyNote(),
                  FilledButton.icon(
                    onPressed: loginLoading ? null : attemptLogin,
                    icon: loginLoading
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.login),
                    label: Text(
                      loginLoading
                          ? 'Giris yapiliyor'
                          : '${selected.title} olarak giris yap',
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            const SecurityStrip(),
          ],
        ),
      ),
    );
  }
}

class RoleShell extends StatefulWidget {
  const RoleShell({
    super.key,
    required this.profile,
    required this.onLogout,
    required this.parentNotifications,
    required this.onParentNotification,
  });

  final RoleProfile profile;
  final VoidCallback onLogout;
  final List<String> parentNotifications;
  final ValueChanged<String> onParentNotification;

  @override
  State<RoleShell> createState() => _RoleShellState();
}

class _RoleShellState extends State<RoleShell> {
  int selectedIndex = 0;

  List<NavItem> get items {
    switch (widget.profile.role) {
      case UserRole.owner:
        return const [
          NavItem('Panel', Icons.dashboard_outlined, Icons.dashboard),
          NavItem('Satis', Icons.sell_outlined, Icons.sell),
          NavItem(
            'Finans',
            Icons.account_balance_wallet_outlined,
            Icons.account_balance_wallet,
          ),
          NavItem('Ekip', Icons.groups_outlined, Icons.groups),
        ];
      case UserRole.teacher:
        return const [
          NavItem('Ders', Icons.co_present_outlined, Icons.co_present),
          NavItem('Ogrenci', Icons.groups_outlined, Icons.groups),
          NavItem('Odev', Icons.task_alt_outlined, Icons.task_alt),
          NavItem('Rapor', Icons.analytics_outlined, Icons.analytics),
        ];
      case UserRole.student:
        return const [
          NavItem('Panel', Icons.school_outlined, Icons.school),
          NavItem(
            'Program',
            Icons.calendar_month_outlined,
            Icons.calendar_month,
          ),
          NavItem('Hedef', Icons.flag_outlined, Icons.flag),
          NavItem('Deneme', Icons.query_stats_outlined, Icons.query_stats),
        ];
      case UserRole.parent:
        return const [
          NavItem(
            'Ozet',
            Icons.family_restroom_outlined,
            Icons.family_restroom,
          ),
          NavItem('Rapor', Icons.summarize_outlined, Icons.summarize),
          NavItem('Odeme', Icons.credit_card_outlined, Icons.credit_card),
          NavItem('Mesaj', Icons.chat_bubble_outline, Icons.chat_bubble),
        ];
    }
  }

  Widget pageForIndex() {
    switch (widget.profile.role) {
      case UserRole.owner:
        return [
          const OwnerDashboard(),
          const SalesPage(),
          const FinancePage(),
          const TeamPage(),
        ][selectedIndex];
      case UserRole.teacher:
        return [
          TeacherDashboard(onParentNotification: widget.onParentNotification),
          const TeacherStudentsPage(),
          const HomeworkPage(),
          const TeacherReportPage(),
        ][selectedIndex];
      case UserRole.student:
        return [
          const StudentDashboard(),
          const StudentSchedulePage(),
          const StudentGoalsPage(),
          const StudentExamPage(),
        ][selectedIndex];
      case UserRole.parent:
        return [
          ParentDashboard(parentNotifications: widget.parentNotifications),
          const ParentReportsPage(),
          const ParentPaymentsPage(),
          ParentMessagesPage(parentNotifications: widget.parentNotifications),
        ][selectedIndex];
    }
  }

  @override
  Widget build(BuildContext context) {
    final navItems = items;
    return Scaffold(
      appBar: AppBar(
        title: BrandHeader(profile: widget.profile),
        actions: [
          IconButton(
            tooltip: 'Bildirimler',
            onPressed: () => showDialog<void>(
              context: context,
              builder: (context) => NotificationsDialog(
                profile: widget.profile,
                parentNotifications: widget.parentNotifications,
              ),
            ),
            icon: const Icon(Icons.notifications_outlined),
          ),
          IconButton(
            tooltip: 'Cikis',
            onPressed: widget.onLogout,
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: pageForIndex(),
      bottomNavigationBar: NavigationBar(
        selectedIndex: selectedIndex,
        onDestinationSelected: (index) => setState(() => selectedIndex = index),
        destinations: navItems
            .map(
              (item) => NavigationDestination(
                icon: Icon(item.icon),
                selectedIcon: Icon(item.selectedIcon),
                label: item.label,
              ),
            )
            .toList(),
      ),
    );
  }
}

class OwnerDashboard extends StatelessWidget {
  const OwnerDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    return PageList(
      children: const [
        ExecutiveHero(),
        ActionDock(
          title: 'Hizli yonetim aksiyonlari',
          actions: [
            DemoButtonData(
              'Demo teklifi hazirla',
              Icons.request_quote_outlined,
            ),
            DemoButtonData('AI kurum raporu', Icons.smart_toy_outlined),
            DemoButtonData('Veli kampanyasi baslat', Icons.campaign_outlined),
          ],
        ),
        SectionTitle(title: 'Kurum performansi', action: 'Canli rapor'),
        MetricGrid(
          metrics: [
            MetricData('550', 'aktif ogrenci', Icons.school, capBlue),
            MetricData('94%', 'veli memnuniyeti', Icons.favorite, capGreen),
            MetricData('₺842K', 'aylik gelir', Icons.trending_up, capDark),
            MetricData(
              '37',
              'risk alarmi',
              Icons.warning_amber_rounded,
              capAmber,
            ),
          ],
        ),
        SectionTitle(title: 'Bugun karar bekleyenler'),
        ActionList(
          items: [
            ActionData(
              '3 satis gorusmesi',
              'Pro paket demo ve fiyat teklifi hazir.',
              Icons.sell_outlined,
              capBlue,
            ),
            ActionData(
              '12 riskli ogrenci',
              'Rehberlik ekibi icin takip listesi olustu.',
              Icons.psychology_alt_outlined,
              capAmber,
            ),
            ActionData(
              '2 ogretmen kapasitesi',
              'Persembe programinda cakisma giderilmeli.',
              Icons.auto_fix_high,
              capGreen,
            ),
          ],
        ),
        SectionTitle(title: 'Urun modulleri'),
        ModuleGrid(),
      ],
    );
  }
}

class SalesPage extends StatelessWidget {
  const SalesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return PageList(
      children: const [
        SectionTitle(title: 'Satis CRM', action: 'Yeni lead'),
        ActionDock(
          title: 'Satis otomasyonu',
          actions: [
            DemoButtonData('Lead ekle', Icons.person_add_alt_outlined),
            DemoButtonData('Demo linki gonder', Icons.video_call_outlined),
            DemoButtonData('Teklif PDF olustur', Icons.picture_as_pdf_outlined),
          ],
        ),
        PipelineCard(),
        SectionTitle(title: 'Teklifler'),
        OfferTile(
          name: 'Akademi Plus',
          plan: 'Pro / 320 ogrenci',
          value: '₺96.000',
          status: 'Imza bekliyor',
        ),
        OfferTile(
          name: 'Zirve Kurs',
          plan: 'Enterprise',
          value: '₺240.000',
          status: 'Demo tamamlandi',
        ),
        OfferTile(
          name: 'Final Etut',
          plan: 'Starter',
          value: '₺18.000',
          status: 'Aranacak',
        ),
      ],
    );
  }
}

class FinancePage extends StatelessWidget {
  const FinancePage({super.key});

  @override
  Widget build(BuildContext context) {
    return PageList(
      children: const [
        SectionTitle(title: 'Finans ve tahsilat', action: 'Rapor indir'),
        ActionDock(
          title: 'Finans aksiyonlari',
          actions: [
            DemoButtonData(
              'Tahsilat hatirlat',
              Icons.notifications_active_outlined,
            ),
            DemoButtonData('Fatura kes', Icons.receipt_long_outlined),
            DemoButtonData('Gelir raporu indir', Icons.download_outlined),
          ],
        ),
        MetricGrid(
          metrics: [
            MetricData('₺842K', 'MRR', Icons.payments_outlined, capGreen),
            MetricData('8.4%', 'churn riski', Icons.trending_down, capAmber),
            MetricData(
              '₺126K',
              'geciken tahsilat',
              Icons.timer_outlined,
              capRed,
            ),
            MetricData(
              '41%',
              'AI paket orani',
              Icons.smart_toy_outlined,
              capBlue,
            ),
          ],
        ),
        BillingTile(
          title: 'SMS paketi',
          detail: '28.400 gonderim / 72% kullanim',
          amount: '₺14.200',
        ),
        BillingTile(
          title: 'Pro abonelik',
          detail: '18 kurum aktif yenileme',
          amount: '₺386.000',
        ),
        BillingTile(
          title: 'Enterprise destek',
          detail: '4 ozel kurum sozlesmesi',
          amount: '₺240.000',
        ),
      ],
    );
  }
}

class TeamPage extends StatelessWidget {
  const TeamPage({super.key});

  @override
  Widget build(BuildContext context) {
    return PageList(
      children: const [
        SectionTitle(title: 'Ekip ve operasyon', action: 'Gorev ata'),
        ActionDock(
          title: 'Operasyon komutlari',
          actions: [
            DemoButtonData('Cakismayi coz', Icons.auto_fix_high),
            DemoButtonData('Gorev ata', Icons.assignment_ind_outlined),
            DemoButtonData('Plani kilitle', Icons.lock_clock_outlined),
          ],
        ),
        StaffTile(
          name: 'Selin Hoca',
          role: 'Matematik lideri',
          load: 86,
          status: 'Yogun',
        ),
        StaffTile(
          name: 'Derya Hoca',
          role: 'Rehberlik',
          load: 64,
          status: 'Dengeli',
        ),
        StaffTile(
          name: 'Murat Bey',
          role: 'Satis yoneticisi',
          load: 72,
          status: 'Takipte',
        ),
        SectionTitle(title: 'Operasyon sagligi'),
        HealthCard(),
      ],
    );
  }
}

class TeacherDashboard extends StatelessWidget {
  const TeacherDashboard({super.key, required this.onParentNotification});

  final ValueChanged<String> onParentNotification;

  @override
  Widget build(BuildContext context) {
    return PageList(
      children: [
        const TeacherHero(),
        AttendanceAlertComposer(onParentNotification: onParentNotification),
        const ActionDock(
          title: 'Ogretmen aksiyonlari',
          actions: [
            DemoButtonData('Yoklama al', Icons.how_to_reg_outlined),
            DemoButtonData('Odev ata', Icons.task_alt_outlined),
            DemoButtonData(
              'Veli notu gonder',
              Icons.mark_email_unread_outlined,
            ),
          ],
        ),
        const SectionTitle(title: 'Bugunku dersler', action: 'Yoklama al'),
        const LessonTile(
          time: '09:00',
          title: 'TYT Matematik',
          detail: 'A-102 / 28 ogrenci',
          status: 'Yoklama hazir',
        ),
        const LessonTile(
          time: '11:00',
          title: 'Problem kampi',
          detail: 'B-204 / 18 ogrenci',
          status: 'Odev kontrol',
        ),
        const LessonTile(
          time: '15:30',
          title: 'Deneme analizi',
          detail: 'A-301 / sayisal grup',
          status: 'Rapor cikacak',
        ),
        const SectionTitle(title: 'Oncelikli ogrenciler'),
        const RiskStudent(
          name: 'Ece Yilmaz',
          course: 'Fonksiyonlarda dusus var',
          risk: 82,
        ),
        const RiskStudent(
          name: 'Mert Kaya',
          course: 'Odev teslimi ve devamsizlik kritik',
          risk: 68,
        ),
      ],
    );
  }
}

class TeacherStudentsPage extends StatelessWidget {
  const TeacherStudentsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return PageList(
      children: const [
        SectionTitle(title: 'Ogrenci listem', action: 'Filtrele'),
        SearchBox(),
        ActionDock(
          title: 'Toplu ogrenci islemleri',
          actions: [
            DemoButtonData('Risklileri filtrele', Icons.warning_amber_rounded),
            DemoButtonData('AI hedef ata', Icons.flag_outlined),
            DemoButtonData(
              'Veli raporu gonder',
              Icons.family_restroom_outlined,
            ),
          ],
        ),
        StudentTile(
          name: 'Ayse Demir',
          group: 'YKS Sayisal',
          score: 91,
          change: '+12',
        ),
        StudentTile(
          name: 'Kerem Aydin',
          group: 'LGS Hazirlik',
          score: 76,
          change: '+5',
        ),
        StudentTile(
          name: 'Ece Yilmaz',
          group: 'YKS Esit Agirlik',
          score: 62,
          change: '-9',
        ),
        StudentTile(
          name: 'Mert Kaya',
          group: 'TYT Kamp',
          score: 58,
          change: '-14',
        ),
      ],
    );
  }
}

class HomeworkPage extends StatelessWidget {
  const HomeworkPage({super.key});

  @override
  Widget build(BuildContext context) {
    return PageList(
      children: const [
        SectionTitle(title: 'Odev yonetimi', action: 'Yeni odev'),
        ActionDock(
          title: 'Odev aksiyonlari',
          actions: [
            DemoButtonData('Odev olustur', Icons.add_task_outlined),
            DemoButtonData('Eksikleri bul', Icons.manage_search_outlined),
            DemoButtonData('Hatirlatma gonder', Icons.notifications_outlined),
          ],
        ),
        TaskTile(
          title: 'Parabol test 4',
          detail: '32 ogrenciye atandi',
          progress: 0.74,
          color: capBlue,
        ),
        TaskTile(
          title: 'Problem kampi tekrar',
          detail: '18 teslim, 7 bekliyor',
          progress: 0.61,
          color: capAmber,
        ),
        TaskTile(
          title: 'Haftalik net hedefi',
          detail: 'AI kisisel hedef olusturdu',
          progress: 0.88,
          color: capGreen,
        ),
      ],
    );
  }
}

class TeacherReportPage extends StatelessWidget {
  const TeacherReportPage({super.key});

  @override
  Widget build(BuildContext context) {
    return PageList(
      children: const [
        SectionTitle(title: 'Sinif analitigi', action: 'Veli raporu'),
        MetricGrid(
          metrics: [
            MetricData('74.2', 'ortalama net', Icons.query_stats, capBlue),
            MetricData('+8', 'haftalik artis', Icons.trending_up, capGreen),
            MetricData('11', 'konu eksigi', Icons.rule_outlined, capAmber),
            MetricData('92%', 'katilim', Icons.how_to_reg_outlined, capDark),
          ],
        ),
        InsightCard(
          title: 'AI ogretmen notu',
          text:
              'Problem ve fonksiyon konularinda 9 ogrenci icin 20 dakikalik tekrar dersi oneriliyor.',
        ),
      ],
    );
  }
}

class StudentDashboard extends StatelessWidget {
  const StudentDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    return PageList(
      children: const [
        StudentHero(),
        ActionDock(
          title: 'Ogrenci aksiyonlari',
          actions: [
            DemoButtonData('Bugunu tamamla', Icons.done_all_outlined),
            DemoButtonData('Cozum videosu ac', Icons.play_circle_outline),
            DemoButtonData('Hocaya soru sor', Icons.chat_bubble_outline),
          ],
        ),
        SectionTitle(title: 'Bugunku planin', action: 'Tamamla'),
        TaskTile(
          title: 'Matematik deneme analizi',
          detail: 'Yanlis sorulari izle',
          progress: 0.35,
          color: capBlue,
        ),
        TaskTile(
          title: 'Paragraf 30 soru',
          detail: 'Gunluk seri gorevi',
          progress: 0.70,
          color: capGreen,
        ),
        TaskTile(
          title: 'Fen tekrar notlari',
          detail: '12 dakikalik tekrar',
          progress: 0.20,
          color: capAmber,
        ),
      ],
    );
  }
}

class StudentSchedulePage extends StatelessWidget {
  const StudentSchedulePage({super.key});

  @override
  Widget build(BuildContext context) {
    return PageList(
      children: const [
        SectionTitle(title: 'Ders programim'),
        LessonTile(
          time: '09:00',
          title: 'TYT Matematik',
          detail: 'Mehmet Hoca / A-102',
          status: 'Katildin',
        ),
        LessonTile(
          time: '13:00',
          title: 'Paragraf',
          detail: 'Derya Hoca / B-204',
          status: 'Siradaki',
        ),
        LessonTile(
          time: '16:30',
          title: 'Fen tekrar',
          detail: 'Online kaynak',
          status: 'Planlandi',
        ),
      ],
    );
  }
}

class StudentGoalsPage extends StatelessWidget {
  const StudentGoalsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return PageList(
      children: const [
        SectionTitle(title: 'Hedef takibi', action: 'Hedef guncelle'),
        GoalCard(),
        TaskTile(
          title: 'Haftalik net hedefi',
          detail: '84 net / hedef 90',
          progress: 0.93,
          color: capGreen,
        ),
        TaskTile(
          title: 'Devamsizlik limiti',
          detail: 'Bu ay 1 devamsizlik',
          progress: 0.12,
          color: capBlue,
        ),
      ],
    );
  }
}

class StudentExamPage extends StatelessWidget {
  const StudentExamPage({super.key});

  @override
  Widget build(BuildContext context) {
    return PageList(
      children: const [
        SectionTitle(title: 'Deneme analizi', action: 'Cozum izle'),
        MetricGrid(
          metrics: [
            MetricData('84', 'son net', Icons.fact_check_outlined, capBlue),
            MetricData('+11', 'son 30 gun', Icons.trending_up, capGreen),
            MetricData('7', 'kritik konu', Icons.flag_outlined, capAmber),
            MetricData('18', 'gun kaldi', Icons.event_outlined, capDark),
          ],
        ),
        InsightCard(
          title: 'AI calisma onerisi',
          text:
              'En yuksek puan artisi icin problem, paragraf ve elektrik konularina 5 gunluk mini kamp hazirlandi.',
        ),
      ],
    );
  }
}

class ParentDashboard extends StatelessWidget {
  const ParentDashboard({super.key, required this.parentNotifications});

  final List<String> parentNotifications;

  @override
  Widget build(BuildContext context) {
    return PageList(
      children: [
        const ParentHero(),
        if (parentNotifications.isNotEmpty)
          ParentLiveAlert(message: parentNotifications.first),
        const ActionDock(
          title: 'Veli aksiyonlari',
          actions: [
            DemoButtonData('Haftalik rapor al', Icons.summarize_outlined),
            DemoButtonData('Ogretmene mesaj', Icons.chat_bubble_outline),
            DemoButtonData('Odeme planini gor', Icons.credit_card_outlined),
          ],
        ),
        const SectionTitle(title: 'Cocugumun durumu', action: 'Haftalik rapor'),
        const MetricGrid(
          metrics: [
            MetricData('91%', 'katilim', Icons.how_to_reg_outlined, capGreen),
            MetricData('84', 'son deneme neti', Icons.query_stats, capBlue),
            MetricData('+11', 'gelisim', Icons.trending_up, capGreen),
            MetricData('1', 'devamsizlik', Icons.event_busy_outlined, capAmber),
          ],
        ),
        const InsightCard(
          title: 'Rehberlik notu',
          text:
              'Ayse bu hafta matematikte belirgin artis gosterdi. Paragraf rutini korunursa hedef puana yaklasiyor.',
        ),
      ],
    );
  }
}

class ParentReportsPage extends StatelessWidget {
  const ParentReportsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return PageList(
      children: const [
        SectionTitle(title: 'Veli raporlari', action: 'PDF indir'),
        ReportTile(
          title: 'Haftalik gelisim raporu',
          date: '13 Mayis 2026',
          status: 'Okundu',
        ),
        ReportTile(
          title: 'Deneme sinavi analizi',
          date: '10 Mayis 2026',
          status: 'Yeni',
        ),
        ReportTile(
          title: 'Rehberlik gorusmesi',
          date: '08 Mayis 2026',
          status: 'Planlandi',
        ),
      ],
    );
  }
}

class ParentPaymentsPage extends StatelessWidget {
  const ParentPaymentsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return PageList(
      children: const [
        SectionTitle(title: 'Odeme plani', action: 'Odeme yap'),
        BillingTile(
          title: 'Mayis taksiti',
          detail: 'Son odeme 20 Mayis 2026',
          amount: '₺8.500',
        ),
        BillingTile(
          title: 'Kaynak paketi',
          detail: 'TYT-YKS soru bankasi seti',
          amount: '₺1.250',
        ),
        BillingTile(
          title: 'Odenen toplam',
          detail: '2025-2026 sezonu',
          amount: '₺42.000',
        ),
      ],
    );
  }
}

class ParentMessagesPage extends StatelessWidget {
  const ParentMessagesPage({super.key, required this.parentNotifications});

  final List<String> parentNotifications;

  @override
  Widget build(BuildContext context) {
    return PageList(
      children: [
        const SectionTitle(title: 'Kurum iletisimi', action: 'Mesaj yaz'),
        ...parentNotifications.map(
          (message) => MessageTile(
            sender: 'Yoklama Sistemi',
            text: message,
            time: 'Simdi',
          ),
        ),
        const MessageTile(
          sender: 'Mehmet Hoca',
          text:
              'Ayse bugun problem dersinde aktifti. 12 soru ek calisma verdim.',
          time: '10:42',
        ),
        const MessageTile(
          sender: 'Rehberlik',
          text: 'Haftalik veli gorusmeniz cuma 17:30 olarak planlandi.',
          time: 'Dun',
        ),
        const MessageTile(
          sender: 'Muhasebe',
          text: 'Mayis taksitiniz icin guvenli odeme linki hazir.',
          time: 'Dun',
        ),
      ],
    );
  }
}

class AttendanceAlertComposer extends StatefulWidget {
  const AttendanceAlertComposer({
    super.key,
    required this.onParentNotification,
  });

  final ValueChanged<String> onParentNotification;

  @override
  State<AttendanceAlertComposer> createState() =>
      _AttendanceAlertComposerState();
}

class _AttendanceAlertComposerState extends State<AttendanceAlertComposer> {
  final controller = TextEditingController();
  final api = CapApiClient();
  String status = 'Ayse Demir icin yoklama bekliyor.';

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  Future<void> submitAttendance() async {
    final value = controller.text.trim().toLowerCase();
    if (value.isEmpty) {
      setState(() => status = 'Once yoklama durumunu yaz.');
      return;
    }

    if (value.contains('yok')) {
      const message =
          'Ayse Demir bugun TYT Matematik dersinde yok olarak isaretlendi. Veliye otomatik bildirim gonderildi.';
      try {
        await api.submitAttendance(studentId: 'stu-001', status: value);
      } catch (_) {
        if (mounted) {
          showAppMessage(
            context,
            'Backend kapaliysa veli bildirimi lokal demo modda olusturuldu.',
          );
        }
      }
      if (!mounted) return;
      widget.onParentNotification(message);
      setState(() => status = message);
      showAppMessage(context, 'Veliye devamsizlik bildirimi gonderildi.');
      return;
    }

    setState(() {
      status =
          'Ayse Demir "$value" olarak kaydedildi. Veli bildirimi gerekmiyor.';
    });
    showAppMessage(context, 'Yoklama kaydi guncellendi.');
  }

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.fact_check_outlined, color: capBlue),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Canli yoklama ve veli bildirimi',
                  style: TextStyle(fontWeight: FontWeight.w900, fontSize: 18),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          const Text(
            'Ayse Demir icin durumu yaz. "yok" yazarsan veli paneline otomatik bildirim duser.',
            style: TextStyle(color: capMuted, height: 1.35),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: controller,
            decoration: InputDecoration(
              hintText: 'var / gec / yok',
              prefixIcon: const Icon(Icons.edit_note_outlined),
              filled: true,
              fillColor: capBg,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide.none,
              ),
            ),
            onSubmitted: (_) => submitAttendance(),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: FilledButton.icon(
                  onPressed: submitAttendance,
                  icon: const Icon(Icons.send_outlined),
                  label: const Text('Yoklamayi kaydet'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            status,
            style: const TextStyle(
              color: capText,
              fontWeight: FontWeight.w700,
              height: 1.35,
            ),
          ),
        ],
      ),
    );
  }
}

class ParentLiveAlert extends StatelessWidget {
  const ParentLiveAlert({super.key, required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFFFFBEB),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFFDE68A)),
      ),
      child: Row(
        children: [
          const Icon(Icons.notifications_active_outlined, color: capAmber),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(
                color: Color(0xFF92400E),
                fontWeight: FontWeight.w800,
                height: 1.35,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class LoginHero extends StatelessWidget {
  const LoginHero({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: capDark,
        borderRadius: BorderRadius.circular(8),
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Dershaneni yonet, performansi artir, herkese dogru paneli ver.',
            style: TextStyle(
              color: Colors.white,
              fontSize: 24,
              height: 1.12,
              fontWeight: FontWeight.w900,
            ),
          ),
          SizedBox(height: 12),
          Text(
            'CAP; kurum sahibi, ogretmen, ogrenci ve veli icin tek platformda farkli yetki ve gorev akislari sunan egitim isletim sistemidir.',
            style: TextStyle(color: Color(0xFFCBD5E1), height: 1.45),
          ),
        ],
      ),
    );
  }
}

class ExecutiveHero extends StatelessWidget {
  const ExecutiveHero({super.key});

  @override
  Widget build(BuildContext context) {
    return const HeroPanel(
      title: 'Kurumunun tum nabzi tek ekranda',
      text:
          'Satis boru hatti, finans, ogretmen kapasitesi ve ogrenci basarisi canli karar panelinde birlesir.',
      icon: Icons.insights_outlined,
    );
  }
}

class TeacherHero extends StatelessWidget {
  const TeacherHero({super.key});

  @override
  Widget build(BuildContext context) {
    return const HeroPanel(
      title: 'Bugun hangi ogrenciye dokunman gerektigini gor',
      text:
          'Yoklama, odev, ders notu ve risk analizi ogretmen akisina gore onceliklendirilir.',
      icon: Icons.co_present_outlined,
    );
  }
}

class StudentHero extends StatelessWidget {
  const StudentHero({super.key});

  @override
  Widget build(BuildContext context) {
    return const HeroPanel(
      title: 'Hedef puana giden gunluk yol haritan hazir',
      text:
          'Deneme sonuclari, eksik konular ve odevler kisisel calisma planina donusur.',
      icon: Icons.flag_outlined,
    );
  }
}

class ParentHero extends StatelessWidget {
  const ParentHero({super.key});

  @override
  Widget build(BuildContext context) {
    return const HeroPanel(
      title: 'Cocugunun gelisimini net, guvenilir ve zamaninda takip et',
      text:
          'Devamsizlik, deneme, rehberlik notu, odeme ve kurum mesajlari veli panelinde toplanir.',
      icon: Icons.family_restroom_outlined,
    );
  }
}

class HeroPanel extends StatelessWidget {
  const HeroPanel({
    super.key,
    required this.title,
    required this.text,
    required this.icon,
  });

  final String title;
  final String text;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: capDark,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    height: 1.12,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  text,
                  style: const TextStyle(
                    color: Color(0xFFCBD5E1),
                    height: 1.42,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 14),
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: capBlue,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: Colors.white),
          ),
        ],
      ),
    );
  }
}

class BrandHeader extends StatelessWidget {
  const BrandHeader({super.key, this.profile, this.showBadge = false});

  final RoleProfile? profile;
  final bool showBadge;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: capBlue,
            borderRadius: BorderRadius.circular(8),
          ),
          child: const Center(
            child: Text(
              'C',
              style: TextStyle(
                color: Colors.white,
                fontSize: 22,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'CAP Egitim Teknolojileri',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900),
              ),
              Text(
                profile == null
                    ? 'Her rol icin akilli egitim isletim sistemi'
                    : '${profile!.title} / ${profile!.person}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: capMuted,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
        if (showBadge)
          const Chip(
            label: Text('Demo'),
            visualDensity: VisualDensity.compact,
            side: BorderSide.none,
          ),
      ],
    );
  }
}

class RoleLoginCard extends StatelessWidget {
  const RoleLoginCard({
    super.key,
    required this.profile,
    required this.selected,
    required this.onTap,
  });

  final RoleProfile profile;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: selected ? profile.color : capLine,
            width: selected ? 2 : 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(profile.icon, color: profile.color, size: 28),
            const Spacer(),
            Text(
              profile.title,
              style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16),
            ),
            const SizedBox(height: 4),
            Text(
              profile.subtitle,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: capMuted,
                fontSize: 12,
                height: 1.25,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class PageList extends StatelessWidget {
  const PageList({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(18, 10, 18, 24),
      itemCount: children.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (context, index) => children[index],
    );
  }
}

class MetricGrid extends StatelessWidget {
  const MetricGrid({super.key, required this.metrics});

  final List<MetricData> metrics;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= 760;
        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: metrics.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: wide ? 4 : 2,
            mainAxisExtent: 132,
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
          ),
          itemBuilder: (context, index) => MetricCard(data: metrics[index]),
        );
      },
    );
  }
}

class ModuleGrid extends StatelessWidget {
  const ModuleGrid({super.key});

  @override
  Widget build(BuildContext context) {
    const features = [
      FeatureData(
        'Smart Scheduler',
        'Sinif, ogretmen ve kapasiteye gore program optimizasyonu.',
        Icons.auto_awesome,
      ),
      FeatureData(
        'Risk Analizi',
        'Dususte olan ogrenciler icin erken uyari sistemi.',
        Icons.warning_amber_rounded,
      ),
      FeatureData(
        'Veli Paneli',
        'Otomatik gelisim raporu, mesaj ve odeme takibi.',
        Icons.family_restroom,
      ),
      FeatureData(
        'Sinav Analitigi',
        'Konu bazli net, hedef ve eksik kazanim haritasi.',
        Icons.query_stats,
      ),
    ];

    return Column(
      children: features.map((feature) => FeatureTile(data: feature)).toList(),
    );
  }
}

class PipelineCard extends StatelessWidget {
  const PipelineCard({super.key});

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: const [
          Text(
            'Aylik satis boru hatti',
            style: TextStyle(fontWeight: FontWeight.w900, fontSize: 18),
          ),
          SizedBox(height: 14),
          StageBar(label: 'Lead', value: 0.92, amount: '42 kurum'),
          StageBar(label: 'Demo', value: 0.66, amount: '18 kurum'),
          StageBar(label: 'Teklif', value: 0.48, amount: '9 kurum'),
          StageBar(label: 'Imza', value: 0.30, amount: '4 kurum'),
        ],
      ),
    );
  }
}

class GoalCard extends StatelessWidget {
  const GoalCard({super.key});

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Row(
        children: [
          Container(
            width: 58,
            height: 58,
            decoration: BoxDecoration(
              color: const Color(0xFFEFF6FF),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(
              Icons.emoji_events_outlined,
              color: capBlue,
              size: 30,
            ),
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Hedef: Bogazici Bilgisayar',
                  style: TextStyle(fontWeight: FontWeight.w900),
                ),
                SizedBox(height: 4),
                Text(
                  'Gerekli puan artisi: +27. Mini kamp plani aktif.',
                  style: TextStyle(color: capMuted, height: 1.3),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class HealthCard extends StatelessWidget {
  const HealthCard({super.key});

  @override
  Widget build(BuildContext context) {
    return const AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Sistem sagligi',
            style: TextStyle(fontWeight: FontWeight.w900, fontSize: 18),
          ),
          SizedBox(height: 12),
          StageBar(label: 'Ders doluluk', value: 0.84, amount: 'ideal'),
          StageBar(label: 'Veli rapor acma', value: 0.76, amount: 'iyi'),
          StageBar(label: 'Odev teslim', value: 0.69, amount: 'takip'),
        ],
      ),
    );
  }
}

class SecurityStrip extends StatelessWidget {
  const SecurityStrip({super.key});

  @override
  Widget build(BuildContext context) {
    return const AppCard(
      child: Row(
        children: [
          Icon(Icons.verified_user_outlined, color: capGreen),
          SizedBox(width: 10),
          Expanded(
            child: Text(
              'Rol bazli yetki, KVKK uyumlu veri akisi ve kurum seviyesinde guvenli oturum modeli.',
              style: TextStyle(
                color: capText,
                height: 1.35,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class SessionSafetyNote extends StatelessWidget {
  const SessionSafetyNote({super.key});

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Icon(Icons.lock_outline, color: capMuted, size: 18),
          SizedBox(width: 8),
          Expanded(
            child: Text(
              'Sifre cihazda saklanmaz; oturum dogrulamasi kurum API tarafinda yapilir.',
              style: TextStyle(
                color: capMuted,
                fontSize: 12,
                fontWeight: FontWeight.w700,
                height: 1.3,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class DemoCredentialsCard extends StatelessWidget {
  const DemoCredentialsCard({
    super.key,
    required this.profile,
    required this.account,
  });

  final RoleProfile profile;
  final DemoAccount account;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFEFF6FF),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFBFDBFE)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.key_outlined, color: profile.color, size: 20),
              const SizedBox(width: 8),
              const Expanded(
                child: Text(
                  'Ornek demo girisi',
                  style: TextStyle(fontWeight: FontWeight.w900),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          CredentialLine(label: 'Kullanici', value: account.email),
          const SizedBox(height: 4),
          CredentialLine(label: 'Sifre', value: account.password),
        ],
      ),
    );
  }
}

class CredentialLine extends StatelessWidget {
  const CredentialLine({super.key, required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        SizedBox(
          width: 72,
          child: Text(
            label,
            style: const TextStyle(
              color: capMuted,
              fontSize: 12,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        Expanded(
          child: SelectableText(
            value,
            style: const TextStyle(color: capDark, fontWeight: FontWeight.w900),
          ),
        ),
      ],
    );
  }
}

class ErrorBanner extends StatelessWidget {
  const ErrorBanner({super.key, required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFFEF2F2),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFFECACA)),
      ),
      child: Row(
        children: [
          const Icon(Icons.error_outline, color: capRed),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(
                color: Color(0xFF991B1B),
                fontWeight: FontWeight.w800,
                height: 1.3,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class NotificationsDialog extends StatelessWidget {
  const NotificationsDialog({
    super.key,
    required this.profile,
    required this.parentNotifications,
  });

  final RoleProfile profile;
  final List<String> parentNotifications;

  @override
  Widget build(BuildContext context) {
    final defaultItems = switch (profile.role) {
      UserRole.owner => const [
        '4 yeni satis firsati puanlandi.',
        '2 kurumda yenileme riski var.',
        'AI haftalik performans raporu hazir.',
      ],
      UserRole.teacher => const [
        '09:00 dersi icin yoklama bekliyor.',
        'Ece Yilmaz icin risk notu olustu.',
        '7 ogrenci odev hatirlatmasi bekliyor.',
      ],
      UserRole.student => const [
        'Bugunku paragraf gorevin tamamlanmadi.',
        'Deneme yanlis defterin guncellendi.',
        'Hocan yeni cozum videosu paylasti.',
      ],
      UserRole.parent => const [
        'Haftalik veli raporu hazir.',
        'Mayis odeme hatirlatmasi var.',
        'Rehberlik gorusmesi cuma 17:30.',
      ],
    };
    final items = profile.role == UserRole.parent
        ? [...parentNotifications, ...defaultItems]
        : defaultItems;

    return AlertDialog(
      title: Text('${profile.title} bildirimleri'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: items
            .map(
              (item) => ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Icon(
                  Icons.notifications_active_outlined,
                  color: profile.color,
                ),
                title: Text(item),
              ),
            )
            .toList(),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Kapat'),
        ),
        FilledButton(
          onPressed: () {
            Navigator.of(context).pop();
            showAppMessage(
              context,
              'Tum bildirimler okundu olarak isaretlendi.',
            );
          },
          child: const Text('Okundu yap'),
        ),
      ],
    );
  }
}

class ActionDock extends StatelessWidget {
  const ActionDock({super.key, required this.title, required this.actions});

  final String title;
  final List<DemoButtonData> actions;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: const [
              Icon(Icons.bolt_outlined, color: capBlue),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Canli aksiyon merkezi',
                  style: TextStyle(fontWeight: FontWeight.w900, fontSize: 18),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: const TextStyle(
              color: capMuted,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: actions
                .map(
                  (action) => FilledButton.tonalIcon(
                    onPressed: () => showDialog<void>(
                      context: context,
                      builder: (context) => ActionResultDialog(action: action),
                    ),
                    icon: Icon(action.icon),
                    label: Text(action.label),
                  ),
                )
                .toList(),
          ),
        ],
      ),
    );
  }
}

class ActionResultDialog extends StatelessWidget {
  const ActionResultDialog({super.key, required this.action});

  final DemoButtonData action;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Row(
        children: [
          Icon(action.icon, color: capBlue),
          const SizedBox(width: 10),
          Expanded(child: Text(action.label)),
        ],
      ),
      content: Text(
        '${action.label} basarili. Bu demo akisinda ilgili kayit olusturuldu, panel metrikleri guncellendi ve sorumlu kullaniciya bildirim hazirlandi.',
        style: const TextStyle(height: 1.35),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Kapat'),
        ),
        FilledButton(
          onPressed: () {
            Navigator.of(context).pop();
            showAppMessage(context, '${action.label} tamamlandi.');
          },
          child: const Text('Tamamla'),
        ),
      ],
    );
  }
}

class SectionTitle extends StatelessWidget {
  const SectionTitle({super.key, required this.title, this.action});

  final String title;
  final String? action;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: const TextStyle(
              color: capDark,
              fontSize: 19,
              fontWeight: FontWeight.w900,
            ),
          ),
        ),
        if (action != null)
          TextButton(
            onPressed: () => showAppMessage(
              context,
              '$action islemi baslatildi. Demo prototipte akisin ciktisi hazirlandi.',
            ),
            child: Text(
              action!,
              style: const TextStyle(fontWeight: FontWeight.w800),
            ),
          ),
      ],
    );
  }
}

class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
  });

  final Widget child;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: capLine),
      ),
      child: child,
    );
  }
}

class AppTextField extends StatelessWidget {
  const AppTextField({
    super.key,
    required this.controller,
    required this.label,
    required this.icon,
    this.obscure = false,
    this.errorText,
    this.suffixIcon,
  });

  final TextEditingController controller;
  final String label;
  final IconData icon;
  final bool obscure;
  final String? errorText;
  final Widget? suffixIcon;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      obscureText: obscure,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
        suffixIcon: suffixIcon,
        errorText: errorText,
        filled: true,
        fillColor: capBg,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }
}

class SearchBox extends StatelessWidget {
  const SearchBox({super.key});

  @override
  Widget build(BuildContext context) {
    return TextField(
      decoration: InputDecoration(
        hintText: 'Ogrenci, sinif veya program ara',
        prefixIcon: const Icon(Icons.search),
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }
}

class MetricCard extends StatelessWidget {
  const MetricCard({super.key, required this.data});

  final MetricData data;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Icon(data.icon, color: data.color),
          Text(
            data.value,
            style: const TextStyle(fontSize: 25, fontWeight: FontWeight.w900),
          ),
          Text(
            data.label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: capMuted,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class FeatureTile extends StatelessWidget {
  const FeatureTile({super.key, required this.data});

  final FeatureData data;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: AppCard(
        child: Row(
          children: [
            Container(
              width: 46,
              height: 46,
              decoration: BoxDecoration(
                color: const Color(0xFFEFF6FF),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(data.icon, color: capBlue),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    data.title,
                    style: const TextStyle(fontWeight: FontWeight.w900),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    data.description,
                    style: const TextStyle(color: capMuted, height: 1.3),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class RiskStudent extends StatelessWidget {
  const RiskStudent({
    super.key,
    required this.name,
    required this.course,
    required this.risk,
  });

  final String name;
  final String course;
  final int risk;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  name,
                  style: const TextStyle(fontWeight: FontWeight.w900),
                ),
              ),
              Text(
                '$risk%',
                style: TextStyle(
                  fontWeight: FontWeight.w900,
                  color: risk > 70 ? capAmber : capGreen,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(course, style: const TextStyle(color: capMuted, fontSize: 12)),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(99),
            child: LinearProgressIndicator(
              value: risk / 100,
              minHeight: 8,
              backgroundColor: capLine,
              color: risk > 70 ? capAmber : capGreen,
            ),
          ),
        ],
      ),
    );
  }
}

class StudentTile extends StatelessWidget {
  const StudentTile({
    super.key,
    required this.name,
    required this.group,
    required this.score,
    required this.change,
  });

  final String name;
  final String group;
  final int score;
  final String change;

  @override
  Widget build(BuildContext context) {
    final positive = change.startsWith('+');
    return AppCard(
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: const Color(0xFFEFF6FF),
            child: Text(
              name.characters.first,
              style: const TextStyle(fontWeight: FontWeight.w900),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, style: const TextStyle(fontWeight: FontWeight.w900)),
                Text(
                  group,
                  style: const TextStyle(color: capMuted, fontSize: 12),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '$score',
                style: const TextStyle(
                  fontWeight: FontWeight.w900,
                  fontSize: 18,
                ),
              ),
              Text(
                change,
                style: TextStyle(
                  color: positive ? capGreen : capRed,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class LessonTile extends StatelessWidget {
  const LessonTile({
    super.key,
    required this.time,
    required this.title,
    required this.detail,
    required this.status,
  });

  final String time;
  final String title;
  final String detail;
  final String status;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Row(
        children: [
          SizedBox(
            width: 54,
            child: Text(
              time,
              style: const TextStyle(
                color: capBlue,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
          Container(width: 1, height: 48, color: capLine),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(fontWeight: FontWeight.w900),
                ),
                const SizedBox(height: 4),
                Text(
                  detail,
                  style: const TextStyle(color: capMuted, fontSize: 12),
                ),
              ],
            ),
          ),
          Chip(
            label: Text(status),
            visualDensity: VisualDensity.compact,
            side: BorderSide.none,
          ),
        ],
      ),
    );
  }
}

class TaskTile extends StatelessWidget {
  const TaskTile({
    super.key,
    required this.title,
    required this.detail,
    required this.progress,
    required this.color,
  });

  final String title;
  final String detail;
  final double progress;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(fontWeight: FontWeight.w900),
                ),
              ),
              Text(
                '${(progress * 100).round()}%',
                style: TextStyle(color: color, fontWeight: FontWeight.w900),
              ),
            ],
          ),
          const SizedBox(height: 5),
          Text(detail, style: const TextStyle(color: capMuted, fontSize: 12)),
          const SizedBox(height: 9),
          ClipRRect(
            borderRadius: BorderRadius.circular(99),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 8,
              backgroundColor: capLine,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

class InsightCard extends StatelessWidget {
  const InsightCard({super.key, required this.title, required this.text});

  final String title;
  final String text;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: const Color(0xFFEFF6FF),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(Icons.smart_toy_outlined, color: capBlue),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(fontWeight: FontWeight.w900),
                ),
                const SizedBox(height: 4),
                Text(
                  text,
                  style: const TextStyle(color: capMuted, height: 1.35),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class OfferTile extends StatelessWidget {
  const OfferTile({
    super.key,
    required this.name,
    required this.plan,
    required this.value,
    required this.status,
  });

  final String name;
  final String plan;
  final String value;
  final String status;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, style: const TextStyle(fontWeight: FontWeight.w900)),
                Text(
                  plan,
                  style: const TextStyle(color: capMuted, fontSize: 12),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(value, style: const TextStyle(fontWeight: FontWeight.w900)),
              Text(
                status,
                style: const TextStyle(
                  color: capBlue,
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class BillingTile extends StatelessWidget {
  const BillingTile({
    super.key,
    required this.title,
    required this.detail,
    required this.amount,
  });

  final String title;
  final String detail;
  final String amount;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Row(
        children: [
          const Icon(Icons.receipt_long_outlined, color: capBlue),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(fontWeight: FontWeight.w900),
                ),
                Text(
                  detail,
                  style: const TextStyle(color: capMuted, fontSize: 12),
                ),
              ],
            ),
          ),
          Text(amount, style: const TextStyle(fontWeight: FontWeight.w900)),
        ],
      ),
    );
  }
}

class StaffTile extends StatelessWidget {
  const StaffTile({
    super.key,
    required this.name,
    required this.role,
    required this.load,
    required this.status,
  });

  final String name;
  final String role;
  final int load;
  final String status;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  name,
                  style: const TextStyle(fontWeight: FontWeight.w900),
                ),
              ),
              Text(
                status,
                style: const TextStyle(
                  color: capBlue,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          Text(role, style: const TextStyle(color: capMuted, fontSize: 12)),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(99),
            child: LinearProgressIndicator(
              value: load / 100,
              minHeight: 8,
              backgroundColor: capLine,
              color: load > 80 ? capAmber : capGreen,
            ),
          ),
        ],
      ),
    );
  }
}

class StageBar extends StatelessWidget {
  const StageBar({
    super.key,
    required this.label,
    required this.value,
    required this.amount,
  });

  final String label;
  final double value;
  final String amount;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
              ),
              Text(
                amount,
                style: const TextStyle(
                  color: capMuted,
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(99),
            child: LinearProgressIndicator(
              value: value,
              minHeight: 8,
              backgroundColor: capLine,
              color: capBlue,
            ),
          ),
        ],
      ),
    );
  }
}

class ReportTile extends StatelessWidget {
  const ReportTile({
    super.key,
    required this.title,
    required this.date,
    required this.status,
  });

  final String title;
  final String date;
  final String status;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Row(
        children: [
          const Icon(Icons.picture_as_pdf_outlined, color: capRed),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(fontWeight: FontWeight.w900),
                ),
                Text(
                  date,
                  style: const TextStyle(color: capMuted, fontSize: 12),
                ),
              ],
            ),
          ),
          Chip(
            label: Text(status),
            visualDensity: VisualDensity.compact,
            side: BorderSide.none,
          ),
        ],
      ),
    );
  }
}

class MessageTile extends StatelessWidget {
  const MessageTile({
    super.key,
    required this.sender,
    required this.text,
    required this.time,
  });

  final String sender;
  final String text;
  final String time;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const CircleAvatar(
            backgroundColor: Color(0xFFEFF6FF),
            child: Icon(Icons.chat_bubble_outline, color: capBlue),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        sender,
                        style: const TextStyle(fontWeight: FontWeight.w900),
                      ),
                    ),
                    Text(
                      time,
                      style: const TextStyle(color: capMuted, fontSize: 12),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  text,
                  style: const TextStyle(color: capText, height: 1.35),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class NavItem {
  const NavItem(this.label, this.icon, this.selectedIcon);

  final String label;
  final IconData icon;
  final IconData selectedIcon;
}

class DemoButtonData {
  const DemoButtonData(this.label, this.icon);

  final String label;
  final IconData icon;
}

class MetricData {
  const MetricData(this.value, this.label, this.icon, this.color);

  final String value;
  final String label;
  final IconData icon;
  final Color color;
}

class FeatureData {
  const FeatureData(this.title, this.description, this.icon);

  final String title;
  final String description;
  final IconData icon;
}

class ActionData {
  const ActionData(this.title, this.detail, this.icon, this.color);

  final String title;
  final String detail;
  final IconData icon;
  final Color color;
}

class ActionList extends StatelessWidget {
  const ActionList({super.key, required this.items});

  final List<ActionData> items;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: items.map((item) => ActionTile(item: item)).toList(),
    );
  }
}

class ActionTile extends StatelessWidget {
  const ActionTile({super.key, required this.item});

  final ActionData item;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: AppCard(
        child: Row(
          children: [
            Icon(item.icon, color: item.color),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.title,
                    style: const TextStyle(fontWeight: FontWeight.w900),
                  ),
                  Text(
                    item.detail,
                    style: const TextStyle(
                      color: capMuted,
                      fontSize: 12,
                      height: 1.3,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: capMuted),
          ],
        ),
      ),
    );
  }
}
