class City {
  const City({
    required this.key,
    required this.name,
    required this.latitude,
    required this.longitude,
    required this.sourceUrl,
  });

  final String key;
  final String name;
  final double latitude;
  final double longitude;
  final String sourceUrl;
}

const cities = <City>[
  City(
    key: 'bangkok',
    name: 'กรุงเทพมหานคร',
    latitude: 13.7563,
    longitude: 100.5018,
    sourceUrl: 'https://www.openstreetmap.org/relation/92277',
  ),
  City(
    key: 'chiang_mai',
    name: 'เชียงใหม่',
    latitude: 18.7883,
    longitude: 98.9853,
    sourceUrl: 'https://www.openstreetmap.org/node/108088435',
  ),
  City(
    key: 'nakhon_ratchasima',
    name: 'นครราชสีมา',
    latitude: 14.9799,
    longitude: 102.0978,
    sourceUrl: 'https://www.openstreetmap.org/node/269076652',
  ),
];
