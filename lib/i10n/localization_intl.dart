import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'messages_all.dart';

class LanguageLocalizations {

  static Future<LanguageLocalizations> load(Locale locale) {
    final String name = locale.countryCode == null ? locale.languageCode : locale.toString();
    final String localeName = Intl.canonicalizedLocale(name);
    //2
    return initializeMessages(localeName).then((b) {
      Intl.defaultLocale = localeName;
      return new LanguageLocalizations();
    });
  }

  static LanguageLocalizations of(BuildContext? context) {
    return Localizations.of<LanguageLocalizations>(context!, LanguageLocalizations)!;
  }

  String get title {return Intl.message('TOKENBUFF',name: 'title',desc: '');}
  String get failed_operation {return Intl.message('操作失败',name: 'failed_operation',desc: '');}
  String get successful_operation {return Intl.message('操作成功', name: 'successful_operation',desc: '');}
  String get ok {return Intl.message('OK', name: 'ok',desc: '');}
  String get tips {return Intl.message('提示', name: 'tips',desc: '');}
  String get amicable_tips {return Intl.message('温馨提示', name: 'amicable_tips',desc: '');}
  String get loading {return Intl.message('加载中', name: 'loading',desc: '');}
  String get next {return Intl.message('下一步', name: 'next',desc: '');}
  String get login {return Intl.message('登录', name: 'login',desc: '');}
  String get logout {return Intl.message('退出登录', name: 'logout',desc: '');}
  String get sure_logout {return Intl.message('确定要退出登录吗？', name: 'sure_logout',desc: '');}
  String get sure_delete_account {return Intl.message('确定要删除账号吗？', name: 'sure_delete_account',desc: '');}
  String get delete_account {return Intl.message('删除账号', name: 'delete_account',desc: '');}
  String get phone_number {return Intl.message('手机号', name: 'phone_number',desc: '');}
  String get email {return Intl.message('邮箱', name: 'email',desc: '');}
  String get facebook {return Intl.message('Facebook', name: 'facebook',desc: '');}
  String get whatapp {return Intl.message('Whatapp', name: 'whatapp',desc: '');}
  String get trade {return Intl.message('交易', name: 'trade',desc: '');}
  String get balance {return Intl.message('资产', name: 'balance',desc: '');}
  String get mine {return Intl.message('我的', name: 'mine',desc: '');}
  String get manage_money {return Intl.message('理财', name: 'manage_money',desc: '');}
  String get please_enter_your_phone_number {return Intl.message('请输入手机号', name: 'please_enter_your_phone_number',desc: '');}
  String get please_enter_your_email {return Intl.message('请输入邮箱', name: 'please_enter_your_email',desc: '');}
  String get please_enter_your_new_email {return Intl.message('请输入新邮箱', name: 'please_enter_your_new_email',desc: '');}
  String get login_password {return Intl.message('登录密码', name: 'login_password',desc: '');}
  String get change_language {return Intl.message('语言切换', name: 'change_language',desc: '');}
  String get second {return Intl.message('秒', name: 'second',desc: '');}
  String get password {return Intl.message('密码', name: 'password',desc: '');}
  String get search {return Intl.message('搜索', name: 'search',desc: '');}
  String get cancel {return Intl.message('取消', name: 'cancel',desc: '');}
  String get confirm {return Intl.message('确认', name: 'confirm',desc: '');}
  String get forget_password {return Intl.message('忘记密码', name: 'forget_password',desc: '');}
  String get none_data {return Intl.message('暂无数据', name: 'none_data',desc: '');}
  String get search_for_country {return Intl.message('搜索区号', name: 'search_for_country',desc: '');}
  String get get_verification_code {return Intl.message('获取验证码', name: 'get_verification_code',desc: '');}
  String get advanced_chart {return Intl.message('Advanced chart with\nreal-time data', name: 'advanced_chart',desc: '');}
  String get track_crypto {return Intl.message('Track your crypto positions and\nget access to analysis tools.', name: 'track_crypto',desc: '');}
  String get import_wallet {return Intl.message('导入钱包', name: 'import_wallet',desc: '');}
  String get wallet_import_success {return Intl.message('钱包导入成功！', name: 'wallet_import_success',desc: '');}
  String get wallet_create_success {return Intl.message('钱包创建成功！', name: 'wallet_create_success',desc: '');}
  String get new_create_wallet {return Intl.message('新建钱包', name: 'new_create_wallet',desc: '');}
  String get create_wallet {return Intl.message('创建钱包', name: 'create_wallet',desc: '');}
  String get mnemonic_import {return Intl.message('助记词导入', name: 'mnemonic_import',desc: '');}
  String get private_key_import {return Intl.message('导入钱包', name: 'private_key_import',desc: '');}
  String get please_import_mnemonic {return Intl.message('请导入助记词', name: 'please_import_mnemonic',desc: '');}
  String get please_import_private_key {return Intl.message('请导入私钥', name: 'please_import_private_key',desc: '');}
  String get wallet_name {return Intl.message('钱包名称', name: 'wallet_name',desc: '');}
  String get enter_wallet_name {return Intl.message('请输入钱包名称', name: 'enter_wallet_name',desc: '');}
  String get passwords_are_different {return Intl.message('两次密码不一样', name: 'passwords_are_different',desc: '');}
  String get enter_password_not_digits {return Intl.message('请输入密码，不少于8位数', name: 'enter_password_not_digits',desc: '');}
  String get set_token_password {return Intl.message('设置TOKENBUFF密码', name: 'set_token_password',desc: '');}
  String get enter_mnemonic_or_scan {return Intl.message('输入助记词或扫描二维码，请注意大小写', name: 'enter_mnemonic_or_scan',desc: '');}
  String get enter_observer_wallet {return Intl.message('输入观察钱包的地址', name: 'enter_observer_wallet',desc: '');}
  String get confirm_password {return Intl.message('确认密码', name: 'confirm_password',desc: '');}
  String get already_read_and_agree {return Intl.message('我已仔细阅读并同意', name: 'already_read_and_agree',desc: '');}
  String get user_agreement {return Intl.message('用户协议', name: 'user_agreement',desc: '');}
  String get need_camera_permission {return Intl.message('需要摄像头权限才能扫描二维码', name: 'need_camera_permission',desc: '');}
  String get whether_enable_biometric_login {return Intl.message('是否开始生物识别登录？', name: 'whether_enable_biometric_login',desc: '');}
  String get please_agree_agreement {return Intl.message('请同意协议', name: 'please_agree_agreement',desc: '');}
  String get wallet {return Intl.message('钱包', name: 'wallet',desc: '');}
  String get chat {return Intl.message('聊天', name: 'chat',desc: '');}
  String get join {return Intl.message('加入', name: 'join',desc: '');}
  String get dapps {return Intl.message('DAPPs', name: 'dapps',desc: '');}
  String get settings {return Intl.message('设置', name: 'settings',desc: '');}
  String get transfer_account {return Intl.message('转账', name: 'transfer_account',desc: '');}
  String get payment {return Intl.message('收款', name: 'payment',desc: '');}
  String get convert {return Intl.message('兑换', name: 'convert',desc: '');}
  String get select_network {return Intl.message('选择网络', name: 'select_network',desc: '');}
  String get show_test_network {return Intl.message('显示测试网络', name: 'show_test_network',desc: '');}
  String get add_network {return Intl.message('添加网络', name: 'add_network',desc: '');}
  String get select_account {return Intl.message('选择账户', name: 'select_account',desc: '');}
  String get select_language {return Intl.message('选择语言', name: 'select_language',desc: '');}
  String get select_member {return Intl.message('选择成员', name: 'select_member',desc: '');}
  String get select_token {return Intl.message('选择代币', name: 'select_token',desc: '');}
  String get mnemonic_stash {return Intl.message('最优的选择是将助记词抄写在密码纸并存放到您认为安全的地方', name: 'mnemonic_stash',desc: '');}
  String get backup_mnemonic {return Intl.message('备份助记词', name: 'backup_mnemonic',desc: '');}
  String get copy_mnemonic_after1 {return Intl.message('复制助记词后，', name: 'copy_mnemonic_after1',desc: '');}
  String get copy_mnemonic_after2 {return Intl.message('不打开其他应用', name: 'copy_mnemonic_after2',desc: '');}
  String get copy_mnemonic_after3 {return Intl.message('避免被读取粘贴板', name: 'copy_mnemonic_after3',desc: '');}
  String get not_paste_mnemonic1 {return Intl.message('不在', name: 'not_paste_mnemonic1',desc: '');}
  String get not_paste_mnemonic2 {return Intl.message('任何连网的应用中进行粘贴，', name: 'not_paste_mnemonic2',desc: '');}
  String get not_paste_mnemonic3 {return Intl.message('不用', name: 'not_paste_mnemonic3',desc: '');}
  String get not_paste_mnemonic4 {return Intl.message('任何网盘、聊天工具进行备份', name: 'not_paste_mnemonic4',desc: '');}
  String get not_share_mnemonic1 {return Intl.message('不将助记词分享给任何人，请注意，', name: 'not_share_mnemonic1',desc: '');}
  String get not_share_mnemonic2 {return Intl.message('我们永远不会向您索要助记词', name: 'not_share_mnemonic2',desc: '');}
  String get mnemonic_remind {return Intl.message('\n•请勿将助记词透露给任何人\n•助记词一旦丢失，资产将无法恢复\n•请勿通过截屏、网络传输的方式进行备份保存\n•遇到任何情况，请不要轻易卸载钱包 App ', name: 'mnemonic_remind',desc: '');}
  String get mnemonic_stash2 {return Intl.message('把你的助记词语写在一张密码纸上，存放在安全的地助方记词用于恢复钱包及重置钱包密码，请准确无误抄写助记词，并存放在安全的地方', name: 'mnemonic_stash2',desc: '');}
  String get later {return Intl.message('稍后进行', name: 'later',desc: '');}
  String get verify_mnemonic {return Intl.message('验证助记词', name: 'verify_mnemonic',desc: '');}
  String get fill_mnemonic {return Intl.message('请根据您备份的助记词，按顺序选择填充', name: 'fill_mnemonic',desc: '');}
  String get mnemonic_check_failed {return Intl.message('助记词验证失败', name: 'mnemonic_check_failed',desc: '');}
  String get mnemonic_check_success {return Intl.message('助记词验证成功', name: 'mnemonic_check_success',desc: '');}
  String get successfully_protected_your_wallet {return Intl.message('你已经成功地保护了你的钱包。记住保护你的助记词安全，丢失后将无法找回！你可以随时在设置→钱包管理→选择钱包→导出助记词进行备份', name: 'successfully_protected_your_wallet',desc: '');}
  String get start_use_app {return Intl.message('开始使用 TOKENBUFF', name: 'start_use_app',desc: '');}
  String get hot_network {return Intl.message('热门网络', name: 'hot_network',desc: '');}
  String get manually_add_network {return Intl.message('手动添加网络', name: 'manually_add_network',desc: '');}
  String get network_name {return Intl.message('网络名称', name: 'network_name',desc: '');}
  String get please_enter_network_name {return Intl.message('请输入网络名称', name: 'please_enter_network_name',desc: '');}
  String get new_rpc_url {return Intl.message('新的 RPC URL', name: 'new_rpc_url',desc: '');}
  String get please_enter_new_rpc_url {return Intl.message('请输入RCP URL链接', name: 'please_enter_new_rpc_url',desc: '');}
  String get chain_id {return Intl.message('链 ID', name: 'chain_id',desc: '');}
  String get please_enter_chain_id {return Intl.message('请输入链ID', name: 'please_enter_chain_id',desc: '');}
  String get currency_symbol {return Intl.message('货币符号', name: 'currency_symbol',desc: '');}
  String get please_enter_currency_symbol {return Intl.message('请输入货币符号', name: 'please_enter_currency_symbol',desc: '');}
  String get blockchain_browser {return Intl.message('区块链浏览器', name: 'blockchain_browser',desc: '');}
  String get blockchain_browser_url {return Intl.message('区块链浏览器 URL(可选)', name: 'blockchain_browser_url',desc: '');}
  String get enter_blockchain_browser_url {return Intl.message('区块浏览器链接', name: 'enter_blockchain_browser_url',desc: '');}
  String get add_success {return Intl.message('添加成功', name: 'add_success',desc: '');}
  String get do_not_click_frequently {return Intl.message('请勿频繁点击', name: 'do_not_click_frequently',desc: '');}
  String get add_token {return Intl.message('添加代币', name: 'add_token',desc: '');}
  String get hot_token {return Intl.message('热门代币', name: 'hot_token',desc: '');}
  String get custom_token {return Intl.message('自定义代币', name: 'custom_token',desc: '');}
  String get import_or_create {return Intl.message('导入 & 新建', name: 'import_or_create',desc: '');}

