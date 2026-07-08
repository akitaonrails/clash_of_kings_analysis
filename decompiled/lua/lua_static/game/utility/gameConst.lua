require("game.utility.gameConst2")
require("game.activity.CiviMiracleDefenceWar.CiviMiracleConstData")

RACE_TYPE_LONG_YI = 0   --龙裔文明
RACE_TYPE_WEI_JING = 1  --维京文明 
RACE_TYPE_DA_HE = 2     --大和文明
RACE_TYPE_HUA_XIA = 3   --华夏文明
RACE_TYPE_ARAB = 4      --阿拉伯文明

GOODS_ICON_TAG = 99
GOODS_BG_TAG = 100
GOODS_NUM_BG_TAG = 101
GOODS_NUM_LBL_TAG = 102
GOODS_COMBINE_ICON_TAG = 103

KINGDOM_KING_ID ="216000"

MSG_PAY_FAILED = "pay_failed"
PAYMENT_COMMAND_RETURN = "pay_return"
MSG_REFREASH_TOOL_DATA = "msg_refreash_tool_data"
MSG_CITY_RESOURCES_UPDATE = "city_resources_update"
GOLDEXCHANGE_ADVERTISING_SCROLL = "goldexchange.advertising.scroll"
GOLDEXCHANGE_ADVERTISING_STOP_SCROLL = "goldexchange.advertising.stop.scroll"
GOLDEXCHANGE_LIST_CHANGE = "GoldExchange.Change"
GOLDEXCHANGE_GROUP_LIST_CHANGE = "GoldExchange.group.Change"
MAG_TOOLNUMSELVIEW_CALLBACK = "msg.toolnumselview.callback"
GUIDE_INDEX_CHANGE = "guide_index_change"
BEDGE_COMPOSE_MSG = "bedge.compose.msg"
MSG_BEDGE_UPDATE = "msg.bedge.update"
GOLDEXCHANGE_SHOW_COMMAND = "exchange.info"
msg_lua_pack_down = "msg_lua_pack_down"
GOLDEXCHANGE_SHOW_REFRESH = "goldexchange.show.refresh"
MSG_COLLECT_SOLDIER_ADD_POWER = "msg_collect_soldier_add_power"
MSG_DYNAMIC_DOWNLOAD_FINISH = "msg.dynamic.download.finish"
ARMY_NUM_CHANGE = "armyNumChange"
MSG_UPDATE_ARMY_DATA = "msg_update_army_data"
MSG_QUICK_TROOPS_HARVEST = "msg_quick_troops_harvest"
MSG_TROOPS_CHANGE = "msg_troops_change"
MSG_QUICK_TROOPS = "msg_quick_troops"
MSG_QUEUE_REMOVE = "msg_queue_remove"
MSG_QUEUE_ADD = "msg_queue_add"
MSG_TENGXUN_WENJUAN_COMMIT = "msg_tengxun_wenjuan_commit"
MSG_DRAGON_REFRESH_VIEW = "msg_dragon_refresh_view"
MSG_GET_REWARD_DETAIL_BACK = "MSG_GET_REWARD_DETAIL_BACK"
MSG_MAINSCENCE_SAVEPOS = "msg_main_scence_savePos"
MSG_BUILD_FUNCTION_EFFECT = "msg_build_function_effect"

-- sounds 目录统一音频资源名（key/value 同名，便于直接拷贝文件名使用）
SoundName = {
    m_city_new = "m_city_new",
    m_field_new = "m_field_new",
    m_sky_bg = "m_sky_bg",
    sfx_logo_loading = "sfx_logo_loading",
    city_barrack = "city_barrack",
    city_build = "city_build",
    city_castle = "city_castle",
    city_click = "city_click",
    city_complete = "city_complete",
    city_farm = "city_farm",
    city_hospital = "city_hospital",
    city_military = "city_military",
    city_stable = "city_stable",
    city_train = "city_train",
    city_walls = "city_walls",
    city_wood = "city_wood",
    firework_in1 = "firework_in1",
    firework_in2 = "firework_in2",
    firework_out = "firework_out",
    guide_begin = "guide_begin",
    harvest_farm = "harvest_farm",
    harvest_infantry = "harvest_infantry",
    harvest_soldier = "harvest_soldier",
    harvest_wood = "harvest_wood",
    ui_buildfinish = "ui_buildfinish",
    ui_cancle = "ui_cancle",
    ui_collect = "ui_collect",
    ui_confirm = "ui_confirm",
    ui_foodreward = "ui_foodreward",
    ui_guide = "ui_guide",
    ui_levelup = "ui_levelup",
    ui_reward = "ui_reward",
    ui_loteryrwd = "ui_loteryrwd",
    ui_woodreward = "ui_woodreward",
    world_cloud = "world_cloud",
    world_march = "world_march",
    push_building = "push_building",
    push_chat = "push_chat",
    push_dark_knight = "push_dark_knight",
    push_harbor = "ui_loteryrwd",
    push_mail = "push_mail",
    push_reinforcement = "push_reinforcement",
    push_resouce_full = "push_resouce_full",
    push_under_attack = "push_under_attack",
    paoku_add_soldier = "paoku_add_soldier",
    paoku_barrel_explosion = "paoku_barrel_explosion",
    paoku_bullet_hit = "paoku_bullet_hit",
    paoku_enemy_dead = "paoku_enemy_dead",
    paoku_weapon_1 = "paoku_weapon_1",
    paoku_weapon_2 = "paoku_weapon_2",
    paoku_weapon_3 = "paoku_weapon_3",
    paoku_weapon_4 = "paoku_weapon_4",
    paoku_bg = "paoku_bg",
}

SFX_UI_CONFIRM_CLICK = SoundName.ui_confirm -- 通用按钮点击音效

WORLD_DEFAULT_HD_SCALE = 1.4
DOWN_HEIGHT = 105
Cocos_iPhoneXBottomSpace = 30
Seconds_Per_Day = 86400
-- 打点宏
LOG_MONTH_CARD = "logMonthCard"  -- 点击进入月卡界面打点

MAIL_EXTRA_SQL = "mail_extra_sql" -- mailExtra数据库操作
MAIL_EXTRA_SNAPSHOT_SQL = "mail_extra_snapshot_sql" -- mailExtra快照数据库操作

_limit_cross_server = 5

WorldResourceType = {
    Wood = 0, 		-- 木材
    Stone = 1,		-- 秘银
    Iron = 2,		-- 铁
    Food = 3,		-- 粮食
    Silver = 4,    	-- 钢矿
    Gold = 5,
    Chip = 6,    	-- 铜矿
    Diamond = 7,    	-- 龙矿
    LongJing = 8,    	-- 龙晶
    YinBi = 9,     	-- 银币
    WorldResource_Max = 10,
    DragonFood = 20,
    
    Sandstone = 21,        	-- 砂岩
    Carbite = 22,          	-- 金刚石
    Marble = 23,           	-- 大理石
    Granite = 24,          	-- 花岗岩
    Limestone = 25,        	-- 石灰石
    
    DragonGold = 26,
    svipPoint = 27,         -- svip点数，适用于商店    
    newNeutralScore = 28,         -- 矿脉积分   
    AncestralScore = 29,    --【Awen】先祖战场积分
    CivCrystal = 30,        --【Awen】文明堡垒-文明结晶
    CivStone = 31,          --【Awen】文明堡垒-科研石
    CivIron = 32,           --【Awen】文明堡垒-精铁
    
    --更后端对不上，这里只是预留一下
    RANGER_SETTLEMENT = 35,  --不稳定A 18 游侠聚落 英雄   传奇点数
    FORGE_SETTLEMENT   = 36, --不稳定B 19 锻冶聚落 装备   武装点数
    TAMER_SETTLEMENT   = 37, --不稳定C 20 驯师聚落 龙技能 空域点数
    SAVANT_SETTLEMENT  = 38, --不稳定D 21 学者聚落 战技书 传承点数
    DISCIPLE_SETTLEMENT = 39, --不稳定E 22 信徒聚落 护身符 信念点数
    EVANGEL_SETTLEMENT  = 40, --不稳定F 23 福音聚落 神器   韵律点数
    ALCHEMY_SETTLEMENT =41, --不稳定G 24 炼金聚落 科技类 智慧点数
    
    FineIron = 211508,
}


