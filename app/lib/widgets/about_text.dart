import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../theme/app_theme.dart';

const String githubUrl = 'https://github.com/sodacan15/LingGaling';

/// Short introduction plus the project link, used on About.
class AboutText extends StatelessWidget {
  const AboutText({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final style = Theme.of(context).textTheme.bodySmall;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          'LingGaling translates typed Ilocano symptom terms into medical '
          'terms with a Moore DFA and a pushdown automaton, fully on device.',
          style: style,
        ),
        const SizedBox(height: 8),
        InkWell(
          onTap: () => launchUrl(
            Uri.parse(githubUrl),
            mode: LaunchMode.externalApplication,
          ),
          child: Text(
            'github.com/sodacan15/LingGaling',
            style: style?.copyWith(
              color: colors.primary,
              decoration: TextDecoration.underline,
              decorationColor: colors.primary,
            ),
          ),
        ),
      ],
    );
  }
}
