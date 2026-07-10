import 'package:desire_value/features/calculator/domain/future_value_simulation.dart';
import 'package:desire_value/features/calculator/domain/purchase_category.dart';

class NavalReflection {
  const NavalReflection({required this.chinese, required this.english});

  final String chinese;
  final String english;
}

class NavalReflectionService {
  const NavalReflectionService();

  NavalReflection buildResultShortline({
    required String productName,
    required PurchaseCategory category,
    required FutureValueSimulation simulation,
  }) {
    return _select(
      source: _resultShortlines,
      seed: _seed(
        kind: 'result',
        productName: productName,
        category: category,
        simulation: simulation,
      ),
    );
  }

  NavalReflection buildStyleReflection({
    required String productName,
    required PurchaseCategory category,
    required FutureValueSimulation simulation,
  }) {
    return _select(
      source: _styleReflections,
      seed: _seed(
        kind: 'style',
        productName: productName,
        category: category,
        simulation: simulation,
      ),
    );
  }

  static NavalReflection _select({
    required List<NavalReflection> source,
    required String seed,
  }) {
    return source[_stableIndex(seed, source.length)];
  }

  static String _seed({
    required String kind,
    required String productName,
    required PurchaseCategory category,
    required FutureValueSimulation simulation,
  }) {
    return '$kind|${category.id}|${productName.trim()}|'
        '${simulation.presentValue.toStringAsFixed(2)}|'
        '${simulation.selectedHorizonMonths}|${simulation.preset.id}';
  }

  static int _stableIndex(String seed, int length) {
    var hash = 0;
    for (final codeUnit in seed.codeUnits) {
      hash = (hash * 31 + codeUnit) & 0x7fffffff;
    }
    return hash % length;
  }
}

const _resultShortlines = [
  NavalReflection(
    chinese: '你仍然可以買，只是先看清楚，這筆錢換走了哪一種未來可能。',
    english: 'You can still buy it. Just see what future you are trading for.',
  ),
  NavalReflection(
    chinese: '今天花出去的錢，也會悄悄影響未來能選擇的空間。',
    english: 'What you spend today also shapes your future room to move.',
  ),
  NavalReflection(
    chinese: '不急著買，不是錯過，而是把選擇權多留在自己手上一點。',
    english: 'Not rushing keeps the choice in your hands.',
  ),
  NavalReflection(
    chinese: '不是每一個想要，都需要立刻被滿足。',
    english: 'Not every desire needs to be acted on right away.',
  ),
  NavalReflection(
    chinese: '拉長時間看，小小的決定也會慢慢累積成差距。',
    english: 'In the long run, small decisions compound into big differences.',
  ),
  NavalReflection(
    chinese: '有些東西買來是價值，有些只是暫時安放情緒。',
    english: 'Some purchases add value. Some only answer a feeling.',
  ),
  NavalReflection(
    chinese: '先停一下，不是否定自己，而是讓自己多一點清楚。',
    english: 'A pause is not a rejection of yourself.',
  ),
  NavalReflection(
    chinese: '真正的富足，不只是擁有更多，也是不那麼容易被需要牽著走。',
    english: 'Real abundance is not only having more, but needing less.',
  ),
  NavalReflection(
    chinese: '此刻很想買，和它真的值得買，有時候不是同一件事。',
    english: 'Wanting it now is not always the same as it being worth it.',
  ),
  NavalReflection(
    chinese: '自由常常來自少一點衝動，多一點可以選擇的餘地。',
    english: 'Freedom often comes from less impulse and more choice.',
  ),
];

const _styleReflections = [
  NavalReflection(
    chinese: '每個欲望，都像是暫時答應自己：現在還不夠。',
    english: 'Every desire is a temporary agreement to be dissatisfied.',
  ),
  NavalReflection(
    chinese: '自由不只是擁有更多，也可能是被更少東西綁住。',
    english: 'Freedom is not having more. It is being bound by less.',
  ),
  NavalReflection(
    chinese: '長期比較好的結果，常常來自當下多一點清醒。',
    english:
        'Long-term outcomes often come from a little more clarity in the moment.',
  ),
  NavalReflection(
    chinese: '真正的財富，是即使你停下來，仍然留在生活裡的價值。',
    english: 'Real wealth is value that remains even when you are not working.',
  ),
  NavalReflection(
    chinese: '越平靜的人，越不需要每一個衝動都立刻被滿足。',
    english: 'A peaceful person does not need every impulse fulfilled.',
  ),
  NavalReflection(
    chinese: '能看清欲望的人，往往比只是壓抑欲望的人更自由。',
    english:
        'The person who sees desire clearly is freer than the one who only suppresses it.',
  ),
  NavalReflection(
    chinese: '你買的不只是物品，也是在替未來的某些機會做取捨。',
    english:
        'You are not only buying an item. You are choosing against other future options.',
  ),
  NavalReflection(
    chinese: '長期思考，往往就是從一次小小的停頓開始。',
    english: 'Long-term thinking begins with a single small decision.',
  ),
];