AllianceResourceType = {
     SAND_STONE   = 12-- 砂岩 12
    ,DIAMOND_STONE = 13 -- 金刚石 13
    ,MARBLE = 14--大理石 14
    ,GRANITE = 15-- 花岗岩 15
    ,LIMESTONE = 16-- 石灰石 16
    ,RANGER_SETTLEMENT = 18  --不稳定A 18 游侠聚落 英雄   传奇点数
    ,FORGE_SETTLEMENT   = 19 --不稳定B  锻冶聚落 装备   武装点数
    ,TAMER_SETTLEMENT   = 20 --不稳定C 20 驯师聚落 龙技能 空域点数
    ,SAVANT_SETTLEMENT  = 21 --不稳定D 21 学者聚落 战技书 传承点数
    ,DISCIPLE_SETTLEMENT = 22 --不稳定E 22 信徒聚落 护身符 信念点数
    ,EVANGEL_SETTLEMENT  = 23 --不稳定F 23 福音聚落 神器   韵律点数
    ,ALCHEMY_SETTLEMENT = 24 --不稳定G 24 炼金聚落 科技类 智慧点数
}
WorldCityType = {
    OriginTile = 0
    ,CityTile = 1
    ,CampTile = 2 --扎营地
    ,ResourceTile = 3 -- 3 资源
    ,KingTile = 4 -- 4 遗迹
    ,BattleTile = 5 ---- 5 塔
    ,MonsterTile = 6 ---- 6 地宫
    ,MonsterRange = 7 
    ,CityRange = 8 ---- 8 玩家周边
    ,FieldMonster = 9 -- -- 9 野怪
    ,Throne = 10 -- --王座
    ,ThroneRange = 11 ----王座周边
    ,Trebuchet = 12 -- --投石机
    ,TrebuchetRange = 13 --投石机周边
    ,Tile_allianceArea = 14--联盟堡垒
    ,ActBossTile = 15--活动怪物boss
    ,Tile_allianceRange = 16--联盟领地周边
    ,ActBossTileRange = 17
    ,tile_superMine = 18--联盟超级矿
    ,tile_superMineRange = 19
    ,tile_tower = 20--联盟箭塔
    ,tile_wareHouse = 21--联盟仓库
    ,tile_wareHouseRange = 22
    ,tile_banner = 23--联盟国旗
    -- ----- dragon building
    ,Crystal = 24 --24水晶
    ,Crystal_Range = 25 --25水晶周边
    ,Armory = 26 --26军械库
    ,Armory_Range = 27 --27军械库周边
    ,TrainingField = 28 --28训练场
    ,TrainingField_Range = 29 --29训练场周边
    ,SupplyPoint = 30 --30供给点
    ,BessingTower = 31 --31祝福塔
    ,MedicalTower = 32 --32医疗塔
    ,DragonTower = 33 --33龙塔
    ,Barracks = 34 --34兵营 骑士大厅
    ,Barracks_Range = 35 --35兵营周边
    ,TransferPoint = 36--36传送点
    ,Resource_new = 37 --37 活动资源点
    ,Resource_newRang = 38--38 range
    ,Little_Crystal = 41-- 小水晶点
    ,Alliance_Tree = 42 -- 42 联盟树
    ,Alliance_TreeRange = 43 --43 联盟树周边
    ,Barbarian = 44--44野蛮人城堡
    ,Barbarian_Range = 45--45野蛮人城堡周边
    ,tile_flagsbuilding = 46--旗帜建筑物
    ,tile_Cannon = 47 --联盟大炮
    ,tile_winTower = 48 --胜利之塔
    ,tile_HpWorldBoss = 49 --世界boss信息地块
    ,tile_HpWorldBossRange = 50 --boss周边
    ,Basttile = 51         --51 巴士底狱
    , AllianceTrapTile = 52 -- 联盟陷阱
    , ResourceBattleTile = 53 -- 资源战地格
    ,KingdomMiracle = 54 -- 奇迹
    ,KingdomMiracleRange = 55 -- 奇迹周边
    ,KingdomAttBuilding = 56 -- 王国攻击建筑
    ,KingdomAttBuildingRange = 57 -- 王国攻击建筑周边
    ,KingdomDefBuilding = 58 -- 王国防御建筑
    ,KingdomDefBuildingRange = 59 -- 王国防御建筑
    ,NeutralLand_Resource = 60 -- 中立地带稀有资源
    ,NeutralLand_Tower = 61 -- 中立地带哨塔
    ,DEFENSOR = 62 -- 守护者 
    ,NewResourceBattleTile = 63 -- 新资源战地格
    , Totem = 64  -- 图腾
    , TotemRange = 65 -- 图腾周边
    , AllianceBoss = 66 -- 联盟boss
    , AllianceBossRange = 67 -- boss周边
    , Civilization_castle = 68 -- 文明堡垒
    , Civilization_castle_Range = 69 -- 文明堡垒周边
    , tile_hospital = 70 --  联盟医院

    , city_barracks = 77 -- 营地
    , tile_civi_miracle = 78 --文明奇迹
    , tile_civi_miracle_range = 79 --文明奇迹周边
    , crossthrone_blessing_tower = 80 --大王战祝福塔
    , crossthrone_blessing_tower_range = 81 --大王战祝福塔周边
    , crossthrone_curse_tower = 82 --大王战诅咒塔
    , crossthrone_curse_tower_range = 83 --大王战诅咒塔周边
    , SNK_Portal = 84 -- SNK活动前的传送门建筑
    , FOUR_FIELD_MONSTER = 85       --【Awen】4格普通野怪 85
    , FOUR_FIELD_MONSTER_RANGE = 86 --【Awen】4格普通野怪周边 86
    , Resource_new_dragon = 87 -- 巨龙活动资源田 87
    , Resource_new_dragonRang = 88 -- 巨龙活动资源田周边 88
    , void_portal = 89 -- 虚空战场传送门 89
    , void_throne = 91 -- 虚空战场王座 91
    , SakuraTree = 93 -- 樱花树 93
    ,DonateSoldire = 94 --士兵消耗捐兵建筑
    ,DonateSoldireRang = 95--士兵消耗捐兵建筑

    -- , SNK_Portal = 84 --SNK活动的传送门
    -- , void_portal = 89 --虚空战场传送门
    -- , void_throne = 91 -- 虚空战场王座 
    , expedition_super_mine = 96 --远征超级矿 96
    , expedition_super_mine_range = 97 --远征超级矿周边 97
    , expedition_super_mine_sub = 98 --远征超级矿辅矿 98
    , expedition_super_mine_sub_range = 99 --远征超级矿辅矿周边 99
    , nationalwar_buff_building = 100 -- 八国国战祝福塔（后端想做成通用）
    , nationalwar_mine = 101 -- 八国国战世界地图矿
    , nationalwar_boss = 102 -- 八国国战世界boss
    , nationalwar_boss_range = 103 -- 八国国战世界boss周边
    , hero_maintheme_scout = 105 --英雄主题月 异国旅人侦查点 105
    , hero_maintheme_monster = 106 --英雄主题月 异国旅人怪物点 106
    , hero_maintheme_resource = 107 --英雄主题月 异国旅人采集点 107

    , kingdomTransPortal = 108 --王国传送门
    , kingdomTransPortalRange = 109 --王国传送门周边
    , kingdomTransBarracks = 110 --王国传送门兵营
    , SuperCampsiteRally = 111 --王国传送门兵营
    , SuperCampsiteRallyRange = 112 --王国传送门兵营周边
    ,balloonWarBox =113-- 气球大作战
    , giftWarBox = 114 -- 礼物大作战 礼物盒子
    , nationalwar_spring = 115 -- 海域圣泉 八国国战医院
    ,treasureMap = 117  -- 藏宝图活动 藏宝图
    , nationalwar_statue = 118 -- 海王雕像 
    , station = 120 --商镖驿站
    , station_range = 121 --商镖驿站周边
    , treasureMap_special = 122 -- 藏宝图活动 特殊藏宝图
    , commercial_camel = 123 --商镖生成的点
    ,dark_civilization = 124--暗黑文明
    ,dark_civilization_ext = 125--暗黑文明预留
    ,GRANARY = 126       -- 开仓放粮 126
    ,GRANARY_RANGE = 127 -- 开仓放粮周边 127
    ,gift_box = 128-- 天降礼盒
    ,barracks_new = 130 -- 世界杯新兵营
    ,barracks_newRange = 131 -- 世界杯新兵营周边
    ,craft_building = 132 -- 世界争霸建筑
    ,dark_civ_monster = 134 --游寇野怪（古迹争夺战）
    ,ROMANCE_IN_SKY = 135-- 天降浪漫
    ,craft_boss = 137 -- 世界争霸神兽
    ,craft_boss_range = 138 --世界争霸神兽周边
    ,tile_shelter = 139--联盟庇护所 139
    ,tile_shelter_range = 140--联盟庇护所周边 140
    ,craft_duel = 141 -- 世界争霸决斗塔
    ,craft_duel_range = 142 -- 世界争霸决斗塔周边
    ,tile_statue = 143 --联盟神像 143
    ,tile_statue_range = 144 --联盟神像周边 144
    ,ERA_STAGE = 145 --纪元建筑 145
    ,ERA_STAGE_RANGE = 146 --纪元建筑周边 146
    ,world_cup_crystal = 147 --世界杯水晶矿 147
    ,world_cup_crystal_range = 148 --世界杯水晶矿周边 148
    ,world_cup_armory = 149 --世界杯兵营 149
    ,world_cup_armory_range = 150 --世界杯兵营周边 150
    ,world_cup_training_field = 151 --世界杯训练场 151
    ,world_cup_training_field_range = 152 --/世界杯训练场周边 152
    ,world_cup_supply_point = 153 --世界杯补给点 153
    ,world_cup_supply_point_range = 154 --世界杯补给点周边 154
    ,world_cup_blessing_tower = 155 --世界杯祝福塔 155
    ,world_cup_medical_tower = 156 --世界杯治疗塔 156
    ,world_cup_dragon_tower = 157 --世界杯龙塔 157
    ,world_cup_transferPoint = 158 --世界杯传送点 158
    ,HIT_DESINER_NPC = 159 --打策划活动npc
    ,ANNUA_SEVEN_NPC = 160 --永夜城市引导龙
    ,ANNUA_SEVEN_NPC_RANGE = 161 --永夜城市引导龙周边

    ,STALL = 162       -- 砍价王-摊位 160
    ,STALL_RANGE = 163 -- 砍价王-摊位周边 161
    ,CrossThroneBuff = 164 -- 霸主战buff建筑
    ,CrossThroneBuffRange = 165 --霸主战buff建筑周边
    ,HERO_CHALLENGE_BUILDING = 166 -- 英雄觉醒试炼建筑 166
    ,HERO_CHALLENGE_BUILDING_RANGE = 167 -- 英雄觉醒试炼周边 167
    ,SA_KVK_BOSS = 168 -- 168新海域kvk阶段世界boss
    ,SA_KVK_BOSS_RANGE = 169 --169新海域kvk阶段世界boss周边
    ,SA_PVE_BOSS = 170 --170 新海域pve阶段世界boss
    ,SA_PVE_BOSS_RANGE = 171 --171 新海域pve阶段世界boss周边
    ,SA_THRONE = 172 -- 172 新海域王座 对应 10
    ,SA_THRONE_RANGE = 173 -- 173 新海域王座周边 对应 11
    ,SA_TREBUCHET = 174 --174 新海域投石机 对应 11
    ,SA_TREBUCHET_RANGE = 175 --175 新海域投石机周边 对应 13
    ,RAMADANLAMP = 176 -- 斋月灯 176
    ,WORLD_CUP_LAIR = 177 -- 世界杯 龙穴 177
    ,WORLD_CUP_LAIR_RANGE = 178 -- 世界杯 龙穴 周边 178
    ,BOSS_ATTACK = 179--8周年伊欧德boss
    ,BOSS_ATTACK_RANGE = 180--8周年伊欧德boss 周边
    ,WORLD_CUP_CLASH_CIVILIZATION = 181     -- 纷争古迹 181
    ,WORLD_CUP_CLASH_CIVILIZATION_RANGE = 182   -- 纷争古迹周边 182
    ,SA_CHANCEL = 183 --新海域圣坛 183
    ,SA_CHANCEL_RANGE = 184 --新海域圣坛周边 184
    ,SA_TOWER_CURSE = 185 --新海域诅咒塔 185
    ,SA_TOWER_CURSE_RANGE = 186 --新海域诅咒塔周边 186
    ,SA_SPRING = 188--新海域圣泉 188
    ,SA_SPRING_RANGE = 189 --新海域圣泉周边 189
    ,SA_STATUE = 190 --新海雕像 190
    ,SA_STATUE_RANGE = 191 --新海雕像周边 191
    ,SA_KING_THRONE = 192  --192 新海域海王阶段王座 对应 10
    ,SA_KING_THRONE_RANGE = 193 --193 新海域海王阶段王座周边 对应 11
    ,SA_KING_TREBUCHET = 194  --194 新海域海王阶段投石机 对应 11
    ,SA_KING_TREBUCHET_RANGE = 195 --195 新海域海王阶段投石机周边 对应 13
    ,WORLD_GIFT = 196 --世界地图礼物
    ,WORLD_RESOURCE_ITEM = 197 --197 世界点道具田

    ,TERRITORIAL_WAR_CRYSTAL = 198 --198 领土战水晶矿
    ,TERRITORIAL_WAR_OLD_CASTLE = 200 --200 领土战古堡
    ,TERRITORIAL_WAR_WELL = 202 --202 领土战水井
    ,TERRITORIAL_WAR_DESERT_HAND = 204 --204 领土战沙漠之手
    ,TERRITORIAL_WAR_EYE_OF_TIME = 206 --206 领土战时光之眼
    ,TERRITORIAL_WAR_KNIGHT_STATUETTE = 208 --208 领土战骑士雕像
    ,TERRITORIAL_WAR_WARRIOR_STATUE = 210 --210 领土战勇士雕像
    ,TERRITORY_DINNER_TABLE = 212--212 联盟饭桌
    ,TERRITORY_DINNER_TABLE_RANGE = 213--213 联盟饭桌周边
    ,FACTION_CLASH_ORE_ATK = 214            -- 纷争战场攻击矿
    ,FACTION_CLASH_ORE_ATK_RANGE = 215      -- 纷争战场攻击矿周边
    ,FACTION_CLASH_ORE_DEF = 216            -- 纷争战场防守矿
    ,FACTION_CLASH_ORE_DEF_RANGE = 217      -- 纷争战场防守矿周边

    ,TERRITORY_WORLD_RESOURCE = 218 --联盟世界资源点
    -- ,TERRITORY_RESOURECE_BUILD = 219 --219 联盟资源建筑点 - 村庄 1格
    -- ,TERRITORY_RESOURECE_BUILD_MANOR=220 --220 联盟资源建筑点 - 庄园 1格
    -- ,TERRITORY_RESOURCE_BUILD_SMALL_TOWN = 221  --221 联盟资源建筑点 - 小镇 1格
    ,PVE2023_PLAYER = 220--PVE玩家点
    ,PVE2023_MONSTER = 221--PVE普通野怪
    ,PVE2023_BRIDGE = 226--PVE桥
    ,PVE2023_BRIDGE_RANGE = 227--PVE桥周边
    ,PVE2023_HOSPITAL = 228--PVE医院
    ,PVE2023_HOSPITAL_RANGE = 229--PVE医院周边
    ,PVE_RECRUIT = 230--PVE战场的 募兵所
    ,PVE_RECRUIT_RANGE = 231--PVE战场的 募兵所周边
    ,PVE2023_BRIDGE_2 = 232--PVE战场的 桥2
    ,PVE2023_BRIDGE_RANGE_2 = 233--PVE战场的 桥2周边
    ,PVE2023_BRIDGE_3 = 234--PVE战场的 桥3
    ,PVE2023_BRIDGE_RANGE_3 = 235--PVE战场的 桥3周边
    ,PVE2023_BRIDGE_4 = 236--PVE战场的 桥4
    ,PVE2023_BRIDGE_RANGE_4 = 237--PVE战场的 桥4周边
    ,PVE2023_MONSTER_BASE_1 = 238--PVE战场的 怪物底座1
    ,PVE2023_MONSTER_BASE_1_RANGE = 239--PVE战场的 怪物底座1周边
    ,PVE2023_MONSTER_BASE_2 = 240--PVE战场的 怪物底座2
    ,PVE2023_MONSTER_BASE_2_RANGE = 241--PVE战场的 怪物底座2周边
    ,PVE2023_MONSTER_BASE_3 = 242--PVE战场的 怪物底座3
    ,PVE2023_MONSTER_BASE_3_RANGE = 243--PVE战场的 怪物底座3周边
    ,PVE2023_MONSTER_BASE_4 = 244--PVE战场的 怪物底座4
    ,PVE2023_MONSTER_BASE_4_RANGE = 245--PVE战场的 怪物底座4周边
    ,PVE2023_GOD_TREE = 246--PVE战场的 神树
    ,PVE2023_GOD_TREE_RANGE = 247--PVE战场的 神树周边
    ,PVE2023_CONSTRUCTION_BASE = 248--PVE战场的 构装体基地
    ,PVE2023_CONSTRUCTION_BASE_RANGE = 249--PVE战场的 构装体基地周边

    ,PVE2023_MEDITATION_1 = 270--PVE战场的 冥想1
    ,PVE2023_MEDITATION_1_RANG = 271--PVE战场的 冥想1周边
    ,PVE2023_MEDITATION_2 = 272--PVE战场的 冥想2
    ,PVE2023_MEDITATION_2_RANG = 273--PVE战场的 冥想2周边
    ,PVE2023_MEDITATION_3 = 274--PVE战场的 冥想3
    ,PVE2023_MEDITATION_3_RANG = 275--PVE战场的 冥想3周边
    ,PVE2023_MEDITATION_4 = 276--PVE战场的 冥想4
    ,PVE2023_MEDITATION_4_RANG = 277--PVE战场的 冥想4周边
    ,PVE2023_MEDITATION_5 = 278--PVE战场的 冥想5
    ,PVE2023_MEDITATION_5_RANG = 279--PVE战场的 冥想5周边
    

    ,TERRITORY_RESOURECE_BUILD = 222 --222 联盟资源建筑点 - 村庄 1格
    ,TERRITORY_RESOURECE_STONE = 224 --石料场

    ,DB_TERRITORIAL_WAR_CRYSTAL                     = 264 -- 巨龙领土战水晶矿 
    ,DB_TERRITORIAL_WAR_CRYSTAL_RANGE               = 265 -- 巨龙领土战水晶矿周边 
    ,DB_TERRITORIAL_WAR_OLD_CASTLE                  = 252 -- 巨龙领土战古堡 
    ,DB_TERRITORIAL_WAR_OLD_CASTLE_RANGE            = 253 -- 巨龙领土战古堡周边 
    ,DB_TERRITORIAL_WAR_WELL                        = 254 -- 巨龙领土战水井 
    ,DB_TERRITORIAL_WAR_WELL_RANGE                  = 255 -- 巨龙领土战水井周边 
    ,DB_TERRITORIAL_WAR_DESERT_HAND                 = 256 -- 巨龙领土战沙漠之手 
    ,DB_TERRITORIAL_WAR_DESERT_HAND_RANGE           = 257 -- 巨龙领土战沙漠之手周边
    ,DB_TERRITORIAL_WAR_EYE_OF_TIME                 = 258 -- 巨龙领土战时光之眼
    ,DB_TERRITORIAL_WAR_EYE_OF_TIME_RANGE           = 259 -- 巨龙领土战时光之眼周边
    ,DB_TERRITORIAL_WAR_KNIGHT_STATUETTE            = 260 -- 巨龙领土战骑士雕像
    ,DB_TERRITORIAL_WAR_KNIGHT_STATUETTE_RANGE      = 261 -- 巨龙领土战骑士雕像周边
    ,DB_TERRITORIAL_WAR_WARRIOR_STATUE              = 262 -- 巨龙领土战勇士雕像
    ,DB_TERRITORIAL_WAR_WARRIOR_STATUE_RANGE        = 263 -- 巨龙领土战勇士雕像周边

    ,HEIQISHI_BUILD = 250--黑骑士建筑
    
    ,TERRITORY_TREE_V2 = 266 --第二期联盟树
    ,TERRITORY_TREE_RANGE_V2 = 267  --第二期联盟树周边
    ,TERRITORY_NEVERLAND_RANCH = 268 --梦幻庄园

    -- pve建筑占位
    ,PVE_NEW_40 = 280 -- PVE战场的 新的点
    --280-419都是pve建筑
    ,PVE_NEW_109_RANGE = 419 --PVE战场的 新的点
    
    ,SKYBATTLEFIELD_GODDESS  = 420       --420 天空战场 女神
    ,SKYBATTLEFIELD_GODDESS_RANGE  = 421      --421 天空战场 女神周边
    ,SKYBATTLEFIELD_INNER_GATE = 422       --422天空战场 内城门
    ,SKYBATTLEFIELD_INNER_GATE_RANGE  = 423       --423 天空战场 内城门周边
    ,SKYBATTLEFIELD_OUTER_GATE  = 424       --424 天空战场 外城门
    ,SKYBATTLEFIELD_OUTER_GATE_RANGE  = 425        --425 天空战场 外城门周边
    ,SKYBATTLEFIELD_GATE_WAY  = 426      --426 天空战场 关口
    ,SKYBATTLEFIELD_GATE_WAY_RANGE  = 427       --427 天空战场 关口周边
    ,SKYBATTLEFIELD_STRONGPOINT = 428       --428 天空战场 据点
    ,SKYBATTLEFIELD_STRONGPOINT_RANGE  = 429       --429 天空战场 据点周边
    ,SKYBATTLEFIELD_TAX_STATION  = 430       --430 天空战场 税收站
    ,SKYBATTLEFIELD_TAX_STATION_RANGE  = 431       --431 天空战场 税收站周边
    ,SKYBATTLEFIELD_BIG_RESOURCE  = 432       --432 天空战场 大资源矿
    ,SKYBATTLEFIELD_BIG_RESOURCE_RANGE  = 433       --433 天空战场 大资源矿周边
    ,SKYBATTLEFIELD_ROBBING_DARTS = 434 --434 镖车被攻击后占用点
    ,SKYBATTLEFIELD_WALL = 435 --435 城墙
    ,SKYBATTLEFIELD_WALL_RANGE = 436 --城墙周边
    ,SKY_NPC = 437 --437 天空战场 NPC
    ,SKY_NPC_RANGE = 438 --438 天空战场 NPC周边
    ,SKY_BIG_CARAVAN = 439 -- 镖车被攻击后占用点
    ,SKY_STRONGPOINT2  = 440 -- 440 天空战场 据点2
    ,SKY_STRONGPOINT_RANGE2 = 441  --441 天空战场 据点2周边
    ,SKY_GODDESS_OCCUPT = 442  --442 天空战场 女神
    ,SKY_GODDESS_OCCUPT_RANGE = 443  --443 天空战场 女神周边
    ,SKY_RESOURCE = 444 --天空战场矿点
    ,SKY_SUPER_MONSTER = 445 --天空战场集结怪
    ,SKY_SUPER_MONSTER_RANGE = 446 --天空战场集结怪周边
    ,CLASH_CIVILIZATION_FALL_MATERIAL = 448 --纷争古迹破碎掉落材料

     
    ,SKY_MECHANICAL_CAMP = 449 --449 天空战场 机械营
    ,SKY_MECHANICAL_CAMP_RANGE = 450 --450 天空战场 机械营周边
    ,SKY_ASSEMBLY_HALL = 451 -- 451 天空战场 集会大厅
    ,SKY_ASSEMBLY_HALL_RANGE = 452 --452 天空战场 集会大厅周边
    ,SKY_BUILDING_LOCATION = 453 --453 天空战场 -建筑位
    ,SKY_BUILDING_LOCATION_RANGE = 454 --454 天空战场 -建筑位周边

    ,DRAGON_BATTLE_CRYSTAL_RESOURCE = 455 --巨龙晶矿
    ,DRAGON_BATTLE_ABANDON_SUPPLY = 456 --废弃的补给点
    ,DRAGON_BATTLE_ABANDON_BLESSING_TOWER = 457 --荒废的祝福塔
    ,DRAGON_BATTLE_ABANDON_RELAY_STATION = 458 --失修的传送站
    ,DRAGON_BATTLE_ABANDON_SUPPLY_RANGE = 459 --废弃的补给点周边
    ,DRAGON_BATTLE_ABANDON_BLESSING_TOWER_RANGE = 460 --荒废的祝福塔周边
    ,DRAGON_BATTLE_ABANDON_RELAY_STATION_RANGE = 461 --失修的传送站周边
    ,DB_TERRITORIAL_WAR_CARRIAGE_POINT = 464 --领土战马车
    

    ,TRADE_CARAVAN = 462 --462 新押镖
    ,TRADE_CARAVAN_RANGE = 463 --463 新押镖周边
    ,NEW_ALLIANCE_BOSS = 465--465新联盟boss
    ,NEW_ALLIANCE_BOSS_RANG = 466-- 新联盟boss周边
     
    ,NEUTRAL_OP = 467 --467 据点
    ,NEUTRAL_OP_RANGE = 468 --468 据点周边


    --以下是lua预留类型
    ,LuaItemTile = 1000 --1000 for lua use -- add by js 占位 2*2
    ,LuaItemTile_Range = 1001 -- 1001
    ,LuaItemTile1 = 1002 --1002 for lua use -- add by js 占位 1*1
    ,LuaNewTile = 1003 -- add at 2016.11.21 占地格大小根据服务器返回值
    ,LuaNewTile_Range = 1004
}