  String get create_method {return Intl.message('创建方式', name: 'create_method',desc: '');}

  String get recommend {return Intl.message('推荐', name: 'recommend',desc: '');}

  String get synchronize_wallet_to_network {return Intl.message('创建一个新的钱包', name: 'synchronize_wallet_to_network',desc: '');}

  String get no_import_private_key {return Intl.message('可观察或追踪其他钱包的资产动态', name: 'no_import_private_key',desc: '');}

  String get add_observer_wallet {return Intl.message('添加观察钱包', name: 'add_observer_wallet',desc: '');}

  String get not_have_wallet_to_create {return Intl.message('还没有钱包？立即创建', name: 'not_have_wallet_to_create',desc: '');}

  String get synchronization_with_evm {return Intl.message('一键创建钱包，自动同步EVM网络', name: 'synchronization_with_evm',desc: '');}

  String get create_wallet_count {return Intl.message('填写创建数量(选填)', name: 'create_wallet_count',desc: '');}

  String get max_create_count {return Intl.message('默认创建1个，单次最高创建10个钱包', name: 'max_create_count',desc: '');}

  String get authorize_use_biometrics {return Intl.message('请授权使用生物识别', name: 'authorize_use_biometrics',desc: '');}

  String get verification_failed {return Intl.message('校验失败', name: 'verification_failed',desc: '');}

  String get token_address {return Intl.message('代币地址', name: 'token_address',desc: '');}

  String get please_enter_token_address {return Intl.message('请输入代币地址', name: 'please_enter_token_address',desc: '');}

  String get token_symbol {return Intl.message('代币符号', name: 'token_symbol',desc: '');}

  String get please_enter_token_symbol {return Intl.message('请输入代币符号', name: 'please_enter_token_symbol',desc: '');}

  String get decimal_places {return Intl.message('小数位', name: 'decimal_places',desc: '');}

  String get observer_wallet {return Intl.message('观察钱包', name: 'observer_wallet',desc: '');}

  String get transfer_account_record {return Intl.message('转账记录', name: 'transfer_account_record',desc: '');}

  String get direct_transfer {return Intl.message('直接转账', name: 'direct_transfer',desc: '');}

  String get address_transfer {return Intl.message('地址本转账', name: 'address_transfer',desc: '');}

  String get scan_transfer {return Intl.message('扫码转账', name: 'scan_transfer',desc: '');}

  String get transfer_history {return Intl.message('转账历史', name: 'transfer_history',desc: '');}

  String get receive_address {return Intl.message('接收地址', name: 'receive_address',desc: '');}

  String get enter_or_paste_address {return Intl.message('输入或粘贴钱包地址', name: 'enter_or_paste_address',desc: '');}

  String get transfer_amount {return Intl.message('转账金额', name: 'transfer_amount',desc: '');}

  String get all {return Intl.message('全部', name: 'all',desc: '');}

  String get transfer_in {return Intl.message('转入', name: 'transfer_in',desc: '');}

  String get transfer_out {return Intl.message('转出', name: 'transfer_out',desc: '');}

  String get wallet_balance {return Intl.message('钱包余额', name: 'wallet_balance',desc: '');}

  String get network_fee {return Intl.message('网络费用', name: 'network_fee',desc: '');}

  String get network {return Intl.message('网络', name: 'network',desc: '');}

  String get me {return Intl.message('我', name: 'me',desc: '');}

  String get after_update {return Intl.message('秒后更新', name: 'after_update',desc: '');}

  String get estimated_cost {return Intl.message('预估费用', name: 'estimated_cost',desc: '');}

  String get max_cost {return Intl.message('最高费用', name: 'max_cost',desc: '');}

  String get please_enter_number {return Intl.message('请输入数量', name: 'please_enter_number',desc: '');}

  String get estimated_cost_and_max_cost {return Intl.message('预估费用：正常情况需支付的成本\n最高费用：网络波动，最大可接受的成本，可调节', name: 'estimated_cost_and_max_cost',desc: '');}

  String get search_dapp_or_url {return Intl.message('请输入网站地址', name: 'search_dapp_or_url',desc: '');}

  String get wallet_manage {return Intl.message('钱包管理', name: 'wallet_manage',desc: '');}

  String get use_setting {return Intl.message('使用设置', name: 'use_setting',desc: '');}

  String get help_feedback {return Intl.message('帮助与反馈', name: 'help_feedback',desc: '');}

  String get newbie_guide {return Intl.message('新手反馈', name: 'newbie_guide',desc: '');}

  String get about_us {return Intl.message('关于我们', name: 'about_us',desc: '');}

  String get copy_success {return Intl.message('复制成功', name: 'copy_success',desc: '');}

  String get export_mnemonic {return Intl.message('导出助记词', name: 'export_mnemonic',desc: '');}

  String get export_private {return Intl.message('导出私钥', name: 'export_private',desc: '');}

  String get delete_wallet {return Intl.message('删除钱包', name: 'delete_wallet',desc: '');}

  String get delete {return Intl.message('删除', name: 'delete',desc: '');}

  String get withdraw {return Intl.message('撤回', name: 'withdraw',desc: '');}

  String get withdraw_message {return Intl.message('撤回了一条消息', name: 'withdraw_message',desc: '');}

  String get change_wallet_name {return Intl.message('修改钱包名称', name: 'change_wallet_name',desc: '');}

  String get please_enter_wallet_name {return Intl.message('请输入钱包名', name: 'please_enter_wallet_name',desc: '');}

  String get enter_delete {return Intl.message('输入Delete确认删除钱包', name: 'enter_delete',desc: '');}

  String get please_enter {return Intl.message('请输入', name: 'please_enter',desc: '');}

  String get enter_password_delete {return Intl.message('输入密码确认删除钱包', name: 'enter_password_delete',desc: '');}

