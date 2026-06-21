enum LocationZone {
  downtown,
  northYork,
  scarborough,
  etobicoke,
  eastYork,
  mississauga,
  brampton,
  markham,
  vaughan,
}

extension LocationZoneX on LocationZone {
  String get displayName {
    switch (this) {
      case LocationZone.downtown:
        return 'Downtown';
      case LocationZone.northYork:
        return 'North York';
      case LocationZone.scarborough:
        return 'Scarborough';
      case LocationZone.etobicoke:
        return 'Etobicoke';
      case LocationZone.eastYork:
        return 'East York';
      case LocationZone.mississauga:
        return 'Mississauga';
      case LocationZone.brampton:
        return 'Brampton';
      case LocationZone.markham:
        return 'Markham';
      case LocationZone.vaughan:
        return 'Vaughan';
    }
  }
}