BatchTagType =
{
    defaultTag = 0
    ,LevelTag = 1
    ,FireTag = 2
    ,ProtectTag = 3
    ,ResourceProtectTag = 4
    ,SmokeTag = 5
    ,CityMoveInTag = 6
    ,CityMoveOutTag = 7
    ,ShengdanNameBg = 8
    ,NameTag = 9
    ,NameTag1 = 10
    ,NameTag2 = 11
    ,EdgyTag = 12
    ,EdgyTag1 = 13
    ,WorldBorder = 14
    ,WorldBorder1 = 15
    ,CityTag = 16
    ,CityMoveInViewTag = 17
    ,MonsterAttack = 18
    ,MonsterAttack1 = 19
    ,MonsterDead = 20
    ,MonsterDead1 = 21
    ,MonsterBreath = 22
    ,MonsterAppear = 23
    ,Rock = 24
    ,Rock1 = 25
    ,Rock2 = 26
    ,Rock3 = 27
    ,WarFire = 28
    ,MonsterBreath1 = 29
    ,MonsterProBG1 = 30
    ,AllianceFlag = 31
    ,Shadow = 32
    ,MonsterTalkText = 33
    ,MonsterTalkLine = 34
    ,AllianceParticle = 35
    ,MonsterAttackParticle = 36
    ,TrebuchetWait = 37
    ,TrebuchetAttack = 38
    ,OfficerTagBG = 39
    ,OfficerTag = 40
    ,OfficerTagParticle = 41
    ,WarBuildTextTag1 = 42
    ,WarBuildTextTag2 = 43
    ,WarBuildTextTag3 = 44
    ,WarBuildStateBG = 45
    ,ThroneProtectParticle = 46
    ,Partical_fieldMonster = 47
    ,Partical_AAreaBuild = 48
    ,Partical_mapMask = 49
    ,AllianceTerritoryParticle = 50
    ,CSProtectTag = 51
    ,TreasureMapCDBarBG = 52
    ,Rs_Spreading = 53
    ,Rs_Flying = 54
    ,Rs_fadein = 55
    ,Rs_fadeout = 56
    ,CityStar = 57
    ,Partical_castleWing = 58
    ,Partical_castleWing2 = 59
    ,Partical_castleWing3 = 60
    ,Partical_castleWing4 = 61
    ,Partical_castleWing5 = 62
    ,CityCustomTag = 63
    ,DragonTowerParticleTag = 64
    ,ScoutBgTag = 65
    ,ScoutTag = 66
    ,CrossThroneAttackerNormalTag = 67
    ,CrossThroneAttackerFireTag = 68
    ,SendHeartTag = 69
    ,Partical_AlTerritorySkill = 70 --联盟领地技能特效
    ,Partical_AllianceTree = 71    --联盟树特效
    ,Partical_AllianceCannonFire = 72  --被攻击点粒子
    ,Partical_AllianceCannonStart = 73  --攻击点粒子
    ,Partical_AllianceCannonFly = 74    --粒子弹道轨迹
    ,Partical_CannonToCityImpact = 75   --粒子城堡撞击
    ,SendTroubleTag = 76    -- 捣乱活动
    ,WorldBossHPBG = 77  --世界boss血值背景图
    ,WorldBossHP = 78    --世界boss血值
    ,WorldBossDJ = 79    --待机状态
    ,WorldBossGJ = 80    --攻击状态
    ,WorldBossSW = 81    --死亡状态
    ,WorldBossOver = 82  --静止死亡状态
    ,WorldBossEff = 83   --boss特效
    ,Partical_AllianceTrap = 84   --联盟陷阱特效
    ,Partical_AllianceTrapMark = 85   --联盟堡垒，有陷阱标记特效
    ,ResBattleMultiBg = 86 -- 当前倍数的底图

}


