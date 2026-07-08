
-- print("game.utility.gameConst2+++")
actId_ShaLuZhiWang = "57312" --杀戮之王
actId_MakeDumplings = "57335" --做饺子
actId_CnYearMonster = "57334" --春节打怪
actId_MakeCakesOnWomensDay = "57343" --女神节做蛋糕

MSG_CAKE_STORE_CELL_TOUCH_CHANGED="MSG_CAKE_STORE_CELL_TOUCH_CHANGED"
MSG_FESTIVAL_ACTIVITIES_CELL_TOUCHED="MSG_FESTIVAL_ACTIVITIES_CELL_TOUCHED"
MSG_FIND_NO_RESULT="showFindNoResoult"
MSG_MAKE_XXX_REQ_HELP="ItemGetMethodView.MakeXXX.ReqHelp"
Chat_Key_reqHelpMakexxx="reqHelpMakexxx"

gtblGoodsId = {
	chongshengshi="214432", --重生道具
	fakeCake="214740",
	fakePilaf="215316" 
}

gtblTimeoutKey = {
	diaDisctNewItem="diamond_discount_new_item_notice_key", 
	makeXXXReqHelp="MoonCake_lastReqHelpTime"
}

gtblAnalyticId = {
	MarketGlobal = "market_global", --GOOGLE
	AppStore = "AppStore", --IOS
	TStore = "tstore", 
	NStore = "nstore",
	Amazon = "amazon"
}

gtblGoType = {
	integrateMainView_MonthCard=999
}

--背包道具类型
ToolItemType={
	Sundries_tType = 0,        --0  杂物道具
	March_tType  = 1,          --1  队列道具
	Speed_tType = 2,           --2  加速道具
	Buff_tType  = 3,           --3  作用效果道具
	State_tTpye  = 4,          --4  状态效果道具
	LiBao_tType = 5,           --5  礼包
	AutoChange_tType = 6,      --6  自动生成道具
	EquipMaterial_tType = 7,   --7  装备材料
	ProductSoldier_tType = 8,  --8  加兵道具
	DragonGlass_tType = 9,     --9  龙晶道具
	Flower_tType = 10,         --10  鲜花道具
	Resource_tType = 11,       --11  资源点道具
	Monster_tType = 12,        --12  怪物道具
	Exchange_tType = 13,       --13  物品兑换道具
	Dragon_Glass_tType = 14,   --14  龙晶道具
	GoldPacket_tType = 15,     --15  金币红包道具
	PlaceMonster_tType = 16,   --16  放置怪物
	Fill_tType = 17,           --17  填充道具
	CommonEquip_tType = 18,    --18  万能装备道具
	Knight_tType = 19,         --19  骑士徽章
	Gift_tType = 20,           --20  互送道具
	SpEffect_tType = 21,       --21  特效道具
	PopUp_tType = 22,          --22  使用弹出界面
	DoubleValue_tType = 23,    --23  双重效果道具
	LiBaoBuff_tType = 24,      --24  礼包增益道具
	DragonTool_tType = 32,     --32  龙道具
	DragonSkill_tType = 40,    --40  龙技能道具
	Glory6Strengthen_tType = 71, --71 强化经验道具
	AlchemyMap_tType = 72, --72 炼金图纸
	DragonExp_tType = 9543,    --TODO 龙经验道具，该道具不可使用，龙技能升级可时使用
}

-- 虚空之门坐标
VoidBattlefieldPoint = {pointX = 601, pointY = 605}
--图片保存本地的消息通知
SAVE_IMAGE_TO_ALBUM_RES = "saveImageToAlbumResult"
--渠道catappult平台包标识文件
CATAPPULT_PLATFORM_CONFIG_FILE = 'catappult_platform.ini'
--悬浮聊天获取道新消息通知
SMALLCHAT_NEW_MESSAGE = "smallChatNewMessage"


-- 兵种背景配置
BACKGROUND_CONFIG = {
	[0] = {
		-- 旗帜背景
		["flag_bg"] = "glory6-flag1.png", 
		-- 圆形背景
		["icon_bg_1"] = "",	
		-- 圆形发光			  
		["icon_bg_2"] = "",				  
	},
	[1] = {
		["flag_bg"] = "arms_DB_1.png",
		["icon_bg_1"] = "",
		["icon_bg_2"] = "",
	},
	[2] = {
		["flag_bg"] = "arms_DB_2.png",
		["icon_bg_1"] = "",
		["icon_bg_2"] = "",
	},
	[3] = {
		["flag_bg"] = "arms_DB_3.png",
		["icon_bg_1"] = "BG_jinengkuang_lan.png",
		["icon_bg_2"] = "arms_GQ_3.png",
	},
	[4] = {
		["flag_bg"] = "arms_DB_4.png",
		["icon_bg_1"] = "BG_jinengkuang_zi.png",
		["icon_bg_2"] = "arms_GQ_4.png",
	},
	[5] = {
		["flag_bg"] = "arms_DB_5.png",
		["icon_bg_1"] = "BG_jinengkuang_cheng.png",
		["icon_bg_2"] = "arms_GQ_5.png",
	},
	[6] = {
		["flag_bg"] = "arms_DB_6.png",
		["icon_bg_1"] = "BG_jinengkuang_jin.png",
		["icon_bg_2"] = "arms_GQ_6.png",
	},
}

WorldBossType = 
{
	WorldBossType_Normal = 1,
    WorldBossType_Big = 2,
    WorldBossType_Snow = 3,
    WorldBossType_Npc = 4,
    
    WorldBossType_Normal_Low = 5,
    WorldBossType_Normal_Mid = 6,
    WorldBossType_Normal_High = 7,
    WorldBossType_Big_Low = 8,
    WorldBossType_Big_Mid = 9,
    WorldBossType_Big_High = 10,
    WorldBossType_IceDragon_Low= 11,
    WorldBossType_IceDragon_Mid = 12,
    WorldBossType_IceDragon_High = 13,
    WorldBossType_NEWEXCEPDITION = 15,
    WorldBossType_NEWNORMAL = 16,
    WorldBossType_NEWELITE = 17,
    WorldBossType_ShadowDragon = 18,
    WorldBossType_Monet = 19,
    WorldBossType_NEWELITE2 = 20,
	WorldBossType_Vampire = 21,		-- 暗影之主活动Boss

    WorldBossType_World_Cup_Ice_Dragon = 22,		--世界杯-冰龙
    WorldBossType_World_Cup_Fire_Dragon = 23,		--世界杯-火龙
    WorldBossType_World_Cup_Wind_Dragon = 24,		--世界杯-风龙
    WorldBossType_World_Cup_Thunder_Dragon = 25,	--世界杯-雷龙
    WorldBossType_Tutorial = 27,  --新服boss
    WorldBossType_DHBoss_Camp1 = 28, --敦煌bossA
    WorldBossType_DHBoss_Camp2 = 29, --敦煌bossB
	WorldBossType_DunhuangDragon = 30, --敦煌龙
	WorldBossType_FireEagle = 31, --火鹰boss
}

--PVE类型
PVE_TYPE = {
	Dungeon = 1,--新手pve
	ThemeGuide = 101,--主题活动pve
}
--PVE事件类型
PveEventType = {
    EventAddPower = '1', --加战力，有作用号
    EventJump = '2', --跳过战斗
    EventSelect = '3', --有子选项
}
