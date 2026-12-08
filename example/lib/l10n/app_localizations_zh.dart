// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Chinese (`zh`).
class AppLocalizationsZh extends AppLocalizations {
  AppLocalizationsZh([String locale = 'zh']) : super(locale);

  @override
  String get appTitle => '文石设备插件';

  @override
  String get clearResult => '清除结果';

  @override
  String get switchOn => '开';

  @override
  String get switchOff => '关';

  @override
  String actionRunning(Object label) {
    return '$label（执行中…）';
  }

  @override
  String actionFailed(Object error, Object label) {
    return '$label失败：$error';
  }

  @override
  String actionSucceeded(Object label) {
    return '$label成功';
  }

  @override
  String actionResult(Object label, Object message) {
    return '$label：$message';
  }

  @override
  String get read => '读取';

  @override
  String get refresh => '刷新';

  @override
  String get retry => '重试';

  @override
  String get unsupported => '不支持';

  @override
  String get unavailable => '不可用';

  @override
  String get noData => '无数据';

  @override
  String get success => '成功';

  @override
  String get capabilityOnyxDevice => '文石设备';

  @override
  String get capabilityEpd => '墨水屏刷新';

  @override
  String get capabilityPen => '手写笔';

  @override
  String get capabilityFrontLight => '前光';

  @override
  String get capabilityWarmAndColdLight => '冷暖光';

  @override
  String get capabilityEac => 'EAC';

  @override
  String get capabilityHighContrast => '高对比度';

  @override
  String get capabilityWallpaper => '壁纸设置';

  @override
  String get capabilityShutdownImage => '关机图设置';

  @override
  String get capabilityReader => 'NeoReader';

  @override
  String get capabilitySystemLauncher => '系统桌面组件';

  @override
  String get capabilitySettingsComponent => '系统设置组件';

  @override
  String get recheckCapabilities => '重新检测能力';

  @override
  String get deviceOverview => '设备概览';

  @override
  String get functionModules => '功能模块';

  @override
  String modulesAvailable(Object available, Object total) {
    return '$available / $total 个可用';
  }

  @override
  String capabilitiesAvailable(Object available, Object total) {
    return '$available/$total 可用';
  }

  @override
  String capabilitiesSupported(Object supported, Object total) {
    return '已支持 $supported / $total 项能力';
  }

  @override
  String get demoTips => '演示提示';

  @override
  String get demoTipsHint => '在文石真机上快速定位可用能力';

  @override
  String get tipResultBar => '点击按钮调用插件，失败时可查看原生返回的 code / message。';

  @override
  String get tipEac => 'EAC、CTM 与系统设置写入需要系统签名或 adb 授权，普通设备会返回权限错误。';

  @override
  String get tipPenWebView => '手写笔与墨水屏 WebView 使用 AndroidView，仅 Android 真机可用。';

  @override
  String get tipPlatformView => 'PlatformView 笔迹回调的手工验证步骤见 README「真机测试指南」。';

  @override
  String probeFailed(Object error) {
    return '能力探测失败：$error\n模块仍可尝试打开，调用时会返回具体原因。';
  }

  @override
  String get probingCapabilities => '正在检测设备能力…';

  @override
  String get unsupportedDeviceNotice =>
      '当前设备未识别为文石设备：依赖系统能力的模块会标记为不可用，仍可进入查看返回的错误。';

  @override
  String get viewDetails => '查看能力明细';

  @override
  String get hideDetails => '收起能力明细';

  @override
  String get supported => '支持';

  @override
  String get notSupported => '不支持';

  @override
  String get systemLauncherUnavailable => '系统桌面组件不可用';

  @override
  String get moduleDeviceInfoTitle => '设备信息';

  @override
  String get moduleDeviceInfoSubtitle => '机型、系统版本、存储路径、固件信息';

  @override
  String get moduleEpdTitle => '屏幕刷新';

  @override
  String get moduleEpdSubtitle => '局刷 / 全刷 / 刷新预设 / 应用刷新模式';

  @override
  String get moduleFrontLightTitle => '前光与色温';

  @override
  String get moduleFrontLightSubtitle => '单前光、冷暖光、CTM 亮度与色温';

  @override
  String get moduleSystemTitle => '系统集成';

  @override
  String get moduleSystemSubtitle => '全屏、设置跳转、主界面模块、屏幕旋转';

  @override
  String get moduleContentTitle => '内容与阅读';

  @override
  String get moduleContentSubtitle => '字典查询、屏保/关机图/壁纸、NeoReader';

  @override
  String get moduleEacTitle => 'EAC 应用优化';

  @override
  String get moduleEacSubtitle => 'EAC 开关、刷新配置、跟随系统旋转';

  @override
  String get modulePenTitle => '低延迟手写';

  @override
  String get modulePenSubtitle => 'TouchHelper 笔迹、笔型、颜色、抬笔刷新';

  @override
  String get moduleWebViewTitle => '墨水屏 WebView';

  @override
  String get moduleWebViewSubtitle => 'WebView 对比度优化、网页书写';

  @override
  String get modulePowerTitle => '电源与屏保';

  @override
  String get modulePowerSubtitle => 'WakeLock、Daydream 屏保服务';

  @override
  String get moduleAdvancedTitle => 'SDK 高级能力';

  @override
  String get moduleAdvancedSubtitle => '硬件/网络/前光高层 API、EPD 高级刷新、屏保配置';

  @override
  String get moduleUnsupported => '当前设备不支持';

  @override
  String readDeviceInfoFailed(Object error) {
    return '读取设备信息失败：$error';
  }

  @override
  String get readingDeviceInfo => '正在读取设备信息…';

  @override
  String get deviceSection => '设备';

  @override
  String get brand => '品牌';

  @override
  String get manufacturer => '制造商';

  @override
  String get model => '型号';

  @override
  String get deviceCodename => '设备代号';

  @override
  String get product => '产品';

  @override
  String get osVersion => '系统版本';

  @override
  String get appPackage => '应用包名';

  @override
  String get storageSection => '存储';

  @override
  String get externalStorage => '外部存储';

  @override
  String get storageState => '存储状态';

  @override
  String get sdCardPath => 'SD 卡路径';

  @override
  String get firmwareSection => '固件';

  @override
  String get firmwareHint => '读取当前固件信息';

  @override
  String get readFirmwareInfo => '读取固件信息';

  @override
  String get readSuccess => '读取成功';

  @override
  String get deviceStatusSection => '设备状态（SDK）';

  @override
  String get deviceStatusHint => '序列号 / CPU ID / 电池 / 屏幕状态';

  @override
  String get readStatus => '读取状态';

  @override
  String get readDone => '已读取';

  @override
  String get serialNumber => '序列号';

  @override
  String get batteryLevel => '电量';

  @override
  String get interacting => '交互中';

  @override
  String get refreshTestArea => '刷新测试区';

  @override
  String get refreshTestHint => '修改下面的数字后执行局刷，观察墨水屏刷新效果';

  @override
  String get partialRefresh => '局刷';

  @override
  String get regalPartialRefresh => 'Regal 局刷';

  @override
  String get fullGc => '全屏 GC';

  @override
  String get applyRefreshPreset => '应用刷新预设';

  @override
  String currentMode(Object mode) {
    return '当前：$mode';
  }

  @override
  String get applyAppScope => '应用刷新模式';