  String get enter_password {return Intl.message('输入密码', name: 'enter_password',desc: '');}

  String get language {return Intl.message('语言', name: 'language',desc: '');}

  String get monetary_unit {return Intl.message('货币单位', name: 'monetary_unit',desc: '');}

  String get copy_mnemonic {return Intl.message('复制助记词', name: 'copy_mnemonic',desc: '');}

  String get private_careful_export {return Intl.message('私钥未加密，请谨慎导出，做好安全备份！做私钥备份时，请确保周边没有其他人！', name: 'private_careful_export',desc: '');}

  String get click_show_qr {return Intl.message('点击展示私钥二维码', name: 'click_show_qr',desc: '');}

  String get plaintext_private_key {return Intl.message('明文私钥', name: 'plaintext_private_key',desc: '');}

  String get safety_reminder {return Intl.message('安全提醒', name: 'safety_reminder',desc: '');}

  String get copy {return Intl.message('复制', name: 'copy',desc: '');}

  String get copy_private_key {return Intl.message('复制私钥', name: 'copy_private_key',desc: '');}

  String get backup_private_key {return Intl.message('备份私钥', name: 'backup_private_key',desc: '');}

  String get address_illegal {return Intl.message('地址不合法', name: 'address_illegal',desc: '');}

  String get copy_private_key_after {return Intl.message('复制私钥后，务必对私钥进行妥善保管，否则会造成资产丢失', name: 'copy_private_key_after',desc: '');}

  String get session {return Intl.message('会话', name: 'session',desc: '');}

  String get hold_talk {return Intl.message('按住说话', name: 'hold_talk',desc: '');}

  String get business_card {return Intl.message('名片', name: 'business_card',desc: '');}

  String get voice_call {return Intl.message('语音通话', name: 'voice_call',desc: '');}

  String get video_call {return Intl.message('视频通话', name: 'video_call',desc: '');}

  String get take_photo {return Intl.message('拍照', name: 'take_photo',desc: '');}

  String get album {return Intl.message('相册', name: 'album',desc: '');}

  String get video {return Intl.message('视频', name: 'video',desc: '');}

  String get yesterday {return Intl.message('昨天', name: 'yesterday',desc: '');}

  String get add_friend {return Intl.message('添加好友', name: 'add_friend',desc: '');}

  String get create_group_chat {return Intl.message('创建群聊', name: 'create_group_chat',desc: '');}

  String get scan {return Intl.message('扫一扫', name: 'scan',desc: '');}

  String get chat_info {return Intl.message('聊天信息', name: 'chat_info',desc: '');}

  String get enter_nickname_or_address {return Intl.message('输入昵称或者钱包地址进行搜索', name: 'enter_nickname_or_address',desc: '');}

  String get say_hello {return Intl.message('打招呼', name: 'say_hello',desc: '');}

  String get topping {return Intl.message('置顶', name: 'topping',desc: '');}

  String get share_card {return Intl.message('分享名片', name: 'share_card',desc: '');}

  String get clear_chat_record {return Intl.message('清除聊天记录', name: 'clear_chat_record',desc: '');}

  String get sure_clear_chat_record {return Intl.message('确定要清除聊天记录？', name: 'sure_clear_chat_record',desc: '');}

  String get auto_clear {return Intl.message('自动清除', name: 'auto_clear',desc: '');}

  String get delete_session {return Intl.message('删除对话', name: 'delete_session',desc: '');}

  String get sure_delete_session {return Intl.message('您是否要删除该对话？', name: 'sure_delete_session',desc: '');}

  String get add_this_network {return Intl.message('想要添加此网络吗？', name: 'add_this_network',desc: '');}

  String get delete_this_network {return Intl.message('想要删除此网络吗？', name: 'delete_this_network',desc: '');}

  String get after_delete_this_network {return Intl.message('删除之后资产不变，再次添加该网络资产仍会存在当前钱包内', name: 'after_delete_this_network',desc: '');}

  String get use_this_network {return Intl.message('这样，此网络就可以在TOKENBUFF中使用\nTOKENBUFF对自定义网络或其案例性不提供保证。', name: 'use_this_network',desc: '');}

  String get show_name {return Intl.message('显示名称', name: 'show_name',desc: '');}

  String get network_url {return Intl.message('网络URL', name: 'network_url',desc: '');}

  String get approve {return Intl.message('批准', name: 'approve',desc: '');}

  String get enter_contract_address_search {return Intl.message('输入合约地址搜索并添加代币', name: 'enter_contract_address_search',desc: '');}

  String get enter_contract_token_name {return Intl.message('搜索代币名称/合约/项目名称', name: 'enter_contract_token_name',desc: '');}

  String get token_detail {return Intl.message('Token详情', name: 'token_detail',desc: '');}

  String get property_balance {return Intl.message('资产余额', name: 'property_balance',desc: '');}

  String get transaction_detail {return Intl.message('交易详情', name: 'transaction_detail',desc: '');}

  String get finish {return Intl.message('完成', name: 'finish',desc: '');}

  String get failed {return Intl.message('失败', name: 'failed',desc: '');}

  String get in_transaction {return Intl.message('交易中', name: 'in_transaction',desc: '');}

  String get time {return Intl.message('时间', name: 'time',desc: '');}

  String get transaction_id {return Intl.message('交易ID', name: 'transaction_id',desc: '');}

  String get transfer_in_address {return Intl.message('转入地址', name: 'transfer_in_address',desc: '');}

  String get collection_money {return Intl.message('收款', name: 'collection_money',desc: '');}

  String get transfer_in_property {return Intl.message('仅向该地址转入%s相关资产', name: 'transfer_in_property',desc: '');}

  String get collection_address {return Intl.message('收款地址', name: 'collection_address',desc: '');}

  String get save_collection_code {return Intl.message('保存收款码', name: 'save_collection_code',desc: '');}

  String get save {return Intl.message('保存', name: 'save',desc: '');}

  String get save_success {return Intl.message('保存成功', name: 'save_success',desc: '');}

  String get password_error {return Intl.message('密码错误', name: 'password_error',desc: '');}

  String get transfer_failed {return Intl.message('转账失败', name: 'transfer_failed',desc: '');}

  String get transfer_to_contact {return Intl.message('给联系人转账', name: 'transfer_to_contact',desc: '');}

  String get community_name {return Intl.message('社群名称', name: 'community_name',desc: '');}

  String get join_community {return Intl.message('加入社群', name: 'join_community',desc: '');}

  String get see_more {return Intl.message('查看更多', name: 'see_more',desc: '');}

  String get cover {return Intl.message('封面', name: 'cover',desc: '');}

  String get name {return Intl.message('名称', name: 'name',desc: '');}

  String get mingzi {return Intl.message('名字', name: 'mingzi',desc: '');}

  String get introduction {return Intl.message('简介', name: 'introduction',desc: '');}

  String get message_not_disturb {return Intl.message('消息免打扰', name: 'message_not_disturb',desc: '');}

  String get clear_history_message {return Intl.message('清除历史消息', name: 'clear_history_message',desc: '');}

  String get select_auto_clear_history {return Intl.message('选择自动清空周期', name: 'select_auto_clear_history',desc: '');}

  String get exit {return Intl.message('退出', name: 'exit',desc: '');}

  String get invite_new_member {return Intl.message('邀请新成员', name: 'invite_new_member',desc: '');}

  String get all_member {return Intl.message('所有成员', name: 'all_member',desc: '');}

  String get remove_member {return Intl.message('移除成员', name: 'remove_member',desc: '');}

  String get search_member_name {return Intl.message('搜索成员备注、名称或地址', name: 'search_member_name',desc: '');}

  String get voice {return Intl.message('语音', name: 'voice',desc: '');}

  String get picture {return Intl.message('图片', name: 'picture',desc: '');}

  String get edit_info {return Intl.message('编辑信息', name: 'edit_info',desc: '');}

  String get user_in_here {return Intl.message('%s个用户在这里', name: 'user_in_here',desc: '');}

  String get only_owner_modify_name {return Intl.message('只有群主才可以修改群名称', name: 'only_owner_modify_name',desc: '');}

  String get group_name_cannot_empty {return Intl.message('群名称不能为空', name: 'group_name_cannot_empty',desc: '');}

  String get sure_delete_chat_history {return Intl.message('确定删除聊天记录吗？', name: 'sure_delete_chat_history',desc: '');}

  String get sure_exit_group {return Intl.message('您是否要退出群组？', name: 'sure_exit_group',desc: '');}

  String get update_to_last_version {return Intl.message('更新到最新版本', name: 'update_to_last_version',desc: '');}

  String get already_last_version {return Intl.message('已经是最新版本', name: 'already_last_version',desc: '');}

  String get hello {return Intl.message('Hello', name: 'hello',desc: '');}

  String get no_clear {return Intl.message('不清除', name: 'no_clear',desc: '');}

  String get one_day {return Intl.message('1天', name: 'one_day',desc: '');}

  String get three_day {return Intl.message('3天', name: 'three_day',desc: '');}

  String get one_week {return Intl.message('1周', name: 'one_week',desc: '');}

  String get one_month {return Intl.message('1月', name: 'one_month',desc: '');}

  String get notice {return Intl.message('公告', name: 'notice',desc: '');}

