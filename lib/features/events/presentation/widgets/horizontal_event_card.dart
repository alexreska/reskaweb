import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:jetlag_widgets/jetlag_widgets.dart';
import 'package:mobile/features/events/domain/entities/mec_shortcode_event_entity.dart';

class HorizontalEventCard extends StatelessWidget {
  final MECShortCodeEventEntity event;
  final void Function(MECShortCodeEventEntity) onTap;
  final String _formattedDateTime;

  HorizontalEventCard({
    super.key,
    required this.event,
    required this.onTap,
  }) : _formattedDateTime = DateFormat('EEE, MMM d • h:mm a')
            .format(DateTime.parse(event.start.toString()));

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final Widget dateWidget = Row(
      children: [
        Icon(
          Icons.calendar_today,
          color: theme.colorScheme.primary,
          size: 16,
        ),
        const SizedBox(width: 4),
        Expanded(
          child: Text(
            _formattedDateTime,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.primary,
              fontWeight: FontWeight.w600,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
    return ContentCard(
      imageUrl: event.featuredImage.large,
      title: event.title,
      onTap: () => onTap(event),
      width: 180,
      imageHeight: 180,
      contentPadding:
          const EdgeInsets.only(left: 4, right: 4, top: 8, bottom: 0),
      subtitle: dateWidget,
    );
  }
}
