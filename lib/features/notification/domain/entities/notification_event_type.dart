enum NotificationEventType {
  received('NotificationReceived'),
  removed('NotificationRemoved'),
  updated('NotificationUpdated'),
  clicked('NotificationClicked'),
  read('NotificationRead');

  final String eventName;
  const NotificationEventType(this.eventName);
}
