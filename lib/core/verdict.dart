/// A plain-language read on a cost, in hours.
enum VerdictTone { easy, consider, heavy }

class Verdict {
  const Verdict({
    required this.title,
    required this.note,
    required this.tone,
  });

  final String title;
  final String note;
  final VerdictTone tone;
}

Verdict verdictFor(double hours) {
  if (hours <= 0) {
    return const Verdict(
      title: 'Nothing yet',
      note: 'Put in a price and see what it asks of you.',
      tone: VerdictTone.consider,
    );
  }
  if (hours < 1) {
    return const Verdict(
      title: 'Pocket change',
      note: 'Under an hour. If you want it, take it.',
      tone: VerdictTone.easy,
    );
  }
  if (hours < 4) {
    return const Verdict(
      title: 'Easy yes',
      note: "Half a morning's work. Little to lose.",
      tone: VerdictTone.easy,
    );
  }
  if (hours < 16) {
    return const Verdict(
      title: 'Worth a second look',
      note: 'Two workdays. Sleep on it once.',
      tone: VerdictTone.consider,
    );
  }
  if (hours < 40) {
    return const Verdict(
      title: 'A full work week',
      note: "You'd hand over an entire week of your life for this.",
      tone: VerdictTone.heavy,
    );
  }
  if (hours < 120) {
    return const Verdict(
      title: 'A month of work',
      note: 'This is a month of showing up. Be sure.',
      tone: VerdictTone.heavy,
    );
  }
  return const Verdict(
    title: 'Sleep on it, then sleep again',
    note: 'More than a month of your working life. Decide slowly.',
    tone: VerdictTone.heavy,
  );
}
