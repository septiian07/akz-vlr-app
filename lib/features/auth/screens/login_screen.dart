import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tactical_app/core/config/app_colors.dart';
import 'package:tactical_app/core/config/app_config.dart';
import 'package:tactical_app/core/config/app_dimens.dart';
import 'package:tactical_app/core/config/app_routes.dart';
import 'package:tactical_app/core/config/app_text_styles.dart';
import 'package:tactical_app/core/storage/secure_storage_service.dart';
import 'package:tactical_app/di/injection.dart';
import 'package:tactical_app/features/auth/blocs/auth_bloc.dart';
import 'package:tactical_app/features/auth/widgets/login_web_view_body.dart';
import 'package:tactical_app/l10n/app_localizations.dart';

/// Login screen that loads the Riot Games OAuth page using [AppWebView].
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  String? _regionCode;

  @override
  void initState() {
    super.initState();
    _loadRegion();
  }

  Future<void> _loadRegion() async {
    final storage = getIt<SecureStorageService>();
    final region = await storage.read(AppConfig.regionKey);
    if (mounted) setState(() => _regionCode = region);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return BlocProvider(
      create: (_) => getIt<AuthBloc>(),
      child: PopScope(
        canPop: false,
        child: Scaffold(
          backgroundColor: AppColors.background,
          appBar: AppBar(
            automaticallyImplyLeading: false,
            title: Text(
              '${l10n.regionLabel} ${_getRegionLabel(_regionCode, l10n)}',
              style: AppTextStyles.labelSm,
            ),
            actions: [
              IconButton(
                icon: Icon(Icons.language, size: AppDimens.iconSm),
                onPressed: () =>
                    Navigator.of(context).pushNamed(AppRoutes.region),
              ),
            ],
          ),
          body: const LoginWebViewBody(),
        ),
      ),
    );
  }

  String _getRegionLabel(String? regionCode, AppLocalizations l10n) {
    if (regionCode == null) return '-';
    final localizedName = switch (regionCode.toLowerCase()) {
      'na' => l10n.regionNaName,
      'eu' => l10n.regionEuName,
      'ap' => l10n.regionApName,
      'kr' => l10n.regionKrName,
      _ => regionCode,
    };
    return '$localizedName (${regionCode.toUpperCase()})';
  }
}