RewardTypeConfig = {
    R_WOOD = 0,
    R_STONE = 1,
    R_IRON = 2,
    R_FOOD = 3,
    R_SILVER = 4,
    R_GOLD = 5,
    R_EXP = 6,
    R_GOODS = 7,
    R_GENERAL = 8,
    R_POWER = 9,
    R_HONOR = 10,
    R_ALLIANCE_POINT = 11,
    R_CHIP = 12,
    R_DIAMOND = 13,
    R_EQUIP = 14,
    R_DRAGONFOOD = 15,
    R_DRAGONGOLD = 16,
    R_EFFECT = 17,
    R_WIN_POINT = 18,
    R_CRYSTAL = 19, --水晶 19
    R_YINBI = 20,   --银币 20
    R_MILITARYPOINT = 21, --军衔点数 21
    R_SANDSTONE = 22,
    R_CARBITE = 23,
    R_MARBLE = 24,
    R_GRANITE = 25,
    R_LIMESTONE = 26,
    R_MILITARYHONOR = 27,  --军衔荣誉 27
    R_HEROEXP = 28,
    R_DRAGON_MODEL = 29,   --如需添加奖励类型，需要在R_DRAGON_MODEL之前添加并与后台值相对应
    R_DRAGON_RING = 30,     --R_DRAGON_MODEL和R_DRAGON_RING是实物奖励只有在前台用到
    R_PRESTIGE = 31,    --声望(声望总类型）
    R_NULL = 32,    --占位 无用
    R_CIVIZILATION_POINT  = 33, --文明积分
    R_CIVIZILATION_CRYSTAL = 34,    --文明结晶
    R_CIVIZILATION_CRYSTAL_ROB_ADD = 35,    --额外获取文明结晶
    R_DRAGON_SKILL_ITEM = 36, --龙焰技能道具ID，不存背包，仅展示
    R_DRAGON_SKILL_ID = 37, --龙技能ID
    R_ARMY = 38, --部队
    R_EQUIPMENT_GEM = 39, --【Awen】装备宝石
    R_HERO_BADGE = 40, -- R英雄信物
    R_THRONE_SKIN = 41, --王座皮肤
    R_PVE_EQUIP = 42, --pve装备 42
    R_ARKHAM_RESOURCE = 43, --阿卡姆工厂资源 43
    R_DECORATIONS = 44, --天空家园 装饰品 44
    R_DECORATIONS_SEASON = 45, --赛季装饰品 45（申购商店随机的）
    R_SKY_CAMP_GOLD = 46,  --天空战场的阵营币
    R_OUTLAND_ITEM = 47,  --异界传奇道具

    R_CIVIZILATION_DRAGON = 101,    --龙族文明声望 (声望子类型）
    R_CIVIZILATION_VIKING = 102,    --维京文明声望 (声望子类型）
    R_CIVIZILATION_JAPAN  = 103,    --日本文明声望 (声望子类型）
    R_PRESTIGE_MINE = 104,  -- 当前文明声望 (声望子类型）
    R_PRESTIGE_OTHER = 105, -- 其他文明声望 (声望子类型）
}

QuestState = {
    ACCEPT = 0,
    COMPLETE = 1,
    REWARD = 2,
}

ServerType =
{
    SERVER_NORMAL = 0,-- 普通服
    SERVER_TEST = 1,-- 测试服
    SERVER_BATTLE_FIELD = 2,-- 远古战场服务器
    SERVER_DRAGON_BATTLE = 3,-- 巨龙战役服务器
    SERVER_BATTLE_FIELD_TEST = 4,-- 远古战场测试服
    SERVER_DRAGON_BATTLE_TEST = 5,-- 巨龙战役测试服
    SERVER_INNER_TEST = 6,-- 内网测试服
    SERVER_DRAGON_PLAYOFF = 7,-- 巨龙季后赛服务器
    SERVER_DRAGON_PLAYOFF_TEST = 8,-- 巨龙季后赛测试服
    SERVER_NEUTRAL_LAND = 9,-- 中立地带服务器
    SERVER_NEUTRAL_LAND_TEST = 10,-- 中立地带测试服
    SERVER_ARENA = 11,-- 竞技场服务器
    SERVER_ARENA_TEST = 12,-- 竞技场测试服
    SERVER_DRAGON_BATTLE_GLOBAL = 13, --巨龙战役全球对抗赛服务器 13
    SERVER_DRAGON_BATTLE_GLOBAL_TEST = 14, --巨龙战役全球对抗赛服务器 14
    SERVER_DESPOT = 15, --霸王争夺服 15
    SERVER_DESPOT_TEST = 16, --霸王争夺测试服 16
    SERVER_EMPIRE = 17, --帝王争夺服 17
    SERVER_EMPIRE_TEST = 18, --帝王争夺测试服 18
    SERVER_ANCESTRAL = 19,        --【Awen】先祖战场 19  已废弃
    SERVER_ANCESTRAL_TEST = 20,   --【Awen】先祖战场测试服 20 已废弃
    SERVER_NATIONALWAR = 21,        -- 八国国战战场 21
    SERVER_NATIONALWAR_TEST = 22,   -- 八国国战战场测试服 22
    SERVER_GREEN = 23,              --怀旧服
    SERVER_GREEN_TEST = 24,         --怀旧服测试服
    SERVER_WORLD_CRAFT = 25,        --世界争霸
    SERVER_WORLD_CRAFT_TEST = 26,   --世界争霸测试服 26
    SERVER_SEA_WAR = 27,            --新海域 27
    SERVER_SEA_WAR_TEST = 28,       --新海域测试服 28
    SERVER_NIGHT_ARENA = 29,        --决战暗影岛 29
    SERVER_NIGHT_ARENA_TEST = 30,   --决战暗影岛测试服 30
    SERVER_SEA_WAR_KING = 31,       --新海域王座争夺服务器31
    SERVER_SEA_WAR_KING_TEST = 32,  --新海域王座争夺测试服务器32
    SERVER_TERRITORIAL_WAR = 33,    --领土战
    SERVER_TERRITORIAL_WAR_TEST = 34, --领土战 测试服
    SERVER_PVE2023 = 35,--PVE
    SERVER_PVE2023_TEST = 36, --PVE
    SERVER_DRAGON_BATTLE_TERRITORIAL_WAR = 38,          --巨龙领土战服务器 38
    SERVER_DRAGON_BATTLE_TERRITORIAL_WAR_TEST = 39,     --巨龙领土战服务器测试 39
    SERVER_DRAGON_PLAYOFF_TERRITORIAL_WAR = 40,         --巨龙领土战季后赛服务器 40
    SERVER_DRAGON_PLAYOFF_TERRITORIAL_WAR_TEST = 41,    --巨龙领土战季后赛测试服 41
    
    SERVER_SKY_BATTLEFIELD = 42, --天空战场
    SERVER_SKY_BATTLEFIELD_TEST= 43, --天空战场测试
    
    SERVER_HOLYLAND_BATTLE = 44, -- 圣域之战
    SERVER_HOLYLAND_BATTLE_TEST = 45, -- 圣域之战测试
}

TouchPriority =
{
    Touch_Default = 1, --//默认touch优先级
    Touch_Popup_Item = 2, --//嵌入面板内元素touch优先级
    Touch_Popup = 3, --//嵌入面板touch优先级
    Touch_Imperial_City = 4, --//主城建筑touch优先级
}

GridType =
{
    NEUTRALLY = 1004
    , STOP = 1005
    , SPACE = 1006
}

FUN_BUILD_MAIN            = 400000  -- 城堡
FUN_BUILD_TAVERN          = 401000  -- 市场
FUN_BUILD_STABLE          = 402000  -- 大使馆
FUN_BUILD_SCIENE          = 403000  -- 学院
FUN_BUILD_CELLAR          = 404000  -- 仓库
FUN_BUILD_WAR             = 405000  --
FUN_BUILD_GOLD            = 406000  --
FUN_BUILD_SMITHY          = 407000  -- 战争大厅
FUN_BUILD_PRISON          = 408000  -- 老监狱
FUN_BUILD_SILVER          = 409000  -- 民居
FUN_BUILD_BARRACK         = 410000  -- 行军帐篷
FUN_BUILD_HOSPITAL        = 411000  -- 急救帐篷：医院
FUN_BUILD_STONE           = 412000  -- 秘银矿场
FUN_BUILD_WOOD            = 413000  -- 伐木场
FUN_BUILD_IRON            = 414000  -- 铁矿场
FUN_BUILD_FOOD            = 415000  -- 农田
FUN_BUILD_FORT            = 416000  -- 战争堡垒
FUN_BUILD_WATCH_TOWER     = 417000  -- 瞭望塔
FUN_BUILD_ARROW_TOWER     = 418000  -- 箭塔
FUN_BUILD_WALL            = 419000  -- 城墙
FUN_BUILD_AFFAIR_CENTER   = 420000  -- 内政厅
FUN_BUILD_TEMPLE          = 421000  --
FUN_BUILD_QIJI            = 422000  -- 奇迹
FUN_BUILD_BARRACK1        = 423000  -- 兵营
FUN_BUILD_BARRACK2        = 424000  -- 马厩
FUN_BUILD_BARRACK3        = 425000  -- 靶场
FUN_BUILD_BARRACK4        = 426000  -- 战车工坊
FUN_BUILD_TRAINFIELD      = 427000  -- 校场
FUN_BUILD_SACRIFICE       = 428000  -- 许愿池
FUN_BUILD_FORGE           = 429000  -- 铁匠铺
FUN_BUILD_WORKSHOP        = 430000  -- 作坊
FUN_BUILD_KNIGHT          = 431000  -- 龙语神殿
FUN_BUILD_DRAGONTOWER     = 432000  -- 上古龙塔
FUN_BUILD_HALLOFHERO      = 433000  -- 英雄殿堂
FUN_BUILD_HEROPRISON      = 434000  -- 监狱
FUN_BUILD_HEROGRAVEYARD   = 435000  -- 墓地
FUN_BUILD_HIGHTECH        = 436000  -- 贤者之塔
FUN_BUILD_SCIENCESTONE    = 437000  -- 科研工坊
FUN_BUILD_BANK            = 438000  -- 银行
FUN_BUILD_NEWARMY         = 439000  -- 戒律大厅：荣耀6新兵营
FUN_BUILD_NEWARMY_IMPROVE = 440000  -- 祷告礼堂
FUN_BUILD_NEWARMY_CURE    = 441000  -- 庇护所
FUN_BUILD_NEUTRAL_SHOP    = 442000  -- 神迹之塔：积分商店
FUN_BUILD_FORTRESS        = 443000  -- 文明堡垒
FUN_BUILD_ARTILLERY       = 444000  -- 火器营
FUN_BUILD_THEHEAVENS      = 445000  -- 天空之境

SPE_BUILD_FLAG            = 9990001 -- 集结旗
SPE_BUILD_HD              = 9990002 -- 活动中心
SPE_BUILD_GOLD            = 9990003 -- 
SPE_BUILD_MAIL            = 9990004 -- 客服中心
SPE_BUILD_GOLD_BOX        = 9990005 -- 酒馆
SPE_BUILD_CHR_TREE        = 9990006
SPE_BUILD_WILL_OPEN       = 9990007
SPE_BUILD_MERCHANTE       = 9990008 -- 旅行商人
SPE_BUILD_SHIP            = 9990009 -- 码头
SPE_BUILD_LOTTERY         = 9990010
SPE_BUILD_CARGO           = 9990011 -- 时间宝箱
SPE_BUILD_XIONGDI         = 9990012 -- 兄弟会
SPE_BUILD_NEWED           = 9990013
SPE_BUILD_QIJI            = 9990015 -- 奇迹
SPE_BUILD_ZIYUANMEN       = 9990016
SPE_BUILD_CAVALRYSTATUE1  = 9990017 -- 雕像：排行榜-名人录
SPE_BUILD_CAVALRYSTATUE2  = 9990018 -- 雕像：荣誉墙
SPE_BUILD_EXCHANGE_UI     = 9990019 -- 主UI上礼包和累充图标 特殊处理新手前期是否显示
SPE_BUILD_FLOWERBEDS      = 9990020 -- 喷泉
SPE_BUILD_HERO            = 9990021 -- 小公主

FUN_BUILD_MAIN_CITY_ID = 400000000
FUN_BUILD_HALLOFHERO_ID = 433000058 -- 英雄殿堂建筑id
FUN_BUILD_FORGE = 429000 --铁匠铺

SPE_BUILD_CARGO = 9990011   -- 码头：时间宝箱
--【Awen】文明堡垒分城建筑
FUN_CIV_BUILD_MAIN      = 8200000   --文明堡垒-主城
FUN_CIV_BUILD_CRYSTAL   = 8201000   --文明堡垒-结晶工坊
FUN_CIV_BUILD_IRON      = 8202000   --文明堡垒-精铁工坊
FUN_CIV_BUILD_STONE     = 8203000   --文明堡垒-科研工坊
FUN_CIV_BUILD_WALL      = 8204000   --文明堡垒-城墙

FUN_CIV_BUILD_MAIN_ID   = 820000100

-- 永夜城建筑
FUN_NC_BUILD_MAIN       = 450000 -- 主城
FUN_NC_BUILD_HALL       = 451000 -- 礼堂
FUN_NC_BUILD_CAMP       = 452000 -- 营地
FUN_NC_BUILD_HOSPITAL   = 453000 -- 医院
FUN_NC_BUILD_DOCK       = 454000 -- 码头
FUN_NC_BUILD_FOREST     = 8880001 --魔物森林

FUN_NC_BUILD_MAIN_ID    = 450000200 -- 永夜城主城Key


FUN_BUILD_NORMAL        = 0
FUN_BUILD_LOCK          = 1
FUN_BUILD_ULOCK         = 2
FUN_BUILD_CREATE        = 3
FUN_BUILD_UPING         = 4
FUN_BUILD_CHANGE        = 5
FUN_BUILD_UPING_END     = 6
FUN_BUILD_NOT_OPEN      = 7
FUN_BUILD_INIT          = 8
FUN_BUILD_CREATE_ERROR  = 9
FUN_BUILD_UPING_ERROR   = 10
FUN_BUILD_NORMAL_ERROR  = 11
FUN_BUILD_DESTROY       = 12
FUN_BUILD_DESTROY_END   = 13
FUN_BUILD_CANCEL_CREATE = 14
FUN_BUILD_CANCEL_OTH    = 15
FUN_BUILD_CANOPEN       = 16

ImperialData = 
{
    Race1SceneInitWidth = 326,
    Race2SceneInitWidth = 688,
    Race3SceneInitWidth = 760,
    Race4SceneInitWidth = 860,
    HeroSceneWidth = 780,
    Race1HeroSceneWidth = 1108,
    Race2HeroSceneWidth = 1456,
    Race3HeroSceneWidth = 1410,
    Race4HeroSceneWidth = 1410,
    LeftSceneWidth = 3432,
    RightSceneWidth = 3560,
    TopSceneHeight = 2694,
    BottomSceneHeight = 250,
}

--和QueueInfo.h里面定义保持一致 
QueueType = 
{
    TYPE_BUILDING = 0,   --建筑0
    TYPE_FORCE = 1, -- 步兵
    TYPE_HOSPITAL = 3, --医院
    TYPE_MARCH = 5, --出征
    TYPE_SCIENCE = 6, --科技
    TYPE_RIDE_SOLDIER = 8, -- 骑兵
    TYPE_BOW_SOLDIER = 9, -- 弓兵
    TYPE_CAR_SOLDIER = 10, -- 车兵
    TYPE_FORGE = 11, --锻造
    TYPE_MATE = 12, --造材料
    TYPE_HIGHTECH = 16, --研究高级科技
    TYPE_NEWARMY = 17,  --戒律大厅：13级兵训练
    TYPE_NEWARMY_CURE = 18, --新兵种虚弱兵的恢复
    TYPE_RACETECH = 19, --文明科技 19
    TYPE_OCCUPY_RESOURCE = 20, --占领资源
    TYPE_OCCUPY_MAZE = 21, --占领迷宫
    TYPE_OCCUPY_CAMP = 22, --帐篷
    TYPE_ARMY_MASS = 23, --集结中
    TYPE_OCCUPY_ALLIANCE = 24, --协助防守
    TYPE_BUILDING_TERRITORY = 25, --修造领地
    TYPE_REPAIR_TERRITORY = 26, --修理领地
    TYPE_STATION_TERRITORY = 27, --驻守领地
    TYPE_DESTROY_TERRITORY = 28, --摧毁领地
    TYPE_OCCUPY_TERRITORY_RESOURCE = 29, --占领超级矿
    TYPE_OCCUPY_LITTLECRYSTAL = 30,
    TYPE_OCCUPY_DEFENSOR = 31, --占领守护者
    TYPE_ALLIANCE_HOSPITAL = 32, -- 联盟医院
    TYPE_ARTILLERY = 33, -- 大炮
    TYPE_CIV_FORTRESS = 35, --【Awen】文明堡垒分城建造/升级 35
    TYPE_AORMATION = 36, --阵法研习
    TYPE_ARMORY = 38,--制造军械
    TYPE_ARMY_REFORM = 39,--士兵改造
    TYPE_NATIONALWAR_HOSPITAL   = 40, --海域圣泉，八国国战医院
    TYPE_NONE2                  = 41, --占位，老版本里算出的qid和步兵队列一样
    TYPE_ANGLE_ARMY_TRAIN       = 42, --戒律大厅：天使兵训练
    TYPE_FOREIGN_CIVI_TECH = 43, --外来文明科技
    TYPE_OCCUPY_ALLIANCE_RES = 44, --联盟新资源占领
    TYPE_OCCUPY_SKY_BUILD  = 45 , -- 天空战场占领
    TYPE_DESTROY_SKY_BUILD = 46 ,--天空战场摧毁
}

QID_MAX = 32767

MarchStateType =
{
    StateMarch = 0,
    StateOccupy = 1,
    StateReturn = 2,
}

ItemSpdMenu = 
{
    ItemSpdMenu_BuildingRemove = 0,
    ItemSpdMenu_ALL = 1, --——城建，造兵，科技，造陷阱，治疗
    ItemSpdMenu_Troop = 2,  --——行军
    ItemSpdMenu_Soldier = 3, --——造兵
    ItemSpdMenu_Heal = 4, -- 治疗
    ItemSpdMenu_Trap = 5, -- 造陷阱
    ItemSpdMenu_Science = 6, -- 科技
    ItemSpdMenu_City = 7, -- 城建
    ItemSpdMenu_DuanZao = 8, --锻造
    ItemSpdMenu_Alliance = 9,
    ItemSpdMenu_Mate = 10, --造材料
    ItemSpdMenu_HighTech = 11, --新科技
    ItemSpdMenu_JieLv = 12, --戒律大厅
    ItemSpdMenu_Civ_City = 13,  --【Awen】文明堡垒分城城建
    ItemSpdMenu_Tactical=14, --阵法研习
    ItemSpdMenu_RaceScience = 19,--【Awen】先祖之魂，与队列类型一致
    ItemSpdMenu_Extension = 20, --新城建,扩建(不走队列，为了支持一键加速而扩展,防止歧义,此处仅占位,并不使用)
    ItemSpdMenu_Armament = 21,--军械库
    ItemSpdMenu_ArmyReform = 22,--士兵改造
    ItemSpdMenu_ForeignCiviTech = 23,--外来文明科技
}

CCLoadSpriteType = 
{
    CCLoadSpriteType_NONE = 0,  --小白点
    CCLoadSpriteType_DEFAULT = 1,
    CCLoadSpriteType_GOODS = 2,
    CCLoadSpriteType_AVATARICON = 3,
    CCLoadSpriteType_EQUIP = 4,
    CCLoadSpriteType_MONSTER = 5,
    CCLoadSpriteType_MAP = 6,
    CCLoadSpriteType_MONSTERLAYERBUST = 7,
    CCLoadSpriteType_MONSTERLAYERLITTLE = 8,
    CCLoadSpriteType_HEAD_ICON = 9,
    CCLoadSpriteType_HEAD_ICON_BUST = 10,
    CCLoadSpriteType_HEAD_ICON_MIDDLE = 11,
    CCLoadSpriteType_ACTIVITY_RES = 12,
    CCLoadSpriteType_SCIENCE = 13,
    CCLoadSpriteType_RESOURCE = 14,
    CCLoadSpriteType_QUEST = 15,
    CCLoadSpriteType_WORLDCITY = 16,
    CCLoadSpriteType_COUNTRY_ICON = 17,
    CCLoadSpriteType_DRAGON_SKILL = 18,
}

OpenPanelType = {
    GOLD_PANEL = 0, 
    GOLD_PANEL_SUCCESS = 1,
    GOLD_BUTTON = 2, 
    GENERAL_OPEN = 3, 
    UPGRADE_OK = 4,
    UPGRADE_ADD = 5,
    ADD_TALENT = 6,
    RECHARGE_ACT = 7,
    MAIL_OPEN = 8,
    POINT_ACTIVITY_OPEN = 9,
    FB_SHARE_FEED = 17,
    FB_INVITE_FRIEND = 18
}

SPE_BUILD_EXCHANGE_UI     = 9990019
SPE_BUILD_PRESTIGE        = 9990027    -- 声望入口

LEVEL_SCENE      =  0
LEVEL_MINIMAP      =  1
LEVEL_POPUP_IN   =  2
LEVEL_GUI        =  3
LEVEL_POPUP      =  4
LEVEL_TIP        =  5
LEVEL_CONTROL    =  6
LEVEL_WORLD_UI   =  7
LEVEL_GUIDE      =  8
LEVEL_POP_TOUCH      =  9
LEVEL_SCENE_TRANSITION  = 10
LEVEL_SCENE_FOREVIEW    = 11
LEVEL_MAX         = 12
SCENE_ID_LOADING       =  0
SCENE_ID_MAIN          =  1
SCENE_ID_BATTLE        =  2
SCENE_ID_CROP          =  3
SCENE_ID_WOOD          =  4
SCENE_ID_PVE           =  5
SCENE_ID_GUI           =  6
SCENE_ID_IRON          =  7
SCENE_ID_BARRACKS      =  8
SCENE_ID_MARKET        =  9
SCENE_ID_IMPERIAL       = 10
SCENE_ID_WORLD          = 11
SCENE_ID_BATTLE2          = 12
SCENE_ID_DRAGON           = 13
SCENE_ID_NIGHTCITY        = 14
SCENE_ID_DUMMY            = 15
SCENE_ID_SMALLGAME     =16
SCENE_ID_PVE2023           =  17
SCENE_ID_NEWBATTLE         = 19
MSG_REPAY_INFO_INIT     = "repay.info.init"

SocialShareTriggerType = {
    eSocialShareTrigger_Null = 0,
    eSocialShareTrigger_AlianceHelp = 1,
    eSocialShareTrigger_DragonTowerResult = 1000,
    eSocialShareTrigger_OldPlayerRecall = 2000,
    eSocialShareTrigger_DragonBattle = 3000
}

TriggerEventPromotionType = {
    eTriggerEventPromotion_FirstPay = 0,
    eTriggerEventPromotion_CastleLevel = 1,
    eTriggerEventPromotion_KeepSignIn = 2,
    eTriggerEventPromotion_AllianceHelp = 3,
    eTriggerEventPromotion_PayAction = 4,
    eTriggerEventPromotion_CompletedRegist = 5,
    eTriggerEventPromotion_HireWorker = 6,
    eTriggerEventPromotion_Shopping = 7,
    eTriggerEventPromotion_Share = 8,
    eTriggerEventPromotion_ClickOnGold = 9,
    eTriggerEventPromotion_ClickOnGift = 10,
    eTriggerEventPromotion_SecondDayLogin = 11,
};

TileButtonState = { -- 世界地块按钮状态
    ButtonNone = -1,
    ButtonTeleport = 0,         -- 迁城
    ButtonOccupy = 1,
    ButtonProfile = 2,
    ButtonScout = 3,
    ButtonMarch = 4,        -- 攻击
    ButtonViewTroop = 5,
    ButtonGoHome = 6,
    ButtonRally = 7,
    ButtonEnterCity = 8,
    ButtonSupport = 9,          -- 士兵援助
    ButtonResourceHelp = 10,
    ButtonInformation = 11,
    ButtonExplore = 12,
    ButtonInvite = 13,
    ButtonGoto = 14,
    ButtonSpeedUp = 15,     -- 行军加速
    ButtonRecall = 16,
    ButtonRalliedTroops = 17,       -- 士兵集结
    ButtonMyKing = 18,
    AppointOfficals = 19,
    ButtonAddEffect = 20,
    ButtonAllianceAct = 21,
    ButtonWorldInviteTeleport = 22,
    ButtonBuilding = 23,
    ButtonStation = 24,
    ButtonRepair = 25,
    ButtonPlace = 26,
    ButtonGather = 27,
    ButttonTreasureMapSPD = 28,
    ButtonStorage = 29,
    ButtonRetreat = 30,
    ButtonFunction = 31,
    ButtonMarkLine = 32,
    ButtonOrderIcon = 33,
    ButtonTransKingdom = 34,
    ButtonKingdomWarRank = 35,
    ButtonSimplifyModelOn = 36,
    ButtonSimplifyModelOff = 37,
    ButtonFengShou = 38,
    ButtonSkill = 39,
    ButtonAlDonate = 40,
    ButtonCannon = 41,
    ButtonMass = 42, -- 捣乱
    ButtonBeautify = 43, -- 美化
    ButtonMassHelp = 44, -- 捣乱活动里面的帮助
    ButtonUpgrade = 45, -- 世界中联盟建筑升级按钮
    ButtonBossAttack = 46, -- 世界Boss攻打
    ButtonBossRank = 47, -- 世界boss攻打排名
    ButtonBossReward = 48, -- 世界Boss攻打奖励
    ButtonFisk = 49, -- 国库
    ButtonKingdomRally = 50, -- 王国集结
    ButtonPatrol = 51, -- 巡视
    ButtonNpcItem = 52 , -- 访问npc野怪
    ButtonBossCostItem = 53  , -- npcboss 攻击
    ButtonBattleMail = 54 , -- 邮件
    ButtonTreat = 55,
    ButtonAllianceShield = 56 , -- 盟友开罩
    ButtonArtilleryAttack = 57 , --大炮攻击
    ButtonHospitalInjured = 58 , -- 伤兵概况
    ButtonBarracks_Reward = 59, -- 奖励
    ButtonordLord         = 60, -- 领主详情
    ButtonSacrifice       = 61, -- 文明奇迹献祭
    ButtonStarMap         = 62, -- 文明奇迹星盘
    ButtonBuild           = 63, -- 文明堡垒建造
    ButtonVoidPortal      = 65, -- 虚空战场虚空之门
    ButtonVoidMap         = 66, -- 虚空战场虚空地图
    ButtonVoidBattlefield = 67, -- 虚空战场虚空战场
    ButtonCivilizationTimeLimit = 68,  -- 文明堡垒限时活动
    ButtonCOSSoldireInfo = 69,  --士兵消耗活动部队详情
    ButtonCOSDonateSoldire = 70, --士兵消耗活动捐兵
    ButtonCOSMainView = 71, --士兵消耗活动主界面
    ButtonExpeditionDetail = 72, --远征超级矿详情
    ButtonKingdomTransPortal = 73, --王国传送门
    ButtonKingdomTransBarrack = 74, --王国英雄
    ButtonKingdomTransBattle = 75, --战争准备
    ButtonCrown = 76, --八国国战海域之王
    ButtonTrrowCake = 77, --扔蛋糕
    ButtonCommercial = 78, --商旅
    ButtonStartPoint = 79,  -- 定位到起点
    ButtonEndPoint = 80,    -- 定位到终点
    ButtonMyTroop = 81,     -- 定位到部队
    ButtonMiracleDefence = 82, --奇迹保卫战建筑驻守
    ButtonGranaryRecord = 83,  --记录icon - 开仓放粮
    ButtonAllianceBuildStore = 84,  --联盟建筑贮藏
    ButtonAllianceStatueVisit = 85,  --联盟神像参拜
    ButtonAllianceShelterDonate = 86,  --联盟庇护所捐兵
    ButtonDragonBattleS8Npc = 87, --巨龙s8npc部队
    ButtonEkPlunder = 88, --八国国战资源掠夺
    ButtonShadowDragon = 89, --影龙情报
    ButtonHeroAwakenTrial = 90, -- 英雄觉醒试炼
    ButtonWorldCupDragonInfo = 91,  --世界杯龙情报
    ButtonExpeditionDonate = 92,  --远征捐献
    ButtonGrave = 1001, -- 墓地
    ButtonKingChangePalace = 1002,
    ButtonReset = 1003, --领土战，古堡和水井 重置
    ButtonResetDisable = 1004, --领土战，古堡和水井 重置
    ButtonSwerve = 1005, --领土战，沙漠之手 转向
    ButtonSwerveDisable = 1006, --领土战，沙漠之手 转向

    ButtonResTransport = 2001, --新资源运输
    ButtonBuildTransport = 2002, --联盟建筑信息

    ButtonTreeMove = 2020,--联盟树移动
    ButtonTreeWater = 2021,--联盟树浇灌
    ButtonTreeUp = 2022,--联盟树升级（占位，可以老的资源）
    
    --天空战场军政官
    ButtonSkyCommission =  3001, --天空战场任命
    ButtonSkyConstruct =  3002, --天空战场修建
    ButtonSkyArms =  3003, --天空战场军火
    ButtonSkyCampRank =  3004, --天空战场阵营排行榜
    ButtonSkyPersonRank=  3005, --天空战场个人排行榜

    --天空战场内政官
    ButtonSkyCamp =  3006, --天空战场阵营
    ButtonSkyTask =  3007, --天空战场任务
    
     --天空战场商店
    ButtonSkyShop =  3008, --天空战场商店

    ButtonSkyRecord = 3009, -- 战斗记录
    ButtonDBTWBuffUse = 3010, -- 巨龙领土战buff使用
    ButtonSkyShopClub = 3011, -- 可选建筑激活
    ButtonSkyBuildInfo = 3012, --新增建筑状态

    ButtonNewBossSummon = 3013,-- 新联盟boss召唤
    ButtonNewBossTrap = 3014,--猎龙陷阱
    ButtonNewBossReward = 3015,--奖励
};

ActivityStage = 
{
    ActivityStage_Running = 1, --  进行中
    ActivityStage_Comming = 2, --  即将进行
    ActivityStage_Preparing = 3, -- 准备中 或者  已经结束
}


PlayerType = { -- 玩家类型
    PlayerNone = -1,
    PlayerSelf = 0, -- 玩家自己
    PlayerAlliance = 1, -- 盟友
    PlayerOther = 2, -- 其他
    PlayerKing = 3, -- 王座
    PlayerTeamMate = 4, -- 小队队友
    PlayerSameCamp = 5, --同一个阵营 这里和盟友相同，暂时预留
}

MapType = { -- 地图类型
    DEFAULT_MAP = 0,
    NORMAL_MAP = 1, -- 正常地图
    SERVERFIGHT_MAP = 2, -- 远征
    DRAGON_MAP = 3, -- 巨龙
    NEUTRALLAND_MAP = 4, -- 中立地带
    ARENA_MAP = 5, -- 竞技场
    DESPOT_MAP = 6, --霸主战
    EMPIRE_MAP = 7, --帝王战
    ANCESTRAL_MAP = 8,   --先祖战场
    NATIONALWAR_MAP= 9, --八国国战
    CRAFT_MAP = 10, --世界争霸
    WORLDCUP_MAP = 11, -- 世界杯
    NIGHTARENA_MAP = 12, -- 夜之角斗场
    SEAWAR_MAP = 13, -- 新海域
};

SoilderDetailType = { -- 兵种类型 1步兵,2抢兵,3骑兵,4骑射,5弓,6弩,7投石,8冲车,100箭塔,101陷阱
    Infantry = 1,--步兵
    Pikeman = 2,--枪兵
    Cavalry = 3,--骑兵
    CavalryArcher = 4,--骑射
    Archer = 5,--弓
    Crossbowman = 6,--弩
    Catapult = 7,--投石
    BatteringRam = 8,--冲车
    ArrowTower = 100,--箭塔
    Fort = 101,--陷阱
}

spEventType = { -- spine动画事件类型
    SP_ANIMATION_START = 0,
    SP_ANIMATION_END = 1,
    SP_ANIMATION_COMPLETE = 2,
    SP_ANIMATION_DISPOSE = 3,
    SP_ANIMATION_EVENT = 4,
    SP_ANIMATION_INTERRUPT = 5,
}

FlyHintType = {
    FLY_HINT_LOGIN = 0,
    FLY_HINT_KING = 1,
    FLY_HINT_SYSTEM = 2,
    FLY_HINT_ALLIANCE_INVITE = 3,
    FLY_HINT_SHAKEALLIANCE = 4,
    FLY_HINT_WAR = 5,
    FLY_HINT_SERVER_STOP = 6,--为停服维护中进入游戏提示
    FLY_HINT_NORMAL = 7,--正常提示
    FLY_HINT_ACHIEVEMENT = 8,--成就提示
}

MailType = {
    MAIL_SELF_SEND = 0,         --0，个人栏
    MAIL_USER = 1,
    MAIL_SYSTEM = 2,            --2，系统邮件
    MAIL_SERVICE = 3,           --3，废弃
    MAIL_BATTLE_REPORT = 4,     --4，战报
    MAIL_RESOURCE = 5,          --5，资源
    MAIL_DETECT = 6,            --6，被侦查
    MAIL_GENERAL_TRAIN = 7,     --7，废弃
    MAIL_DETECT_REPORT = 8,     --8，侦查
    MAIL_ENCAMP = 9,            --9，占领地图点，宫殿，投石机等
    MAIL_FRESHER = 10,          --10，字面意思为新手邮件，未见使用
    MAIL_WOUNDED = 11,          --11，治疗
    MAIL_DIGONG = 12,           --12，废弃
    ALL_SERVICE = 13,           --13，可回复(GM 回复个人/全服)
    WORLD_NEW_EXPLORE = 14,     --14，世界探险邮件
    MAIL_SYSNOTICE = 15,        --15，系统提示
    MAIL_SYSUPDATE = 16,        --16，更新公告
    MAIL_ALLIANCEINVITE = 17,   --17，联盟邀请
    MAIL_ATTACKMONSTER = 18,    --18，野外打怪
    WORLD_MONSTER_SPECIAL = 19, --19，废弃
    MAIL_Alliance_ALL = 20,     --20，联盟邮件
    MAIL_RESOURCE_HELP = 21,    --21，未见使用
    MAIL_PERSONAL = 22,         --22，废弃
    MAIL_MOD_PERSONAL = 23,     --23，MOD
    MAIL_MOD_SEND = 24,         --24，MOD
    MAIL_ALLIANCEAPPLY = 25,    --25，申请加入联盟
    MAIL_INVITE_TELEPORT = 26,  --26，邀请迁城
    MAIL_ALLIANCE_KICKOUT = 27, --27，踢出联盟成员
    MAIL_GIFT = 28,             --28，邮件送礼
    MAIL_DONATE = 29,           --29，礼包赠送
    MAIL_WORLD_BOSS = 30,       --30，世界BOSS战报
    CHAT_ROOM = 31,             --31，客户端聊天室的类型标注（兼容历史的原生代码），游戏服废弃
    MAIL_ACTIVITY = 32,         --32，废弃
    MAIL_REFUSE_ALL_APPLY = 33, --33，拒绝申请加入联盟
    MAIL_ALLIANCE_PACKAGE = 34, --34，联盟礼包
    MAIL_ALLIANCE_RANKCHANGE = 35,      --35，联盟等级变化邮件
    MAIL_ALLIANCE_OFFICER = 36,         --36，联盟官职
    MAIL_AUDIO_SELF_SEND = 37,          --37，自己发的聊天语音
    MAIL_AUDIO_OTHER_SEND = 38,         --38，别人发的聊天语音
    MAIL_MOD_AUDIO_SELF_SEND = 39,      --39，自己发的MOD聊天语音
    MAIL_MOD_AUDIO_OTHER_SEND = 40,     --40，mod发的MOD聊天语音
    CHAT_ROOM_AUDIO = 41,               --41，聊天室语音，游戏服废弃
    MAIL_NEW_WORLD_BOSS = 42,           --42，世界boss
    MAIL_DRIFTING_SELF_SEND = 43,       --43，漂流瓶自己的消息
    MAIL_DRIFTING_OTHER_SEND = 44,      --44，漂流瓶别人的消息
    MAIL_EXPRESSION_USER_SELF_SEND = 45,--45，个人邮件自己发的表情
    MAIL_EXPRESSION_USER_OTHER_SEND = 46,--46，个人邮件别人发的表情
    CHATROOM_EXPRESSION = 47,           --47，聊天室发的表情
    MAIL_ALLIANCE_BOSS = 48,            --48，联盟boss
    MAIL_CIVILIZATION_CASTLE_SETTLE =49,--49，废弃
    MAIL_REPUTATION = 50,               --50，声望战报
    MAIL_H5_ACTIVITY = 51,              --51，H5活动邮件类型
    MAIL_KING_HELP = 52,                --52，国王援助
    MAIL_ALLIANCE_MARK = 53,            --53，联盟标记
    MAIL_WORLD_CUP_BOSS = 54,           --54，世界杯boss
    MAIL_ALLIANCEEMPLOYINVITE = 56,     --56，联盟雇佣邀请
}

---------------------
AvatarType_None = 0
AvatarType_Diamond = 98 --//钻石购买的
AvatarType_MysteryPiece = 99 -- //神秘碎片，神秘礼盒碎片购买的
AvatarType_Castle = 100 --//城堡皮肤 包括内城和外城
AvatarType_March = 101 --// 队列：行军皮肤
AvatarType_Ground = 102  --// 主城地表皮肤
AvatarType_ChatBg = 103 --// 聊天气泡
AvatarType_Nameplate = 104 --// 铭牌
AvatarType_CastleBubble = 105 --// 城堡上冒气泡
AvatarType_Protect = 106 --// 保护罩
AvatarType_HEHEHE = 107 -- 被莫名其妙占着了
AvatarType_CastleEffect = 108 --// 城堡上冒特效  和 105很像
AvatarType_Wings = 109  --// 翅膀
AvatarType_Civ = 110  --// 文明
AvatarType_CivFort = 114  --// 文明堡垒皮肤
AvatarType_HeadFrame = 115 -- // 头像框
AvatarType_Aura = 116 -- // 光环
AvatarType_HeroSkin = 117 --英雄出征皮肤
AvatarType_ActivityEffect = 118 --活动特效
AvatarType_Coin = 119 -- //金币购买的
AvatarType_ForthTag = 120 -- //闪耀宝钻，avatar商店第四个切页 这个切页可放置任何货币种类购买的商品(同一时期只能用一种货币)
AvatarType_TeleportEffect = 121 -- //迁城特效
AvatarType_Title = 122 --称号
AvatarType_InnerCastle = 123 --内城皮肤
AvatarType_InnerCommon = 124 --内城其它皮肤
AvatarType_BrilliantPearl = 125 --璀璨之珠，珍珠碎片
AvatarType_Item = 199
AvatarType_SkyCity_Skin = 200 --天空家园岛屿皮肤
AvatarType_MAX = 201


AvatarType_Coin_New = 1     --// 金币
AvatarType_Diamond_New = 2  --// 钻石
AvatarType_Goods_New = 3    --// 道具兑换
---------------------

MarchMethodType = {
    MethodBattle = 0,
    MethodScout = 1,
    MethodBarrack = 2,
    MethodDeal = 3,
    MethodRally = 4,
    MethodUnion = 5,
    MethodFieldMonster = 6,
    MethodYuanSolider = 7,
    MethodHeiqishi = 8,
    MethodWarehouse = 9,
    MethodChristmasMarch = 10,
    MethodBarbarian = 11,        -- 野蛮人城堡行军,
    MethodTerritoryWarehouseDonate = 12,         --  捐献联盟物资行军,
    MethodForMass = 13,      --  捣乱行军,
    MethodWorldBoss = 14,        -- 世界boss,
    KingdomTeamBattle = 15,          -- 王国集结-（集结进攻奇迹）  15,
    KingdomTeamAssembly = 16,        -- 参与王国集结   16,
    MethodNpcWorldBoss = 17,         -- npc世界 boss,
    ArenaTeamBattle = 18,        -- 竞技场组队集结 18,
    ArenaTeamAssembly = 19,      -- 竞技场参与组队集结 19,
    AllianceBossMethodType = 20,         --  联盟boss,
    CIVILIZATION_DEF = 21,       -- 21文明堡垒驻守行军  与服务器保持命名一致,
    CIVILIZATION_AID = 22,       -- 22文明堡垒援助行军,
    CIVILIZATION_ATTACK = 23,        -- 23文明堡垒攻击行军
    ARTILLERY_ATTACK = 25, -- 25大炮攻击
    MethodCAMP       = 26, -- 营地
    CivFortress2March = 27,     -- 文明堡垒分城驻守、援助、攻击
    NewWorldBossReward = 28, --新世界boss领奖出征
    VoidBattlefield = 29, -- 虚空战场在本服的行军
    SakuraTreeMarch = 30, -- 樱花树行军
    VoidBattlefieldInVacant = 31, -- 虚空战场在战场的行军
    COSDonateSoldireMarch = 32, -- 消耗士兵的行军
    HeroThemeScout = 33, --异国旅人侦查
    HeroThemeMonster = 34, --异国旅人侦查
    HeroThemeCollect = 35, --异国旅人采集
    super_camp = 36, --超级营地
    THROW_CAKE = 37, --扔蛋糕
    NationalWarBoss = 38, --八国王战boss
    NationalWarBossTeamAssembly = 39, --八国王战boss集结
    NationalWarBossTeamMarch = 40, -- 服务器boss出征
    GiftWarBox = 41,--礼物大战 
    treasureMapMarch = 43, -- 藏宝图行军
    DarkCivOne = 44, --暗黑文明城堡第一阶段
    DarkCivTwo = 46, --暗黑文明城堡第二阶段
    DarkCivThree = 45, --暗黑文明城堡第三阶段
    CiviMiracleDefence = 47, --奇迹保卫战黑骑士类型
    FightDeath = 48,    --领主死斗
    MethodGranary = 49,   -- 49 开仓放粮-粮仓
    MethodShelterDonateSoldier = 53, -- 53 向庇护所捐兵
    MethodShelterSoldierFight = 54, -- 54 庇护所援护
    MethodTeamRally = 55, -- 小队发起集结
    MethodTeamUnion = 56, -- 小队参与集结
    MethodStatueDismissSoldier = 57, -- 57 神像解散参拜行军队列
    MethodShadowDragonBoss = 59, -- 59影龙Boss参与奖
    ANNUA_SEVEN_NAP_MARCH = 60, -- 60永夜城引导npc
    GENERAL_AWAKE_CHALLENGE_MONSTER_MARCH = 61, -- 61玩家英雄觉醒试炼怪行军
    METHOD_BOSS_ATTACK = 65,--玩家向BOSS伊欧德行军
    METHOD_CLASH_CIV_ATTACK = 66,  -- 纷争古迹集结攻击
    METHOD_CLASH_CIV_RALLY = 67, -- 纷争古迹集结援助
    CAMP_TEAM_BATTLE = 68, -- 68 阵营集结(出发去敌军单位)
    CAMP_MEMBER_ASSEMBLY = 69, --69 阵营集结(去友方单位)
    WorldGift = 70, -- 70世界中通用的礼物
    WorldResourceItem = 71, --71 出征新道具资源田
    WORLD_HDBOSS_CAMP = 72, --敦煌boss
    WORLD_TERRITORY_DINNER_TABLE = 73, -- 73 联盟饭桌行军
    WORLD_TERRITORY_DINNER_TABLE_DONATE = 74, -- 74 联盟饭桌捐献行军
    WORLD_TERRITORY_RESOURCE = 75,--联盟新资源 - 金刚石、砂岩、大理石、花岗岩
    SKY_CAMP_REINFORCE = 85,--天空战场阵营援助
    CLASH_CIVILIZATION_GAIN_FALL = 86, -- 纷争捡古迹破碎材料
    DRAGON_BATTLE_GAIN_CRYSTAL = 87, -- 巨龙战场捡晶矿
}

AllServerRankType =
{
    KILL = 0,                            -- 全服杀敌榜
    LORD_POWER = 1,                      -- 全服领主角色战力榜
    TRAIN_POWER = 2,                     -- 全服领主训练部队战力榜
    ATTACK_WIN = 3,                      -- 全服领主进攻胜利次数榜
    DEFEND_WIN = 4,                      -- 全服领主防御胜利次数榜
    PLAY_POWER = 5,                      -- 全服战力榜
    AVATAR_SUM_EXP = 6,                  -- 全服图鉴点数
    KILL_RAISE = 7,                      -- 全服杀敌提升榜
    LORD_POWER_RAISE = 8,                -- 全服领主角色战力提升榜
    TRAIN_POWER_RAISE = 9,               -- 全服领主训练部队战力提升榜
    ATTACK_WIN_RAISE = 10,               -- 全服领主进攻胜利次数提升榜
    DEFEND_WIN_RAISE = 11,               -- 全服领主防御胜利次数提升榜
    PLAY_POWER_RAISE = 12,               -- 全服战力提升榜
    AVATAR_SUM_EXP_RAISE = 13,           -- 全服图鉴点数提升榜
}


AuctionType =
{
    RES         = 1, --资源
    SPEED_UP    = 2, --加速
    GAIN        = 3, --增益
    OTHER       = 4, --其他
}

BOX_UN_COMPLETE = 0
BOX_COMPLETE = 1
BOX_GET_REWARD = 2

USE_TOOL_CITY_MOVE = "city.move"
USE_TOOL_MARCH_CANCEL = "march.cancel"
USE_TOOL_COMMERCIAL_CANCEL = "commercial.cancel"
USE_TOOL_SKYCOMMERCIAL_CANCEL =  "skyCommercial.cancel"
USE_TOOL_SKYMINEESCORT_CANCEL =  "skyMineEscort.cancel"
USE_TOOL_SKYMINEESCORT_TEAM_CANCEL =  "skyMineEscortTeam.cancel"
USE_TOOL_MARCH_CANCEL_RALLY = "march.cancel.rally" --高级行军召回
MSG_TOOL_CHANGE = "msg.tool.change"
MSG_ITME_STATUS_TIME_CHANGE = "msg.item.status.time.change"
MSG_AVATAR_ITEM_USE = "MSG_AVATAR_ITEM_USE"
USE_TOOL_CHANGE_NAME = "change.nickName"
USE_TOOL_CHANGE_PIC = "change.pic"
USE_TOOL_VIP_PIC = "use.vip"
USE_TOOL_VIP_ACTIVITY = "use.vip.activity"
USE_TOOL_MATE_BOX = "use.mate.box"
MSG_TOOL_HOT_GET_RETURN = "msg.tool.hotget.return"
MSG_TOOL_MERCHANTE_LEAVE = "msg.tool.merchante.leave"
USE_TOOL_LOTTERY1 = "lottery.buy1"
USE_TOOL_LOTTERY2 = "lottery.buy2"
MSG_TOOL_FUSE = "msg_tool_fuse"
USE_TOOL_allianceDaily_addSend = "allianceDaily.addSend"
USE_TOOL_allianceDaily_addRefresh = "allianceDaily.addRefresh"
USE_TOOL_STAMINA = "use.stamina.tool"
USE_TOOL_WISH = "use.tool.wish"
USE_TOOL_EXP = "use.tool.exp"       --[awen-lvliang]使用领主经验道具
USE_TOOL_SHUIJING = "use.tool.shuijing" --使用水晶宝箱
USE_TOOL_PRODUCTSOLDIEREFT1 = "use.tool.productionSoldierEft1" --使用普通士兵单次造兵加成道具
USE_TOOL_PRODUCTSOLDIEREFT2 = "use.tool.productionSoldierEft2" --使用P6士兵单次造兵加成道具
USE_TOOL_PRODUCTSOLDIEREFT_NIGHT = "use.tool.productionSoldierEft.Night" --使用永夜兵单次造兵加成道具
USE_TOOL_PRODUCTSOLDIEREFT_ANGEL = "use.tool.productionSoldierEft.Angel" --使用天使兵单次造兵加成道具
USE_TOOL_MAKE_TRAP_EFFECT = "use.tool.make.trap" --X及陷阱单次制造数量加成
USE_TOOL_KILL_MONSTER_EFFECT = "use.tool.kill.monster" --下次杀怪加成道具
USE_TOOL_PRODUCTARMORY11 = "use.tool.productArmory11"
USE_TOOL_PRODUCTARMORY12 = "use.tool.productArmory12"
USE_TOOL_PRODUCTARMORY13 = "use.tool.productArmory13"
USE_TOOL_PRODUCTARMORYSOILDER11 = "use.tool.productArmorySoilder11"
USE_TOOL_PRODUCTARMORYSOILDER12 = "use.tool.productArmorySoilder12"
USE_TOOL_PRODUCTARMORYSOILDER13 = "use.tool.productArmorySoilder13"
USE_TOOL_ANSHUIJING = "use.tool.anshuijing" --使用暗水晶宝箱
SettingListPlayerId = "240020"
ThroneId = "240021" -- 王座id
SPECIAL_MONTH_CARD_ID_QJS = "763000" --奇迹石月卡
SCIENCE_SECEND_QUEUE = "80007" --科技二队列
USE_TOOL_TRADECARAVAN_CANCEL = "tradeCaravan.cancel"

MSG_SHOW_TIME_BAR = 'msg_show_time_bar' --建筑上的进度条

AAreaState = {
    Astate_None = -1,
    Astate_Building = 0, --建造中
    Astate_BeforeBuild = 1, --未出兵建造
    Astate_Garrison = 2, --已驻防
    Astate_UnGarrison = 3, --未驻防
    Astate_Damaged = 4, --破损-未采集
    Astate_FixIng = 5, --修理中
    Astate_Destroy = 6, --被摧毁中-采集中
    Astate_Donate = 7, --捐献状态
}

HFVIEWPORT_VIEW_TAG = 68686868

CityType = {
    CityMain = 1,       --主城
    CityCivFortress = 2,--文明堡垒分城
}

--审核状态
AuditType = {
    AuditOver = 0,--审核完毕
    Auditing = 1--审核中
}

-- iphoneX适配节点位置
NODEPOS_X = {
    BOTTOM = 1,
    CENTER = 2,
    TOP = 3,
}

MONTHCARD_EXP_TYPE = 6868

-- 跨服转场类型
BattleChangeType = {
    None = -1,  --不设置
    OwnServer = 0 , -- 回自己服
    EkWar = 1, -- 神秘海域
    Vein = 2, -- 矿脉
    Expedition = 3, -- 远征
    Ancient = 4, -- 远古
    Slaughter = 5, -- 杀戮
    Dragon = 6, -- 巨龙
    Overlord = 7, -- 霸主
    Craft = 8, --世界争霸
    Night_Arena = 9,    -- 决战暗影岛
    Clash = 10, -- 纷争战场
    PVE2023 = 11, -- pve活动战场
    SkyBattlefield = 12,--天空战场
    OtherServer = 100 , -- 其他未配置的情况
}

BankViewType = {
    BANK_INVESTMENT = 1, -- 投资
    BANK_FINANCE    = 2, -- 理财
}

BankProductType = {
    GOLD = "1",    -- 1为金币
    DIAMOND = "2", -- 2为钻石
    GOODS = "3",   -- 3为道具
}

DynamicResource = {
    DRAGON_CAVE     = "dragonCave",
    NewHero         = "NewHero",
    DIY_MASS_FACE   = "diy_mass_face",
}




MessageType = {
    MSG_TROOPS_BACK                 = "msg_troops_back",
    MSG_TROOPS_BATTLE_LOAD          = "msg_troops_battle_load",
    MSG_TROOPS_TIME                 = "msg_troops_time",
    MSG_BATTLEHERO_SELECTED_HERO    = "msg_battlehero_selected_hero",
    MSG_BATTLEHERO_SELECTED_DRAGON  = "msg_battlehero_selected_dragon",
    MSG_CLOSE_CHALLENGEPOPVIEW      = "msg_close_challengePopView",
    MSG_CORRECT_MARCH_NUM           = "msg_correct_march_num",
    MSG_DRAGON_CANCEL_GUARD         = "msg_dragon_cancel_guard",          --【awen】龙取消驻守
    MSG_BATTLEVIEW_AORMATION        = "msg_battleview_aormation",
    MSG_BATTLEVIEW_MARCH            = "msg_battleview_march",
    MSG_SOILDERSET_UPDATE           = "msg_soilderSet_update",
    MSG_WORLD_MARCH_CHECK_CALLBACK  = "world_march_check_callback",     -- 检测出征协议回传信息给lua
    MSG_WORLD_MARCH_CALLBACK        = "world_march_callback",           -- 出征协议回传信息给lua
    MSG_WORLD_MARCH_CALLBACK_CLOSE  = "world_march_callback_close",     -- 出征协议回调关闭对话框
    MSG_BATTLE_VIEW_BUFF            = "msg_battle_view_buff",           -- 出征增益界面
    MSG_SEND_BATTLE_VIEW_BUFF_CMD   = "msg_send_battle_view_buff_cmd",  -- 请求刷新出征增益界面数据
    MSG_BATTLE_ACTIVE_BUFF_TABLEVIEW = "msg_battle_active_buff_tableview", -- 刷新出征生效增益/技能界面列表
    MSG_TIANDAO_BOX_VIEW_TASK       = "msg_tiandao_box_view_task",      -- 天道宝箱任务
    MSG_TIANDAO_BOX_UPGRADE_VIEW    = "msg_tiandao_box_upgrade_view",   -- 更新天道宝箱升级界面
    MSG_UPDATE_BATTLE_PARAMS        = "MSG_UPDATE_BATTLE_PARAMS",       -- 更新出征界面参数
    MSG_COMMERCIAL_MARCHTIME        = "COMMERCIAL_MARCHTIME",           -- 商旅更新出征时间
    MSG_SKYCOMMERCIAL_MARCHTIME     = "SKYCOMMERCIAL_MARCHTIME",           -- 商旅更新出征时间
    MSG_SKYMINEESCORT_MARCHTIME     = "SKYMINEESCORT_MARCHTIME",           -- 矿车出时间
    MSG_ACHIEVEMENT_STAGEREWARD     = "MSG_ACHIEVEMENT_STAGEREWARD",    -- 荣誉墙阶段奖励
    MSG_MEDAL_TOUCH                 = "MSG_MEDAL_TOUCH",                -- 印记装备
    ACHIEVEMENT_STATE_CHAGE         = "ACHIEVEMENT_STATE_CHAGE"         -- 成就数据更新
}

SOILDERTYPE = {
    BU                  = 1,
    QI                  = 2,
    GONG                = 3,
    CHE                 = 4,
    SENG                = 5,
    GLORY6BU            = 6,  -- 荣耀6兵种
    GLORY6QI            = 7,
    GLORY6GONG          = 8,
    GLORY6CHE           = 9,  -- 格朗达重锤
    GLORY6CHE_ELEPHANT  = 10, -- 2019-11-01 新增象兵
    HERO                = 100,
    DRAGON              = 101,
    AvatarFigure        = 200, -- 动画形象替换, 后面需保留是个数字，用于拓展
    NEWHEROTRAINING     = 300,
}

ChannelMsgType = {
    CHANNEL_TYPE_COUNTRY = 0,
    CHANNEL_TYPE_ALLIANCE = 1,
    CHANNEL_TYPE_USER = 2,
    CHANNEL_TYPE_CHATROOM = 3,
    CHANNEL_TYPE_OFFICIAL = 4,
    CHANNEL_TYPE_ALLIANCE_SHARE = 5,
    CHANNEL_TYPE_CUSTOM_CHAT = 6,
    CHANNEL_TYPE_BATTLE = 7,
    CHNNAEL_TYPE_TEAM = 15, -- 小队
    
    CHNNAEL_TYPE_CAMP = 1000, -- 阵营
    CHANNEL_TYPE_COMMON_BATTLE = 1002, -- (天空)战场
    CHANNEL_TYPE_BATTLE_CAMP = 1003, -- (天空)战场阵营
}
--小兵种
ArmEnumType = {
    ARM_BU           = 1,
    ARM_QIANG        = 2,
    ARM_RIDE         = 3,
    ARM_RIDE_SHE     = 4,
    ARM_GONG         = 5,
    ARM_NU           = 6,
    ARM_TOU_SHI_BING = 7,
    ARM_CHE          = 8,
}
--大兵种
ArmyEnumBigType = {
    ARM_BU = 1,
    ARM_QI = 2,
    ARM_GONG = 3,
    ARM_CHE = 4,
}
PveTrainingType = {
    PveHeroTraining = -1,
}

TreasureFamType = {
    TreasureFamMonster = -101,  -- 秘境守卫
    TreasureFamMine = -102,     -- 秘境矿产
}

ArenaBattleType = {
    ArenaBattle = -68,          -- 竞技场战斗
    AllianceDuelBattle = -69,   -- 联盟对决
}

ChatType = {
    CHAT_TYPE_COUNTRY               = 0,
    CHAT_TYPE_SELF                  = 1,
    CHAT_TYPE_ALLIANCE              = 2,
    CHAT_TYPE_INVITE                = 3,
    CHAT_TYPE_BATTLE_SHARE          = 4,
    CHAT_TYPE_DETECT_SHARE          = 5,
    CHAT_TYPE_NOTICE                = 6,
    CHAT_TYPE_EQUIP_SHARE           = 7,
    CHAT_TYPE_ALLIANCE_JOIN         = 8,
    CHAT_TYPE_ALLIANCE_RALLY        = 9,
    CHAT_TYPE_LOTTERY_SHARE         = 10,
    CHAT_TYPE_ALLIANCETASK_SHARE    = 11,
    CHAT_TYPE_RED_PACKAGE           = 12,
    CHAT_TYPE_FAVOR_SHARE           = 13, -- 13
    CHAT_TYPE_ALLIANCE_TREASURE     = 14, -- 14
    CHAT_TYPE_AUDIO                 = 15, -- 15
    CHAT_TYPE_ALLIANCEHELP          = 16, -- 16
    CHAT_TYPE_ALLIANCEOFFICER       = 17, -- 17
    CHAT_TYPE_ALLIANCE_USESKILL     = 18, -- 18联盟使用技能
    CHAT_TYPE_STEAL_FAILED          = 19, -- 偷窃失败
    CHAT_TYPE_ALLIANCE_CANNONATTACK = 20, -- 20 联盟大炮攻击信息发送
    CHAT_TYPE_MONSTER_FIRST_KILL    = 21, -- 21
    CHAT_TYPE_NEW_BATTLE_REPORT     = 22, -- 22
    CHAT_TYPE_VIP_GIFTBOX_SHARE     = 23, -- 23 vip宝箱
    CHAT_TYPE_DRAGON_SHARE          = 30, -- 30 龙分享
    CHAT_TYPE_KINGDOM_RALLY         = 31, -- 31 王国集结
    CHAT_TYPE_COMMON_SHARE          = 32, -- 32 通用分享
    CHAT_TYPE_GOLDEN_BOX            = 33, -- 33 宝箱
    CHAT_TYPE_FOURTHANNIVERSARY     = 34, -- 四周年集画分享求助
    CHAT_TYPE_FOURTHANNIVERSARYGOLD = 35, -- 四周年集画抽奖分享
    CHAT_TYPE_ANCESTOR              = 36, --【Awen】先祖战场
    CHAT_TYPE_ALLIANCE_SYSTEM       = 37, -- 联盟系统
}

DartsState =
{
    --空 理论上不存在此状态
    Null = 0,
    --接镖中
    Receive = 1,
    -- 休息
    Rest = 2,
    -- 运输
    Transfer = 3,
    -- 被攻击停了
    Attack = 4,
    -- 修整中 夺回镖车会持续此状态一段时间
    Repair = 5,
    -- 结束 此状态存在server 
    Finish = 6,
}

StationName = 
{
    "41576061",
    "41576062",
    "41576063",
    "41576064",
}

--低矮屏设计分辨率高度
DESIGN_VIEW_MIN_HEIGHT = 1136
--怀旧服本地key
SHARED_USERDEFAULT_IS_GREEN_SERVER = "sharedUserDefaultIsGreenServer"
--怀旧服id偏移
GREEN_SERVER_ID_OFFSET = 10000

eBattleType = {
    eBattleType_PVE         = 0,
    eBattleType_PVP         = 1,
    eBattleType_MINE        = 2,  -- 矿战:包含普通资源,矿脉资源,资源战的田
    eBattleType_CITY        = 3,  -- 攻城:包含1、玩家城堡。2、可以联盟集结攻击的建筑，都属于攻城（除了联盟建筑外）。3、巨龙季后赛小水晶
    eBattleType_CAMP        = 4,
    eBattleType_DIGONG      = 5,
    eBattleType_MONSTER_SIEGE   = 6,
    eBattleType_TERRITORY       = 7,
    eBattleType_BARBARION       = 8,
    eBattleType_BASTTILE        = 9,
    eBattleType_DRAGONTOWER     = 10,
    eBattleType_GENERALCHALLENGE    = 11,
    eBattleType_CIVILIZATION_CASTLE = 12,
    eBattleType_LEADER_BOSS         = 13,  --首领怪
    eBattleType_NEW_GENERAL_CHALLENGE   = 14, --新英雄试炼
    eBattleType_TREASURE_FAM_PVE    = 15, --秘境宝藏pve
    eBattleType_TREASURE_FAM_PVP    = 16, --秘境宝藏pvp
    eBattleType_NEW_CAMP_PVE        = 17, --营地功能
    eBattleType_NEW_CAMP_PVP        = 18, --营地功能
    eBattleType_CIVILIZATION_CASTLE_REPORT = 19, --文明堡垒被掠夺战报邮件，其实此时没发生战斗，但是要显示在战报中
    eBattleype_LADDER_REPORT        = 20,  --天梯竞技场
    eBattleType_SUPER_CAMP_PVE        = 21, --超级营地功能
    eBattleType_ALLIANCE_DUEL         = 22,  --联盟对决
    eBattleType_DARKCIV_ONE           = 23, --名城第一阶段
    eBattleType_COMMERCIAL            = 24, --商镖
    eBattleType_CIVIDEFENCE           = 25, --奇迹保卫战
    eBattleType_DEATH_MATCH           = 26, --死斗
    eBattleType_DRAGON_BATTLE_NPC     = 27, --巨龙建筑打NPC
    eBattleType_PEAK_LADDER           = 29, --巅峰竞技场
    eBattleType_CONFERENCETOURNAMENT  = 31, --联盟锦标赛
    eBattleType_GENERAL_AWAKE_CHALLENGE_FIGHT = 32, --英雄试炼觉醒战斗
    eBattleType_VIRTUAL_GOD           = 33, --幻兽
    eBattleType_VAMPIRE_FIGHT         = 34,  -- 暗影领主
    eBattleType_POWER_VERIFY_FIGHT    = 35,  -- 战力验证
}

UIComponent_Alliance_Invite_Tag = 10000000

-- 超链接跳转类型
HyperType = 
{
    HyperTypeActivity = 1, -- 活动
    HyperTypeBuilding = 2, -- 建筑
    HyperTypeWorldCoord = 3, -- 坐标
    HyperTypeBag = 4, -- 背包
    HyperTypeLiBao = 5, -- 礼包
    HyperTypeYueKa =6, -- 月卡
    HyperTypeWeb = 7, -- 外部链接
}

-- 需要特殊处理的旗帜列表
SpecialRegion = {
    CN = true,
    HK = true,
    MO = true,
    TW = true,
}

-- 巨龙战役状态
DragonBattleState = {
    global = 0,
    apply = 1,
    prepare = 2,
    fight = 3,
    updateRank = 4,
    award = 5,
    over = 6,
    sortRank = 7,
    hour_apply = 8,
    hour_prepare = 9,
    hour_fight = 10,
    hour_fight_over = 11,
    hour_award = 12,
    hour_over = 13,
    hour_global = 14,
    season_over = 15,
    season_award = 16,
    season_sleep = 17,
    rank_apply = 18, --18 排行榜报名
    rank_cal = 19, --19 排行榜结算中
    champion_choose_group = 20,--20 64强选分组
    champion_group_end = 21, --21 冠军组小组赛结束时间
    champion_draw = 22,--22 冠军组抽签（小组赛和淘汰赛之间）
    champion_area = 23,--23 冠军组淘汰赛（决赛除外）
    champion_final = 24,--24 冠军组决赛
}

--龙技能类型
EDragonSkillType = 
{
    Battle = 1, --战斗
    Develop = 2, --发展
    Assist = 3, --辅助
}


-- 聊天频道
-- https://git.elex-tech.com/opt-connect/document/wikis/COK-ChannelType%E7%BA%A6%E5%AE%9A
ChatChannelType = {
    COUNTRY     = 0, -- 国家频道
    ALLIANCE    = 1, -- 联盟频道
    PRIVATE     = 2, -- 私聊频道
    NORMAL      = 3, -- 普通聊天室
}

-- BuildInfo中m_scene场景类型
BuildSceneType = {
    MainCity = 1,
    NightCity = 2,
}

-- 作用号定义
EffectType = {
    AddNewTroop = 601, --第六队士兵配置的作用号
}

-- 纷争阶段
FACTION_STATE = {
    CLOSE_STATE         = 0,    -- 关闭阶段
    WAITING_STATE       = 1,    -- 准备阶段
    MATCHING_STATE      = 2,    -- 宣战阶段
    ANNOUNCING_STATE    = 3,    -- 公示阶段
    FIGHTING_STATE      = 4,    -- 纷争阶段
    AWARD_STATE         = 5,    -- 结算阶段
    FINAL_RANK_STATE    = 6,    -- 赛季结算阶段（冲刺）
    FINAL_AWARD_STATE   = 7,    -- 赛季结束阶段（兑换）
}

-- 纷争古迹状态
CLASH_CIVI_STATE = {
    CLOSE_STATE = 0,    -- 关闭 
    FIGH_STATE  = 1,    -- 争夺
    END_STATE   = 2,    -- 结束
}

-- 亚特兰蒂斯boss副本
RAID_STATE = {
    NOT_OPEN         = 0, -- 未开启
    SIGNUP_STATE     = 1, --报名
    FIGHT            = 2, --战斗阶段
    FIGHT_END        = 3, --战斗结束
    ACTIVITY_END     = 4, --结束
}

RAID_ACCESS = {
    MEMBER = 0, --队员
    LEADER = 1, --队长
    VICE_LEADER = 2, --副队长
    VIEWER = 3, --观众
}

RAID_ROLE = {
    ORDINARY = 0, --普通
    TANK = 1, --坦克
}

RedTipsModuleTypeEnum = 
{
    DRAGON_STORE_MALL = 1,      -- 龙裔商店
}

--联盟副本boss 点类型
RaidMapTileType = {
    FREE = 0, --空闲点0
    PLAYER_CITY = 1, --玩家城堡1
    MONSTER = 2, --小怪2
    BOSS = 3, --boss3
    BOSS_RANGE = 4, --副点4
    T_PLAYER_CITY = 5, --坦克玩家城堡5
    T_PLAYER_CITY_RANGE = 6, --坦克玩家副点6
    BOSS_SEPARATION = 7, --boss分身1
    BOSS_SEPARATION1 = 8, --boss分身2
    MONSTER_BIG = 9,--4个字也怪
    MONSTER_BIG1 = 10,--4个字也怪副点
}

PveDailyRecordType = {
    BIRTH = 1,                      --"出生,{0}进入时空之门，出生点{1}"), //
    ATK = 2,                        --"进攻,{0}向敌人进攻，{1}"), //
    EXPLORE_MONSTERS = 3,           --"探索发现怪,{0}探索到敌人，{1}"), //
    FIGHT_SUCC = 4,                 --"战斗成功,{0}战斗成功，{1}"), //
    FIGHT_FAIL = 5,                 --"战斗失败,{0}战斗失败，{1}"), //
    FIND_BUILD = 6,                 --"发现建筑,发现{0}！"), //
    START_BUILD = 7,                --"开始修建,{0}出发修建{1}"), //
    BUILD_FINSH = 8,                --"修建完成,{0}修建完成！{1}"), //
    HEAL = 9,                       --"治疗,{0}治疗了{1}士兵，{2}"), //
    RECRUIT = 10,                   --"招募,{0}招募了{1}士兵，{2}"), //
    DYING = 11,                     --"濒死,{0}没有士兵了，濒死状态。快去救他{1}。"), //
    ASSIST = 12,                    --"援助,{0}援助了{1}"), //
    ASSEMBLE = 13,                  --"集结,{0}开启了集结，{1}"), //
    KICKED_ASSEMBLY = 14,           --"被踢出集结,{0}被踢出集结队伍。"), //
    FALL_EXPECTED_POSITION = 15,    --"没有落到预期位置,由于目标点数据变化等原因，{0}落在了{1}"), //
    BOSS_FIGHT = 16,                --"BOSS战,{0}报名了BOSS战，快去参加。"), //
    BOSS_FIGHT_SUCC = 17,           --"BOSS战斗成功,BOSS挑战成功，{0}人参加，耗时{1}，{2}"), //
    BOSS_FIGHT_FAIL = 18,           --"BOSS战斗成功,BOSS挑战失败，{0}人参加，耗时{1}，{2}"), //
    BOSS_FIGHT_SUCC_REWARD = 19,    --击败了{0}，已为全员发放奖励
    EXPLORE_FORT = 23,              --{0}探索了要塞，击杀了{1}个怪物，获得了{2}份奖励，{3}
}