  @override
  String get appScopeHint => '对应 EpdController.applyAppScopeUpdate';

  @override
  String get refreshStrategy => '刷新策略';

  @override
  String get gcIntervalHint => 'GC 间隔（每 N 次局刷全刷一次）';

  @override
  String get animationFastMode => '动画快速模式';

  @override
  String get animationFastHint => '进入/退出动画时使用更快的刷新策略';

  @override
  String get transientUpdate => '应用瞬时快速刷新';

  @override
  String get transientUpdateHint =>
      'applyTransientUpdate(ANIMATION_X) / clearTransientUpdate，与应用级刷新模式是两套机制';

  @override
  String get globalHighContrast => '全局高对比度';

  @override
  String get globalHighContrastHint => 'Boox 全局高对比度开关（部分机型支持）';

  @override
  String get displayAdjustments => '显示调节（1.3.7）';

  @override
  String get displayAdjustmentsHint => '抖动 / 亮度 / 饱和度 / 夜间模式 / Regal+';

  @override
  String get dither => '抖动处理';

  @override
  String get displayBrightness => '显示亮度';

  @override
  String get displaySaturation => '显示饱和度';

  @override
  String get nightModeClear => '夜间模式清屏';

  @override
  String get epdStatusSection => 'EPD 状态与坐标度量';

  @override
  String get epdStatusHint => '聚合状态 / 原始点变换矩阵';

  @override
  String get regalSupport => 'Regal 支持';

  @override
  String get ctpPower => 'CTP 供电';

  @override
  String get gcInterval => 'GC 间隔';

  @override
  String get epdSize => 'EPD 尺寸';

  @override
  String readFrontLightFailed(Object error) {
    return '读取前光状态失败：$error';
  }

  @override
  String get frontLightType => '前光类型';

  @override
  String get singleFrontLight => '单前光';

  @override
  String get warmColdDual => '冷暖双通道';

  @override
  String get ctmMaster => 'CTM 总控';

  @override
  String get readingFrontLight => '正在读取前光状态…';

  @override
  String get frontLightUnreadable => '无法读取前光状态，请确认设备支持。';

  @override
  String get noWritePermission => '未获得系统设置写入权限，部分前光操作可能无效。';

  @override
  String get grantWritePermission => '授予系统设置写入权限';

  @override
  String get allowInSystemSettings => '请在系统设置中允许';

  @override
  String get systemBrightnessPanel => '系统亮度面板';

  @override
  String get systemBrightnessPanelHint => '打开文石系统亮度调节面板';

  @override
  String get openSystemBrightnessPanel => '打开系统亮度面板';

  @override
  String get frontLightBrightness => '前光亮度';

  @override
  String get warmLight => '暖光';

  @override
  String get coldLight => '冷光';

  @override
  String get ctmBrightness => 'CTM 亮度';

  @override
  String get ctmTemperature => 'CTM 色温';

  @override
  String get turnOff => '关闭';

  @override
  String get turnOn => '开启';

  @override
  String get fullScreen => '全屏';

  @override
  String get fullScreenHint => '切换当前应用的全屏状态';

  @override
  String get systemSettings => '系统设置';

  @override
  String get systemSettingsHint => '跳转文石系统设置页面';

  @override
  String get noSystemSettingsComponent =>
      '未检测到文石系统设置组件（com.onyx），该功能仅在本机系统桌面上可用。';

  @override
  String get networkSettings => '网络设置';

  @override
  String get dateTime => '日期时间';

  @override
  String get onyxLauncherModules => '文石主界面模块';

  @override
  String get launcherModulesHint => '跳转系统桌面的书库、商店、笔记等模块';

  @override
  String get noLauncherNotice =>
      '未检测到文石系统桌面（com.onyx.main.ui.MainActivity）。\n请确认设备为文石设备且系统桌面未被卸载或停用；若使用第三方桌面，该功能不可用。';

  @override
  String get openStorageDir => '打开存储目录';

  @override
  String get openStorageHint => 'openModule(OPEN_STORAGE) 可携带 jumpPath';

  @override
  String get directoryPath => '目录路径';

  @override
  String get open => '打开';

  @override
  String get systemBroadcast => '系统集成广播（1.5.9）';

  @override
  String get systemBroadcastHint => '三点手势 / 笔记分屏 / 书库刷新 / KCB 数据';

  @override
  String get threeFingerGesture => '三点手势';

  @override
  String get noteSplitScreen => '笔记分屏开';

  @override
  String get refreshLibrary => '刷新书库';

  @override
  String get requestKcb => '请求 KCB';

  @override
  String get noteSubPage => '笔记子页面';

  @override
  String get noteSubPageHint => '配合「笔记」模块使用，跳转指定子页面';

  @override
  String get needsLauncher => '需要文石系统桌面组件支持。';

  @override
  String get screenRotation => '屏幕旋转';

  @override
  String appRotation(Object degrees) {
    return '当前应用旋转：$degrees°';
  }

  @override
  String rotationApp(Object degrees) {
    return '$degrees°（应用）';
  }

  @override
  String rotationSystem(Object degrees) {
    return '$degrees°（系统）';
  }

  @override
  String get appOptimizeBroadcast => '应用优化广播';

  @override
  String get appOptimizeHint => 'com.onyx.app.optimize.setting，文石私有协议';

  @override
  String get targetPackage => '目标包名';

  @override
  String get enableFullScreenOptimize => '开启全屏优化';

  @override
  String get disableFullScreenOptimize => '关闭全屏优化';

  @override
  String get broadcastSent => '已发送广播';

  @override
  String get systemStatusControl => '系统状态与控制';

  @override
  String get systemStatusControlHint => '显示旋转 / 状态栏 / 音量面板 / 跟随系统旋转';

  @override
  String get hideStatusBar => '隐藏状态栏';

  @override
  String get showStatusBar => '显示状态栏';

  @override
  String get volumePanel => '音量面板';

  @override
  String get followSystemRotation => '跟随系统旋转';

  @override
  String dictionaryQueryFailed(Object error) {
    return '字典查询失败：$error';
  }

  @override
  String get dictStatusSuccess => '查询成功';

  @override
  String get dictParamError => '参数错误';

  @override
  String get dictQueryFailed => '查询失败';

  @override
  String get dictNoData => '查询成功但无数据';

  @override
  String get dictLoading => '正在加载';

  @override
  String get dictError => '查询出错（未安装字典或异常）';

  @override
  String get dictUnknown => '未知状态';

  @override
  String get dictionaryQuery => '字典查询';

  @override
  String get dictionaryHint => '调用 DictionaryUtil.queryKeyWord，需安装文石字典';

  @override
  String get keyword => '关键词';

  @override
  String get keywordHint => '请输入要查询的单词';

  @override
  String get querying => '查询中…';

  @override
  String get query => '查询';

  @override
  String get noDefinition => '（无释义）';

  @override
  String get screenSaverSection => '屏保 / 关机图 / 壁纸';

  @override
  String get screenSaverHint => '设置系统屏保、关机图片和壁纸，需填写图片绝对路径';

  @override
  String get imagePath => '图片路径';

  @override
  String get setAsScreenSaver => '设为屏保';

  @override
  String get setAsShutdownImage => '设为关机图';

  @override
  String get setAsWallpaper => '设为壁纸';

