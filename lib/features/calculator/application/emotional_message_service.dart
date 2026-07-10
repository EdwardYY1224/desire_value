import 'package:desire_value/core/formatting/money_formatter.dart';
import 'package:desire_value/features/calculator/domain/future_value_simulation.dart';
import 'package:desire_value/features/calculator/domain/purchase_category.dart';

class EmotionalMessageService {
  const EmotionalMessageService();

  String buildPrimaryMessage({
    required String productName,
    required FutureValueSimulation simulation,
  }) {
    final label = productName.trim().isEmpty ? '這筆錢' : productName.trim();
    final futureValue = MoneyFormatter.twd(simulation.selectedFutureValue);
    final horizon = simulation.selectedHorizonChinese;

    return '$label 如果留給未來的你，$horizon 後可能變成 $futureValue。';
  }

  String buildSupportMessage({
    required String productName,
    required PurchaseCategory category,
    required FutureValueSimulation simulation,
  }) {
    final messages = _messagesFor(category);
    final seed =
        '${category.id}|${productName.trim()}|${simulation.presentValue.toStringAsFixed(2)}|'
        '${simulation.selectedHorizonMonths}|${simulation.preset.id}|'
        '${simulation.annualReturn.toStringAsFixed(4)}';
    final index = _stableIndex(seed, messages.length);
    return messages[index];
  }

  int supportMessageCount(PurchaseCategory category) {
    return _messagesFor(category).length;
  }

  static int _stableIndex(String seed, int length) {
    var hash = 0;
    for (final codeUnit in seed.codeUnits) {
      hash = (hash * 31 + codeUnit) & 0x7fffffff;
    }
    return hash % length;
  }

  static List<String> _messagesFor(PurchaseCategory category) {
    return _categoryMessages[category.id] ?? _categoryMessages['impulse']!;
  }
}