  String get block_height_explain {return Intl.message('区块高度：高度值越大，代表节点数据同步更完善，其稳定性更好。在节点速度差不多的情况下，选择高度值大的节点，体验更好', name: 'block_height_explain',desc: '');}

  String get node_speed {return Intl.message('节点速度', name: 'node_speed',desc: '');}

  String get fast {return Intl.message('快', name: 'fast',desc: '');}

  String get middle {return Intl.message('中', name: 'middle',desc: '');}

  String get slow {return Intl.message('慢', name: 'slow',desc: '');}

  String get recommend_node {return Intl.message('推荐节点', name: 'recommend_node',desc: '');}

  String get block_height {return Intl.message('区块高度', name: 'block_height',desc: '');}

  String get answer {return Intl.message('接听', name: 'answer',desc: '');}

  String get ring_off {return Intl.message('挂断', name: 'ring_off',desc: '');}

  String get microphone_open {return Intl.message('麦克风已开', name: 'microphone_open',desc: '');}

  String get microphone_off {return Intl.message('麦克风已关', name: 'microphone_off',desc: '');}

  String get speaker_open {return Intl.message('扬声器已开', name: 'speaker_open',desc: '');}

  String get speaker_off {return Intl.message('扬声器已关', name: 'speaker_off',desc: '');}

  String get canceled {return Intl.message('已取消', name: 'canceled',desc: '');}

  String get call_duration {return Intl.message('通话时长', name: 'call_duration',desc: '');}

  String get video_duration {return Intl.message('视频时长', name: 'video_duration',desc: '');}

  String get camera_open {return Intl.message('摄像头已开', name: 'camera_open',desc: '');}

  String get camera_off {return Intl.message('摄像头已关', name: 'camera_off',desc: '');}

  String get share_to {return Intl.message('分享到', name: 'share_to',desc: '');}

  String get search_unable_user {return Intl.message('搜索不到该用户', name: 'search_unable_user',desc: '');}

  String get you_withdraw_message {return Intl.message('您撤回了一条消息', name: 'you_withdraw_message',desc: '');}

  String get side_withdraw_message {return Intl.message('对方撤回了一条消息', name: 'side_withdraw_message',desc: '');}

  String get all_select {return Intl.message('全选', name: 'all_select',desc: '');}

  String get login_text1 {return Intl.message('一站式Web3社交', name: 'login_text1',desc: '');}

  String get login_text2 {return Intl.message('多方位安全服务', name: 'login_text2',desc: '');}

  String get login_text3 {return Intl.message('使用专业的L2钱包', name: 'login_text3',desc: '');}

  String get login_sub_text1 {return Intl.message('好友转账，百万人社群，低延迟音视频通话', name: 'login_sub_text1',desc: '');}

  String get login_sub_text2 {return Intl.message('一键查询解除授权，代币安全检测', name: 'login_sub_text2',desc: '');}

  String get login_sub_text3 {return Intl.message('基于WEB3开发的Layer2去中心化社交钱包', name: 'login_sub_text3',desc: '');}

  String get can_use_wallet {return Intl.message('恭喜您，可以使用钱包啦！', name: 'can_use_wallet',desc: '');}

  String get scan_code {return Intl.message('扫码', name: 'scan_code',desc: '');}

  String get safe_setting {return Intl.message('安全和隐私', name: 'safe_setting',desc: '');}

  String get invite_friend {return Intl.message('邀请好友', name: 'invite_friend',desc: '');}

  String get check_update {return Intl.message('检查更新', name: 'check_update',desc: '');}

  String get select_node {return Intl.message('选择节点', name: 'select_node',desc: '');}

  String get hello_welcome {return Intl.message('Hello, welcome to TOKENBUFF', name: 'hello_welcome',desc: '');}

  String get current_password {return Intl.message('当前密码', name: 'current_password',desc: '');}

  String get change_password {return Intl.message('修改密码', name: 'change_password',desc: '');}

  String get enter_current_password {return Intl.message('输入当前密码', name: 'enter_current_password',desc: '');}

  String get set_password {return Intl.message('设定密码', name: 'set_password',desc: '');}

  String get set_new_password {return Intl.message('请设定新密码', name: 'set_new_password',desc: '');}

  String get confirm_new_password {return Intl.message('确定新密码', name: 'confirm_new_password',desc: '');}

  String get set_new_password_again {return Intl.message('请再次确认新设置的密码', name: 'set_new_password_again',desc: '');}

  String get current_password_incorrect {return Intl.message('当前密码不正确', name: 'current_password_incorrect',desc: '');}

  String get passwords_not_match {return Intl.message('两次新密码不匹配', name: 'passwords_not_match',desc: '');}

  String get change_success {return Intl.message('修改成功', name: 'change_success',desc: '');}

  String get clear_all_history {return Intl.message('一键清除历史聊天记录', name: 'clear_all_history',desc: '');}

  String get clear_all_history_tip {return Intl.message('一键清除将执行双向清理包括文字，音视频通话，语音消息等聊天记录，数据清理后将无法恢复，是否确认清除？', name: 'clear_all_history_tip',desc: '');}

  String get official_channels {return Intl.message('官方渠道', name: 'official_channels',desc: '');}

  String get password_only_saved_locally1 {return Intl.message('该密码用于解锁钱包，我们无法为你恢复密码，若您忘记了钱包密码，可以卸载重装软件，导入助记词或私钥，重设您的钱包密码。', name: 'password_only_saved_locally1',desc: '');}

  String get password_only_saved_locally2 {return Intl.message('注意，前提是您之前已备份好您的助记词或私钥！', name: 'password_only_saved_locally2',desc: '');}

  String get let_go_cancel_send {return Intl.message('松手取消发送', name: 'let_go_cancel_send',desc: '');}

  String get let_go_send_message {return Intl.message('松手发送消息', name: 'let_go_send_message',desc: '');}

  String get person_business_card {return Intl.message('个人名片', name: 'person_business_card',desc: '');}

  String get save_poster {return Intl.message('保存海报', name: 'save_poster',desc: '');}

  String get my_qrcode {return Intl.message('我的二维码', name: 'my_qrcode',desc: '');}

  String get scan_add_friend {return Intl.message('扫码添加我的TOKENBUFF好友吧', name: 'scan_add_friend',desc: '');}

  String get save_qrcode {return Intl.message('保存二维码', name: 'save_qrcode',desc: '');}

  String get not_developed {return Intl.message('暂未开发', name: 'not_developed',desc: '');}

  String get  transfer_must_greater_0 {return Intl.message('转账金额必须大于0', name: 'transfer_must_greater_0',desc: '');}

  String get transfer_out_address {return Intl.message('转出地址', name: 'transfer_out_address',desc: '');}

  String get not_updated {return Intl.message('暂不更新', name: 'not_updated',desc: '');}

  String get immediate_updated {return Intl.message('立即更新', name: 'immediate_updated',desc: '');}

  String get find_new_version {return Intl.message('发现新版本', name: 'find_new_version',desc: '');}

  String get wallet_transfer {return Intl.message('钱包转账', name: 'wallet_transfer',desc: '');}

  String get transfer {return Intl.message('转账', name: 'transfer',desc: '');}

  String get transfer_success {return Intl.message('转账成功', name: 'transfer_success',desc: '');}

  String get transfer_submitted {return Intl.message('转账已提交', name: 'transfer_submitted',desc: '');}

  String get denial {return Intl.message('拒绝', name: 'denial',desc: '');}

  String get apply_info_sign {return Intl.message('申请对信息进行签名', name: 'apply_info_sign',desc: '');}

  String get message {return Intl.message('消息', name: 'message',desc: '');}

  String get sign_wallet {return Intl.message('签名钱包', name: 'sign_wallet',desc: '');}

  String get unable_verify_token {return Intl.message('%s无法验证自定义代币的真伪，请确认您添加的代币合约准确无误', name: 'unable_verify_token',desc: '');}

  String get contract_address {return Intl.message('合约地址', name: 'contract_address',desc: '');}

  String get remark {return Intl.message('备注', name: 'remark',desc: '');}

  String get modify_remark {return Intl.message('修改备注', name: 'modify_remark',desc: '');}

  String get relay {return Intl.message('转发', name: 'relay',desc: '');}

  String get relay_to {return Intl.message('转发到', name: 'relay_to',desc: '');}

  String get identify_qr_code {return Intl.message('识别二维码', name: 'identify_qr_code',desc: '');}

  String get group_qr_code {return Intl.message('群二维码', name: 'group_qr_code',desc: '');}

  String get scan_code_join_group {return Intl.message('使用TOKENBUFF App扫码进群', name: 'scan_code_join_group',desc: '');}

  String get transaction_info {return Intl.message('交易信息', name: 'transaction_info',desc: '');}

  String get apply_transfer_authorize {return Intl.message('申请%s转账授权', name: 'apply_transfer_authorize',desc: '');}

  String get authorize_address {return Intl.message('授权地址', name: 'authorize_address',desc: '');}

  String get my_group_nickname {return Intl.message('我的群昵称', name: 'my_group_nickname',desc: '');}

  String get modify_group_nickname {return Intl.message('修改群昵称', name: 'modify_group_nickname',desc: '');}

  String get payment_address {return Intl.message('付款地址', name: 'payment_address',desc: '');}

  String get transfer_out_now {return Intl.message('正在转出', name: 'transfer_out_now',desc: '');}