  @override
  String get setOk => '设置成功';

  @override
  String get setFailed => '设置失败，请检查日志';

  @override
  String get readerSection => 'NeoReader 阅读';

  @override
  String get readerHint => '打开本地书籍并查询阅读进度，需安装 com.onyx.kreader';

  @override
  String get bookPath => '书籍路径';

  @override
  String get openBook => '打开书籍';

  @override
  String get queryProgress => '查询进度';

  @override
  String get restartReader => '重启阅读器';

  @override
  String get noReadingRecord => '未找到阅读记录';

  @override
  String progress(Object progress) {
    return '进度 $progress';
  }

  @override
  String get restartRequested => '已请求重启阅读器进程';

  @override
  String readingProgress(Object progress) {
    return '阅读进度：$progress';
  }

  @override
  String readEacFailed(Object error) {
    return '读取 EAC 状态失败：$error';
  }

  @override
  String get readingEac => '正在读取 EAC 状态…';

  @override
  String get eacUnreadable => '无法读取 EAC 状态，当前设备可能不支持。';

  @override
  String get eacConfig => 'EAC 配置';

  @override
  String get eacConfigHint => '设置后会延迟重新查询状态';

  @override
  String get supportEac => '支持 EAC';

  @override
  String get supportEacHint => '关闭后应用优化设置项不可用';

  @override
  String get enableEac => '启用 EAC';

  @override
  String get enableEacHint => '应用级 EAC 刷新优化开关';

  @override
  String get eacRefreshConfig => 'EAC 刷新配置';

  @override
  String get eacRefreshConfigHint => '面向系统版本 3.2 及以上';

  @override
  String get followSystemRotationEac => '跟随系统旋转';

  @override
  String get followSystemRotationEacHint => '面向系统版本 3.3.1 及以上';

  @override
  String get readOnlyState => '只读状态';

  @override
  String get enabled => '已开启';

  @override
  String get disabled => '未开启';

  @override
  String penActionFailedNotReady(Object label) {
    return '$label失败：手写视图尚未就绪';
  }

  @override
  String penActionFailed(Object error, Object label) {
    return '$label失败：$error';
  }

  @override
  String readMaxPressureFailed(Object error) {
    return '读取最大触摸压力失败：$error';
  }

  @override
  String get writeStrokeFirst => '请先写一段笔迹';

  @override
  String get computePoints => '计算点列';

  @override
  String pointCount(Object from, Object to) {
    return '$from → $to 个点';
  }

  @override
  String computedPoints(Object from, Object style, Object to) {
    return '$style：$from → $to 个点';
  }

  @override
  String get rdpFilter => 'RDP 点列滤波';

  @override
  String rdpResult(Object from, Object to) {
    return 'RDP 滤波：$from → $to 个点';
  }

  @override
  String get touchHelperQuery => '查询 / 配置 TouchHelper';

  @override
  String penState(Object created, Object input, Object render) {
    return '已创建：$created，输入：$input，渲染：$render；已开启侧键擦除';
  }

  @override
  String get enableMultiRegion => '启用多区域书写';

  @override
  String get restoreFullRegion => '恢复整幅书写';

  @override
  String get multiRegionEnabled => '已启用左右两个书写区与中央排除区';

  @override
  String get fullRegionRestored => '已恢复整幅书写';

  @override
  String get switchFingerState => '切换手指书写状态';

  @override
  String fingerState(Object state) {
    return '手指书写状态：$state';
  }

  @override
  String get clearScreen => '清屏';

  @override
  String get screenCleared => '已清屏，笔迹与统计均已重置';

  @override
  String get switchPenPipeline => '切换笔迹管线';

  @override
  String get manualPipelineHint => '手动管线：Onyx SDK App 渲染器接管触摸，笔迹由原生绘制';

  @override
  String get touchHelperPipelineHint => '已切回 TouchHelper 原始绘制';

  @override
  String get switchInput => '切换书写输入';

  @override
  String get openPenSettings => '打开书写设置';

  @override
  String get closePenSettings => '关闭书写设置';

  @override
  String penPageTitle(Object count) {
    return '低延迟手写（笔激活 $count 次）';
  }

  @override
  String penInputSuffix(Object enabled) {
    return ' · 输入 $enabled';
  }

  @override
  String get tooltipSwitchPipeline => '切回 TouchHelper / 切到手动笔迹管线';

  @override
  String get tooltipBackToTouchHelper => '切回 TouchHelper';

  @override
  String get tooltipSwitchToManual => '切到手动笔迹管线';

  @override
  String get tooltipComputePoints => '计算最近一段笔迹的点列';

  @override
  String get tooltipRegion => '恢复整幅书写 / 启用多区域书写';

  @override
  String get tooltipTouchHelper => '查询 / 配置 TouchHelper';

  @override
  String get tooltipFinger => '切换手指书写状态';

  @override
  String get tooltipForceRefresh => '强制全屏刷新（诊断）';

  @override
  String get tooltipPenSettings => '书写设置';

  @override
  String get fullScreenRefreshed => '已强制全屏刷新';

  @override
  String fullScreenRefreshFailed(Object error) {
    return '全屏刷新失败：$error';
  }

  @override
  String get manualPipelineBody => '手动管线：Onyx SDK App 渲染器，可用手指或注入的触控笔轨迹书写';

  @override
  String get penWritingHint => '请用触控笔在此区域书写（笔迹由原生 SDK 绘制）';

  @override
  String get switchPenStyle => '切换笔型';

  @override
  String get penStyle => '笔型';

  @override
  String get setPenWidth => '设置笔宽';

  @override
  String get toolbar => '工具栏';

  @override
  String lastStrokePoints(Object count) {
    return ' · 末笔 $count 点';
  }

  @override
  String get eraserSuffix => '（橡皮）';

  @override
  String writingPoints(Object count) {
    return ' · 正在写 $count 点';
  }

  @override
  String strokePointStats(Object points, Object strokes) {
    return '$strokes 笔 / $points 点';
  }

  @override
  String get penWidth => '笔宽';

  @override
  String get pauseWriting => '暂停书写';

  @override
  String get resumeWriting => '开始书写';

  @override
  String get penSettingsTitle => '书写设置';

  @override
  String get penSettingsHint => '墨水屏上手写仅支持黑色，其余选项影响延迟、误触与刷新策略。';

  @override
  String get fingerTouchProtection => '防误触';

  @override
  String get fingerTouchProtectionHint => '由 SDK 屏蔽手指书写，不再下发系统级触摸禁用区';

  @override
  String get setFingerTouchProtection => '设置防误触';

  @override
  String get autoPause => '系统 UI 自动暂停';

  @override
  String get autoPauseHint => '通知栏、状态栏出现时暂停书写，关闭后恢复';

  @override
  String get setAutoPause => '设置自动暂停';

  @override
  String get systemRender => '系统直接渲染';

  @override
  String get systemRenderHint => '开启由设备底层直绘（延迟最低）；关闭由示例自绘笔迹';

  @override
  String get setSystemRender => '设置系统渲染';

  @override
  String get fingerWriting => '手指书写';

  @override
  String get fingerWritingHint => '允许手指作为输入设备';

  @override
  String get setFingerWriting => '设置手指书写';

  @override
  String get moveEraser => '移动擦除';

