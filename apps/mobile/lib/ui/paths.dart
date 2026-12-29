/// Where people without a profile become professionals.
const onboardingPath = '/pro/onboarding';

String _with(String path, String? next) =>
    next == null ? path : Uri(path: path, queryParameters: {'next': next}).toString();

/// Signing in, then on to [next].
String loginPath([String? next]) => _with('/login', next);

/// Creating an account, then on to [next].
String registerPath([String? next]) => _with('/register', next);

/// Where to go after signing in: the `next` path when it is one of ours, else the first tab.
String destinationAfterSignIn(String? next) =>
    next != null && next.startsWith('/') && !next.startsWith('//') ? next : '/';