  String get request_sign {return Intl.message('请求签名', name: 'request_sign',desc: '');}

  String get wallet_address {return Intl.message('钱包地址', name: 'wallet_address',desc: '');}

  String get sign_content {return Intl.message('签名内容', name: 'sign_content',desc: '');}

  String get switch_network {return Intl.message('切换网络', name: 'switch_network',desc: '');}

  String get sure_switch_network {return Intl.message('检测到您已添加%s，是否切换到该网络', name: 'sure_switch_network',desc: '');}

  String get network_not_detected {return Intl.message('未检测到该网络', name: 'network_not_detected',desc: '');}

  String get authorize_number {return Intl.message('授权数量', name: 'authorize_number',desc: '');}

  String get data_detail {return Intl.message('数据详情', name: 'data_detail',desc: '');}

  String get my_dapps {return Intl.message('我的DApps', name: 'my_dapps',desc: '');}

  String get more {return Intl.message('更多', name: 'more',desc: '');}

  String get collect {return Intl.message('收藏', name: 'collect',desc: '');}

  String get none_collect {return Intl.message('暂无收藏', name: 'none_collect',desc: '');}

  String get none_record {return Intl.message('暂无记录', name: 'none_record',desc: '');}

  String get latest_visited {return Intl.message('最近访问', name: 'latest_visited',desc: '');}

  String get history_record {return Intl.message('历史记录', name: 'history_record',desc: '');}

  String get refresh {return Intl.message('刷新', name: 'refresh',desc: '');}

  String get copy_url {return Intl.message('复制链接', name: 'copy_url',desc: '');}

  String get clear_cache {return Intl.message('清除缓存', name: 'clear_cache',desc: '');}

  String get community {return Intl.message('社区', name: 'community',desc: '');}

  String get related_group {return Intl.message('相关群', name: 'related_group',desc: '');}

  String get dapp_service {return Intl.message('DApp服务由%s提供', name: 'dapp_service',desc: '');}

  String get close {return Intl.message('关闭', name: 'close',desc: '');}

  String get copy_failed {return Intl.message('复制失败', name: 'copy_failed',desc: '');}

  String get unlimited {return Intl.message('无限制', name: 'unlimited',desc: '');}

  String get transaction_number {return Intl.message('交易数量', name: 'transaction_number',desc: '');}

  String get paste {return Intl.message('粘贴', name: 'paste',desc: '');}

  String get collected {return Intl.message('已收藏', name: 'collected',desc: '');}

  String get not_collected {return Intl.message('尚未收藏任何内容', name: 'not_collected',desc: '');}

  String get distinguish_case {return Intl.message('输入不正确，请区分大小写', name: 'distinguish_case',desc: '');}

  String get cannot_access {return Intl.message('无法访问', name: 'cannot_access',desc: '');}

  String get please_check_network_resend {return Intl.message('请检查网络并重新发送', name: 'please_check_network_resend',desc: '');}

  String get message_send_failed {return Intl.message('消息发送失败', name: 'message_send_failed',desc: '');}

  String get resend {return Intl.message('重新发送', name: 'resend',desc: '');}

  String get insufficient_gas_fee {return Intl.message('手续费不足', name: 'insufficient_gas_fee',desc: '');}

  String get enter_private_key_or_scan {return Intl.message('输入私钥或扫描二维码，请注意大小写', name: 'enter_private_key_or_scan',desc: '');}

  String get mnemonic {return Intl.message('助记词', name: 'mnemonic',desc: '');}

  String get private_key {return Intl.message('私钥', name: 'private_key',desc: '');}

  String get the_other_side_offline {return Intl.message('对方不在线', name: 'the_other_side_offline',desc: '');}

  String get online {return Intl.message('在线', name: 'online',desc: '');}

  String get offline {return Intl.message('离线', name: 'offline',desc: '');}

  String get group_notice {return Intl.message('群公告', name: 'group_notice',desc: '');}

  String get enter_title {return Intl.message('输入标题', name: 'enter_title',desc: '');}

  String get enter_notice_content {return Intl.message('输入公告内容', name: 'enter_notice_content',desc: '');}

  String get publish_successful {return Intl.message('发布成功', name: 'publish_successful',desc: '');}

  String get sure_want_delete_notice {return Intl.message('确定要删除这条公告吗？', name: 'sure_want_delete_notice',desc: '');}

  String get delete_successful {return Intl.message('删除成功', name: 'delete_successful',desc: '');}

  String get last_login_in_day {return Intl.message('最近登录于%s天前', name: 'last_login_in_day',desc: '');}

  String get last_login_in_hour {return Intl.message('最后上线于%s小时前', name: 'last_login_in_hour',desc: '');}

  String get last_login_in_minute {return Intl.message('%s分钟前在线', name: 'last_login_in_minute',desc: '');}

  String get safe {return Intl.message('安全', name: 'safe',desc: '');}

  String get good_morning {return Intl.message('早上好！', name: 'good_morning',desc: '');}

  String get good_noon {return Intl.message('中午好！', name: 'good_noon',desc: '');}

  String get good_afternoon {return Intl.message('下午好！', name: 'good_afternoon',desc: '');}

  String get good_evening {return Intl.message('晚上好！', name: 'good_evening',desc: '');}

  String get token {return Intl.message('代币', name: 'token',desc: '');}

  String get turnover {return Intl.message('流水', name: 'turnover',desc: '');}

  String get destination {return Intl.message('去向', name: 'destination',desc: '');}

  String get add_nft {return Intl.message('添加NFT', name: 'add_nft',desc: '');}

  String get hot_nft {return Intl.message('热门NFT', name: 'hot_nft',desc: '');}

  String get custom_nft {return Intl.message('自定NFT', name: 'custom_nft',desc: '');}

  String get enter_nft_address {return Intl.message('输入NFT合约', name: 'enter_nft_address',desc: '');}

  String get people {return Intl.message('人', name: 'people',desc: '');}

  String get invite_join_group {return Intl.message('邀请加群', name: 'invite_join_group',desc: '');}

  String get join_the_group_chat {return Intl.message('确认加入群聊', name: 'join_the_group_chat',desc: '');}

  String get join_group_tip {return Intl.message('1，请不要随意授权群内用户发出的Dapp链接，谨防代币授权产生被盗风险\n\n2，请保护好自己的私钥与助记词，不要随意复制或转发给他人', name: 'join_group_tip',desc: '');}

  String get view_all {return Intl.message('查看全部', name: 'view_all',desc: '');}

  String get recent_login {return Intl.message('近期曾上线', name: 'recent_login',desc: '');}

  String get file {return Intl.message('文件', name: 'file',desc: '');}

  String get token_added {return Intl.message('代币已添加', name: 'token_added',desc: '');}

  String get network_error {return Intl.message('网络异常，数据无法显示', name: 'network_error',desc: '');}

  String get private_key_illegal {return Intl.message('无效的私钥', name: 'private_key_illegal',desc: '');}

  String get send_envelope {return Intl.message('发红包', name: 'send_envelope',desc: '');}

  String get fortune_envelope {return Intl.message('拼手气红包', name: 'fortune_envelope',desc: '');}

  String get general_envelope {return Intl.message('普通红包', name: 'general_envelope',desc: '');}

  String get select_currency {return Intl.message('选择币种', name: 'select_currency',desc: '');}

  String get balance2 {return Intl.message('余额', name: 'balance2',desc: '');}

  String get envelope_number {return Intl.message('红包个数', name: 'envelope_number',desc: '');}

  String get digital_envelope {return Intl.message('数字红包', name: 'digital_envelope',desc: '');}

  String get enter_number {return Intl.message('填写个数', name: 'enter_number',desc: '');}

  String get good_luck {return Intl.message('恭喜发财，大吉大利', name: 'good_luck',desc: '');}

  String get insert_money_to_envelope {return Intl.message('塞钱进红包', name: 'insert_money_to_envelope',desc: '');}

  String get master_envelope {return Intl.message('%s的红包', name: 'master_envelope',desc: '');}

  String get open {return Intl.message('开', name: 'open',desc: '');}

  String get envelope_detail {return Intl.message('红包详情', name: 'envelope_detail',desc: '');}

  String get received_total {return Intl.message('共收到', name: 'received_total',desc: '');}

  String get send_total {return Intl.message('共发出', name: 'send_total',desc: '');}

  String get received_envelope {return Intl.message('收到的红包', name: 'received_envelope',desc: '');}

  String get send_out_envelope {return Intl.message('发出的红包', name: 'send_out_envelope',desc: '');}

  String get browser {return Intl.message('浏览器', name: 'browser',desc: '');}

  String get release_sending {return Intl.message('松开发送', name: 'release_sending',desc: '');}

  String get individual_amount {return Intl.message('单个金额', name: 'individual_amount',desc: '');}

  String get compete {return Intl.message('拼', name: 'compete',desc: '');}

  String get received_envelope_count {return Intl.message('收到%s个红包', name: 'received_envelope_count',desc: '');}

  String get send_envelope_count {return Intl.message('发出%s个红包', name: 'send_envelope_count',desc: '');}

  String get already_snatched {return Intl.message('您已经抢过该红包', name: 'already_snatched',desc: '');}

  String get received_count {return Intl.message('已领取 %s/%s，共 %s/%s %s', name: 'received_count',desc: '');}