  @override
  String get moveEraserHint => '开启后硬件橡皮按轨迹擦除离屏位图';

  @override
  String get setMoveEraser => '设置移动擦除';

  @override
  String get regionMode => '书写区域模式';

  @override
  String get setRegionMode => '设置书写区域模式';

  @override
  String get penUpRefresh => '抬笔局刷';

  @override
  String get penUpRefreshHint => '抬笔后对笔迹区域做局部刷新';

  @override
  String get setPenUpRefresh => '设置抬笔局刷';

  @override
  String get refreshInterval => '刷新间隔';

  @override
  String get setRefreshInterval => '设置抬笔局刷间隔';

  @override
  String milliseconds(Object value) {
    return '$value ms';
  }

  @override
  String maxPressure(Object pressure) {
    return '最大触摸压力：$pressure';
  }

  @override
  String receivedErasePoints(Object count) {
    return '收到 $count 个擦除点';
  }

  @override
  String receivedStrokePoints(Object count) {
    return '收到 $count 个笔迹点';
  }

  @override
  String get webExitRequested => '网页请求退出手写模式';

  @override
  String get noBackPage => '没有可后退的页面';

  @override
  String get back => '后退';

  @override
  String get load => '加载';

  @override
  String get url => '网址';

  @override
  String get webContrast => '墨水屏对比度优化';

  @override
  String get webContrastHint =>
      'EpdController.setWebViewContrastOptimize（书写开启时自动关闭）';

  @override
  String get webPenWriting => '网页书写';

  @override
  String webStrokeStats(Object count) {
    return 'TouchHelper.create(WebView)，笔迹 $count 段';
  }

  @override
  String webEraserStats(Object count) {
    return '（橡皮 $count 段）';
  }

  @override
  String get powerTitle => '电源与屏保';

  @override
  String get wakeLockHint => '防止设备在长时间任务期间进入 idle';

  @override
  String get holdWakeLock => '持有 WakeLock';

  @override
  String get releaseImmediately => '关闭后立即释放';

  @override
  String wakeLockTimed(Object seconds) {
    return '限时 $seconds 秒';
  }

  @override
  String wakeLockHeld(Object seconds) {
    return '已持有 $seconds 秒';
  }

  @override
  String get unlimited => '不限时';

  @override
  String get forceRelease => '强制释放';

  @override
  String get dreamService => '文石屏保服务';

  @override
  String get dreamServiceHint => 'OnyxDreamService 已随插件注册';

  @override
  String get dreamInstructions =>
      '进入系统「设置 → 屏幕保护程序 / Daydream」，选择本应用即可启用。\n\n服务特性：\n• 非交互、全屏，周期性刷新随机位置的文本\n• 刷新期间通过 WakeLockHolder 持有 WakeLock\n• 通过 AlarmManager 定时唤醒设备\n• 延时进入 Doze 降低功耗\n\n如不需要该服务，可在宿主 Manifest 中移除：\n<service tools:node=\"remove\" android:name=\"...\" />';

  @override
  String readAdvancedFailed(Object error) {
    return '读取高级能力失败：$error';
  }

  @override
  String get advancedTitle => 'SDK 高级能力';

  @override
  String get readingAdvanced => '正在读取 SDK 高级状态…';

  @override
  String get hardwareSection => '硬件与主动笔';

  @override
  String get hardwareHint => '来自 BaseDevice 的只读状态';

  @override
  String get wifiBluetooth => 'WiFi / 蓝牙';

  @override
  String get stylusSupport => '主动笔支持';

  @override
  String get stylusBattery => '主动笔电量';

  @override
  String get stylusHaptic => '主动笔触觉';

  @override
  String get wirelessCharging => '无线充电';

  @override
  String get powerSave => '省电模式';

  @override
  String get tfUsbStorage => 'TF / USB 存储';

  @override
  String get ipAddress => 'IP 地址';

  @override
  String get shutdownTimeout => '关机 / 待机超时';

  @override
  String get networkSection => '网络状态';

  @override
  String get networkHint => 'SSID 可能受 Android 定位权限限制';

  @override
  String get networkConnected => '网络已连接';

  @override
  String get wifiConnected => 'WiFi 已连接';

  @override
  String get signalRate => '信号 / 速率';

  @override
  String get enableWifi => '开启 WiFi';

  @override
  String get wifiEnabledRequest => '已请求开启';

  @override
  String get disableWifi => '关闭 WiFi';

  @override
  String get wifiDisabledRequest => '已请求关闭';

  @override
  String get frontLightAdvanced => '前光高层信息';

  @override
  String get frontLightAdvancedHint => 'FrontLightController 的范围、自然光与冷暖光';

  @override
  String get brightnessRange => '亮度范围 / 当前';

  @override
  String get levelRange => '档位范围';

  @override
  String get warmCold => '暖 / 冷光';

  @override
  String get warmColdConfig => '暖 / 冷配置值';

  @override
  String get naturalLightPlus => '自然光 +1';

  @override
  String get naturalLightMinus => '自然光 -1';

  @override
  String get increased => '已增加';

  @override
  String get decreased => '已降低';

  @override
  String get deviceRejected => '设备未接受';

  @override
  String get epdAdvanced => 'EPD 高级刷新';

  @override
  String systemAppMode(Object modes) {
    return '系统/应用刷新模式：$modes';
  }

  @override
  String get fastScheme => '快速方案';

  @override
  String get applied => '已应用';

  @override
  String get gcRefresh => 'GC 间隔刷新';

  @override
  String get refreshed => '已刷新';

  @override
  String get regalGcRefresh => 'Regal GC 刷新';

  @override
  String get resetEpd => '重置 EPD';

  @override
  String get resetDone => '已重置';

  @override
  String get closePenStyle => '关闭画笔样式';

  @override
  String get closed => '已关闭';

  @override
  String get resetUpdateList => '复位更新列表';

  @override
  String get resetListDone => '已复位';

  @override
  String get systemCapabilities => '系统能力';

  @override
  String get systemInversion => '全局反色';

  @override
  String get systemInversionHint => 'SystemInversionState，部分固件可能忽略';

  @override
  String get checkFirmware => '在线检查固件';

  @override
  String firmwareUpdateAvailable(Object version) {
    return '有新版本：$version';
  }

  @override
  String noUpdate(Object version) {
    return '无更新：$version';
  }

  @override
  String get wifiLowPowerTimeout => 'WiFi 低功耗超时';

  @override
  String get screenSaverConfig => '屏保配置';

  @override
  String get screenSaverConfigHint => 'ScreenSaverManager 的当前配置';

  @override
  String get name => '名称';

  @override
  String get dirFormat => '目录 / 格式';

  @override
  String get startIndex => '起始编号';

  @override
  String get rotationAngle => '旋转角度';

  @override
  String get grayscale => '灰度转换';

  @override
  String get resolution => '分辨率';
}

/// The translations for Chinese, using the Han script (`zh_Hant`).
class AppLocalizationsZhHant extends AppLocalizationsZh {
  AppLocalizationsZhHant() : super('zh_Hant');

  @override
  String get appTitle => '文石設備外掛';

  @override
  String get clearResult => '清除結果';

  @override
  String get switchOn => '開';

  @override
  String get switchOff => '關';

  @override
  String actionRunning(Object label) {
    return '$label（執行中…）';
  }