PveSearchType = {
    FOG = 1,        -- "迷雾"
    MOVE = 2,       -- "移动"
    EXPLORE = 3,    -- "探索"
    HEAL = 4,       -- "治疗"
    RECRUIT = 5,    -- "招募"
    MONSTER = 6,    -- "怪物"
    DONATE = 7,     -- "捐献建筑"
}

PveStage = {
    CLOSE_STATE     = 0,    --休息阶段
    WAITING_STAGE   = 1,    --准备阶段
    MATCHING_STAGE  = 2,    --活动阶段
    AWARD_STAGE     = 3,    --结算阶段
}
PveTaskType = {
    PVETASK_PLOT    = 1,    --剧情
    PVETASK_SEASON  = 2,    --赛季
    PVETASK_URGENT  = 3,    --紧急
    PVETASK_PERSONAL  = 4,  --个人成就
}
-- 主阶段类型
SkyMainStageType = {
    SKYMAIN_END   = -2,       -- 结束
    SKYMAIN_OFF   = -1,       -- 关闭状态
    SKY_MATCH = 1,        -- 匹配阶段
    SKY_FIGHT = 2,        -- 战斗阶段
    SKY_SETTLEMENT = 3    -- 结算阶段
}
-- 子阶段类型
SkyStageType = {
    SKY_OVER = -2,             -- 结束
    SKY_OFF = -1,              -- 关闭
    SKY_REGISTRATION = 1,      -- 报名
    SKY_PUBLICITY = 2,         -- 公示
    SKY_COMPENSATE = 3,        -- 补偿
    SKY_ELECT = 4,             -- 领袖选举
    SKY_RESET = 5,             -- 休息阶段
    SKY_DAILY = 6,             -- 日常阶段
    SKY_ESCORT = 7,            -- 护送阶段      
    SKY_RESET_2 = 8,           -- 休息阶段
    SKY_DAILY_2 = 9,           -- 日常阶段
    SKY_WAR = 10,              -- 大战阶段                       
    SKY_RESULT = 11,           -- 结算阶段
    SKY_SEASON = 12,           -- 赛季展示
}
-- 阵营玩家职位类型
SkyCampPosType = {
    SKY_POS_NORMAL   = 0,      -- 普通
    SKY_POS_LEADER   = 2,      -- 领袖
    SKY_POS_OFFICIAL = 1       -- 官员

}
--天空战场轮休阶段类型
RRPeriodType = {
    REST = 1, -- 休息
    SING_UP = 3, -- 补签
    CHANGE_CAMP = 2, -- 换营
}
-- 英雄分类tab
HERO_TAB_TYPE = {
    HERO_TAB_ALL     = 0, -- 全部
    HERO_TAB_COMBAT  = 1, -- 战斗
    HERO_TAB_DEV     = 2, -- 发展
    HERO_TAB_SUPPORT = 3, -- 辅助
}

