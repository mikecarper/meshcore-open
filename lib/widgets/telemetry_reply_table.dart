import 'package:flutter/material.dart';

import '../services/telemetry_packet_decoder.dart';

class TelemetryReplyTable extends StatelessWidget {
  const TelemetryReplyTable({super.key, required this.reply});

  final String reply;

  @override
  Widget build(BuildContext context) {
    final DecodedTelemetry telemetry;
    try {
      telemetry = decodeTelemetry(reply);
    } on FormatException {
      return const SizedBox.shrink();
    }

    final theme = Theme.of(context);
    final label = telemetry.channel == null
        ? telemetry.kind
        : '${telemetry.kind} (CH${telemetry.channel})';
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxHeight: 220),
        child: SingleChildScrollView(
          primary: false,
          child: Table(
            columnWidths: const {
              0: FlexColumnWidth(1.5),
              1: FlexColumnWidth(),
              2: FlexColumnWidth(),
            },
            border: TableBorder(
              horizontalInside: BorderSide(color: theme.dividerColor),
            ),
            children: [
              TableRow(
                children: [
                  for (final heading in ['Time (UTC)', label, 'Status'])
                    _cell(heading, theme.textTheme.labelMedium),
                ],
              ),
              for (final sample in telemetry.samples.reversed)
                TableRow(
                  children: [
                    _cell(
                      sample.utc.substring(0, 16).replaceFirst('T', ' '),
                      theme.textTheme.bodySmall,
                    ),
                    _cell(
                      sample.value.isEmpty ? '—' : sample.value,
                      theme.textTheme.bodySmall,
                    ),
                    _cell(sample.status, theme.textTheme.bodySmall),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _cell(String value, TextStyle? style) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 5),
    child: Text(value, style: style),
  );
}