  @override
  String actionFailed(Object error, Object label) {
    return '$label失敗：$error';
  }

  @override
  String actionSucceeded(Object label) {
    return '$label成功';
  }

  @override
  String actionResult(Object label, Object message) {
    return '$label：$message';
  }

  @override
  String get read => '讀取';

  @override
  String get refresh => '重新整理';

  @override
  String get retry => '重試';

  @override
  String get unsupported => '不支援';

  @override
  String get unavailable => '不可用';

  @override
  String get noData => '無資料';

  @override
  String get success => '成功';

  @override
  String get capabilityOnyxDevice => '文石設備';

  @override
  String get capabilityEpd => '電子紙更新';

  @override
  String get capabilityPen => '手寫筆';

  @override
  String get capabilityFrontLight => '前光';

  @override
  String get capabilityWarmAndColdLight => '冷暖光';

  @override
  String get capabilityEac => 'EAC';

  @override
  String get capabilityHighContrast => '高對比';

  @override
  String get capabilityWallpaper => '桌布設定';

  @override
  String get capabilityShutdownImage => '關機圖設定';

  @override
  String get capabilityReader => 'NeoReader';

  @override
  String get capabilitySystemLauncher => '系統桌面元件';

  @override
  String get capabilitySettingsComponent => '系統設定元件';

  @override
  String get recheckCapabilities => '重新偵測能力';

  @override
  String get deviceOverview => '裝置總覽';

  @override
  String get functionModules => '功能模組';

  @override
  String modulesAvailable(Object available, Object total) {
    return '$available / $total 個可用';
  }

  @override
  String capabilitiesAvailable(Object available, Object total) {
    return '$available/$total 可用';
  }

  @override
  String capabilitiesSupported(Object supported, Object total) {
    return '已支援 $supported / $total 項能力';
  }

  @override
  String get demoTips => '示範提示';

  @override
  String get demoTipsHint => '在文石真機上快速定位可用能力';

  @override
  String get tipResultBar => '點擊按鈕呼叫外掛，失敗時可查看原生回傳的 code / message。';

  @override
  String get tipEac => 'EAC、CTM 與系統設定寫入需要系統簽章或 adb 授權，一般裝置會回傳權限錯誤。';

  @override
  String get tipPenWebView => '手寫筆與電子紙 WebView 使用 AndroidView，僅 Android 真機可用。';

  @override
  String get tipPlatformView => 'PlatformView 筆跡回呼的手動驗證步驟請見 README「真機測試指南」。';

  @override
  String probeFailed(Object error) {
    return '能力偵測失敗：$error\n模組仍可嘗試開啟，呼叫時會回傳具體原因。';
  }

  @override
  String get probingCapabilities => '正在偵測裝置能力…';

  @override
  String get unsupportedDeviceNotice =>
      '目前裝置未識別為文石設備：依賴系統能力的模組會標記為不可用，仍可進入查看回傳的錯誤。';

  @override
  String get viewDetails => '查看能力明細';

  @override
  String get hideDetails => '收起能力明細';

  @override
  String get supported => '支援';

  @override
  String get notSupported => '不支援';

  @override
  String get systemLauncherUnavailable => '系統桌面元件不可用';

  @override
  String get moduleDeviceInfoTitle => '裝置資訊';

  @override
  String get moduleDeviceInfoSubtitle => '機型、系統版本、儲存路徑、韌體資訊';

  @override
  String get moduleEpdTitle => '螢幕更新';

  @override
  String get moduleEpdSubtitle => '區域更新 / 全刷新、更新預設、應用程式更新模式';

  @override
  String get moduleFrontLightTitle => '前光與色溫';

  @override
  String get moduleFrontLightSubtitle => '單前光、冷暖光、CTM 亮度與色溫';

  @override
  String get moduleSystemTitle => '系統整合';

  @override
  String get moduleSystemSubtitle => '全螢幕、設定跳轉、主畫面模組、螢幕旋轉';

  @override
  String get moduleContentTitle => '內容與閱讀';

  @override
  String get moduleContentSubtitle => '字典查詢、螢幕保護程式/關機圖/桌布、NeoReader';

  @override
  String get moduleEacTitle => 'EAC 應用程式優化';

  @override
  String get moduleEacSubtitle => 'EAC 開關、更新設定、跟隨系統旋轉';

  @override
  String get modulePenTitle => '低延遲手寫';

  @override
  String get modulePenSubtitle => 'TouchHelper 筆跡、筆型、顏色、抬筆更新';

  @override
  String get moduleWebViewTitle => '電子紙 WebView';

  @override
  String get moduleWebViewSubtitle => 'WebView 對比優化、網頁書寫';

  @override
  String get modulePowerTitle => '電源與螢幕保護程式';

  @override
  String get modulePowerSubtitle => 'WakeLock、Daydream 螢幕保護程式服務';

  @override
  String get moduleAdvancedTitle => 'SDK 進階能力';

  @override
  String get moduleAdvancedSubtitle => '硬體/網路/前光高階 API、EPD 進階更新、螢幕保護程式設定';

  @override
  String get moduleUnsupported => '目前裝置不支援';

  @override
  String readDeviceInfoFailed(Object error) {
    return '讀取裝置資訊失敗：$error';
  }

  @override
  String get readingDeviceInfo => '正在讀取裝置資訊…';

  @override
  String get deviceSection => '裝置';

  @override
  String get brand => '品牌';

  @override
  String get manufacturer => '製造商';

  @override
  String get model => '型號';

  @override
  String get deviceCodename => '裝置代號';

  @override
  String get product => '產品';

  @override
  String get osVersion => '系統版本';

  @override
  String get appPackage => '應用程式套件名';

  @override
  String get storageSection => '儲存';

  @override
  String get externalStorage => '外部儲存';

  @override
  String get storageState => '儲存狀態';

  @override
  String get sdCardPath => 'SD 卡路徑';

  @override
  String get firmwareSection => '韌體';

  @override
  String get firmwareHint => '讀取目前韌體資訊';

  @override
  String get readFirmwareInfo => '讀取韌體資訊';

  @override
  String get readSuccess => '讀取成功';

  @override
  String get deviceStatusSection => '裝置狀態（SDK）';

  @override
  String get deviceStatusHint => '序號 / CPU ID / 電池 / 螢幕狀態';

  @override
  String get readStatus => '讀取狀態';

  @override
  String get readDone => '已讀取';

  @override
  String get serialNumber => '序號';

  @override
  String get batteryLevel => '電量';

  @override
  String get interacting => '互動中';

  @override
  String get refreshTestArea => '更新測試區';

  @override
  String get refreshTestHint => '修改下面的數字後執行區域更新，觀察電子紙更新效果';

  @override
  String get partialRefresh => '區域更新';

  @override
  String get regalPartialRefresh => 'Regal 區域更新';

  @override
  String get fullGc => '全螢幕 GC';

  @override
  String get applyRefreshPreset => '套用更新預設';

  @override
  String currentMode(Object mode) {
    return '目前：$mode';
  }

  @override
  String get applyAppScope => '套用應用程式更新模式';

  @override
  String get appScopeHint => '對應 EpdController.applyAppScopeUpdate';

  @override
  String get refreshStrategy => '更新策略';

  @override
  String get gcIntervalHint => 'GC 間隔（每 N 次區域更新全刷新一次）';

