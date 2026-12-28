/// The computer that runs the app during development, as the emulator and the simulators name it.
const _thisComputer = {'localhost', '127.0.0.1', '10.0.2.2'};

/// [address] without a slash at its end, when it is safe to send a password and tokens to it: over HTTPS,
/// or to the developer's own computer. The app does not start with anything else.
String checkedAddress(String address) {
  final uri = Uri.tryParse(address.trim());
  final safe =
      uri != null &&
      uri.host.isNotEmpty &&
      uri.userInfo.isEmpty &&
      !uri.hasQuery &&
      !uri.hasFragment &&
      (uri.isScheme('https') || uri.isScheme('http') && _thisComputer.contains(uri.host));
  if (!safe) throw FormatException('API_URL must be an https address', address);
  return '$uri'.replaceFirst(RegExp(r'/+$'), '');
}
