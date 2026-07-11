import 'package:flutter/material.dart';

class HelpSupportScreen extends StatelessWidget {
  const HelpSupportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Help & support')),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Text('Frequently asked questions', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 12),
          _FaqTile(
            question: 'Why can\'t my startup post opportunities yet?',
            answer: 'Every startup is reviewed by an ALU Nexus admin before it can post. '
                'You\'ll see a "Verification pending" screen until that review is complete, '
                'and a notification once it is.',
          ),
          _FaqTile(
            question: 'Why can I only apply to a posting once?',
            answer: 'Each posting keeps a single application per student, so your status history '
                'stays in one place instead of being split across duplicate applications.',
          ),
          _FaqTile(
            question: 'When can I message a startup?',
            answer: 'Once you\'ve applied to one of their postings, either side can open a chat '
                'scoped to that specific application.',
          ),
          const SizedBox(height: 24),
          Text('Contact', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          const Text('support@alunexus.dev'),
        ],
      ),
    );
  }
}

class _FaqTile extends StatelessWidget {
  const _FaqTile({required this.question, required this.answer});

  final String question;
  final String answer;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(question, style: const TextStyle(fontWeight: FontWeight.w600)),
          const SizedBox(height: 4),
          Text(answer, style: Theme.of(context).textTheme.bodyMedium),
        ],
      ),
    );
  }
}
