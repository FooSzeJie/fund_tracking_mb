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
  String get navGroups => '群组';

  @override
  String get navActivity => '明细';

  @override
  String get navProfile => '我的';

  @override
  String get quickAddTooltip => '记一笔支出';

  @override
  String get commonClose => '关闭';

  @override
  String get commonCancel => '取消';

  @override
  String get commonSave => '保存';

  @override
  String get commonEdit => '编辑';

  @override
  String get commonDelete => '删除';

  @override
  String get commonAdd => '添加';

  @override
  String get commonReset => '恢复默认';

  @override
  String get commonCurrency => '货币';

  @override
  String get commonAmount => '金额';

  @override
  String get commonCategory => '分类';

  @override
  String get commonPaymentMethod => '支付方式';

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
  String get commonUntitledExpense => '未命名支出';

  @override
  String get commonSystemDefault => '系统默认';

  @override
  String get commonCustom => '自定义';

  @override
  String get commonCopy => '复制';

  @override
  String get commonCopied => '已复制到剪贴板';

  @override
  String get catFoodBeverage => '餐饮美食';

  @override
  String get catItem => '物品购物';

  @override
  String get catGame => '游戏娱乐';

  @override
  String get catNetworkFee => '网络通讯';

  @override
  String get catTransport => '交通出行';

  @override
  String get catBills => '账单水电';

  @override
  String get catOther => '其他';

  @override
  String get pmCash => '现金';

  @override
  String get pmTng => 'TNG 电子钱包';

  @override
  String get pmDebitCard => '借记卡';

  @override
  String get pmCreditCard => '信用卡';

  @override
  String get pmOther => '其他';

  @override
  String homeGreeting(String name) {
    return '你好，$name';
  }

  @override
  String get homeSubtitle => '月度日常支出总览';

  @override
  String get homePrevMonth => '上个月';

  @override
  String get homeNextMonth => '下个月';

  @override
  String get homePickMonthTitle => '选择月份';

  @override
  String get homePickMonthTooltip => '选择年份与月份';

  @override
  String get homeJumpToCurrentMonth => '本月';

  @override
  String get homeBackToCurrentMonth => '回到本月';

  @override
  String get homeViewingPastMonth => '正在查看历史月份';

  @override
  String get homeViewingFutureMonth => '正在查看未来月份';

  @override
  String get homePrevPeriod => '上一周期';

  @override
  String get homeNextPeriod => '下一周期';

  @override
  String get homePickDateTooltip => '选择日期或区间';

  @override
  String get periodDay => '按日';

  @override
  String get periodWeek => '按周';

  @override
  String get periodMonth => '按月';

  @override
  String get periodRange => '自定义';

  @override
  String get homeTotalSaved => '本月结余';

  @override
  String homeSavedRate(String rate) {
    return '储蓄率 $rate%';
  }

  @override
  String get homeMonthlyRevenue => '月收入';

  @override
  String get homeTotalSpending => '总支出';

  @override
  String get homeDefaultBadge => '默认';

  @override
  String get homeCustomBadge => '自定义';

  @override
  String get homeDailyOnlyHint => '仅统计日常支出 · 旅行群组独立记录';

  @override
  String get homeAllocationLabel => '收入分配';

  @override
  String homeAllocationSpent(String rate) {
    return '已花 $rate%';
  }

  @override
  String get homeCategoryBreakdown => '分类支出统计';

  @override
  String get homeTapCategoryHint => '点击分类查看明细';

  @override
  String homeCategoryItemCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 笔',
    );
    return '$_temp0';
  }

  @override
  String homeCategoryDetailSubtitle(String month, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '共 $count 笔支出',
    );
    return '$month · $_temp0';
  }

  @override
  String get homeNoCategorySpendingTitle => '本月暂无日常支出';

  @override
  String get homeNoCategorySpendingSubtitle => '点击 + 记录你的日常消费，查看各分类占比明细。';

  @override
  String get homeRecentDailyActivity => '近期日常支出';

  @override
  String get homeSeeAll => '查看全部';

  @override
  String get homeAddExpense => '添加支出';

  @override
  String revenueEditMonthTitle(String month) {
    return '设置月收入 ($month)';
  }

  @override
  String revenueAmountLabel(String currency) {
    return '月收入金额 ($currency)';
  }

  @override
  String get revenueNoteLabel => '备注（可选）';

  @override
  String get revenueNoteHint => '例如：包含年终奖金';

  @override
  String revenueResetToDefault(String amount) {
    return '恢复默认 ($amount)';
  }

  @override
  String get revenueUpdatedSnack => '已更新本月收入';

  @override
  String get revenueRevertedSnack => '已恢复默认月收入';

  @override
  String get validationNonNegativeAmount => '请输入大于或等于 0 的金额';

  @override
  String get txTitle => '日常明细';

  @override
  String get txSearchHint => '搜索名称、备注、分类、支付方式...';

  @override
  String get txFilterAll => '全部';

  @override
  String get txFilterByCategory => '分类';

  @override
  String get txFilterByPaymentMethod => '支付方式';

  @override
  String get txEmptyTitle => '没有匹配的日常支出';

  @override
  String get txEmptySubtitle => '请尝试清除搜索词或切换筛选条件。';

  @override
  String get txResetFilters => '重置筛选';

  @override
  String get txDeletedSnack => '支出已删除';

  @override
  String get commonAllCategories => '全部分类';

  @override
  String get commonAllPaymentMethods => '全部方式';

  @override
  String get deleteExpenseConfirmTitle => '删除这笔支出？';

  @override
  String get deleteExpenseConfirmBody => '该笔支出记录将被移除。';

  @override
  String get txDetailTitle => '支出详情';

  @override
  String get txDetailScopeLabel => '所属账本';

  @override
  String get txDetailDateLabel => '日期';

  @override
  String get txDetailNoteLabel => '备注';

  @override
  String get txDetailNoNote => '暂无备注';

  @override
  String get txDetailLockedRateLabel => '锁定汇率';

  @override
  String get txDetailGroupAmountLabel => '群组货币金额';

  @override
  String get txDetailNotFoundTitle => '未找到该笔支出';

  @override
  String get txDetailNotFoundSubtitle => '该笔支出记录可能已被删除。';

  @override
  String get quickAddTitle => '记一笔支出';

  @override
  String get quickAddEditTitle => '编辑支出';

  @override
  String get scopeDailyUse => '日常支出';

  @override
  String get scopeTravelGroup => '旅行 / 群组';

  @override
  String get fieldTravelGroup => '旅行 / 活动群组';

  @override
  String get validationAmountPositive => '请输入大于 0 的金额';

  @override
  String get validationFxRatePositive => '请输入大于 0 的有效汇率';

  @override
  String get quickAddFxPreview => '折合本位货币';

  @override
  String quickAddExchangeRateTo(String from, String to) {
    return '汇率 (1 $from → $to)';
  }

  @override
  String quickAddDateLabel(String date) {
    return '日期：$date';
  }

  @override
  String get fieldExpenseTitleLabel => '支出名称';

  @override
  String get fieldExpenseTitleHint => '例如：鸡饭、打车、电费';

  @override
  String get fieldNoteLabel => '备注（可选）';

  @override
  String get fieldNoteHint => '例如：补充说明或单据备注';

  @override
  String get btnSaveExpense => '保存支出';

  @override
  String get btnUpdateExpense => '更新支出';

  @override
  String get snackSelectGroupFirst => '请先创建或加入一个旅行 / 活动群组。';

  @override
  String get snackExpenseSaved => '支出已保存';

  @override
  String get snackExpenseUpdated => '支出已更新';

  @override
  String get groupsTitle => '旅行与活动群组';

  @override
  String get groupsSeparateNote => '与日常支出及月度总览严格分开记录';

  @override
  String get groupsNewButton => '新建';

  @override
  String get groupsJoinButton => '加入';

  @override
  String get groupsConverterTooltip => '汇率换算';

  @override
  String get groupsCreateSheetTitle => '新建旅行 / 活动群组';

  @override
  String get groupsEditSheetTitle => '编辑旅行 / 活动群组';

  @override
  String get fieldGroupName => '群组名称';

  @override
  String get fieldGroupNameHint => '例如：2026 新加坡之旅';

  @override
  String get validationGroupName => '请输入群组名称';

  @override
  String get fieldDescriptionOptional => '描述（可选）';

  @override
  String get fieldDescriptionHint => '机票、酒店与餐饮';

  @override
  String get fieldStartingBudget => '初始预算金额';

  @override
  String get groupsSetBudgetTitle => '设置初始预算';

  @override
  String get groupsSetBudgetOnSubtitle => '追踪剩余预算与使用进度';

  @override
  String get groupsSetBudgetOffSubtitle => '不设预算上限，仅统计总花费';

  @override
  String get groupsNoBudgetBadge => '未设预算';

  @override
  String get groupsBudgetHintOptional => '填 0 或留空表示不设预算';

  @override
  String get validationBudgetPositive => '请输入大于 0 的预算';

  @override
  String get btnCreateGroup => '创建群组';

  @override
  String get btnUpdateGroup => '更新群组';

  @override
  String get groupsCreatedSnack => '群组已创建';

  @override
  String get groupsUpdatedSnack => '群组已更新';

  @override
  String get groupsDeletedSnack => '群组已删除';

  @override
  String groupsMoreOptionsTooltip(String name) {
    return '$name 的更多操作';
  }

  @override
  String get groupsHideAction => '隐藏群组';

  @override
  String get groupsShowAction => '显示群组';

  @override
  String deleteGroupConfirmTitle(String name) {
    return '删除“$name”？';
  }

  @override
  String deleteGroupConfirmBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 笔群组支出',
    );
    return '将删除该群组及其 $_temp0，不会影响日常支出与月度总览。';
  }

  @override
  String get groupsEmptyTitle => '暂无旅行或活动群组';

  @override
  String get groupsEmptySubtitle => '创建个人或共享群组设置预算，或输入邀请码加入他人群组。';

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
  String groupsHomeSpentLabel(String amount) {
    return '折合实际花费：$amount';
  }

  @override
  String get groupsSortLatestUpdated => '最近更新';

  @override
  String get groupsSortLastTouched => '最近查看';

  @override
  String get groupsSortCustomOrder => '自定义顺序';

  @override
  String get groupsManageButton => '管理';

  @override
  String groupsManageWithHidden(int count) {
    return '管理 (已隐藏 $count)';
  }

  @override
  String get groupsManageSheetTitle => '排序与显示设置';

  @override
  String get groupsManageSheetSubtitle =>
      '设置群组排序方式、按类型筛选，或隐藏暂时不想查看的行程（不会删除记录）。';

  @override
  String get groupsFilterTypeLabel => '群组类型';

  @override
  String get groupsShowHiddenTitle => '显示已隐藏群组';

  @override
  String get groupsShowHiddenSubtitle => '在列表中以半透明方式预览已隐藏行程';

  @override
  String get groupsSequenceVisibilityTitle => '自定义顺序与显示';

  @override
  String get groupsSequenceVisibilityHint => '拖动或点击箭头调整自定义顺序 · 开关控制显示或隐藏';

  @override
  String get groupsHiddenBadge => '已隐藏';

  @override
  String get groupsVisibleLabel => '显示中';

  @override
  String get groupsFilteredEmptyTitle => '当前没有显示的群组';

  @override
  String get groupsFilteredEmptySubtitle => '群组可能已被隐藏或筛选条件无匹配项，可调整显示设置或显示全部群组。';

  @override
  String get groupsFilteredEmptyAction => '管理显示设置';

  @override
  String get groupsShowAllAction => '显示全部群组';

  @override
  String groupsMoveUpTooltip(String name) {
    return '上移 $name';
  }

  @override
  String groupsMoveDownTooltip(String name) {
    return '下移 $name';
  }

  @override
  String groupsVisibilityToggleLabel(String name) {
    return '显示 $name';
  }

  @override
  String get joinGroupTitle => '加入共享群组';

  @override
  String get joinGroupSubtitle => '输入群主分享的 6 位邀请码即可加入。';

  @override
  String get joinGroupCodeLabel => '邀请码';

  @override
  String get joinGroupCodeHint => '例如：739204';

  @override
  String get joinGroupCodeInvalid => '请输入有效的邀请码';

  @override
  String get joinGroupAction => '加入群组';

  @override
  String get joinGroupSuccess => '已成功加入共享群组';

  @override
  String get joinGroupAlreadyMember => '你已经在该群组中。';

  @override
  String get joinGroupNotFound => '未找到该邀请码对应的共享群组。';

  @override
  String get groupDetailNotFoundTitle => '未找到该群组';

  @override
  String get groupDetailNotFoundSubtitle => '该旅行或活动群组可能已被删除。';

  @override
  String get groupDetailAddExpense => '添加支出';

  @override
  String get groupDetailOverBudgetBy => '超出预算';

  @override
  String get groupDetailOverBudgetPill => '已超支';

  @override
  String get groupDetailStartingMoney => '初始预算';

  @override
  String get groupDetailTotalSpent => '已花费';

  @override
  String groupDetailHomeCurrencySummary(String currency) {
    return '折合本位货币 ($currency)';
  }

  @override
  String get groupDetailInviteNumber => '群组邀请码';

  @override
  String get groupDetailInviteHint => '分享此邀请码给同行伙伴加入';

  @override
  String get groupDetailRegenerateCode => '换一个';

  @override
  String get groupDetailCodeRegenerated => '已生成新的邀请码';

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
  String get groupDetailNoExpensesSubtitle => '点击“添加支出”记录第一笔旅行费用。';

  @override
  String get converterTitle => '旅行汇率换算';

  @override
  String get converterSubtitle => '随时查看外币消费折合本位货币的实际花费。';

  @override
  String get converterFrom => '源货币';

  @override
  String get converterTo => '目标货币';

  @override
  String get converterSwapTooltip => '互换货币';

  @override
  String converterRateLabel(String from, String to) {
    return '汇率 (1 $from → $to)';
  }

  @override
  String get converterResultLabel => '换算结果';

  @override
  String get categoriesTitle => '支出分类管理';

  @override
  String get categoriesNewButton => '新建';

  @override
  String get categoriesCreateTitle => '新建分类';

  @override
  String get categoriesEditTitle => '编辑分类';

  @override
  String get categoriesNameLabel => '分类名称';

  @override
  String get categoriesNameHint => '例如：宠物用品';

  @override
  String get categoriesNameRequired => '请输入分类名称';

  @override
  String get categoriesIconLabel => '图标';

  @override
  String get categoriesColorLabel => '颜色';

  @override
  String get categoriesSystemSection => '系统默认分类';

  @override
  String get categoriesCustomSection => '自定义分类';

  @override
  String get categoriesCustomEmpty => '暂无自定义分类，点击右上角“新建”添加。';

  @override
  String get categoriesSavedSnack => '分类已保存';

  @override
  String get categoriesDeletedSnack => '分类已删除（相关记录已归入“其他”）';

  @override
  String get paymentMethodsTitle => '支付方式管理';

  @override
  String get paymentMethodsSubtitle => '仅用于记录支付渠道 · 不追踪余额、无转账功能';

  @override
  String get paymentMethodsNewButton => '新建';

  @override
  String get paymentMethodsCreateTitle => '新建支付方式';

  @override
  String get paymentMethodsEditTitle => '编辑支付方式';

  @override
  String get paymentMethodsNameLabel => '方式名称';

  @override
  String get paymentMethodsNameHint => '例如：GrabPay 或 Maybank QR';

  @override
  String get paymentMethodsNameRequired => '请输入支付方式名称';

  @override
  String get paymentMethodsSystemSection => '系统默认方式';

  @override
  String get paymentMethodsCustomSection => '自定义方式';

  @override
  String get paymentMethodsCustomEmpty => '暂无自定义支付方式，点击右上角“新建”添加。';

  @override
  String get paymentMethodsSavedSnack => '支付方式已保存';

  @override
  String get paymentMethodsDeletedSnack => '支付方式已删除（相关记录已归入“其他”）';

  @override
  String get profileManagementSection => '财务设置';

  @override
  String get profileDefaultRevenue => '默认月收入';

  @override
  String get profileDefaultRevenueSubtitle => '某月未单独设置收入时自动使用该金额';

  @override
  String get profileEditDefaultRevenueTitle => '设置默认月收入';

  @override
  String get profileDefaultRevenueSaved => '默认月收入已更新';

  @override
  String profileCategoriesSubtitle(int count) {
    return '共 $count 个分类（默认 + 自定义）';
  }

  @override
  String profilePaymentMethodsSubtitle(int count) {
    return '共 $count 种方式 · 仅作标签选择';
  }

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
  String get settingsAppSection => '应用';

  @override
  String get settingsCheckUpdates => '检查更新';

  @override
  String settingsCurrentVersion(String version, int build) {
    return '当前版本 $version ($build)';
  }

  @override
  String get settingsCheckingUpdates => '正在检查更新...';

  @override
  String settingsUpToDate(String version) {
    return '已是最新版本 · v$version';
  }

  @override
  String settingsUpToDateSnack(String version) {
    return '当前已是最新版本 (v$version)。';
  }

  @override
  String get settingsLatestBadge => '最新';

  @override
  String get settingsCheckAction => '检查';

  @override
  String settingsUpdateAvailableSubtitle(String version) {
    return '发现新版本 $version';
  }

  @override
  String get settingsUpdateAction => '更新';

  @override
  String get settingsDownloadAndInstall => '下载并安装';

  @override
  String settingsDownloadingUpdate(String version, int percent) {
    return '正在下载 v$version · $percent%';
  }

  @override
  String settingsDownloadingIndeterminate(String version) {
    return '正在下载 v$version...';
  }

  @override
  String settingsReadyToInstallSubtitle(String version) {
    return 'v$version 已下载完成 · 点击安装';
  }

  @override
  String get settingsInstallAction => '安装';

  @override
  String get settingsInstallPermissionSubtitle => '请在系统设置中允许安装更新，然后点击安装';

  @override
  String get settingsInstallPermissionSnack =>
      '请在系统设置中开启“允许安装未知应用”，然后返回点击“安装”。';

  @override
  String get settingsDownloadFailedSubtitle => '下载失败 · 点击重试';

  @override
  String get settingsInstallFailedSubtitle => '无法打开安装程序 · 点击重试';

  @override
  String get settingsUpdateFailedSubtitle => '暂时无法检查更新 · 点击重试';

  @override
  String get settingsRetryAction => '重试';

  @override
  String get settingsUpdateDialogTitle => '发现新版本';

  @override
  String settingsUpdateDialogBody(String latest, String current) {
    return '检测到新版本 (v$latest)，当前版本为 v$current。';
  }

  @override
  String settingsUpdateApkSize(String size) {
    return '安装包大小：$size';
  }

  @override
  String get settingsUpdateLater => '稍后';

  @override
  String get btnSignOut => '退出登录';

  @override
  String get loginWelcomeBack => '欢迎回来';

  @override
  String get loginSubtitle => '轻松管理日常支出、月度储蓄与旅行账本。';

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
  String get btnForgotPassword => '忘记密码？';

  @override
  String get forgotPasswordTitle => '重置密码';

  @override
  String get forgotPasswordSubtitle => '输入你的注册邮箱，我们将发送 6 位验证码。';

  @override
  String get resetPasswordTitle => '验证并设置新密码';

  @override
  String get resetPasswordSubtitle => '请输入邮箱收到的 6 位验证码，并设置新密码。';

  @override
  String get btnSendResetCode => '发送验证码';

  @override
  String forgotPasswordCodeSentBanner(String email, int minutes) {
    return '验证码已发送至 $email，有效期 $minutes 分钟。';
  }

  @override
  String get forgotPasswordCodeSentSnack => '如果该邮箱已注册，我们已发送 6 位验证码，请查收邮件。';

  @override
  String get btnChangeEmail => '更换邮箱';

  @override
  String get fieldVerificationCode => '6 位验证码';

  @override
  String get validationVerificationCode => '请输入 6 位数字验证码';

  @override
  String get fieldNewPassword => '新密码';

  @override
  String get fieldConfirmPassword => '确认新密码';

  @override
  String get validationPasswordsDoNotMatch => '两次输入的密码不一致';

  @override
  String get btnResetPassword => '重置密码';

  @override
  String get btnResendCode => '重新发送验证码';

  @override
  String btnResendCodeIn(int seconds) {
    return '$seconds 秒后可重发';
  }

  @override
  String get btnBackToSignIn => '返回登录';

  @override
  String get resetPasswordSuccessSnack => '密码已重置，请使用新密码登录。';

  @override
  String get forgotPasswordFailedFallback => '发送验证码失败，请稍后重试。';

  @override
  String get resetPasswordFailedFallback => '重置密码失败，请稍后重试。';

  @override
  String get loginNewHere => '还没有账号？';

  @override
  String get btnCreateAccountLink => '立即注册';

  @override
  String get registerTitle => '创建你的账号';

  @override
  String get registerSubtitle => '设置本位货币与默认月收入，开启个人财务追踪。';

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

  @override
  String get showPasswordTooltip => '显示密码';

  @override
  String get hidePasswordTooltip => '隐藏密码';

  @override
  String get clearSearchTooltip => '清除搜索';

  @override
  String get pickerSelectCategory => '选择支出分类';

  @override
  String get pickerSearchCategoriesHint => '搜索分类...';

  @override
  String get pickerSelectPaymentMethod => '选择支付方式';

  @override
  String get pickerSearchPaymentMethodsHint => '搜索支付方式...';

  @override
  String get pickerSelectCurrency => '选择货币';

  @override
  String get pickerSearchCurrenciesHint => '搜索货币代码或名称...';

  @override
  String get pickerNoMatches => '未找到匹配项';

  @override
  String get pickerApply => '应用';

  @override
  String pickerApplyCount(int count) {
    return '应用 ($count)';
  }

  @override
  String get pickerClearAll => '全部（清除）';

  @override
  String txFilterCategoriesCount(int count) {
    return '$count 个分类';
  }

  @override
  String txFilterPaymentMethodsCount(int count) {
    return '$count 种支付';
  }

  @override
  String listShowingCount(int shown, int total) {
    return '已显示 $shown / $total 笔';
  }

  @override
  String listLoadMore(int count) {
    return '加载更多 (+$count)';
  }

  @override
  String get fieldGroupHomeCurrency => '本位 / 折算货币';

  @override
  String get groupDetailSearchHint => '搜索群组备注、分类、支付方式...';

  @override
  String get groupDetailFilteredEmptyTitle => '没有匹配的群组支出';

  @override
  String get groupDetailFilteredEmptySubtitle => '请尝试切换日期范围、分类或支付方式筛选。';

  @override
  String get registerEmailExistsError => '该邮箱已被注册，请直接登录或更换其他邮箱。';

  @override
  String get loginFailedFallback => '登录失败，请检查邮箱和密码。';

  @override
  String get registerFailedFallback => '注册失败，请稍后重试。';

  @override
  String get profileSpendingWarning => '月度支出预警';

  @override
  String get spendingWarningOff => '已关闭';

  @override
  String spendingWarningPercentSummary(String percent) {
    return '超过月收入 $percent% 时预警';
  }

  @override
  String spendingWarningAmountSummary(String amount) {
    return '超过 $amount 时预警';
  }

  @override
  String get spendingWarningSheetTitle => '月度支出预警设置';

  @override
  String get spendingWarningSheetSubtitle => '当日常支出超过设定阈值时，首页进度条将变红提醒。';

  @override
  String get spendingWarningModeOff => '关闭';

  @override
  String get spendingWarningModePercent => '收入百分比';

  @override
  String get spendingWarningModeAmount => '固定金额';

  @override
  String get spendingWarningPercentLabel => '预警百分比 (%)';

  @override
  String spendingWarningAmountLabel(String currency) {
    return '预警金额 ($currency)';
  }

  @override
  String get validationPercentRange => '请输入 1 到 100 之间的百分比';

  @override
  String get spendingWarningSavedSnack => '月度支出预警已更新';

  @override
  String homeWarningBadgePercent(String percent) {
    return '预警 · 超过 $percent%';
  }

  @override
  String homeWarningBadgeAmount(String amount) {
    return '预警 · 超过 $amount';
  }

  @override
  String get fixedExpensesTitle => '固定月度支出';

  @override
  String profileFixedExpensesSubtitle(int count) {
    return '$count 项生效中的固定支出';
  }

  @override
  String get fixedExpensesSummaryLabel => '生效中的固定月支出总额';

  @override
  String get fixedExpensesAddTitle => '新增固定支出';

  @override
  String get fixedExpensesEditTitle => '编辑固定支出';

  @override
  String get fixedExpensesPresetsLabel => '快捷预设（可选）';

  @override
  String get fixedPresetRent => '房租';

  @override
  String get fixedPresetMobile => '手机话费';

  @override
  String get fixedPresetElectric => '电费';

  @override
  String get fixedPresetWater => '水费';

  @override
  String get fixedPresetInternet => '宽带网络';

  @override
  String get fixedPresetInstallment => '分期付款';

  @override
  String get fixedExpensesDayOfMonth => '每月扣款日 (1-31)';

  @override
  String fixedExpensesDayBadge(int day) {
    return '每月 $day 日';
  }

  @override
  String get fixedExpensesActiveToggle => '每月自动记入';

  @override
  String get fixedExpensesPausedBadge => '已暂停';

  @override
  String get fixedExpensesEmptyTitle => '暂无固定月度支出';

  @override
  String get fixedExpensesEmptySubtitle =>
      '添加房租、话费、水电费或分期等固定账单，每月自动记入日常支出，也可单独修改。';

  @override
  String get fixedExpensesCreatedSnack => '固定支出已添加并记入本月';

  @override
  String get fixedExpensesUpdatedSnack => '固定支出已更新';

  @override
  String get fixedExpensesDeletedSnack => '固定支出已删除（历史记录已保留）';

  @override
  String fixedExpensesDeleteTitle(String title) {
    return '删除“$title”？';
  }

  @override
  String get fixedExpensesDeleteBody => '删除后将不再于未来月份自动记入，此前已生成的支出记录会保留。';

  @override
  String get validationDayOfMonth => '请输入 1 到 31 之间的日期';

  @override
  String get quickAddTypeExpense => '支出';

  @override
  String get quickAddTypeIncome => '收入';

  @override
  String get incomeAddTitle => '新增收入';

  @override
  String get incomeEditTitle => '编辑收入';

  @override
  String get incomeTitleLabel => '收入名称';

  @override
  String get incomeTitleHint => '例如：自由职业设计、周末兼职';

  @override
  String get incomeSourceLabel => '收入来源（可选）';

  @override
  String get incomePresetPartTime => '兼职';

  @override
  String get incomePresetFreelance => '自由职业';

  @override
  String get incomePresetBonus => '奖金';

  @override
  String get incomePresetAllowance => '津贴';

  @override
  String get incomePresetInvestment => '投资收益';

  @override
  String get incomePresetOther => '其他';

  @override
  String get btnSaveIncome => '保存收入';

  @override
  String get btnUpdateIncome => '更新收入';

  @override
  String get snackIncomeSaved => '收入已保存';

  @override
  String get snackIncomeUpdated => '收入已更新';

  @override
  String get snackIncomeDeleted => '收入已删除';

  @override
  String get deleteIncomeConfirmTitle => '删除收入记录？';

  @override
  String get deleteIncomeConfirmBody => '该笔收入将从月度收入中移除。';

  @override
  String homeExtraIncomeTag(String amount) {
    return '+$amount 额外';
  }

  @override
  String get revenueBaseSectionTitle => '基础月收入';

  @override
  String revenueExtraIncomesSection(int count) {
    return '额外收入 ($count)';
  }

  @override
  String get revenueExtraIncomesEmpty => '本月暂未记录兼职或自由职业收入。';

  @override
  String revenueTotalSummary(String total) {
    return '本月总收入：$total';
  }

  @override
  String get txFilterTypeAll => '全部';

  @override
  String get txFilterTypeExpenses => '支出';

  @override
  String get txFilterTypeIncomes => '收入';

  @override
  String get incomeBadgeLabel => '收入';

  @override
  String get splitPayTypeLabel => '分摊方式';

  @override
  String get splitModeSharePay => '共同分摊';

  @override
  String get splitModeSelfPay => '自己承担';

  @override
  String get splitSelfPayHint => '由你自己全额承担，其他成员无需分摊，仍计入群组总支出。';

  @override
  String get splitMethodEqual => '平均分摊';

  @override
  String get splitMethodCustom => '自定义金额';

  @override
  String get splitSelectMembersLabel => '选择分摊成员';

  @override
  String splitEqualPerPerson(String amount, int count, int total) {
    return '每人 $amount · $count/$total 位成员';
  }

  @override
  String splitCustomHelper(String currency, String total) {
    return '输入每人金额（$currency，总计 $total）';
  }

  @override
  String get splitCustomSplitEvenly => '平均分配';

  @override
  String splitCustomMatched(String total) {
    return '金额一致（$total）';
  }

  @override
  String splitCustomRemaining(String amount) {
    return '还差 $amount 未分配';
  }

  @override
  String splitCustomOver(String amount) {
    return '超出总金额 $amount';
  }

  @override
  String get splitValidationSelectMember => '请至少选择 1 位分摊成员';

  @override
  String splitValidationMustMatchTotal(String total) {
    return '自定义分摊总额必须等于群组金额（$total）';
  }

  @override
  String get groupDetailSharedSpent => '共同支出';

  @override
  String get groupDetailSelfSpent => '自付支出';

  @override
  String get groupDetailSuggestedSettlement => '建议结算';

  @override
  String groupDetailTransferLine(String from, String to) {
    return '$from 付给 $to';
  }

  @override
  String groupExpenseShareCountBadge(int count) {
    return '分摊 · $count人';
  }

  @override
  String groupExpensePaidBy(String name) {
    return '$name 付款';
  }

  @override
  String get txDetailPaymentTypeLabel => '分摊类型';

  @override
  String get txDetailPaidByLabel => '付款人';

  @override
  String get txDetailSplitBreakdownTitle => '成员分摊明细';

  @override
  String get txDetailSelfPaySummary => '由付款人全额自付 · 其他成员无需分摊';

  @override
  String get scanReceiptButton => '扫描收据';

  @override
  String get scanReceiptSheetTitle => '扫描收据';

  @override
  String get scanReceiptCamera => '拍照扫描';

  @override
  String get scanReceiptGallery => '从相册选择';

  @override
  String get scanReceiptScanning => '正在识别收据...';

  @override
  String get scanReceiptFilledSnack => '已识别收据，请确认自动填写的内容';

  @override
  String get scanReceiptNoMatchSnack => '未识别到金额，请手动输入。';

  @override
  String get scanReceiptFailedSnack => '暂时无法扫描收据';

  @override
  String get scanReceiptCandidatesLabel => '识别到的金额（点击切换）';

  @override
  String get groupSplitSettledBadge => '已结清';

  @override
  String get groupSplitMarkSettled => '标记已付';

  @override
  String get groupSplitMarkUnsettled => '撤销';

  @override
  String get groupSplitSettledSnack => '分摊结算状态已更新';

  @override
  String get groupLeaveAction => '退出群组';

  @override
  String groupLeaveConfirmTitle(String name) {
    return '退出“$name”？';
  }

  @override
  String get groupLeaveConfirmBody => '退出后将无法查看该共享群组及其支出，之后仍可通过邀请码重新加入。';

  @override
  String get groupLeftSnack => '已退出群组';

  @override
  String groupRemoveMemberTooltip(String name) {
    return '移除 $name';
  }

  @override
  String groupRemoveMemberConfirmTitle(String name) {
    return '移除成员 $name？';
  }

  @override
  String get groupRemoveMemberConfirmBody => '确定将该成员移出共享群组吗？已有支出记录将会保留。';

  @override
  String get groupMemberRemovedSnack => '已移除成员';

  @override
  String get groupFilterByPayer => '付款人';

  @override
  String get groupFilterSelectPayerTitle => '按付款人筛选';

  @override
  String get groupFilterSearchPayerHint => '搜索成员名称...';

  @override
  String get homeSixMonthTrendTitle => '近 6 个月趋势';

  @override
  String get homeTrendRevenueLegend => '收入';

  @override
  String get homeTrendSpendingLegend => '支出';

  @override
  String get homeTrendTapHint => '点击月份查看';

  @override
  String get exportCsvTooltip => '导出 CSV';

  @override
  String get exportCsvAction => '导出 CSV';

  @override
  String get exportCsvEmptySnack => '当前筛选条件下没有可导出的记录';

  @override
  String get exportCsvSuccessSnack => 'CSV 已生成，可分享保存';

  @override
  String get exportCsvFailedSnack => '暂时无法导出 CSV';

  @override
  String get profileEditNameTooltip => '修改昵称';

  @override
  String get profileEditNameTitle => '修改显示名称';

  @override
  String get profileDisplayNameUpdatedSnack => '显示名称已更新';

  @override
  String get profileSecuritySection => '账户与安全';

  @override
  String get profileChangePassword => '修改密码';

  @override
  String get profileChangePasswordSubtitle => '更新您的登录密码';

  @override
  String get changePasswordTitle => '修改密码';

  @override
  String get changePasswordCurrentLabel => '当前密码';

  @override
  String get changePasswordNewLabel => '新密码';

  @override
  String get changePasswordConfirmLabel => '确认新密码';

  @override
  String get changePasswordMinLengthError => '密码至少需要 8 位字符';

  @override
  String get changePasswordMismatchError => '两次输入的新密码不一致';

  @override
  String get changePasswordSuccessSnack => '密码已更新';
}