HERO_SUBTYPE = {
    "ICON_leixingtubiao_quanbu.png",
    "ICON_leixingtubiao_zhandou.png",
    "ICON_leixingtubiao_fazhan.png",
    "ICON_leixingtubiao_fuzhu.png",
}

Filter_ConditionType = {
    Equal = 0,--等于
    UnEqual = 1,--不等于
}
Filter_GetValueType = {
    FromXML = 0,
    FromData = 1,
    FromLuaXML = 2,
}
-- 编队类型
NB_BATTLE_MARCH_TYPE = {
    DEF = 0,                    -- 防御
    ATK = 1,                    -- 攻击
    HELP = 2                    -- 援助

}

NB_BATTLE_MARCH_STATE = {
    NONE  = 0,                  -- 无
    MARCH  = 1,                 -- 出征
    HELP = 2,                   -- 援助
    PENDING = 3,                -- 集结
    HEALING = 4,                -- 恢复
    FIGHT_WAIT = 5,             -- 战斗等待
    BACK = 6,                   -- 撤回
    FIGHT = 7                   -- 战斗中
}

NB_BATTLE_USER_STATE = {
    none = 0, -- 静止
    move = 1, -- 移动
    recall = 2, -- 撤回
}

-- 主阶段类型
NB_BATTLE_STAGE = {
    NB_STAGE_END   = -2,       -- 结束
    NB_STAGE_OFF   = -1,       -- 关闭状态
    NB_STAGE_MATCH = 1,        -- 匹配阶段
    NB_STAGE_READY = 2,        -- 准备阶段
    NB_STAGE_FIGHT = 3,        -- 战斗阶段
    NB_STAGE_SETTLEMENT = 4    -- 结算阶段
}