  @override
  String get animationFastMode => '動畫快速模式';

  @override
  String get animationFastHint => '進入/退出動畫時使用更快的更新策略';

  @override
  String get transientUpdate => '套用暫態快速更新';

  @override
  String get transientUpdateHint =>
      'applyTransientUpdate(ANIMATION_X) / clearTransientUpdate 與應用程式級更新模式是兩套機制';

  @override
  String get globalHighContrast => '全域高對比';

  @override
  String get globalHighContrastHint => 'Boox 全域高對比開關（部分機型支援）';

  @override
  String get displayAdjustments => '顯示調整（1.3.7）';

  @override
  String get displayAdjustmentsHint => '抖色 / 亮度 / 飽和度 / 夜間模式 / Regal+';

  @override
  String get dither => '抖色處理';

  @override
  String get displayBrightness => '顯示亮度';

  @override
  String get displaySaturation => '顯示飽和度';

  @override
  String get nightModeClear => '夜間模式清屏';

  @override
  String get epdStatusSection => 'EPD 狀態與座標度量';

  @override
  String get epdStatusHint => '彙總狀態 / 原始點變換矩陣';

  @override
  String get regalSupport => 'Regal 支援';

  @override
  String get ctpPower => 'CTP 供電';

  @override
  String get gcInterval => 'GC 間隔';

  @override
  String get epdSize => 'EPD 尺寸';

  @override
  String readFrontLightFailed(Object error) {
    return '讀取前光狀態失敗：$error';
  }

  @override
  String get frontLightType => '前光類型';

  @override
  String get singleFrontLight => '單前光';

  @override
  String get warmColdDual => '冷暖雙通道';

  @override
  String get ctmMaster => 'CTM 總控';

  @override
  String get readingFrontLight => '正在讀取前光狀態…';

  @override
  String get frontLightUnreadable => '無法讀取前光狀態，請確認裝置支援。';

  @override
  String get noWritePermission => '未獲得系統設定寫入權限，部分前光操作可能無效。';

  @override
  String get grantWritePermission => '授予系統設定寫入權限';

  @override
  String get allowInSystemSettings => '請在系統設定中允許';

  @override
  String get systemBrightnessPanel => '系統亮度面板';

  @override
  String get systemBrightnessPanelHint => '開啟文石系統亮度調整面板';

  @override
  String get openSystemBrightnessPanel => '開啟系統亮度面板';

  @override
  String get frontLightBrightness => '前光亮度';

  @override
  String get warmLight => '暖光';

  @override
  String get coldLight => '冷光';

  @override
  String get ctmBrightness => 'CTM 亮度';

  @override
  String get ctmTemperature => 'CTM 色溫';

  @override
  String get turnOff => '關閉';

  @override
  String get turnOn => '開啟';

  @override
  String get fullScreen => '全螢幕';

  @override
  String get fullScreenHint => '切換目前應用程式的全螢幕狀態';

  @override
  String get systemSettings => '系統設定';

  @override
  String get systemSettingsHint => '跳轉文石系統設定頁面';

  @override
  String get noSystemSettingsComponent =>
      '未偵測到文石系統設定元件（com.onyx），此功能僅在本機系統桌面上可用。';

  @override
  String get networkSettings => '網路設定';

  @override
  String get dateTime => '日期時間';

  @override
  String get onyxLauncherModules => '文石主畫面模組';

  @override
  String get launcherModulesHint => '跳轉系統桌面的書庫、商店、筆記等模組';

  @override
  String get noLauncherNotice =>
      '未偵測到文石系統桌面（com.onyx.main.ui.MainActivity）。\n請確認裝置為文石設備且系統桌面未被卸載或停用；若使用第三方桌面，此功能不可用。';

  @override
  String get openStorageDir => '開啟儲存目錄';

  @override
  String get openStorageHint => 'openModule(OPEN_STORAGE) 可攜帶 jumpPath';

  @override
  String get directoryPath => '目錄路徑';

  @override
  String get open => '開啟';

  @override
  String get systemBroadcast => '系統整合廣播（1.5.9）';

  @override
  String get systemBroadcastHint => '三指手勢 / 筆記分割畫面 / 書庫更新 / KCB 資料';

  @override
  String get threeFingerGesture => '三指手勢';

  @override
  String get noteSplitScreen => '筆記分割畫面開';

  @override
  String get refreshLibrary => '更新書庫';

  @override
  String get requestKcb => '要求 KCB';

  @override
  String get noteSubPage => '筆記子頁面';

  @override
  String get noteSubPageHint => '搭配「筆記」模組使用，跳轉指定子頁面';

  @override
  String get needsLauncher => '需要文石系統桌面元件支援。';

  @override
  String get screenRotation => '螢幕旋轉';

  @override
  String appRotation(Object degrees) {
    return '目前應用程式旋轉：$degrees°';
  }

  @override
  String rotationApp(Object degrees) {
    return '$degrees°（應用程式）';
  }

  @override
  String rotationSystem(Object degrees) {
    return '$degrees°（系統）';
  }

  @override
  String get appOptimizeBroadcast => '應用程式優化廣播';

  @override
  String get appOptimizeHint => 'com.onyx.app.optimize.setting，文石私有協定';

  @override
  String get targetPackage => '目標套件名';

  @override
  String get enableFullScreenOptimize => '開啟全螢幕優化';

  @override
  String get disableFullScreenOptimize => '關閉全螢幕優化';

  @override
  String get broadcastSent => '已傳送廣播';

  @override
  String get systemStatusControl => '系統狀態與控制';

  @override
  String get systemStatusControlHint => '顯示旋轉 / 狀態列 / 音量面板 / 跟隨系統旋轉';

  @override
  String get hideStatusBar => '隱藏狀態列';

  @override
  String get showStatusBar => '顯示狀態列';

  @override
  String get volumePanel => '音量面板';

  @override
  String get followSystemRotation => '跟隨系統旋轉';

  @override
  String dictionaryQueryFailed(Object error) {
    return '字典查詢失敗：$error';
  }

  @override
  String get dictStatusSuccess => '查詢成功';

  @override
  String get dictParamError => '參數錯誤';

  @override
  String get dictQueryFailed => '查詢失敗';

  @override
  String get dictNoData => '查詢成功但無資料';

  @override
  String get dictLoading => '正在載入';

  @override
  String get dictError => '查詢出錯（未安裝字典或例外）';

  @override
  String get dictUnknown => '未知狀態';

  @override
  String get dictionaryQuery => '字典查詢';

  @override
  String get dictionaryHint => '呼叫 DictionaryUtil.queryKeyWord，需安裝文石字典';

  @override
  String get keyword => '關鍵字';

  @override
  String get keywordHint => '請輸入要查詢的單字';

  @override
  String get querying => '查詢中…';

  @override
  String get query => '查詢';

  @override
  String get noDefinition => '（無釋義）';

  @override
  String get screenSaverSection => '螢幕保護程式 / 關機圖 / 桌布';

  @override
  String get screenSaverHint => '設定系統螢幕保護程式、關機圖片與桌布，需填寫圖片絕對路徑';

  @override
  String get imagePath => '圖片路徑';

  @override
  String get setAsScreenSaver => '設為螢幕保護程式';

  @override
  String get setAsShutdownImage => '設為關機圖';

