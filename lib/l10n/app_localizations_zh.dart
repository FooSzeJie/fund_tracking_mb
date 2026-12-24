// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Chinese (`zh`).
class AppLocalizationsZh extends AppLocalizations {
  AppLocalizationsZh([String locale = 'zh']) : super(locale);

  @override
  String get appTitle => '个人财务管理';

  @override
  String get navHome => '首页';

  @override
  String get navActivity => '明细';

  @override
  String get navGroups => '群组';

  @override
  String get navProfile => '我的';

  @override
  String get quickAddTooltip => '快速记账';

  @override
  String get commonClose => '关闭';

  @override
  String get commonCurrency => '货币';

  @override
  String get commonAmount => '金额';

  @override
  String get commonGeneral => '常规';

  @override
  String get commonCategory => '分类';

  @override
  String get commonGroup => '群组';

  @override
  String get commonPersonal => '个人';

  @override
  String get commonShared => '共享';

  @override
  String get commonToday => '今天';

  @override
  String get commonYesterday => '昨天';

  @override
  String get commonUntitledTransaction => '未命名交易';

  @override
  String get catFood => '餐饮美食';

  @override
  String get catTransport => '交通出行';

  @override
  String get catShopping => '购物消费';

  @override
  String get catBills => '账单水电';

  @override
  String get catTravel => '旅行住宿';

  @override
  String get catSalary => '薪资收入';

  @override
  String get catFreelance => '自由职业';

  @override
  String homeGreeting(String name) {
    return '你好，$name';
  }

  @override
  String get homeSubtitle => '个人财务总览';

  @override
  String get homeActiveGroupsSection => '进行中的旅行与活动群组';

  @override
  String get homeAllGroups => '全部群组';

  @override
  String get homeNoGroupsTitle => '暂无旅行或活动群组';

  @override
  String get homeNoGroupsSubtitle => '创建群组以设置预算并实时跟踪剩余金额。';

  @override
  String get homeGoToGroups => '前往群组';

  @override
  String get homeOverBudget => '已超支';

  @override
  String get homeRemaining => '剩余';

  @override
  String homeOfBudget(String amount) {
    return '预算 $amount';
  }

  @override
  String get homeRecentActivity => '近期交易';

  @override
  String get homeSeeAll => '查看全部';

  @override
  String get homeNoTxTitle => '暂无交易记录';

  @override
  String get homeNoTxSubtitle => '点击 + 记录你的第一笔日常支出或收入。';

  @override
  String get homeAddTransaction => '添加交易';

  @override
  String get homePrevMonth => '上个月';

  @override
  String get homeNextMonth => '下个月';

  @override
  String get homeNetSavings => '净储蓄';

  @override
  String homeSavedRate(String rate) {
    return '储蓄率 $rate%';
  }

  @override
  String get homeRevenue => '收入';

  @override
  String get homeSpending => '支出';

  @override
  String get homeIncludeGroupSpending => '计入旅行 / 群组支出';

  @override
  String get txTitle => '交易明细';

  @override
  String get txSearchHint => '搜索备注、分类、群组或货币...';

  @override
  String get txFilterAll => '全部';

  @override
  String get txFilterDaily => '日常';

  @override
  String get txFilterGroup => '旅行 / 群组';

  @override
  String get txFilterIncome => '收入';

  @override
  String get txEmptyTitle => '没有匹配的交易';

  @override
  String get txEmptySubtitle => '请尝试清除搜索关键词或切换筛选条件。';

  @override
  String get txResetFilters => '重置筛选';

  @override
  String get quickAddTitle => '记一笔';

  @override
  String get txTypeExpense => '支出';

  @override
  String get txTypeIncome => '收入';

  @override
  String get scopeDailyUse => '日常消费';

  @override
  String get scopeTravelGroup => '旅行 / 群组';

  @override
  String get fieldTravelGroup => '旅行 / 活动群组';

  @override
  String get validationAmountPositive => '请输入大于 0 的金额';

  @override
  String get validationFxRatePositive => '请输入大于 0 的有效汇率';

  @override
  String get quickAddFxPreview => '锁定汇率预览';

  @override
  String quickAddExchangeRateTo(String currency) {
    return '汇率 → $currency';
  }

  @override
  String quickAddDateLabel(String date) {
    return '日期：$date';
  }

  @override
  String get fieldNoteLabel => '备注 / 说明';