  String get envelope_receive_finish {return Intl.message('手慢了，红包派完了', name: 'envelope_receive_finish',desc: '');}

  String get insufficient_balance {return Intl.message('余额不足', name: 'insufficient_balance',desc: '');}

  String get received_your_envelope {return Intl.message('%s领取了你的_红包', name: 'received_your_envelope',desc: '');}

  String get received_your_envelope_finish {return Intl.message('%s领取了你的_红包_，你的红包已被领完', name: 'received_your_envelope_finish',desc: '');}

  String get create_envelope {return Intl.message('创建红包', name: 'create_envelope',desc: '');}

  String get receive_envelope {return Intl.message('领取红包', name: 'receive_envelope',desc: '');}

  String get envelope {return Intl.message('红包', name: 'envelope',desc: '');}

  String get apply_join {return Intl.message('申请加入', name: 'apply_join',desc: '');}

  String get apply_join_send {return Intl.message('加入申请已发送，请等待审核', name: 'apply_join_send',desc: '');}

  String get group_admin {return Intl.message('群管理', name: 'group_admin',desc: '');}

  String get open_group_verify {return Intl.message('开启申请加入', name: 'open_group_verify',desc: '');}

  String get group_manager {return Intl.message('群管理员', name: 'group_manager',desc: '');}

  String get group_manager_tip1 {return Intl.message('管理员可协助群主管理群聊，拥有发布群公告，移除群成员等能力。', name: 'group_manager_tip1',desc: '');}

  String get group_manager_tip2 {return Intl.message('只有群主具备设置管理员、解散群聊的能力。', name: 'group_manager_tip2',desc: '');}

  String get group_manager_tip3 {return Intl.message('最多可设置3个管理员。', name: 'group_manager_tip3',desc: '');}

  String get remove {return Intl.message('移除', name: 'remove',desc: '');}

  String get confirm_remove {return Intl.message('确认移除该(%s)管理员?', name: 'confirm_remove',desc: '');}

  String get group_apply_notice {return Intl.message('入群申请通知', name: 'group_apply_notice',desc: '');}

  String get have_group_apply_notice {return Intl.message('您有未读的通知消息', name: 'have_group_apply_notice',desc: '');}

  String get apply_join_to {return Intl.message('申请加入%s', name: 'apply_join_to',desc: '');}

  String get agreed {return Intl.message('已同意', name: 'agreed',desc: '');}

  String get rejected {return Intl.message('已拒绝', name: 'rejected',desc: '');}

  String get agreed_join_to {return Intl.message('是否同意%s进群？', name: 'agreed_join_to',desc: '');}

  String get rejected_join_to {return Intl.message('是否拒绝%s进群？', name: 'rejected_join_to',desc: '');}

  String get group_master {return Intl.message('群主', name: 'group_master',desc: '');}

  String get ban_speak {return Intl.message('禁言', name: 'ban_speak',desc: '');}

  String get you_banned_speak {return Intl.message('您已被禁言', name: 'you_banned_speak',desc: '');}

  String get roger {return Intl.message('知道了', name: 'roger',desc: '');}

  String get sure_send {return Intl.message('确认要发送吗？', name: 'sure_send',desc: '');}

  String get wallet_pay {return Intl.message('钱包支付', name: 'wallet_pay',desc: '');}

  String get envelope_expired_notice {return Intl.message('红包过期通知', name: 'envelope_expired_notice',desc: '');}

  String get amount_refund {return Intl.message('待退还金额', name: 'amount_refund',desc: '');}

  String get refund_reason {return Intl.message('退还原因', name: 'refund_reason',desc: '');}

  String get envelope_has_not_been_claimed {return Intl.message('数字红包超过24小时未被领取', name: 'envelope_has_not_been_claimed',desc: '');}

  String get expiration_time {return Intl.message('过期时间', name: 'expiration_time',desc: '');}

  String get payment_time {return Intl.message('支付时间', name: 'payment_time',desc: '');}

  String get view_detail {return Intl.message('查看详情', name: 'view_detail',desc: '');}

  String get envelope_group_send {return Intl.message('红包-发出群红包', name: 'envelope_group_send',desc: '');}

  String get current_state {return Intl.message('当前状态', name: 'current_state',desc: '');}

  String get envelope_unfinished {return Intl.message('未抢完', name: 'envelope_unfinished',desc: '');}

  String get envelope_finished {return Intl.message('已抢完', name: 'envelope_finished',desc: '');}

  String get envelope_refunded {return Intl.message('已退回', name: 'envelope_refunded',desc: '');}

  String get refund {return Intl.message('退回', name: 'refund',desc: '');}

  String get refund_time {return Intl.message('退款时间', name: 'refund_time',desc: '');}

  String get refund_amount {return Intl.message('退回金额', name: 'refund_amount',desc: '');}

  String get envelope_refund {return Intl.message('数字红包-退款', name: 'envelope_refund',desc: '');}

  String get refund_residue_envelope {return Intl.message('退回未抢完红包', name: 'refund_residue_envelope',desc: '');}

  String get envelope_has_expired {return Intl.message('该红包已过期', name: 'envelope_has_expired',desc: '');}

  String get envelope_has_refunded {return Intl.message('该红包已退回', name: 'envelope_has_refunded',desc: '');}

  String get you {return Intl.message('您', name: 'you',desc: '');}

  String get quote {return Intl.message('引用', name: 'quote',desc: '');}

  String get amount_refunded {return Intl.message('已退还金额', name: 'amount_refunded',desc: '');}

  String get message_not_display {return Intl.message('[该消息类型暂不能显示]', name: 'message_not_display',desc: '');}

  String get multiple {return Intl.message('多选', name: 'multiple',desc: '');}

  String get delete_message_num {return Intl.message('删除%s条消息', name: 'delete_message_num',desc: '');}

  String get confirm_delete_message {return Intl.message('您确定要删除这条消息吗？', name: 'confirm_delete_message',desc: '');}

  String get confirm_delete_messages {return Intl.message('您确定要删除这些消息吗？', name: 'confirm_delete_messages',desc: '');}

  String get simultaneously_delete_message {return Intl.message('同时为%s删除', name: 'simultaneously_delete_message',desc: '');}

  String get simultaneously_delete_messages_members {return Intl.message('同时为其他群成员删除', name: 'simultaneously_delete_messages_members',desc: '');}

  String get simultaneously_delete_messages_all_members {return Intl.message('同时为所有群成员删除', name: 'simultaneously_delete_messages_all_members',desc: '');}

  String get text_length_long {return Intl.message('您输入的文字过长，无法发送', name: 'text_length_long',desc: '');}

  String get no_adding_friends {return Intl.message('群内禁止加好友', name: 'no_adding_friends',desc: '');}

  String get no_adding_friends_tip {return Intl.message('群内禁止加好友已开启，无法在群内添加好友', name: 'no_adding_friends_tip',desc: '');}

  String get confirming_blockchain_data {return Intl.message('正在确认区块链数据..', name: 'confirming_blockchain_data',desc: '');}

  String get contacts_book {return Intl.message('通讯录', name: 'contacts_book',desc: '');}

  String get group_chat {return Intl.message('群聊', name: 'group_chat',desc: '');}

  String get not_save_your_password {return Intl.message('该密码仅做为钱包的安全保护作用，TOKENBUFF不会保存您的密码，请您务必记得并保管好密码！', name: 'not_save_your_password',desc: '');}

  String get security_risks_present {return Intl.message('该手机系统已被破解，存在安全隐患，请谨慎使用。', name: 'security_risks_present',desc: '');}

  String get done {return Intl.message('完成', name: 'done',desc: '');}

  String get clear {return Intl.message('清除', name: 'clear',desc: '');}

  String get setup_auto_clear {return Intl.message('%s设置了%s天内自动清除消息', name: 'setup_auto_clear',desc: '');}

  String get have_call_invitation {return Intl.message('你有一个通话邀请', name: 'have_call_invitation',desc: '');}

  String get current_account_not_support {return Intl.message('当前账号不支持该网络', name: 'current_account_not_support',desc: '');}

  String get current_network_not_support {return Intl.message('当前网络不支持该账号', name: 'current_network_not_support',desc: '');}

  String get please_select_need_network_import {return Intl.message('请选择需要导入的网络', name: 'please_select_need_network_import',desc: '');}

  String get please_select_need_network_export {return Intl.message('请选择需要导出的网络', name: 'please_select_need_network_export',desc: '');}

  String get please_select_main_network {return Intl.message('请选择主网', name: 'please_select_main_network',desc: '');}

  String get have_the_wallet {return Intl.message('已存在该钱包', name: 'have_the_wallet',desc: '');}

  String get you_exit_group {return Intl.message('你已退出该群聊', name: 'you_exit_group',desc: '');}

  String get unable_to_send_messages {return Intl.message('无法在已退出的群聊中发送信息', name: 'unable_to_send_messages',desc: '');}

  String get not_your_friend {return Intl.message('对方不是您的好友', name: 'not_your_friend',desc: '');}

  String get unable_send_messages {return Intl.message('无法发送信息', name: 'unable_send_messages',desc: '');}

  String get have_not_finished_transaction {return Intl.message('您有未完成的交易，请稍待再试', name: 'have_not_finished_transaction',desc: '');}

