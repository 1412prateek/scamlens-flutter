/// Compact bundled Public Suffix List (PSL) subset for Indian and common
/// global multi-label suffixes.
abstract final class PublicSuffix {
  static const Set<String> _multiLabelSuffixes = <String>{
    // India
    'co.in',
    'gov.in',
    'nic.in',
    'ac.in',
    'edu.in',
    'org.in',
    'net.in',
    'res.in',
    'firm.in',
    'gen.in',
    'ind.in',
    // Global common
    'co.uk',
    'org.uk',
    'ac.uk',
    'gov.uk',
    'com.au',
    'net.au',
    'org.au',
    'co.jp',
    'ne.jp',
    'or.jp',
    'com.sg',
    'com.br',
    'co.za',
    'com.hk',
    'com.cn',
  };

  /// Computes `(registrableDomain, subdomainLabels, tld)` for [host].
  static ({String registrableDomain, List<String> subdomainLabels, String tld})
  splitHost(String host) {
    final labels = host
        .split('.')
        .where((label) => label.isNotEmpty)
        .toList(growable: false);

    if (labels.length <= 1) {
      return (
        registrableDomain: host,
        subdomainLabels: const <String>[],
        tld: '',
      );
    }

    final lastTwo = '${labels[labels.length - 2]}.${labels.last}';
    final suffixLength =
        _multiLabelSuffixes.contains(lastTwo) && labels.length >= 3 ? 2 : 1;

    final registrableStart = labels.length - suffixLength - 1;
    if (registrableStart <= 0) {
      return (
        registrableDomain: labels.join('.'),
        subdomainLabels: const <String>[],
        tld: labels.last,
      );
    }

    return (
      registrableDomain: labels.sublist(registrableStart).join('.'),
      subdomainLabels: labels.sublist(0, registrableStart),
      tld: labels.last,
    );
  }
}
