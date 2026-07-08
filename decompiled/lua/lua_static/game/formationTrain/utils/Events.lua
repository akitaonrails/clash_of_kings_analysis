-- @Author: yanwei
-- @Date:   2019-12-30 14:04:47
-- @Last Modified by:   haoyanwei
-- @Last Modified time: 2020-12-29 17:37:52
-- lua传递消息的枚举
Events = {
	Test = 'Test',
	FTPositionItemSelect = 'FTPositionItemSelect',--选中某一个阵法
	FTMainShowBottom = 'FTMainShowBottom',--主界面显示某一个底
	FTMainSelectPage = 'FTMainSelectPage',--选择某个阵法页
	FTMainPositionShow = 'FTMainPositionShow', --生效位置
	FTListItemSelect = 'FTListItemSelect',--选中阵法列表中某一个
	FTChangeItemSelect = 'FTChangeItemSelect', --选中阵法变换列表中某一个
	FTBagItemSelect = 'FTBagItemSelect', --选中阵法变换列表中某一个
	FTBagSuitDetailSelect = 'FTBagSuitDetailSelect', --背包套装中的展开
	FTBattleItemSelect = 'FTBattleItemSelect', --出征阵法页选择
	FTAuctionPutOnItemSelect = 'FTAuctionPutOnItemSelect', --上架拍卖品cell选择
	FTAutoBreakSelectOpen = 'FTAutoBreakSelectOpen',--展开
	FormationTrainMailRedPoint = 'FormationTrainMailRedPoint', --邮件红点
	FormationTrainPoolSelect = 'FormationTrainPoolSelect', --奖池选择
	FTNewLevelUpDone = 'FTNewLevelUpDone', --升级完成
	FTNewViewSwitchIdx = 'FTNewViewSwitchIdx', --切换界面
	FTNewLuckCloseReward = 'FTNewLuckCloseReward', --关闭奖励抽卡

	FormationTrainBag = 'formationTrain.bag', --阵法背包消息
	FormationTrainChange = 'FormationTrainChange', --改变阵法球
	FormationTrainUpgrage = 'FormationTrainUpgrage', --阵法升级
	FormationTrainMerge = 'FormationTrainMerge', --阵法合成
	FormationTrainChoose = 'FormationTrainChoose',--选择合成阵法
	FormationTrainChangeName = 'FormationTrainChangeName',--修改阵法页名字
	FormationTrainNewPage = 'FormationTrainNewPage',--解锁新的阵法页
	FormationTrainBreak = 'FormationTrainBreak',--分解
	FormationTrainBreakBatch = 'FormationTrainBreakBatch',--批量分解
	FormationTrainLockBatch = 'FormationTrainLockBatch',--批量锁定
	FormationTrainLock = 'FormationTrainLock',--锁定/解锁
	FormationTrainDraw = 'FormationTrainDraw',--抽卡
	FormationTrainDefence = 'FormationTrainDefence',--设置守军阵法页
	FormationTrainReset = 'FormationTrainReset',--重置阵法
	FormationTrainAutoBreak = 'FormationTrainAutoBreak', --自动分解
	FormationTrainExchange = 'FormationTrainExchange', --抽卡积分奖励
	FormationTrainPool = 'FormationTrainPool', --抽卡卡池
	FormationTrainCollect = 'FormationTrainCollect', --收藏

	FTAuctionAuctionAll = 'FTAuctionAuctionAll',--竞购列表
	FTAuctionCollect = 'FTAuctionCollect',--收藏
	FTAuctionPriceRecord = 'FTAuctionPriceRecord', --出价记录
	FTAuctionAuction = 'FTAuctionAuction', --竞购某个商品
	FTAuctionBuy = 'FTAuctionBuy', --一口价某个商品
	FTAuctionOwnSell = 'FTAuctionOwnSell', --我的出售
	FTAuctionUnlockSell = 'FTAuctionUnlockSell', --解锁上架的格子
	FTAuctionOff = 'FTAuctionOff', --下架
	FTAuctionPutOn = 'FTAuctionPutOn', --上架
	FTAuctionGetPutOnInfo = 'FTAuctionGetPutOnInfo', --获取上架信息
	FTAuctionOwnSellRecord = 'FTAuctionOwnSellRecord', --我的贸易记录
	FTAuctionOwnAuction = 'FTAuctionOwnAuction', --我的竞标列表
	FTAuctionOwnAuctionRecord = 'FTAuctionOwnAuctionRecord', --我的竞拍战绩
	FTAuctionRefreshItem = 'FTAuctionRefreshItem',--刷新单个商品信息
	FTAuctionMails = 'FTAuctionMails', --邮件列表
	FTAuctionMailRead = 'FTAuctionMailRead', --读邮件
	FTAuctionMailReward = 'FTAuctionMailReward', --邮件领奖
	FTAuctionMailAllReward = 'FTAuctionMailAllReward', --邮件一键领奖
	FTAuctionMailAllDelete = 'FTAuctionMailAllDelete', --邮件删除
	FTAuctionOwnSellRedPoint = 'FTAuctionOwnSellRedPoint', --我的出售上的红点
	FTAuctionQuickBuy = 'FTAuctionQuickBuy', --自动扫货  一键购买
	FTAuctionQuickAuction = 'FTAuctionQuickAuction', --自动扫货  一键竞拍
	FTAuctionJumpAuctionAll = 'FTAuctionJumpAuctionAll', --跳转阵法拍卖行all中的页签

	--装备属性转移
	EquipmentDMSelectCell = 'EquipmentDMSelectCell', --点击选择界面cell

	-- 白金币转盘
	LuckyPlatinumData = 'LuckyPlatinumData', -- 转盘信息
	LuckyPlatinumLottery = 'LuckyPlatinumLottery', -- 转动转盘
	LuckyPlatinumChange = 'LuckyPlatinumChange', -- 道具兑换
	LuckyPlatinumLotteryInfoArray = 'LuckyPlatinumLotteryInfoArray', -- 弹幕推送
	LuckyPlatinumTotal = 'LuckyPlatinumTotal', -- 奖池数量
	LuckyPlatinumFinalLog = 'LuckyPlatinumFinalLog', -- 大奖弹幕
	LuckyPlatinumCheckOpen = 'LuckyPlatinumCheckOpen', -- 检查入口

	--成就
	AchievementMedalUnLocking = 'AchievementMedalUnLocking', -- 解锁印记位置
	AchievementClickChangeCell = 'AchievementClickChangeCell', -- 更换印记选择
	AchievementMedalSave = 'AchievementMedalSave', -- 更换印记

	-- 英雄信物
	HeroBadgeOnBadgeList = "HeroBadgeOnBadgeList", -- 信物列表
	HeroBadgeOnPutOn = "HeroBadgeOnPutOn", -- 信物穿戴
	HeroBadgeOnPutOff = "HeroBadgeOnPutOff", -- 信物卸载
	HeroBadgeOnUpgrade = "HeroBadgeOnUpgrade", -- 信物升级
	HeroBadgeOnAdvance = "HeroBadgeOnAdvance", -- 信物进阶
	HeroBadgeOnUpStar = "HeroBadgeOnUpStar", -- 信物升星
	HeroBadgeOnLock = "HeroBadgeOnLock", -- 信物锁定/解锁
	HeroBadgeOnBreak = "HeroBadgeOnBreak", -- 信物分解
	HeroBadgeOnGetPoolInfo = 'HeroBadgeOnGetPoolInfo', -- 信物奖池信息
	HeroBadgeOnDraw = 'HeroBadgeOnDraw', -- 信物抽奖
	HeroBadgeOnInfo = 'HeroBadgeOnInfo', -- 信物更新消息推送
	HeroBadgeOnUpgradeAtt = 'HeroBadgeOnUpgradeAtt', -- 属性升级
	HeroBadgeOnAdd = 'HeroBadgeOnAdd', -- 信物添加
	HeroBadgeOnReforge = 'HeroBadgeOnReforge', -- 属性重塑
	HeroBadgeOnReforgeSave = 'HeroBadgeOnReforgeSave', -- 属性重塑保存
	HeroBadgeOnAdvanceItems = 'HeroBadgeOnAdvanceItems', -- 信物进阶材料

	HeroBadgeSelectUpItem = 'HeroBadgeSelectUpItem', -- 点击英雄信物升级界面Item
	HeroBadgeMountSelectItem = 'HeroBadgeMountSelectItem', -- 信物镶嵌界面选择Item
	HeroBadgeSelectBagItem = 'HeroBadgeSelectBagItem',  -- 点击英雄信物背包界面Item
	HeroBadgeOperateBadge = 'HeroBadgeOperateBadge',  -- 是否修改过信物
	HeroBadgeUpgradeAtt = 'HeroBadgeUpgradeAtt', -- 是否升级过属性
	HeroBadgeSelectReforgeItem = 'HeroBadgeSelectReforgeItem',  -- 点击英雄信物重塑界面Item
	-- 信物之魂
	HeroBadgeGemOnInfo = "HeroBadgeGemOnInfo", -- 信物之魂背包
	HeroBadgeGemOnAddStove = "HeroBadgeGemOnAddStove", -- 加入炉子
	HeroBadgeGemOnBack = "HeroBadgeGemOnBack", -- 退阶
	HeroBadgeGemOnRefine = "HeroBadgeGemOnRefine", -- 淬炼

	FTSelectInProsOpen = 'FTSelectInProsOpen', --阵法锦盒选择属性打开
	FTSelectInProsSelect= 'FTSelectInProsSelect', --阵法锦盒选择属性选择

	-- BP活动
	BPActivityOnData = 'BPActivityOnData', --主界面数据
	BPActivityOnReceive = 'BPActivityOnReceive', --领取某个奖励
	BPActivityOnAllReceive = 'BPActivityOnAllReceive', --一键领取

	-- 装备特殊改造
	EquipRetrofitOnRetrofit = 'EquipRetrofitOnRetrofit', --锻造特殊改造
	EquipRetrofitOnUpgradeAttribute = 'EquipRetrofitOnUpgradeAttribute', --锻造特殊改造————升级属性槽
	EquipRetrofitOnAttributeChange = 'EquipRetrofitOnAttributeChange', --锻造特殊改造————属性槽更改属性
	EquipRetrofitOnSuitChange = 'EquipRetrofitOnSuitChange', --锻造特殊改造————镶嵌套装宝石
	EquipRetrofitClickItem = 'EquipRetrofitClickItem', --点击添加
	EquipRetrofitSelectItem = 'EquipRetrofitSelectItem', --选择item
	EquipRetrofitChangeItemNum = 'EquipRetrofitChangeItemNum', --改变item数量
	EquipRetrofitSelectAttribute = 'EquipRetrofitSelectAttribute', --更换属性
	EquipRetrofitSuitsChangeClickStoneItem = 'EquipRetrofitSuitsChangeClickStoneItem',--宝石选择界面点击宝石
	EquipRetrofitSuitsChangeSelectStoneItem = 'EquipRetrofitSuitsChangeSelectStoneItem',--宝石选择界面剪辑安装

	-- Dungeon
	DungeonSoldierSelect = 'RungeonSoldierSelect', -- 更换兵种
	DungeonOnInfo = 'DungeonOnInfo', -- pve关卡信息
	DungeonOnFight = 'DungeonOnFight', -- pve战斗结果

	GrowthFundNotice = "GrowthFundNotice",	--新版成长基金通知
	-- 圣器
	RelicOnGetRelicList = 'RelicOnGetRelicList', --圣器列表
	RelicOnGetLuckInfo = 'RelicOnGetLuckInfo', --奖池信息
	RelicOnLuckDaw = 'RelicOnLuckDaw', --抽取圣器
	RelicOnLocking = 'RelicOnLocking', --抽卡锁定
	RelicOnExchangeRelic = 'RelicOnExchangeRelic', --积分兑换
	RelicOnUnlockSlotPos = 'RelicOnUnlockSlotPos', --解锁槽位
	RelicOnConsecrate = 'RelicOnConsecrate', --安装圣器
	RelicOnUnconsecrate = 'RelicOnUnconsecrate', --卸载圣器
	RelicOnUpLevelRelic = 'RelicOnUpLevelRelic', --圣器升级
	RelicOnPushRelicTasks = 'RelicOnPushRelicTasks', --推送圣器完成任务
	RelicScoreSelect = 'RelicScoreSelect', -- 抽卡积分宝箱选择
	RelicChangeRelic = 'RelicChangeRelic', -- relicObj修改
	RelicSelUseChangeItem = 'RelicSelUseChangeItem', -- 更换信物

	-- Activity News
	ActivityNewsCheckRed = 'ActivityNewsCheckRed', -- 每日新闻检查小红点

	-- 领主任务
	LordTaskClickCheck = 'LordTaskClickCheck', --点击主城隐藏显示
	LordTaskOnData = 'LordTaskOnData', --任务
	LordTaskOnRewardTask = 'LordTaskOnRewardTask', --任务领奖
	LordTaskOnRewardProcess = 'LordTaskOnRewardProcess', --阶段奖励
	LordTaskOnChangeTask = 'LordTaskOnChangeTask', --任务进度改变
	LordTaskClickTask = 'LordTaskClickTask', --点击任务

	-- 大富翁
	MonopolyOnData = 'MonopolyOnData', --大富翁数据
	MonopolyOnPlayDice = 'MonopolyOnPlayDice', --掷骰子
	MonopolyOnReceiveTask = 'MonopolyOnReceiveTask', --任务奖励
	MonopolyOnReceive = 'MonopolyOnReceive', --领取进度宝箱
	MonopolyOnRefresh = 'MonopolyOnRefresh', --刷新倍率
	MonopolyOnTaskData = "MonopolyOnTaskData", --任务数据
	MonopolyUpdateStroreItem = 'MonopolyUpdateStroreItem', --刷新商店道具
	MonopolyPushTask = 'MonopolyPushTask', --推送任务

	-- mail_extra
	MailExtraClickArmysItem = 'MailExtraClickArmysItam', --点击armyitem
	MailExtraGetExtraInfo = 'MailExtraGetExtraInfo', --获取到邮件特殊信息
	MailExtraGetExtraSnapshotInfo = 'MailExtraGetExtraSnapshotInfo', --获取到邮件特殊快照信息
	-- 新手boss
	TutorialBossOnData = 'TutorialBossOnData', -- 新手boss数据
	TutorialBossOnPushData = 'TutorialBossOnPushData', -- 推送新手boss数据
	-- 敦煌龙
	DunhuangBossOnData = 'DunhuangBossOnData', -- 敦煌龙

	-- 亚特兰蒂斯活动
	ThemeGuideOnPower = 'ThemeGuideOnPower', --战力
	ThemeGuideFightOnInfoEvent = 'ThemeGuideFightOnInfoEvent', --事件触发

	--年夜饭
	NewYearDinnerOnData = 'NewYearDinnerOnData', --年夜饭数据
	NewYearDinnerOnReceiveBox = 'NewYearDinnerOnReceiveBox', --进度奖励
	NewYearDinnerUpdateDonateScore = 'NewYearDinnerUpdateDonateScore', --刷新捐赠积分
	NewYearDinnerOnDonate = 'NewYearDinnerOnDonate', --捐献
	NewYearDinnerOnEatDinner = 'NewYearDinnerOnEatDinner', --吃年夜饭
	
	--新附魔事件
	OnFumoDataBack = "OnFumoDataBack", -- 附魔页面返回数据触发事件
	OnSkinRebornDataBack = "OnSkinRebornDataBack", -- 新附魔自动分解皮肤
	OnSkinEffectNewBack = "OnSkinEffectNewBack", -- 新附魔的效果号
	OnSkinEnchantNewBack = "OnSkinEnchantNewBack", -- 新附魔升级
	OnSkinOneKeyEnchantNewBack = "OnSkinOneKeyEnchantNewBack", -- 新一键附魔升级

	--战力验证事件
	OnCPVMarchBegin = "OnMarchBegin",	-- 行军
	OnCPVSelectMonster = "OnCPVSelectMonster",	--重选了怪物
	OnCPVSelectMonsterConfirm = "OnCPVSelectMonsterConfirm",	--重选怪物确认
	OnCPVMarchDataBack = "OnCPVMarchDataBack",	-- 出征返回
	OnCPVPageDataBack = "OnCPVPageDataBack",	-- 战力页面数据
	OnCPVBattleViewSave = "OnCPVBattleViewSave", --出征页面保存

	--阿卡姆炼金实验工厂
	OnAreaUnLock           = "OnAreaUnLock",           --区域解锁
	OnRoomUnLock           = "OnRoomUnLock",           --房间解锁
	OnFacilityUnlock       = "OnFacilityUnlock",       --设施解锁
	ReqUpdateAreaEffect    = "ReqUpdateAreaEffect",    --请求并更新区域的作用号
	UpdateAreaEffect       = "UpdateAreaEffect",       --更新区域的作用号
	OnClosePrevRoomMapView = "OnClosePrevRoomMapView", --关闭上一次打开的房间地图
	OnRoomUpgrade          = "OnRoomUpgrade",          -- 房间升级
	OnFacilityClick        = "OnFacilityClick",        --点击设施
	OnEnterRoomMapBefore   = "OnEnterRoomMapBefore",   --进入房间地图之前
	OnUnlockRoomMapAfter   = "OnUnlockRoomMapAfter", -- 解锁房间之后
	OnFacilityUpdateStatusChange        = "OnFacilityUpdateStatusChange",        --设施升级状态改变
	OnReDrawRoomMap        = "OnReDrawRoomMap", --房间地图重绘

	ReqUpdateAreaEffectWitchCallback    = "ReqUpdateAreaEffectWitchCallback",    --请求并更新区域的作用号

	OnRoomLevelMax        = "OnRoomLevelMax",        --设施达到最高级
}