  String get moments {return Intl.message('朋友圈', name: 'moments',desc: '');}

  String get publish_time {return Intl.message('发表时间', name: 'publish_time',desc: '');}

  String get today {return Intl.message('今天', name: 'today',desc: '');}

  String get publish {return Intl.message('发表', name: 'publish',desc: '');}

  String get thoughts_at_moment {return Intl.message('这一刻的想法...', name: 'thoughts_at_moment',desc: '');}

  String get who_can_view {return Intl.message('谁可以查看', name: 'who_can_view',desc: '');}

  String get public {return Intl.message('公开', name: 'public',desc: '');}

  String get partially_visible {return Intl.message('部分可见', name: 'partially_visible',desc: '');}

  String get private {return Intl.message('私密', name: 'private',desc: '');}

  String get not_show_anyone {return Intl.message('不给谁看', name: 'not_show_anyone',desc: '');}

  String get all_friends_visible {return Intl.message('所有朋友可见', name: 'all_friends_visible',desc: '');}

  String get self_visible {return Intl.message('仅自己可见', name: 'self_visible',desc: '');}

  String get selected_friends_visible {return Intl.message('选中的朋友可见', name: 'selected_friends_visible',desc: '');}

  String get selected_friends_not_visible {return Intl.message('选中的朋友不可见', name: 'selected_friends_not_visible',desc: '');}

  String get select_friends {return Intl.message('选择朋友', name: 'select_friends',desc: '');}

  String get select {return Intl.message('选择', name: 'select',desc: '');}

  String get confirm_delete_moment {return Intl.message('确定要删除这条朋友圈吗？', name: 'confirm_delete_moment',desc: '');}

  String get save_to_album {return Intl.message('保存到相册', name: 'save_to_album',desc: '');}

  String get detail {return Intl.message('详情', name: 'detail',desc: '');}

  String get month {return Intl.message('月', name: 'month',desc: '');}

  String get change_visible {return Intl.message('修改可见范围', name: 'change_visible',desc: '');}

  String get modify {return Intl.message('修改', name: 'modify',desc: '');}

  String get comment {return Intl.message('评论', name: 'comment',desc: '');}

  String get moment_like {return Intl.message('点赞', name: 'moment_like',desc: '');}

  String get send {return Intl.message('发送', name: 'send',desc: '');}

  String get reply {return Intl.message('回复', name: 'reply',desc: '');}

  String get clean {return Intl.message('清空', name: 'clean',desc: '');}

  String get sure_clean_message {return Intl.message('确认要清空消息？', name: 'sure_clean_message',desc: '');}

  String get full_text {return Intl.message('全文', name: 'full_text',desc: '');}

  String get fold {return Intl.message('折叠', name: 'fold',desc: '');}

  String get cannot_post_moments {return Intl.message('不能发表超过2000字的朋友圈', name: 'cannot_post_moments',desc: '');}

  String get exit_edit_confirm {return Intl.message('退出此次编辑？', name: 'exit_edit_confirm',desc: '');}

  String get save_edit_confirm {return Intl.message('保存此次编辑？', name: 'save_edit_confirm',desc: '');}

  String get not_save {return Intl.message('不保存', name: 'not_save',desc: '');}

  String get drag_here_delete {return Intl.message('拖拽到此处删除', name: 'drag_here_delete',desc: '');}

  String get release_to_delete {return Intl.message('松手即可删除', name: 'release_to_delete',desc: '');}

  String get new_msg_count {return Intl.message('%s条新消息', name: 'new_msg_count',desc: '');}

  String get my_collect {return Intl.message('我的收藏', name: 'my_collect',desc: '');}

  String get create_community {return Intl.message('创建社区', name: 'create_community',desc: '');}

  String get community_member {return Intl.message('社区成员', name: 'community_member',desc: '');}

  String get joined {return Intl.message('已加入', name: 'joined',desc: '');}

  String get just { return Intl.message('刚刚', name: 'just', desc: '');}

  String get minute_ago {return Intl.message('%s分钟前', name: 'minute_ago',desc: '');}

  String get hour_ago {return Intl.message('%s小时前', name: 'hour_ago',desc: '');}

  String get day_ago {return Intl.message('%s天前', name: 'day_ago',desc: '');}

  String get community_address_url {return Intl.message('社区地址链接', name: 'community_address_url',desc: '');}

  String get confirm_delete_community {return Intl.message('您确定要删除该社区吗？', name: 'confirm_delete_community',desc: '');}

  String get deleted {return Intl.message('已删除', name: 'deleted',desc: '');}

  String get release {return Intl.message('发布', name: 'release',desc: '');}

  String get click_change_community_cover {return Intl.message('点击更换社区封面', name: 'click_change_community_cover',desc: '');}

  String get input_community_name {return Intl.message('输入社区名称', name: 'input_community_name',desc: '');}

  String get input_community_english_name {return Intl.message('输入社区英文名称（必填）', name: 'input_community_english_name',desc: '');}

  String get input_community_introduction {return Intl.message('请输入社区简介（30字以内）', name: 'input_community_introduction',desc: '');}

  String get group {return Intl.message('群组', name: 'group',desc: '');}

  String get select_group_hint {return Intl.message('选择群组(只能选择该地址创建的群组)', name: 'select_group_hint',desc: '');}

  String get select_group {return Intl.message('选择群组', name: 'select_group',desc: '');}

  String get tag {return Intl.message('标签（最多选择三个）', name: 'tag',desc: '');}

  String get link {return Intl.message('链接', name: 'link',desc: '');}

  String get twitter_link {return Intl.message('例如：www.twitter.com', name: 'twitter_link',desc: '');}

  String get telegram_link {return Intl.message('例如：www.telegram.com', name: 'telegram_link',desc: '');}

  String get discord_link {return Intl.message('例如：www.discord.com', name: 'discord_link',desc: '');}

  String get name_cannot_exceed_8 {return Intl.message('名称不能大于8个字符', name: 'name_cannot_exceed_8',desc: '');}

  String get english_name_cannot_exceed_16 {return Intl.message('英文名称不能大于16个字符', name: 'english_name_cannot_exceed_16',desc: '');}

  String get introduction_cannot_exceed_30 {return Intl.message('简介不能大于30个字符', name: 'introduction_cannot_exceed_30',desc: '');}

  String get please_select_group {return Intl.message('请选择群组', name: 'please_select_group',desc: '');}

  String get least_one_select_tag {return Intl.message('至少选择一个标签', name: 'least_one_select_tag',desc: '');}

  String get create_success {return Intl.message('创建成功', name: 'create_success',desc: '');}

  String get news_message {return Intl.message('讯息', name: 'news_message',desc: '');}

  String get modify_failed_16 {return Intl.message('修改失败，不能大于16个字符', name: 'modify_failed_16',desc: '');}

  String get monday {return Intl.message('周一', name: 'monday',desc: '');}

  String get tuesday {return Intl.message('周二', name: 'tuesday',desc: '');}

  String get wednesday {return Intl.message('周三', name: 'wednesday',desc: '');}

  String get thursday {return Intl.message('周四', name: 'thursday',desc: '');}

  String get friday {return Intl.message('周五', name: 'friday',desc: '');}

  String get saturday {return Intl.message('周六', name: 'saturday',desc: '');}

  String get sunday {return Intl.message('周日', name: 'sunday',desc: '');}

  String get i_got_it {return Intl.message('我知道了', name: 'i_got_it',desc: '');}

  String get backup_mnemonic_to_safe { return Intl.message('您的钱包暂未备份，丢失后将无法找回', name: 'backup_mnemonic_to_safe', desc: ''); }

  String get immediately_backup {return Intl.message('立即备份', name: 'immediately_backup',desc: '');}

  String get home {return Intl.message('首页', name: 'home',desc: '');}

  String get find {return Intl.message('发现', name: 'find',desc: '');}

  String get more_content_for_your {return Intl.message('更多内容 等你发现', name: 'more_content_for_your',desc: '');}

  String get total_asset_valuation {return Intl.message('总资产估值', name: 'total_asset_valuation',desc: '');}

  String get hot_news {return Intl.message('热点快讯', name: 'hot_news',desc: '');}

  String get news {return Intl.message('快讯', name: 'news',desc: '');}

  String get cooperative_merchants {return Intl.message('合作商家', name: 'cooperative_merchants',desc: '');}

  String get cancel_topping {return Intl.message('取消置顶', name: 'cancel_topping',desc: '');}

  String get web3_only_enter {return Intl.message('Web3 入口，一个就够了', name: 'web3_only_enter',desc: '');}

  String get wallet_transaction_nft {return Intl.message('钱包 · 社交 · NFT · DEFI · DAPP', name: 'wallet_transaction_nft',desc: '');}

  String get manage {return Intl.message('管理', name: 'manage',desc: '');}

  String get address_book {return Intl.message('地址簿', name: 'address_book',desc: '');}

  String get transfer_number {return Intl.message('转账数量', name: 'transfer_number',desc: '');}

  String get usable {return Intl.message('可用', name: 'usable',desc: '');}

  String get no_address {return Intl.message('暂无地址', name: 'no_address',desc: '');}

  String get add_address {return Intl.message('添加地址', name: 'add_address',desc: '');}

  String get add_address_transfer {return Intl.message('添加常用地址，转账更方便', name: 'add_address_transfer',desc: '');}