  @override
  String get setAsWallpaper => '設為桌布';

  @override
  String get setOk => '設定成功';

  @override
  String get setFailed => '設定失敗，請檢查日誌';

  @override
  String get readerSection => 'NeoReader 閱讀';

  @override
  String get readerHint => '開啟本機書籍並查詢閱讀進度，需安裝 com.onyx.kreader';

  @override
  String get bookPath => '書籍路徑';

  @override
  String get openBook => '開啟書籍';

  @override
  String get queryProgress => '查詢進度';

  @override
  String get restartReader => '重新啟動閱讀器';

  @override
  String get noReadingRecord => '找不到閱讀紀錄';

  @override
  String progress(Object progress) {
    return '進度 $progress';
  }

  @override
  String get restartRequested => '已要求重新啟動閱讀器程序';

  @override
  String readingProgress(Object progress) {
    return '閱讀進度：$progress';
  }

  @override
  String readEacFailed(Object error) {
    return '讀取 EAC 狀態失敗：$error';
  }

  @override
  String get readingEac => '正在讀取 EAC 狀態…';

  @override
  String get eacUnreadable => '無法讀取 EAC 狀態，目前裝置可能不支援。';

  @override
  String get eacConfig => 'EAC 設定';

  @override
  String get eacConfigHint => '設定後會延遲重新查詢狀態';

  @override
  String get supportEac => '支援 EAC';

  @override
  String get supportEacHint => '關閉後應用程式優化設定項目不可用';

  @override
  String get enableEac => '啟用 EAC';

  @override
  String get enableEacHint => '應用程式級 EAC 更新優化開關';

  @override
  String get eacRefreshConfig => 'EAC 更新設定';

  @override
  String get eacRefreshConfigHint => '適用於系統版本 3.2 及以上';

  @override
  String get followSystemRotationEac => '跟隨系統旋轉';

  @override
  String get followSystemRotationEacHint => '適用於系統版本 3.3.1 及以上';

  @override
  String get readOnlyState => '唯讀狀態';

  @override
  String get enabled => '已開啟';

  @override
  String get disabled => '未開啟';

  @override
  String penActionFailedNotReady(Object label) {
    return '$label失敗：手寫檢視尚未就緒';
  }

  @override
  String penActionFailed(Object error, Object label) {
    return '$label失敗：$error';
  }

  @override
  String readMaxPressureFailed(Object error) {
    return '讀取最大觸控壓力失敗：$error';
  }

  @override
  String get writeStrokeFirst => '請先寫一段筆跡';

  @override
  String get computePoints => '計算點列';

  @override
  String pointCount(Object from, Object to) {
    return '$from → $to 個點';
  }

  @override
  String computedPoints(Object from, Object style, Object to) {
    return '$style：$from → $to 個點';
  }

  @override
  String get rdpFilter => 'RDP 點列濾波';

  @override
  String rdpResult(Object from, Object to) {
    return 'RDP 濾波：$from → $to 個點';
  }

  @override
  String get touchHelperQuery => '查詢 / 設定 TouchHelper';

  @override
  String penState(Object created, Object input, Object render) {
    return '已建立：$created，輸入：$input，算繪：$render；已開啟側鍵擦除';
  }

  @override
  String get enableMultiRegion => '啟用多區域書寫';

  @override
  String get restoreFullRegion => '還原整幅書寫';

  @override
  String get multiRegionEnabled => '已啟用左右兩個書寫區與中央排除區';

  @override
  String get fullRegionRestored => '已還原整幅書寫';

  @override
  String get switchFingerState => '切換手指書寫狀態';

  @override
  String fingerState(Object state) {
    return '手指書寫狀態：$state';
  }

  @override
  String get clearScreen => '清屏';

  @override
  String get screenCleared => '已清屏，筆跡與統計均已重設';

  @override
  String get switchPenPipeline => '切換筆跡管線';

  @override
  String get manualPipelineHint => '手動管線：Onyx SDK App 算繪器接管觸控，筆跡由原生繪製';

  @override
  String get touchHelperPipelineHint => '已切回 TouchHelper 原始繪製';

  @override
  String get switchInput => '切換書寫輸入';

  @override
  String get openPenSettings => '開啟書寫設定';

  @override
  String get closePenSettings => '關閉書寫設定';

  @override
  String penPageTitle(Object count) {
    return '低延遲手寫（筆啟動 $count 次）';
  }

  @override
  String penInputSuffix(Object enabled) {
    return ' · 輸入 $enabled';
  }

  @override
  String get tooltipSwitchPipeline => '切回 TouchHelper / 切到手動筆跡管線';

  @override
  String get tooltipBackToTouchHelper => '切回 TouchHelper';

  @override
  String get tooltipSwitchToManual => '切到手動筆跡管線';

  @override
  String get tooltipComputePoints => '計算最近一段筆跡的點列';

  @override
  String get tooltipRegion => '還原整幅書寫 / 啟用多區域書寫';

  @override
  String get tooltipTouchHelper => '查詢 / 設定 TouchHelper';

  @override
  String get tooltipFinger => '切換手指書寫狀態';

  @override
  String get tooltipForceRefresh => '強制全刷新（診斷）';

  @override
  String get tooltipPenSettings => '書寫設定';

  @override
  String get fullScreenRefreshed => '已強制全刷新';

  @override
  String fullScreenRefreshFailed(Object error) {
    return '全刷新失敗：$error';
  }

  @override
  String get manualPipelineBody => '手動管線：Onyx SDK App 算繪器，可用手指或注入的觸控筆軌跡書寫';

  @override
  String get penWritingHint => '請用觸控筆在此區域書寫（筆跡由原生 SDK 繪製）';

  @override
  String get switchPenStyle => '切換筆型';

  @override
  String get penStyle => '筆型';

  @override
  String get setPenWidth => '設定筆寬';

  @override
  String get toolbar => '工具列';

  @override
  String lastStrokePoints(Object count) {
    return ' · 末筆 $count 點';
  }

  @override
  String get eraserSuffix => '（橡皮擦）';

  @override
  String writingPoints(Object count) {
    return ' · 正在書寫 $count 點';
  }

  @override
  String strokePointStats(Object points, Object strokes) {
    return '$strokes 筆 / $points 點';
  }

  @override
  String get penWidth => '筆寬';

  @override
  String get pauseWriting => '暫停書寫';

  @override
  String get resumeWriting => '開始書寫';

  @override
  String get penSettingsTitle => '書寫設定';

  @override
  String get penSettingsHint => '電子紙上手寫僅支援黑色，其餘選項影響延遲、誤觸與更新策略。';

  @override
  String get fingerTouchProtection => '防誤觸';

  @override
  String get fingerTouchProtectionHint => '由 SDK 屏蔽手指書寫，不再下發系統級觸控禁用區';

  @override
  String get setFingerTouchProtection => '設定防誤觸';

  @override
  String get autoPause => '系統 UI 自動暫停';

  @override
  String get autoPauseHint => '通知列、狀態列出現時暫停書寫，關閉後恢復';

  @override
  String get setAutoPause => '設定自動暫停';

  @override
  String get systemRender => '系統直接算繪';

  @override
  String get systemRenderHint => '開啟由裝置底層直繪（延遲最低）；關閉由範例自繪筆跡';

  @override
  String get setSystemRender => '設定直接算繪';