  @override
  String get fieldNoteHint => '例如：涩谷晚餐 或 月薪';

  @override
  String get btnSaveTransaction => '保存交易';

  @override
  String get snackSelectGroupFirst => '请先创建或选择一个旅行 / 活动群组。';

  @override
  String get snackTransactionSaved => '交易已保存';

  @override
  String get groupsTitle => '旅行与活动群组';

  @override
  String get groupsNewButton => '新建群组';

  @override
  String get groupsCreateSheetTitle => '新建旅行 / 活动群组';

  @override
  String get fieldGroupName => '群组名称';

  @override
  String get fieldGroupNameHint => '例如：韩国秋季之旅';

  @override
  String get validationGroupName => '请输入群组名称';

  @override
  String get fieldDescriptionOptional => '描述（可选）';

  @override
  String get fieldDescriptionHint => '机票、酒店与餐饮';

  @override
  String get fieldStartingBudget => '初始预算金额';

  @override
  String get validationBudgetPositive => '请输入大于 0 的预算';

  @override
  String get groupsIncludeMonthlyTitle => '计入月度总览';

  @override
  String get groupsIncludeMonthlySubtitle => '将群组支出计入当月总支出';

  @override
  String get btnCreateGroup => '创建群组';

  @override
  String get groupsEmptyTitle => '暂无群组';

  @override
  String get groupsEmptySubtitle => '为旅行或活动设置初始预算，实时掌握剩余资金。';

  @override
  String groupsSharedCount(int count) {
    return '共享 · $count人';
  }

  @override
  String get groupsOverBudgetTitle => '已超预算';

  @override
  String get groupsRemainingMoney => '剩余金额';

  @override
  String groupsPercentUsed(int percent) {
    return '已使用 $percent%';
  }

  @override
  String get groupDetailNotFoundTitle => '未找到该群组';

  @override
  String get groupDetailNotFoundSubtitle => '该旅行或活动群组可能已被删除。';

  @override
  String get groupDetailAddExpense => '添加支出';

  @override
  String get groupDetailOverBudgetBy => '超出预算';

  @override
  String get groupDetailStartingMoney => '初始预算';

  @override
  String get groupDetailTotalSpent => '已花费';

  @override
  String get groupDetailSplitSummary => 'AA 分摊汇总';

  @override
  String groupDetailMemberPaidShare(String paid, String share) {
    return '已付 $paid · 应付 $share';
  }

  @override
  String get groupDetailGetsBack => '应收回';

  @override
  String get groupDetailOwes => '需补付';

  @override
  String groupDetailExpensesCount(int count) {
    return '群组支出 ($count)';
  }

  @override
  String get groupDetailNoExpensesTitle => '该群组暂无支出';

  @override
  String get groupDetailNoExpensesSubtitle => '点击“添加支出”记录第一笔费用。';

  @override
  String get settingsMonthlyBudgets => '月度分类预算';

  @override
  String get settingsPreferences => '偏好设置';

  @override
  String get settingsBaseCurrency => '本位货币';

  @override
  String get settingsLanguage => '语言';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageChinese => '中文';

  @override
  String get settingsAppearance => '外观主题';

  @override
  String get themeSystem => '跟随系统';

  @override
  String get themeLight => '浅色';

  @override
  String get themeDark => '深色';

  @override
  String get btnSignOut => '退出登录';

  @override
  String get loginWelcomeBack => '欢迎回来';

  @override
  String get loginSubtitle => '轻松管理日常收支、月度储蓄与旅行账本。';

  @override
  String get fieldEmail => '邮箱';

  @override
  String get validationValidEmail => '请输入有效的邮箱地址';

  @override
  String get fieldPassword => '密码';

  @override
  String get validationPasswordMin => '密码至少需要 6 个字符';

  @override
  String get btnSignIn => '登录';

  @override
  String get loginNewHere => '还没有账号？';

  @override
  String get btnCreateAccountLink => '立即注册';

  @override
  String get registerTitle => '创建你的账号';

  @override
  String get registerSubtitle => '设置本位货币，开启多币种财务追踪。';

  @override
  String get fieldFullName => '姓名';

  @override
  String get validationEnterYourName => '请输入你的姓名';

  @override
  String get validationUseMinChars => '至少输入 6 个字符';

  @override
  String get btnCreateAccount => '创建账号';

  @override
  String get registerHaveAccount => '已有账号？';

  @override
  String get btnSignInLink => '去登录';
}