NB_BATTLE_SUB_STAGE = {
    NB_SUB_STAGE_CLOSE = 0,                 -- 关闭
    NB_SUB_STAGE_MATCH = 1,                 -- 匹配
    NB_SUB_STAGE_READYDING = 2,             -- 准备阶段中
    NB_SUB_STAGE_READY = 3,                 -- 准备阶段
    NB_SUB_BATTLE_TRUCEPERIOD = 4,          -- 休息阶段
    NB_SUB_WAGEWAR_READY = 5,               -- 宣战准备阶段
    NB_SUB_STAGE_WAGEWAR = 6,               -- 宣战阶段
    NB_SUB_STAGE_ACTIONPERIOD = 7,          -- 行动阶段    
    NB_SUB_STAGE_BATTLE = 8,                -- 战斗阶段
    NB_SUB_BATTLE_TRUCE = 9                 -- 休战
   
}

-- 周年庆11活动阶段状态
ANNI11_ACT_STATE = {
    PREVIEW = 1,               -- 预览(预告期)
    PREVIEW_REWARD = 2,        -- 灰度
    RUNNING = 3,               -- 进行中
    SHOW = 4,                  -- 结算
}

-- 新镖车枚举
NEW_CARAVAN_TYPE = {
    GREEN = 1,                 -- 绿色
    BLUE = 2,                  -- 蓝色
    PURPLE = 3,                -- 紫色
    YELLOW = 4,                -- 黄色
}