  @override
  String get fingerWriting => '手指書寫';

  @override
  String get fingerWritingHint => '允許手指作為輸入裝置';

  @override
  String get setFingerWriting => '設定手指書寫';

  @override
  String get moveEraser => '移動橡皮擦';

  @override
  String get moveEraserHint => '開啟後硬體橡皮擦依軌跡清除離屏點陣圖';

  @override
  String get setMoveEraser => '設定移動橡皮擦';

  @override
  String get regionMode => '書寫區域模式';

  @override
  String get setRegionMode => '設定書寫區域模式';

  @override
  String get penUpRefresh => '抬筆區域更新';

  @override
  String get penUpRefreshHint => '抬筆後對筆跡區域做區域更新';

  @override
  String get setPenUpRefresh => '設定抬筆區域更新';

  @override
  String get refreshInterval => '更新間隔';

  @override
  String get setRefreshInterval => '設定抬筆更新間隔';

  @override
  String milliseconds(Object value) {
    return '$value ms';
  }

  @override
  String maxPressure(Object pressure) {
    return '最大觸控壓力：$pressure';
  }

  @override
  String receivedErasePoints(Object count) {
    return '收到 $count 個擦除點';
  }

  @override
  String receivedStrokePoints(Object count) {
    return '收到 $count 個筆跡點';
  }

  @override
  String get webExitRequested => '網頁要求退出書寫模式';

  @override
  String get noBackPage => '沒有可返回頁面';

  @override
  String get back => '返回';

  @override
  String get load => '載入';

  @override
  String get url => '網址';

  @override
  String get webContrast => '電子紙對比優化';

  @override
  String get webContrastHint =>
      'EpdController.setWebViewContrastOptimize（書寫開啟時自動關閉）';

  @override
  String get webPenWriting => '網頁書寫';

  @override
  String webStrokeStats(Object count) {
    return 'TouchHelper.create(WebView)，筆跡 $count 段';
  }

  @override
  String webEraserStats(Object count) {
    return '（橡皮擦 $count 段）';
  }

  @override
  String get powerTitle => '電源與螢幕保護程式';

  @override
  String get wakeLockHint => '防止裝置在長時間任務期間進入 idle';

  @override
  String get holdWakeLock => '持有 WakeLock';

  @override
  String get releaseImmediately => '關閉後立即釋放';

  @override
  String wakeLockTimed(Object seconds) {
    return '限時 $seconds 秒';
  }

  @override
  String wakeLockHeld(Object seconds) {
    return '已持有 $seconds 秒';
  }

  @override
  String get unlimited => '不限時';

  @override
  String get forceRelease => '強制釋放';

  @override
  String get dreamService => '文石螢幕保護程式服務';

  @override
  String get dreamServiceHint => 'OnyxDreamService 已隨外掛註冊';

  @override
  String get dreamInstructions =>
      '進入系統「設定 → 螢幕保護程式 / Daydream」，選擇本應用程式即可啟用。\n\n服務特性：\n• 非互動、全螢幕，週期性更新隨機位置的文字\n• 更新期間透過 WakeLockHolder 持有 WakeLock\n• 透過 AlarmManager 定時喚醒裝置\n• 延遲進入 Doze 降低功耗\n\n如不需要此服務，可在宿主 Manifest 中移除：\n<service tools:node=\"remove\" android:name=\"...\" />';

  @override
  String readAdvancedFailed(Object error) {
    return '讀取進階能力失敗：$error';
  }

  @override
  String get advancedTitle => 'SDK 進階能力';

  @override
  String get readingAdvanced => '正在讀取 SDK 進階狀態…';

  @override
  String get hardwareSection => '硬體與主動筆';

  @override
  String get hardwareHint => '來自 BaseDevice 的唯讀狀態';

  @override
  String get wifiBluetooth => 'WiFi / 藍牙';

  @override
  String get stylusSupport => '主動筆支援';

  @override
  String get stylusBattery => '主動筆電量';

  @override
  String get stylusHaptic => '主動筆觸覺';

  @override
  String get wirelessCharging => '無線充電';

  @override
  String get powerSave => '省電模式';

  @override
  String get tfUsbStorage => 'TF / USB 儲存';

  @override
  String get ipAddress => 'IP 位址';

  @override
  String get shutdownTimeout => '關機 / 待機逾時';

  @override
  String get networkSection => '網路狀態';

  @override
  String get networkHint => 'SSID 可能受 Android 定位權限限制';

  @override
  String get networkConnected => '網路已連線';

  @override
  String get wifiConnected => 'WiFi 已連線';

  @override
  String get signalRate => '訊號 / 速率';

  @override
  String get enableWifi => '開啟 WiFi';

  @override
  String get wifiEnabledRequest => '已要求開啟';

  @override
  String get disableWifi => '關閉 WiFi';

  @override
  String get wifiDisabledRequest => '已要求關閉';

  @override
  String get frontLightAdvanced => '前光高階資訊';

  @override
  String get frontLightAdvancedHint => 'FrontLightController 的範圍、自然光與冷暖光';

  @override
  String get brightnessRange => '亮度範圍 / 目前';

  @override
  String get levelRange => '檔位範圍';

  @override
  String get warmCold => '暖 / 冷光';

  @override
  String get warmColdConfig => '暖 / 冷設定值';

  @override
  String get naturalLightPlus => '自然光 +1';

  @override
  String get naturalLightMinus => '自然光 -1';

  @override
  String get increased => '已增加';

  @override
  String get decreased => '已降低';

  @override
  String get deviceRejected => '裝置未接受';

  @override
  String get epdAdvanced => 'EPD 進階更新';

  @override
  String systemAppMode(Object modes) {
    return '系統/應用程式更新模式：$modes';
  }

  @override
  String get fastScheme => '快速方案';

  @override
  String get applied => '已套用';

  @override
  String get gcRefresh => 'GC 間隔更新';

  @override
  String get refreshed => '已更新';

  @override
  String get regalGcRefresh => 'Regal GC 更新';

  @override
  String get resetEpd => '重設 EPD';

  @override
  String get resetDone => '已重設';

  @override
  String get closePenStyle => '關閉筆型';

  @override
  String get closed => '已關閉';

  @override
  String get resetUpdateList => '重設更新清單';

  @override
  String get resetListDone => '已重設';

  @override
  String get systemCapabilities => '系統能力';

  @override
  String get systemInversion => '全域反色';

  @override
  String get systemInversionHint => 'SystemInversionState，部分韌體可能忽略';

  @override
  String get checkFirmware => '線上檢查韌體';

  @override
  String firmwareUpdateAvailable(Object version) {
    return '有新版本：$version';
  }

  @override
  String noUpdate(Object version) {
    return '無更新：$version';
  }

  @override
  String get wifiLowPowerTimeout => 'WiFi 低功耗逾時';

  @override
  String get screenSaverConfig => '螢幕保護程式設定';

  @override
  String get screenSaverConfigHint => 'ScreenSaverManager 的目前設定';

  @override
  String get name => '名稱';

  @override
  String get dirFormat => '目錄 / 格式';

  @override
  String get startIndex => '起始編號';

  @override
  String get rotationAngle => '旋轉角度';

  @override
  String get grayscale => '灰階轉換';

  @override
  String get resolution => '解析度';
}
