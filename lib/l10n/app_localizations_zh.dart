// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Chinese (`zh`).
class AppLocalizationsZh extends AppLocalizations {
  AppLocalizationsZh([String locale = 'zh']) : super(locale);

  @override
  String get home => '主页';

  @override
  String get settings => '设置';

  @override
  String get about => '关于';

  @override
  String get theme => '主题';

  @override
  String get light => '浅色';

  @override
  String get dark => '深色';

  @override
  String get system => '跟随系统';

  @override
  String get ok => '确定';

  @override
  String get cancel => '取消';

  @override
  String get useYaruThemeTitle => '使用 Yaru 主题';

  @override
  String get useYaruThemeDescription => '为应用程序使用 Yaru 主题。';

  @override
  String get selectIconThemeTitle => '选择图标主题';

  @override
  String get selectIconThemeDescription => '为应用程序选择一个图标主题。';

  @override
  String get useCustomThemeColorTitle => '使用自定义强调色';

  @override
  String get useCustomThemeColorDescription => '为当前主题使用自定义强调色。';

  @override
  String get selectColor => '选择颜色';

  @override
  String get selectColorShade => '选择颜色色度';

  @override
  String get selectColorAndItsShades => '选择一个颜色及其色度';

  @override
  String get version => '版本';

  @override
  String get contributors => '贡献者';

  @override
  String get license => '许可证';

  @override
  String get dependencies => '依赖';

  @override
  String get acknowledgementsTitle => '致谢';

  @override
  String get copyrightNotice => '版权所有 Dee HY - 保留所有权利。';

  @override
  String get noFrameworkTitle => '未检测到输入法框架';

  @override
  String get noFrameworkDescription =>
      '未找到 Rime 配置目录。请先安装支持 Rime 的输入法框架（IBus、Fcitx4 或 Fcitx5）。';

  @override
  String get currentFramework => '当前框架';

  @override
  String get switchFramework => '切换框架';

  @override
  String get installationInfo => '安装信息';

  @override
  String get distributionCodeName => '发行版代码名称';

  @override
  String get distributionVersion => '发行版版本';

  @override
  String get installTime => '安装时间';

  @override
  String get installationId => '安装 ID';

  @override
  String get rimeVersion => 'Rime 版本';

  @override
  String get updateTime => '更新时间';

  @override
  String get deploymentInfo => '部署信息';

  @override
  String get lastBuildTime => '最后部署时间';

  @override
  String get previouslySelectedSchema => '上次选择的方案';

  @override
  String get schemaAccessTime => '方案访问时间';

  @override
  String get schema => '方案';

  @override
  String get accessTime => '访问时间';

  @override
  String get notAvailable => '不可用';

  @override
  String get loading => '加载中…';

  @override
  String get defaultConfig => '默认配置';

  @override
  String get menuSettings => '菜单';

  @override
  String get pageSizeTitle => '每页显示的候选数量';

  @override
  String get resetToDefault => '恢复默认';

  @override
  String customizedValue(String defaultValue) {
    return '已自定义（默认值：$defaultValue）';
  }

  @override
  String get includeConfig => '引用配置';

  @override
  String get includeConfigTitle => '引用配置';

  @override
  String get includeConfigDescription => '引用其他配置文件的补丁。';

  @override
  String get noInclude => '无';

  @override
  String get schemaList => '方案列表';

  @override
  String get addSchema => '添加方案';

  @override
  String get removeSchema => '移除';

  @override
  String get noSchemasSelected => '未选择任何方案';

  @override
  String get availableSchemas => '可用方案';

  @override
  String get selectSchemas => '选择要添加的方案';

  @override
  String get deploy => '重新部署';

  @override
  String get deploying => '部署中…';
}