-- 飞区2025枚举
CHANGE_SREVER_PHASE = {
    CLOSE = 0, -- 关闭阶段
    PREPARE = 1, -- 准备阶段
    SIGNUP = 2, -- 报名阶段
    SHOW = 3, -- 展示阶段
    TRANSFER = 4, -- 转移阶段
    INVITE = 5, -- 邀请阶段
    RECOVERY = 6, -- 补飞阶段
}

NEW_CARAVAN_TEXTURE = {
    {
        people = "TradeCaravan_yabiao_manbg_04.png",
        icon = "TradeCaravan_yabiao_icon_lv.png",
        bg1 = "TradeCaravan_yabiao_bg_003.png",
        bg2 = "TradeCaravan_yabiao_bg_lv001.png",
        bg3 = "TradeCaravan_yabiao_bg_03.png",
        bg4 = "TradeCaravan_yabiao_bg_lv.png",
        spar_name = "53109937",
        caravan_name = "53109941",
    },
    {
        people = "TradeCaravan_yabiao_manbg_03.png",
        icon = "TradeCaravan_yabiao_icon_lan.png",
        bg1 = "TradeCaravan_yabiao_bg_004.png",
        bg2 = "TradeCaravan_yabiao_bg_lan001.png",
        bg3 = "TradeCaravan_yabiao_bg_04.png",
        bg4 = "TradeCaravan_yabiao_bg_lan.png",
        spar_name = "53109938",
        caravan_name = "53109942",
    },
    {
        people = "TradeCaravan_yabiao_manbg_02.png",
        icon = "TradeCaravan_yabiao_icon_zi.png",
        bg1 = "TradeCaravan_yabiao_bg_002.png",
        bg2 = "TradeCaravan_yabiao_bg_zi001.png",
        bg3 = "TradeCaravan_yabiao_bg_02.png",
        bg4 = "TradeCaravan_yabiao_bg_zi.png",
        spar_name = "53109939",
        caravan_name = "53109943",
    },
    {
        people = "TradeCaravan_yabiao_manbg_01.png",
        icon = "TradeCaravan_yabiao_icon_cheng.png",
        bg1 = "TradeCaravan_yabiao_bg_001.png",
        bg2 = "TradeCaravan_yabiao_bg_jin001.png",
        bg3 = "TradeCaravan_yabiao_bg_01.png",
        bg4 = "TradeCaravan_yabiao_bg_jin.png",
        spar_name = "53109940",
        caravan_name = "53109944",
    }
}