const _categoryMessages = {
  'practical': [
    // Daily-use
    '如果這是每天都會用到的東西，買它不是失控，而是在照顧生活的基本運轉；只要數量和價格合適，就可以安心一點。',
    '日常需要不必被投資報酬率否定。你可以簡單確認：家裡是否還有、近期是否真的會用到，再做決定。',
    '這類支出通常是生活的底盤。重點不是硬省，而是避免重複買、買太多，讓錢用在真的會被使用的地方。',
    '如果它能讓生活更順、更乾淨或更舒服，這本身也有價值。看完未來價值後，再回到現在：是否真的需要補上？',
    '必要用品可以買，理性一點就好。確認規格、用量和保存期限，讓這筆錢換到實際的生活效用。',
    '這不是要你不買生活必需品，而是提醒你用清楚的眼光買：需要、會用、價格可以接受，就可以往前。',
    '好的日常決策通常很樸素：不為促銷多買，不為焦慮囤貨，只買接下來確定會用到的量。',
    '如果這筆支出能減少生活中的小麻煩，它可能值得。把未來價值當參考，而不是對必要生活的責備。',
    '買日用品也可以很有紀律：知道缺什麼、買剛好的量，讓支出服務生活，而不是被促銷帶著走。',
    '如果你已經確認它會被好好使用，買來把生活照顧好，就是一個務實的選擇。',
    // Health-use
    '健康支出常常不是浪費，而是在替未來的身體留餘裕。先確認它真的能改善狀態，再安心把錢用在自己身上。',
    '如果這和醫療、睡眠、運動或身心照顧有關，不必只用省錢衡量；健康本身也是未來生活的一部分。',
    '這筆錢有機會成本，但延後健康需求也有代價。可以溫和地問自己：它是否在解決一個真實問題？',
    '照顧身體不需要有罪惡感。你可以比較方案、確認必要性，然後選擇最能長期支持你的那一個。',
    '如果它能讓生活品質好一點，這也是一種合理的生活支出。確認預期用途與需求真實，這可以是清醒的決定。',
    '健康類支出可以支持自己，只是別把焦慮誤認成需求。先分清楚：這是專業建議、長期習慣，還是一時被說服？',
    '未來價值提醒你看見機會成本；健康也是未來生活的一部分，健康地迎接未來也是一種儲蓄。',
    '如果這是必要醫療或照護，請優先照顧自己。如果是運動或保養品，確認會持續使用再買。',
    '好的健康支出通常會帶來實質的生活改善。先把預算確認清楚，再決定這筆錢是不是值得。',
    '身體狀態不適合長期被忽視。只要需求真實、選項合理，這筆支出可以是成熟的決定。',
    // Work-use
    '如果這能提升工作效率或學習品質，它也可能是在投資未來。先想像你會怎麼使用，而不只是被新鮮感吸引。',
    '工作與學習工具可以用效益來看：它會省時間、提高產出，還是只是讓你覺得自己快要開始？',
    '這筆錢如果能換到穩定使用的能力、效率或作品品質，就不只是消費。把預期用途說清楚再買。',
    '你不一定要省下所有工作支出。理性一點：它是否會在未來三個月內被頻繁使用？',
    '如果這是課程、工具或設備，先問自己：買完後第一個具體行動是什麼？有答案，這筆錢就更有把握。',
    '提升能力的支出可以很值得，但也容易變成準備的幻覺。確認你買的是進步的工具，不是延後開始的理由。',
    '如果它能幫你更專注、更快完成、更好交付，這筆支出可能合理。看過替代方案後再決定。',
    '工作與學習不是免審核通行證。它只是提醒你：用實際使用率與產出改善來判斷。',
    '如果這筆錢能累積技能或收入彈性，它和一般衝動購物不同；重點是買後是否真的投入使用。',
    '可以把它當成一個小型投資案：成本、使用頻率、預期改善都說得通，就可以更安心。',
  ],
  'experience': [
    '體驗的價值不只在帳面上。先確認它會帶來休息、連結或記憶，而不只是逃離壓力的一瞬間。',
    '如果這段體驗能讓你恢復能量，或和重要的人好好相處，它可能值得。看完成本後，再確認它符合你的優先順序。',
    '旅行、活動和聚會可以是好支出。理性一點：這是你真正在乎的經驗，還是只是怕錯過？',
    '有些錢是拿來增加生活厚度的。你可以買，只是讓選擇靠近自己的價值觀，而不是只跟著社群動態走。',
    '這筆體驗如果會被你記得很久，它的價值可能超過數字。仍然值得確認預算與替代方案。',
    '體驗類支出不用一律壓下來。先問：它會補充我，還是只是讓我短暫分心？',
    '如果這是和家人朋友相處的時間，請把關係價值也算進去；只是避免為了排解空虛而過度花費。',
    '你可以把未來價值當作一個停頓點：看見機會成本後，還覺得值得，那就是更清醒的選擇。',
    '好的體驗支出通常有清楚理由：想和誰在一起、想留下什麼、想恢復什麼。',
    '如果這筆錢買到的是重要記憶，別急著否定它；只是讓它在你的整體預算裡有位置。',
  ],
  'reward_self': [
    '計畫性的犒賞是生活的潤滑劑。確認這份獎勵在預算內，且能帶給你真正的快樂，而不是壓力。',
    '犒賞自己不需要罪惡感，但頻率是關鍵。問問自己：這是偶爾為之的禮物，還是最近太常給自己的藉口？',
    '這筆錢如果能幫你充電並重新出發，它有其價值。看過機會成本後，如果心情仍然踏實，那就享受它。',
    '辛苦工作後的獎勵很棒，但別讓一時的快樂變成下個月的帳單壓力。確認金額在合理範圍內。',
    '這份禮物是否真的能提升你的幸福感？有時候，給自己一點時間沉澱，會發現最好的獎勵不一定要花錢。',
    '犒賞自己也可以很有質感：挑選最想要的、算好預算，讓這份獎勵成為生活中閃閃發光的記憶點。',
    '在努力之後給自己一點甜頭是合理的。只要它符合你當前的財務規劃，這筆支出可以是溫暖的決定。',
    '確認這不是為了解決工作壓力而做出的「補償性消費」，如果是，或許一場熱水澡或充足的睡眠更能幫到你。',
    '這筆犒賞如果能在未來幾天或幾週內持續為你帶來好心情，它就值得。量力而為，享受生活. 買來犒賞自己沒關係，理性一點就好。',
    '確認這份喜悅能持久，且不會排擠到你更長遠的理財目標。讓獎勵成為前進的動力，而不是財務負擔。',
  ],
  'impulse': [
    '這看起來像一個當下很想要的選擇。你不必否定它，但可以先等 24 小時，看看明天的你是否仍然想要。',
    '衝動購物最需要的不是責備，而是一點距離。先把它存起來，等情緒退一些後再看一次。',
    '如果你現在很想立刻下單，這正是值得暫停的訊號。真正重要的東西，通常等一天也還重要。',
    '你可以買，但別讓第一波情緒替你付款。先確認用途、預算，以及家裡是否已有類似物品。',
    '這筆錢的未來價值不是禁止令，而是提醒：你正在用一個未來選項，交換此刻的滿足感。',
    '衝動不代表錯，只代表需要慢一點。先離開結帳畫面，晚點再用同一個標準判斷。',
    '如果這是被折扣、限時或推薦推動的想要，先離開畫面。真正適合你的東西，不會只存在於倒數計時裡。',
    '先問三個問題：我會用幾次？我原本就需要嗎？如果沒有折扣還會買嗎？',
    '這筆支出可以等一下。等待不是懲罰自己，而是把選擇權拿回來。',
    '如果明天你仍然想買，而且預算允許，那會是一個更清醒的決定。',
  ],
};
