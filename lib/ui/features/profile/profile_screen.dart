import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/api_constants.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/constants/app_typography.dart';
import '../../../core/utils/responsive_layout.dart';
import '../../../core/utils/validators.dart';
import '../../../data/models/user_model.dart';
import '../../../data/services/api_service.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/order_provider.dart';
import '../../../providers/product_provider.dart';
import '../../../providers/wishlist_provider.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/custom_text_field.dart';
import '../admin/admin_dashboard_screen.dart';
import '../orders/orders_screen.dart';
import '../wishlist/wishlist_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool _useXamppApi = ApiService.instance.useRemoteApi;

  void _showAdminPinModal(BuildContext context) {
    final pinController = TextEditingController();
    String? errorMessage;

    showDialog(
      context: context,
      builder: (dialogCtx) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: Row(
            children: [
              const Icon(Icons.admin_panel_settings_rounded, color: AppColors.primary),
              const SizedBox(width: 8),
              const Text('Admin Access PIN'),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Enter the administrator PIN to unlock product management, inventory controls, and order dispatching.',
                style: TextStyle(fontSize: 13),
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.primarySubtle,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: const Text(
                  'Default PIN: 1234',
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: AppColors.primary,
                    fontSize: 12,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: pinController,
                obscureText: true,
                keyboardType: TextInputType.number,
                maxLength: 4,
                autofocus: true,
                decoration: InputDecoration(
                  labelText: '4-Digit PIN',
                  hintText: '1234',
                  errorText: errorMessage,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogCtx),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                final auth = context.read<AuthProvider>();
                final messenger = ScaffoldMessenger.of(context);
                final success = await auth.switchToAdmin(pinController.text.trim());
                if (success) {
                  if (dialogCtx.mounted) {
                    Navigator.pop(dialogCtx);
                  }
                  messenger.showSnackBar(
                    const SnackBar(
                      content: Text('Switched to Administrator mode!'),
                      backgroundColor: AppColors.primary,
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                } else {
                  setState(() {
                    errorMessage = 'Invalid PIN. Please try again.';
                  });
                }
              },
              child: const Text('Authenticate'),
            ),
          ],
        ),
      ),
    );
  }

  void _showEditProfileModal(BuildContext context, UserModel user) {
    final formKey = GlobalKey<FormState>();
    final nameController = TextEditingController(text: user.name);
    final emailController = TextEditingController(text: user.email);
    final phoneController = TextEditingController(text: user.phone);
    final addressController = TextEditingController(text: user.address);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (modalCtx) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(modalCtx).viewInsets.bottom + 20,
          top: 20,
          left: 20,
          right: 20,
        ),
        child: Form(
          key: formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Edit Profile', style: AppTypography.headingMedium),
                    IconButton(
                      icon: const Icon(Icons.close_rounded),
                      onPressed: () => Navigator.pop(modalCtx),
                    ),
                  ],
                ),
                const Divider(height: 20),
                CustomTextField(
                  label: 'Full Name',
                  controller: nameController,
                  validator: Validators.requiredField,
                ),
                const SizedBox(height: 14),
                CustomTextField(
                  label: 'Email Address',
                  controller: emailController,
                  keyboardType: TextInputType.emailAddress,
                  validator: Validators.email,
                ),
                const SizedBox(height: 14),
                CustomTextField(
                  label: 'Phone Number',
                  controller: phoneController,
                  keyboardType: TextInputType.phone,
                ),
                const SizedBox(height: 14),
                CustomTextField(
                  label: 'Default Shipping Address',
                  controller: addressController,
                  maxLines: 2,
                ),
                const SizedBox(height: 24),
                CustomButton(
                  text: 'Save Changes',
                  width: double.infinity,
                  height: 48,
                  onPressed: () async {
                    if (formKey.currentState!.validate()) {
                      final messenger = ScaffoldMessenger.of(context);
                      await context.read<AuthProvider>().updateProfile(
                            name: nameController.text.trim(),
                            email: emailController.text.trim(),
                            phone: phoneController.text.trim(),
                            address: addressController.text.trim(),
                          );
                      if (modalCtx.mounted) {
                        Navigator.pop(modalCtx);
                      }
                      messenger.showSnackBar(
                        const SnackBar(
                          content: Text('Profile updated!'),
                          behavior: SnackBarBehavior.floating,
                        ),
                      );
                    }
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showXamppConfigModal(BuildContext context) {
    final urlController = TextEditingController(text: ApiService.instance.baseUrl);
    bool isTesting = false;
    String? testResult;
    bool testSuccess = false;

    showDialog(
      context: context,
      builder: (dialogCtx) => StatefulBuilder(
        builder: (context, setModalState) => AlertDialog(
          title: Row(
            children: [
              const Icon(Icons.dns_rounded, color: AppColors.primary),
              const SizedBox(width: 8),
              const Text('XAMPP Server Config'),
            ],
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Connect GoCart to your local XAMPP MySQL backend (gocart_db) using the single-file ecommerce_api.php.',
                  style: TextStyle(fontSize: 13),
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: urlController,
                  decoration: InputDecoration(
                    labelText: 'API Endpoint URL',
                    hintText: ApiConstants.defaultXamppUrl,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    prefixIcon: const Icon(Icons.link_rounded),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  '• Web / Browser: http://localhost/gocart_api/ecommerce_api.php\n• Android Emulator: http://10.0.2.2/gocart_api/ecommerce_api.php',
                  style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
                ),
                const SizedBox(height: 14),
                if (testResult != null)
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: testSuccess ? AppColors.successLight : AppColors.errorLight,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          testSuccess ? Icons.check_circle_rounded : Icons.error_outline_rounded,
                          color: testSuccess ? AppColors.success : AppColors.error,
                          size: 18,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            testResult!,
                            style: TextStyle(
                              fontSize: 12,
                              color: testSuccess ? const Color(0xFF047857) : AppColors.error,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                const SizedBox(height: 12),
                CustomButton(
                  text: 'Test Connection (Ping)',
                  variant: ButtonVariant.secondary,
                  icon: Icons.network_check_rounded,
                  height: 40,
                  isLoading: isTesting,
                  onPressed: () async {
                    setModalState(() {
                      isTesting = true;
                      testResult = null;
                    });
                    final res = await ApiService.instance.testConnection(urlController.text.trim());
                    setModalState(() {
                      isTesting = false;
                      testSuccess = res.isSuccess;
                      testResult = res.isSuccess
                          ? 'Connected to MySQL gocart_db successfully!'
                          : res.message;
                    });
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogCtx),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                final messenger = ScaffoldMessenger.of(context);
                await ApiService.instance.setBaseUrl(urlController.text.trim());
                if (dialogCtx.mounted) {
                  Navigator.pop(dialogCtx);
                }
                messenger.showSnackBar(
                  const SnackBar(
                    content: Text('XAMPP URL saved!'),
                    backgroundColor: AppColors.primary,
                    behavior: SnackBarBehavior.floating,
                  ),
                );
              },
              child: const Text('Save & Apply'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final orderProvider = context.watch<OrderProvider>();
    final wishlistProvider = context.watch<WishlistProvider>();
    final user = authProvider.currentUser;

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Profile & Settings'),
      ),
      body: MaxWidthContainer(
        maxWidth: 800,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // User Card
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: AppColors.primaryGradient,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primary.withValues(alpha: 0.3),
                      blurRadius: 16,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        CircleAvatar(
                          radius: 34,
                          backgroundColor: Colors.white.withValues(alpha: 0.2),
                          child: Text(
                            user.name.isNotEmpty ? user.name[0].toUpperCase() : 'G',
                            style: const TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Flexible(
                                    child: Text(
                                      user.name,
                                      style: AppTypography.headingMedium.copyWith(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w700,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                    decoration: BoxDecoration(
                                      color: Colors.white.withValues(alpha: 0.2),
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: Text(
                                      user.role.label.toUpperCase(),
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 10,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text(
                                user.email,
                                style: const TextStyle(color: Colors.white70, fontSize: 13),
                              ),
                              if (user.phone.isNotEmpty) ...[
                                const SizedBox(height: 2),
                                Text(
                                  user.phone,
                                  style: const TextStyle(color: Colors.white60, fontSize: 12),
                                ),
                              ],
                            ],
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.edit_rounded, color: Colors.white),
                          onPressed: () => _showEditProfileModal(context, user),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // Role Switcher Tile
              Material(
                color: AppColors.surface,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                  side: const BorderSide(color: AppColors.divider),
                ),
                clipBehavior: Clip.antiAlias,
                child: ListTile(
                  leading: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: authProvider.isAdmin ? AppColors.primarySubtle : AppColors.infoLight,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(
                      authProvider.isAdmin
                          ? Icons.admin_panel_settings_rounded
                          : Icons.person_rounded,
                      color: authProvider.isAdmin ? AppColors.primary : const Color(0xFF0284C7),
                    ),
                  ),
                  title: Text(
                    authProvider.isAdmin ? 'Admin Mode Active' : 'Customer Mode Active',
                    style: AppTypography.labelLarge,
                  ),
                  subtitle: Text(
                    authProvider.isAdmin
                        ? 'Tap to switch back to standard customer view'
                        : 'Tap to authenticate as store administrator (PIN: 1234)',
                    style: AppTypography.bodySmall,
                  ),
                  trailing: CustomButton(
                    text: authProvider.isAdmin ? 'Switch to User' : 'Admin Login',
                    variant: authProvider.isAdmin ? ButtonVariant.outline : ButtonVariant.primary,
                    height: 36,
                    onPressed: () {
                      if (authProvider.isAdmin) {
                        authProvider.switchToCustomer();
                      } else {
                        _showAdminPinModal(context);
                      }
                    },
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // Admin Panel shortcut if admin
              if (authProvider.isAdmin) ...[
                Material(
                  color: AppColors.primarySubtle,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                    side: BorderSide(color: AppColors.primary.withValues(alpha: 0.3)),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: ListTile(
                    leading: const Icon(Icons.dashboard_customize_rounded, color: AppColors.primary),
                    title: const Text('Open Admin Control Panel', style: TextStyle(fontWeight: FontWeight.w700, color: AppColors.primary)),
                    subtitle: const Text('Manage products, edit 4-image catalog, and dispatch orders'),
                    trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 16, color: AppColors.primary),
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const AdminDashboardScreen(),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 20),
              ],

              // XAMPP & MySQL Database Configuration Section
              Text('Backend & MySQL Server', style: AppTypography.headingSmall),
              const SizedBox(height: 10),
              Material(
                color: AppColors.surface,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                  side: const BorderSide(color: AppColors.divider),
                ),
                clipBehavior: Clip.antiAlias,
                child: Column(
                  children: [
                    SwitchListTile(
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                      secondary: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: _useXamppApi ? AppColors.successLight : Colors.grey.shade100,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(
                          Icons.dns_rounded,
                          color: _useXamppApi ? AppColors.success : AppColors.textMuted,
                        ),
                      ),
                      title: const Text('Connect to XAMPP Server', style: TextStyle(fontWeight: FontWeight.w700)),
                      subtitle: Text(
                        _useXamppApi
                            ? 'Syncing with MySQL gocart_db via ecommerce_api.php'
                            : 'Using local SharedPreferences client mode',
                        style: const TextStyle(fontSize: 12),
                      ),
                      value: _useXamppApi,
                      activeThumbColor: AppColors.primary,
                      onChanged: (val) async {
                        setState(() => _useXamppApi = val);
                        await ApiService.instance.setUseRemoteApi(val);
                        if (context.mounted) {
                          context.read<ProductProvider>().fetchProducts();
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                val
                                    ? 'Switched to XAMPP MySQL Server mode!'
                                    : 'Switched to Local Storage mode!',
                              ),
                              backgroundColor: val ? AppColors.success : AppColors.primary,
                              behavior: SnackBarBehavior.floating,
                            ),
                          );
                        }
                      },
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.settings_ethernet_rounded, color: AppColors.primary),
                      title: const Text('Configure XAMPP API URL'),
                      subtitle: Text(
                        ApiService.instance.baseUrl,
                        style: const TextStyle(fontSize: 12),
                      ),
                      trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 14),
                      onTap: () => _showXamppConfigModal(context),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // Menu Sections
              Text('Account & Activities', style: AppTypography.headingSmall),
              const SizedBox(height: 10),
              Material(
                color: AppColors.surface,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                  side: const BorderSide(color: AppColors.divider),
                ),
                clipBehavior: Clip.antiAlias,
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.local_shipping_outlined, color: AppColors.primary),
                      title: const Text('My Orders'),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text('${orderProvider.orders.length}', style: AppTypography.bodySmall),
                          const SizedBox(width: 6),
                          const Icon(Icons.arrow_forward_ios_rounded, size: 14),
                        ],
                      ),
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(builder: (_) => const OrdersScreen()),
                        );
                      },
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.favorite_outline_rounded, color: AppColors.error),
                      title: const Text('My Wishlist'),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text('${wishlistProvider.itemCount}', style: AppTypography.bodySmall),
                          const SizedBox(width: 6),
                          const Icon(Icons.arrow_forward_ios_rounded, size: 14),
                        ],
                      ),
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(builder: (_) => const WishlistScreen()),
                        );
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // System & Data Tools
              Text('System & Data Persistence', style: AppTypography.headingSmall),
              const SizedBox(height: 10),
              Material(
                color: AppColors.surface,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                  side: const BorderSide(color: AppColors.divider),
                ),
                clipBehavior: Clip.antiAlias,
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.refresh_rounded, color: AppColors.secondary),
                      title: const Text('Reset Catalog to Seed Data'),
                      subtitle: const Text('Restore default 4-image sample products in store'),
                      onTap: () {
                        context.read<ProductProvider>().resetDefaultCatalog();
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Product catalog reset to defaults!')),
                        );
                      },
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.info_outline_rounded, color: AppColors.textMuted),
                      title: const Text('GoCart Version'),
                      subtitle: const Text('${AppConstants.appName} v${AppConstants.appVersion} • XAMPP & SharedPreferences Hybrid'),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 30),
            ],
          ),
        ),
      ),
    );
  }
}
