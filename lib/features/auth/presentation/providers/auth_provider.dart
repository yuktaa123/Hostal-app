/// Feature-level barrel for auth providers.
///
/// All business logic lives in [lib/providers/auth_provider.dart].
/// Auth screens import from here to keep feature dependencies self-contained
/// and to avoid referencing the global providers directory directly from
/// inside a feature folder.
library;

export '../../../../providers/auth_provider.dart'
    show
        authNotifierProvider,
        AuthNotifier,
        authStateProvider,
        currentUserProvider,
        currentUserRoleProvider,
        authServiceProvider;