  String get web3_wallet {return Intl.message('Web3钱包', name: 'web3_wallet',desc: '');}

  String get input_name_20 {return Intl.message('请输入名称，最多 20 个字符', name: 'input_name_20',desc: '');}

  String get receive {return Intl.message('接收', name: 'receive',desc: '');}

  String get record_following_mnemonic  {return Intl.message('请记录下方助记词', name: 'record_following_mnemonic',desc: '');}

  String get verify_the_mnemonic  {return Intl.message('请按顺序验证助记词', name: 'verify_the_mnemonic',desc: '');}

  String get the_one  {return Intl.message('第%s个', name: 'the_one',desc: '');}

  String get current_network{return Intl.message('当前网络', name: 'current_network',desc: '');}

  String get add_wallet {return Intl.message('添加钱包', name: 'add_wallet',desc: '');}

  String get account_detail {return Intl.message('账户详情', name: 'account_detail',desc: '');}

  String get change_avatar {return Intl.message('更改头像', name: 'change_avatar',desc: '');}

  String get view_private_key {return Intl.message('查看私钥', name: 'view_private_key',desc: '');}

  String get view_mnemonic {return Intl.message('查看助记词', name: 'view_mnemonic',desc: '');}

  String get not_backed_up {return Intl.message('未备份', name: 'not_backed_up',desc: '');}

  String get face_fingerprint {return Intl.message('面容/指纹识别', name: 'face_fingerprint',desc: '');}

  String get sent_soon {return Intl.message('即将发送', name: 'sent_soon',desc: '');}

  String get send_address {return Intl.message('发送地址', name: 'send_address',desc: '');}

  String get apply_transfer_success {return Intl.message('申请转账成功', name: 'apply_transfer_success',desc: '');}

  String get waiting_transfer_confirm {return Intl.message('正在等待区块确认，你可以到订单页查看详情', name: 'waiting_transfer_confirm',desc: '');}

  String get scan_qrcode {return Intl.message('扫描二维码', name: 'scan_qrcode',desc: '');}

  String get auto_scan_qrcode {return Intl.message('将二维码放入框内，即可自动扫描', name: 'auto_scan_qrcode',desc: '');}

  String get password_error_count {return Intl.message('密码错误，您还有 %s 次机会', name: 'password_error_count',desc: '');}

  String get password_error_count_max {return Intl.message('密码错误次数已达上限，请 %s 后重试', name: 'password_error_count_max',desc: '');}

  String get hour {return Intl.message('小时', name: 'hour_ago',desc: '');}

  String get minute {return Intl.message('分钟', name: 'hour_ago',desc: '');}

  String get important_note {return Intl.message('重要提示', name: 'important_note',desc: '');}

  String get system_avatar {return Intl.message('精选头像', name: 'system_avatar',desc: '');}

  String get select_friend {return Intl.message('选择好友', name: 'select_friend',desc: '');}

  String get no_back_up {return Intl.message('未备份', name: 'no_back_up',desc: '');}

  String get update_account_info {return Intl.message('修改资料', name: 'update_account_info',desc: '');}
  String get dapp_last_brow {return Intl.message('最近访问', name: 'dapp_last_brow',desc: '');}
  String get dapp_collect {return Intl.message('收藏', name: 'dapp_collect',desc: '');}
  String get dapp_recommend {return Intl.message('推荐', name: 'dapp_recommend',desc: '');}
  String get switching_identities {return Intl.message('切换身份', name: 'switching_identities',desc: '');}
  String get cross_chain {return Intl.message('跨链', name: 'cross_chain',desc: '');}
  String get auth_check {return Intl.message('授信检查', name: 'auth_check',desc: '');}
  String get payment_party {return Intl.message('发送方', name: 'payment_party',desc: '');}
  String get receiver {return Intl.message('接收方', name: 'receiver',desc: '');}
  String get payment_network {return Intl.message('收款网络', name: 'payment_network',desc: '');}
  String get social_contact {return Intl.message('社交', name: 'social_contact',desc: '');}
  String get invite_you_join {return Intl.message('邀请你加入', name: 'invite_you_join',desc: '');}
  String get save_as_image {return Intl.message('保存图片', name: 'save_as_image',desc: '');}
  String get qr_code_add_friend {return Intl.message('使用TOKENBUFF扫描二维码，加我为好友', name: 'qr_code_add_friend',desc: '');}
  String get copy_address {return Intl.message('复制地址', name: 'copy_address',desc: '');}
  String get device_not_support_biometrics {return Intl.message('设备不支持生物识别', name: 'device_not_support_biometrics',desc: '');}
  String get qrcode_join_group {return Intl.message('使用TOKENBUFF扫描二维码，加入群聊', name: 'qrcode_join_group',desc: '');}
  String get use_mnemonic_or_private_import {return Intl.message('使用助记词或私钥导入', name: 'use_mnemonic_or_private_import',desc: '');}
  String get max_create_wallet {return Intl.message('单次最高创建10个钱包', name: 'max_create_wallet',desc: '');}
  String get group_image_head {return Intl.message('群头像', name: 'group_image_head',desc: '');}
  String get feed_back {return Intl.message('问题反馈', name: 'feed_back',desc: '');}
  String get tokenbuff_email {return Intl.message('官方邮箱', name: 'tokenbuff_email',desc: '');}
  String get qr_down_app {return Intl.message('扫码下载APP', name: 'qr_down_app',desc: '');}
  String get on_chain_assets {return Intl.message('链上资产', name: 'on_chain_assets',desc: '');}
  String get q_title {return Intl.message('标题', name: 'q_title',desc: '');}
  String get problem_description {return Intl.message('问题描述', name: 'problem_description',desc: '');}
  String get enter_problem_description {return Intl.message('请输入问题详细描述', name: 'enter_problem_description',desc: '');}
  String get upload_pictures {return Intl.message('上传图片', name: 'upload_pictures',desc: '');}
  String get limit_1_20 {return Intl.message('标题限制1-20个字符', name: 'limit_1_20',desc: '');}

  String get feedback_record {return Intl.message('反馈记录', name: 'feedback_record',desc: '');}
  String get evm_network {return Intl.message('EVM网络', name: 'evm_network',desc: '');}
  String get bill {return Intl.message('账单', name: 'bill',desc: '');}
  String get mainnet {return Intl.message('主网', name: 'mainnet',desc: '');}
  String get node {return Intl.message('节点', name: 'node',desc: '');}
  String get no_chain_assets {return Intl.message('没有查询到您的链上资产', name: 'no_chain_assets',desc: '');}
  String get sort_rank {return Intl.message('筛选和排序', name: 'sort_rank',desc: '');}
  String get hide_min_coin {return Intl.message('隐藏小额代币', name: 'hide_min_coin',desc: '');}
  String get sort {return Intl.message('排序', name: 'sort',desc: '');}
  String get price_high_low {return Intl.message('价值：高到低', name: 'price_high_low',desc: '');}
  String get sort_time {return Intl.message('按添加时间', name: 'sort_time',desc: '');}
  String get one_web3_app {return Intl.message('Web3，一个应用就够了', name: 'one_web3_app',desc: '');}
  String get can_query_web3 {return Intl.message('您可以探索区块链加密钱包了', name: 'can_query_web3',desc: '');}
  String get query_web3 {return Intl.message('开始探索', name: 'query_web3',desc: '');}
  String get invite_you_down {return Intl.message('邀请您下载', name: 'invite_you_down',desc: '');}
  String get scan_up_code {return Intl.message('扫描以上二维码', name: 'scan_up_code',desc: '');}
  String get trans_for_me {return Intl.message('转账给我', name: 'trans_for_me',desc: '');}
  String get now_network_no_coin {return Intl.message('当前在该网络没有添加代币', name: 'now_network_no_coin',desc: '');}
  String get please_select_coin {return Intl.message('选择代币', name: 'please_select_coin',desc: '');}
  String get chat_group_meet {return Intl.message('发起会议', name: 'chat_group_meet',desc: '');}
  String get soon {return Intl.message('内测中，敬请期待', name: 'soon',desc: '');}
  String get observe_cant_use_chat {return Intl.message('观察钱包无法访问社交程序', name: 'observe_cant_use_chat',desc: '');}
  String get observe_cant_use_dapp {return Intl.message('观察钱包无法访问DApp', name: 'observe_cant_use_dapp',desc: '');}
  String get only_manage_options {return Intl.message('仅管理员可修改', name: 'only_manage_options',desc: '');}
  String get main_coin_no_apply {return Intl.message('当前不支持发送主币', name: 'main_coin_no_apply',desc: '');}




}

//Locale代理类
class LanguageLocalizationsDelegate extends LocalizationsDelegate<LanguageLocalizations> {
  const LanguageLocalizationsDelegate();

  //是否支持某个Local
  @override
  bool isSupported(Locale locale) => ['en', 'zh', 'ja', 'ko', 'nl', 'fr', 'id', 'vi', 'ms'].contains(locale.languageCode);

  // Flutter会调用此类加载相应的Locale资源类
  @override
  Future<LanguageLocalizations> load(Locale locale) {
    //3
    return  LanguageLocalizations.load(locale);
  }

  // 当Localizations Widget重新build时，是否调用load重新加载Locale资源.
  @override
  bool shouldReload(LanguageLocalizationsDelegate old) => false;
}