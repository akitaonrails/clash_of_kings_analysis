-- @Author: tangwen
-- @Date:   2019-11-25 13:59:59
-- @Last Modified by:   haoyanwei
-- @Last Modified time: 2020-03-05 10:42:05
local JumpHandler = {}
local actionHander = {}
actionHander.delaySchedule = nil

for i = 1, 16 do
	JumpHandler[i] = {}
end

for i=100,117 do
	JumpHandler[i] = {}
end

JumpHandler[gtblGoType.integrateMainView_MonthCard] = {}

local FUN_BUILD_BARRACK1 = 423000	--兵营

--局部函数声明
local showReviveView
local showReviveOpenView
local checkBuildIsOpen

local function goMainScene()
	local currentSceneId = SceneController:call("getCurrentSceneId")

    if currentSceneId ~= SCENE_ID_MAIN then
        if currentSceneId == SCENE_ID_WORLD then
		    WorldController:call("getInstance"):setProperty("beHasWorldBackData", true)
        end
        
        local world = WorldMapView:call("instance")
        if world then
            world:call("leaveWorld")
        else
            SceneController:call("gotoScene", SCENE_ID_MAIN)
        end
    end
end

local function goFindResTileView(goIndex)
    PopupViewController:call("forceClearAll", true)
	if SceneController:call("getCurrentSceneId") ~= SCENE_ID_WORLD then
		SceneController:call("gotoScene", SCENE_ID_WORLD)
	end
    params = {goIndex = goIndex}
	local lua_path = "game.WorldMapView.FindResTileViewV4_41"
	local FindResTileView = Drequire(lua_path)
	local view = FindResTileView:create(params)
	PopupViewController:call("addPopupView", view)
end

local function isInAlliance()
    --是否加入联盟
    local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
    if not playerInfo:call("isInAlliance") then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("111138"))
        PopupViewController:call("removeAllPopupView")
    	LuaController:call("openJoinAllianceView")
        return false
    end
    return true
end

JumpHandler[ 1 ] = function( goType, goItemId,currentSceneId,delayNode,moveToBuildByTypeAndId )
   if currentSceneId == SCENE_ID_MAIN then
        moveToBuildByTypeAndId(false,goItemId)
   else
        SceneController:call("gotoScene", SCENE_ID_MAIN)
        runTimeDelayFunc(delayNode,function()
            moveToBuildByTypeAndId(false,goItemId)
        end,2)
   end        
end

JumpHandler[ 2 ] = function( goType, goItemId )
	-- UIComponent
	UIComponent:call("onMoveAndPlay", tonumber(goItemId))
end

JumpHandler[ 3 ] = function( goType, goItemId )
   -- world
   UIComponent:call("onMoveAndPlay", tonumber(goItemId))
end

JumpHandler[ 4 ] = function( goType, goItemId,currentSceneId,delayNode,moveToBuildByTypeAndId )
	--spebuild
	if currentSceneId ~= SCENE_ID_MAIN then
	   SceneController:call("gotoScene", SCENE_ID_MAIN)
	   runTimeDelayFunc(delayNode,function()
		   moveToBuildByTypeAndId(true, goItemId)
	   end,2)
	else
	   moveToBuildByTypeAndId(true, goItemId)
	end        
end

JumpHandler[5][ "57236" ] = function( goType, goItemId )
	local view = Drequire("game.WelfareIntegrate.WelfareIntegrateMainView"):create()
	PopupViewController:addPopupInView(view)
end

JumpHandler[ 6 ] = function( goType, goItemId )
	   -- 跳转到内城指定位置
	   goItemId = tostring(goItemId)
	   local t = string.split(goItemId, ",")
	   local scene = ImperialScene:call("getInstance")
end

JumpHandler[7][ "1" ] = function( goType, goItemId ) 
	PopupViewController:call("removeAllPopupView")
	LuaController:call("openBagView", 0)
end

JumpHandler[7][ "2" ] = function( goType, goItemId ) 
   PopupViewController:call("removeAllPopupView")
   LuaController:call("openBagView", 1)
end

JumpHandler[7][ "3" ] = function( goType, goItemId ) 
	PopupViewController:call("removeAllPopupView")
	UIComponent:call("onMailClick", nil)
end

JumpHandler[7][ "4" ] = function( goType, goItemId ) 
    if isFunOpenByKey("training_enter") then
        local dict = CCDictionary:create()
        dict:setObject(CCString:create("Training1View"), "name")
        LuaController:call("openPopViewInLua", dict)
    else
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("146313"))	--146313=功能暂未开放，敬请期待！
    end
end

JumpHandler[7][ "10" ] = function( goType, goItemId ) --打开礼包界面
	local view = Drequire("game.LiBao.LibaoTabGroupView_New").create()
	PopupViewController:addPopupInView(view)
end

JumpHandler[7][ "11" ] = function( goType, goItemId ) --打开聊天界面
	UIComponent:call("onChatBtnClick", nil)
	PopupViewController:call("removeAllPopupView")
end

JumpHandler[7][ "12" ] = function( goType, goItemId ) --打开许愿池 
   local SacrificePopUpView = Drequire("game.sacrifice.SacrificePopUpView")
   local view = SacrificePopUpView:create()
   PopupViewController:addPopupInView(view)
end

JumpHandler[7][ "13" ] = function( goType, goItemId ) --直接前往日常奖励
    if CCCommonUtilsForLua:isFunOpenByKey("new_daily_active_switch2025") then
		local view = Drequire("game.NewDailyActive2025.NewDailyActiveFrameView2025"):create()
		PopupViewController:addPopupInView(view)
        return
    end
    if CCCommonUtilsForLua:isFunOpenByKey("new_daily_active_switch") then
        local view = Drequire("game.NewDailyActive.NewDailyActiveFrameView"):create()
        PopupViewController:addPopupInView(view)
    else
        local view = Drequire("game.Tavern.DailyActiveView"):create()
        PopupViewController:addPopupInView(view)
    end
end

JumpHandler[7][ "14" ] = function( goType, goItemId ) --直接前往英雄试炼
   local dic = CCDictionary:create()
   dic:setObject(CCString:create("HeroTowerHomeView"), "name")
   LuaController:call("openPopViewInLua", dic)
end

JumpHandler[7][ "16" ] = function( goType, goItemId ) -- 跳转到装扮界面
	local AvatarViewEx = Drequire("game.avatar.AvatarViewEx")
    local view = AvatarViewEx.create()
    PopupViewController:call("addPopupInView", view)    
end

JumpHandler[7][ "18" ] = function( goType, goItemId ) --跳转到上古龙塔界面
    if not CCCommonUtilsForLua:isFunOpenByKey("dragon_tower") then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("102192"))
        return
    end

    if FunBuildController:call("getMainCityLv") < 10 then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("E100177"))
        return
    end

    local crossFightSrcServerId = PlayerInfoController:getCrossFightSrcServerId()
    local serverType = GlobalData:call("shared"):getProperty("serverType")
    if (crossFightSrcServerId > 0 and crossFightSrcServerId ~= PlayerInfoController:getSelfServerId()) or serverType == ServerType.SERVER_BATTLE_FIELD
        or serverType == ServerType.SERVER_DRAGON_BATTLE or serverType == ServerType.SERVER_DRAGON_BATTLE_GLOBAL then
        LuaController:flyHint("", "", getLang("137705"))
        return
    end

	local dic = CCDictionary:create()
	dic:setObject(CCString:create("DragonTowerHomeView"), "name")
	LuaController:call("openPopViewInLua", dic)
end

JumpHandler[7][ "19" ] = function( goType, goItemId ) --跳转到作坊界面
   local view = require("game.equipment.ToolCreateView"):create()
   PopupViewController:addPopupView(view)
end

JumpHandler[7][ "20" ] = function( goType, goItemId ) --跳转到储藏箱
   local dict1 = CCDictionary:create()
   dict1:setObject(CCString:create("EquipmentBagView"), "name")
   dict1:setObject(CCString:create("1"), "defaultTab")
   dict1:setObject(CCBool:create(false), "isFromWorkshop")
   LuaController:call("openPopViewInLua", dict1)
end

JumpHandler[7][ "21" ] = function( goType, goItemId ) --跳转到龙魂秘宝界面
    local buildInfo = FunBuildController:call("getInstance"):call("getFunbuildForLua", 9990500)
    if not checkBuildIsOpen(9990500) then
        return
    end
    local _mainCityLv = FunBuildController:call("getMainCityLv")
	local isFunOpenByKey = isFunOpenByKey("dragon_treasure")
	local is_open =  FunOpenController:isShowAndDef("fun_dragonSoul", _mainCityLv < 20)
	if (FunOpenController:isShowAndDef("fun_dragonSoul", _mainCityLv < 20) and isFunOpenByKey) or CCCommonUtilsForLua:isFunOpenByKey('onNostalgicDragon') then
		LuaController:flyHint("", "", getLang("52792244"))
        return 
	end

   local prlvPath = "game.NewDragon.NewDragon_V2.DragonSoulTreasureView"
   local view = Drequire(prlvPath):create()
   PopupViewController:call("addPopupInView", view)
end

JumpHandler[7][ "22" ] = function( goType, goItemId ) --跳转到龙之馈礼界面
   local params = {}
   params.firstViewKey = "integrateDragonGift"
   local view = Drequire("game.WelfareIntegrate.WelfareIntegrateMainView"):create(params)
   PopupViewController:addPopupInView(view)
end

JumpHandler[7][ "23" ] = function( goType, goItemId ) --跳转到旅行商人
	if CCCommonUtilsForLua:isFunOpenByKey("hotstore_new") then
	   local view = Drequire("game.CommonPopup.Merchant.NewMerchant.NewMerchantView"):create()
	   PopupViewController:addPopupInView(view)
	else
	   local MerchantView = Drequire("game.CommonPopup.Merchant.MerchantView")
	   local view = MerchantView:create()
	   PopupViewController:addPopupInView(view)
	end
end

JumpHandler[7][ "24" ] = function( goType, goItemId ) --跳转到周年打卡
	local params = {}
	params.firstViewKey = "AnniversaryCelebrationSigned"
	local view = Drequire("game.WelfareIntegrate.WelfareIntegrateMainView"):create(params)
	PopupViewController:addPopupInView(view)
end

JumpHandler[7][ "25" ] = function( goType, goItemId ) --跳转到英雄招募
    if isFunOpenByKey("general_draw_new") then
        require("game.hero.recruit.HeroRecruitController").getInstance():openMainView()
    elseif isFunOpenByKey("general_draw") then
        local view = Drequire("game.hero.LuckDraw.HeroLuckDrawView").create()
        PopupViewController:addPopupInView(view)
    else
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("E100177"))--E100177=城堡等级不足
    end
end

JumpHandler[7][ "26" ] = function( goType, goItemId ) --跳转皇家角斗场
	TournamentControllerInst:openLadder()
end

JumpHandler[7][ "27" ] = function( goType, goItemId ) --跳转到每日好礼界面
   local params = {}
   params.firstViewKey = "integrateDailyRecharge"
   local view = Drequire("game.WelfareIntegrate.WelfareIntegrateMainView"):create(params)
   PopupViewController:addPopupInView(view)
end

JumpHandler[7][ "28" ] = function( goType, goItemId ) --跳转到日常奖励-签到
   local params = {}
   params.firstViewKey = "integrateSignIn"
   local view = Drequire("game.WelfareIntegrate.WelfareIntegrateMainView"):create(params)
   PopupViewController:addPopupInView(view)
end

JumpHandler[7][ "29" ] = function( goType, goItemId ) --2019 双11跳转
   require("game.activity.SingleFestival2019.SingleFestival2019Mgr").getInstance():showMainView()
end

JumpHandler[7][ "30" ] = function( goType, goItemId ) --kpi 节日换皮活动
   require("game.KpiFestival2020.NewYearDay2020.NewYearDay2020Mgr").getInstance():showMainView()
end

JumpHandler[7][ "31" ] = function( goType, goItemId ) --2019 兵种进阶
    local dict = CCDictionary:create()
    dict:setObject(CCInteger:create(FUN_BUILD_BARRACK1), "buildType")
    require('game.army.ArmyController'):fireEventRef("openUI", dict)
end

JumpHandler[7][ "32" ] = function( goType, goItemId ) --2019 阵法
    if isFunOpenByKey('formation_train') then
        FormationTrainCtr:getInstance():jumpView('main')
    else
        local view = Drequire("game.TacticalDeploy.TacticalDepMainView"):create()
        PopupViewController:addPopupInView(view)
    end
end

JumpHandler[7][ "33" ] = function( goType, goItemId ) --2019 炼金工坊
    if not require("game.workShop.AlchemyHouseController").getInstance():checkOpen() then
         LuaController:flyHint("", "", getLang("52792244"))
        return 
    end
    if not checkBuildIsOpen(FUN_BUILD_WORKSHOP) then
        return
    end
    if CCCommonUtilsForLua:isFunOpenByKey("alchemy_workshop_formula_open") then
        if isCrossServerNow() then
            CCCommonUtilsForLua:call("flyHint", "", "", getLang("137705"))
            return
        end
        local view = Drequire("game.workShop.Alchemy2024.AlchemyWorkShopView"):create()
        PopupViewController:addPopupInView(view)
    else
        local view = Drequire("game.workShop.AlchemyHouseView"):create()
        PopupViewController:addPopupInView(view)
    end
end

JumpHandler[7][ "34" ] = function( goType, goItemId ) --2019 铁匠铺锻造
    local forgeControl = require('game.equipment.newUI.forge.EquipForgeController'):getInstance()
    if forgeControl:isOpen() then
        -- 跳转新的锻造
        forgeControl:openMainView()
        return
    end
    local vipView = Drequire("game.equipment.NewEquip.NewEquipMainView"):create()
    PopupViewController:addPopupInView(vipView)
end

JumpHandler[7][ "35" ] = function( goType, goItemId ) --2019 先祖之魂
    local open = checkBuildIsOpen(SPE_BUILD_PRESTIGE)
    local dict = CCDictionary:create()
    dict:setObject(CCString:create("ScienceRaceView"), "name")
    LuaController:call("openPopViewInLua", dict)
end

JumpHandler[7][ "36" ] = function( goType, goItemId ) --2019 神器
    CCLoadSprite:call("doResourceByCommonIndex", 209, true)
    local view = Drequire("game.crown.CrownTopView"):create()
    PopupViewController:addPopupInView(view)
end

JumpHandler[7][ "37" ] = function( goType, goItemId ) --2019 声望捐献
    local view = Drequire("game.civilization.prestige.CivilizationDonateView").create()
    PopupViewController:addPopupInView(view)
end

JumpHandler[7][ "38" ] = function( goType, goItemId ) --2019 城堡装扮(装扮页签)
    if FunOpenController:isOpen(FUN_ICON_UI_AVATAR) then
        goMainScene()
        PopupViewController:call("removeAllPopupView")
        local view = Drequire("game.avatar.AvatarViewEx").create()
        view:changeRoom()
        PopupViewController:call("addPopupInView", view)    
    else
        local lv = FunOpenController:getLimitLv(FUN_ICON_UI_AVATAR)
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("666010", tostring(lv)))
    end
end

JumpHandler[7][ "39" ] = function( goType, goItemId ) --2019 城堡装扮(商城页签)
	if FunOpenController:isOpen(FUN_ICON_UI_AVATAR) then
	    goMainScene()
	    PopupViewController:call("removeAllPopupView")
	    local view = Drequire("game.avatar.AvatarViewEx").create()
	    PopupViewController:call("addPopupInView", view)    
	else
	    local lv = FunOpenController:getLimitLv(FUN_ICON_UI_AVATAR)
	    CCCommonUtilsForLua:call("flyHint", "", "", getLang("666010", tostring(lv)))
	end
end

JumpHandler[7][ "40" ] = function( goType, goItemId ) --2019 月卡商店里的秘境商店页签
    local allStoreController = Drequire("game.shop.AllStoreViewController")
    if allStoreController:isSubShopOpenByType("25") then
        local view = Drequire("game.shop.AllStoreView"):create()
        if view then 
            view:setCurrentPage("25")
            PopupViewController:addPopupInView(view)
        end
    else
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("666010"))             --todo. 秘境商店尚未开启
    end
end

JumpHandler[7][ "41" ] = function( goType, goItemId ) --2019 月卡商店里的月卡商店页签
    local view = Drequire("game.shop.AllStoreView"):create()
    if view then 
        view:setCurrentPage("28")
        PopupViewController:addPopupInView(view)
    end
end

JumpHandler[7][ "42" ] = function( goType, goItemId ) --2019 生命之树(联盟)
    if FunOpenController:isUnlock("alliance_tree", true) == false then
        return false
    end
    local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
    local allianceManager = AllianceManager:call("getInstance")
    if false == playerInfo:call("isInAlliance") then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("133032"))
        return
    end

    if false == playerInfo:call("isInSelfServer") then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("137705"))
    end

    if true == allianceManager:call("isHaveAllianceTree") then
        local dict = CCDictionary:create()
        dict:setObject(CCString:create("AllianceTreeManagerView"), "name")
        LuaController:call("openPopViewInLua", dict)
    else
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("666011"))         --未放置生命之树
    end
end

JumpHandler[7][ "43" ] = function( goType, goItemId ) --2019 联盟奇迹里献祭页签
    local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
    local allianceManager = AllianceManager:call("getInstance")
    if false == playerInfo:call("isInAlliance") then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("133032"))
        return
    end

    local CiviMiracleManager = require("game.allianceTerritory.civiMiracle.CiviMiracleManager")
    if CiviMiracleManager.isCiviMiracleExistForLua() then
        if CiviMiracleManager.isSacrificeLock() then
            CCCommonUtilsForLua:call("flyHint", "", "", getLang("250075"), 3, -888)
        else
            local view = Drequire("game.allianceTerritory.civiMiracle.CiviMiracleFunctionView"):create(1)
            if view then
                PopupViewController:addPopupInView(view)
            end
        end
    else
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("133032"))             --todo. 没有文明奇迹
    end
end

JumpHandler[7][ "44" ] = function( goType, goItemId ) --2019 贤者之塔
    if not checkBuildIsOpen(FUN_BUILD_HIGHTECH) then
        return
    end
    local buildId = FunBuildController:call("getMaxLvBuildByType", FUN_BUILD_HIGHTECH)
    if buildId > 0 then
        local buildInfo = FunBuildController:call("getFunbuildForLua", buildId)
        local openLv = buildInfo and buildInfo:getProperty("open")
        if openLv <= FunBuildController:call("getMainCityLv") then
            -- local bookUnlock = HighTechController.getInstance():isBookValid("15")        --远征之书bookid是15
            -- if bookUnlock then
            local view = Drequire("game.HighTech.HighTechView").create()
            PopupViewController:call("addPopupInView", view)
            -- else
            --  CCCommonUtilsForLua:call("flyHint", "", "", getLang("E100174"))        --todo. 远征之书未解锁
            -- end
        else
            CCCommonUtilsForLua:call("flyHint", "", "", getLang("E100174"))            --todo. 贤者之塔未解锁
        end
    else
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("E100174"))            --todo. 贤者之塔未解锁
    end
end

JumpHandler[7][ "45" ] = function( goType, goItemId ) --2019 快速完成每日任务
    if CCCommonUtilsForLua:isFunOpenByKey("new_daily_active_switch2025") then
		local view = Drequire("game.NewDailyActive2025.NewDailyActiveQuicklyDetailView2025"):create()
        PopupViewController:call("addPopupView", view)
        return
    end
    local view = Drequire("game.NewDailyActive.NewDailyActiveQuicklyDetailView"):create()
    PopupViewController:call("addPopupView", view)
end

JumpHandler[7][ "46" ] = function( goType, goItemId ) --2019 祷告礼堂转化
    local buildId = FunBuildController:call("getMaxLvBuildByType", FUN_BUILD_NEWARMY_IMPROVE)
    if buildId > 0 then
        local buildInfo = FunBuildController:call("getFunbuildForLua", buildId)
        local openLv = buildInfo and buildInfo:getProperty("open")
        if openLv <= FunBuildController:call("getMainCityLv") then
            local view = Drequire("game.Glory6.Glory6SkillChangeView"):create()
            PopupViewController:addPopupInView(view)
        else
            CCCommonUtilsForLua:call("flyHint", "", "", getLang("E100174"))            --todo. 祷告礼堂未解锁
        end
    else
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("E100174"))            --todo. 祷告礼堂未解锁
    end
end

JumpHandler[7][ "47" ] = function( goType, goItemId ) --2019 校场军械库
    local buildId = FunBuildController:call("getMaxLvBuildByType", FUN_BUILD_TRAINFIELD)
    if buildId > 0 then
        local buildInfo = FunBuildController:call("getFunbuildForLua", buildId)
        local stateOk = buildInfo:getProperty("state") == FUN_BUILD_NORMAL
        local armyReformOpenLv = tonumber(CCCommonUtilsForLua:getPropByIdGroup("data_config",
            "make_armament_arms","k2")) or 30
        local lvOk = FunBuildController:call("getMainCityLv") >= armyReformOpenLv
        if stateOk and lvOk and CCCommonUtilsForLua:isFunOpenByKey("make_armament_arms") then
            local armyData = DataController.ArmyReformController:getArmysData()
            if #armyData > 0 then
                local view = Drequire("game.productionSoldier.armysReform.ArmysReformView"):create(buildId)
                if view then
                    CCLoadSprite:call("loadDynamicResourceByName", "armament_face")
                    PopupViewController:addPopupInView(view)
                end
            else
                DataController.ArmyReformController:resetLockCacheData()
                CCCommonUtilsForLua:call("flyHint", "", "", getLang("165135"))         -- 未解锁       
            end
        else
            CCCommonUtilsForLua:call("flyHint", "", "", getLang("E100174"))            --todo. 未解锁
        end
    else
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("E100174"))                --todo. 未解锁
    end
end

JumpHandler[7][ "48" ] = function( goType, goItemId ) --2019 流亡者之塔
    if CCCommonUtilsForLua:isFunOpenByKey("graveyard") and CCCommonUtilsForLua:isFunOpenByKey("graveyard_hospital_entrance") then
        if not isCrossServerNow() then
            if CCCommonUtilsForLua:isFunOpenByKey("revive2_fun_new") then
                local valid = DynamicResourceController2:call("checkDynamicResource", "Revive2_face")
                if valid then
                    CCLoadSprite:call("loadDynamicResourceByName", "Revive2_face")
                    showReviveOpenView()
                else
                    CCCommonUtilsForLua:call("flyHint", "", "", getLang("E100091")) --E100091=领主大人，资源下载中，请稍后尝试操作。
                end
            else
                local valid = LuaController:call("checkValidActivityFromConfig", "revive")
                if valid then
                    require("revive.ReviveCommandPlus")
                    local cmd = ReviveGetInfoCmd.create()
                    cmd:send()

                    local rs = isInRevive()
                    if rs == 2 then
                        local totaldead = tonumber(CEMETERY_INFO["KINGDOM"]["totaldead"])
                        local freedead = 0
                        if CEMETERY_INFO["PLAYER"] ~= nil and CEMETERY_INFO["PLAYER"]["freenum"] ~= nil then
                            freedead = tonumber(CEMETERY_INFO["PLAYER"]["freenum"])
                        end
                        if totaldead == 0 or freedead > 0 then
                            cc.UserDefault:getInstance():setIntegerForKey("__revive_open_key",0)
                            showReviveOpenView()
                        else
                            local officer =  GlobalData:comFunc("getPlayerInfo",0):getProperty("officer")
                            if officer == "216000" then --国王
                                showReviveView()
                            else
                                local savekey = cc.UserDefault:getInstance():getIntegerForKey("__revive_open_key")
                                if savekey == 1 then
                                    showReviveView()
                                else
                                    showReviveOpenView()
                                end
                            end
                        end
                    else
                        cc.UserDefault:getInstance():setIntegerForKey("__revive_open_key",0)
                        showReviveOpenView()
                    end
                else
                    CCCommonUtilsForLua:call("flyHint", "", "", getLang("E100091")) --E100091=领主大人，资源下载中，请稍后尝试操作。
                end
            end
        else
            CCCommonUtilsForLua:call("flyHint", "", "", getLang("164891")) 	--跨服中，不能执行此操作
        end
    end
end

JumpHandler[7][ "49" ] = function( goType, goItemId ) --2019 文明堡垒建筑列表
    local buildId = FunBuildController:call("getMaxLvBuildByType", FUN_BUILD_FORTRESS)
    if buildId > 0 then
        local buildInfo = FunBuildController:call("getFunbuildForLua", buildId)
        local openLv = buildInfo and buildInfo:getProperty("open")
        if openLv <= FunBuildController:call("getMainCityLv") then
        	if 0 ~= CivFortressController:getCivFortressStatus() then 		--已放置
        		CivFortress2Controller:fireCommonEvent('openMainView')
	        else
	        	CCCommonUtilsForLua:call("flyHint", "", "", getLang("E100174"))    --todo. 未放置
	        end
        else
            CCCommonUtilsForLua:call("flyHint", "", "", getLang("E100174"))        --todo. 未解锁
        end
    else
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("E100174"))            --todo. 未解锁
    end
end

JumpHandler[7][ "50" ] = function( goType, goItemId ) --2019 储藏箱装备页签
   local dict1 = CCDictionary:create()
   dict1:setObject(CCString:create("EquipmentBagView"), "name")
   dict1:setObject(CCBool:create(false), "isFromWorkshop")
   dict1:setObject(CCString:create("1"), "defaultTab")
   LuaController:call("openPopViewInLua", dict1)
end

JumpHandler[7][ "51" ] = function( goType, goItemId ) --2019 铁匠铺-套装-黑曜石页签
    if isFunOpenByKey("EquipmentAndObsidian_v2021") then
        local view = Drequire("game.equipment.NewEquip.NewSuitListView_v2021"):create(2)
        PopupViewController:addPopupInView(view)
    else
        local view = Drequire("game.equipment.NewEquip.NewSuitListView"):create(2)
        PopupViewController:addPopupInView(view)
    end
end

JumpHandler[7]["52"] = function( goType, goItemId)  --2019 英雄殿堂
    local resReady = DynamicResourceController2:call("checkDynamicResource", "newHero") and
        not CCCommonUtilsForLua:call("isTmpZipFileExist", "newHero")
    if resReady then
        local lua_path = "game.hero.NewUI_v2.HeroListView"
        local view = Drequire(lua_path):create(1) --1：英雄殿堂
        PopupViewController:call("addPopupInView", view)
    else
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("169633"))
    end
end

JumpHandler[7][ "53" ] = function( goType, goItemId ) -- 列王传
    local buildId = FunBuildController:call("getMaxLvBuildByType", FUN_BUILD_STABLE)
    if buildId <= 0 then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("102192"))
        return
    end
    if require("game.activity.KingBiography.KingBiographyController").isOpen() then
        local view = Drequire("game.activity.KingBiography.KingBiographyView"):create()
        if view then
            PopupViewController:call("addPopupInView", view)
        end
    end
end

JumpHandler[7]["54"] = function ( goType, goItemId ) -- SVIP
    local view = Drequire("game.Vip.VipDetailView"):create()
    if view then
        PopupViewController:addPopupInView(view)
    end
end

JumpHandler[7]["55"] = function ( goType, goItemId ) -- 领主界面
    local dict = CCDictionary:create()
    dict:setObject(CCString:create("GeneralsPopupView"), "name")
    -- dict:setObject(CCString:create(self.m_info.uid), "uid")
    LuaController:call("openPopViewInLua", dict)
end

JumpHandler[7][ "56" ] = function( goType, goItemId ) --2019 联盟奇迹-文明奇迹-联盟星盘
    if FunOpenController:isUnlock("alliance_civ", true) == false then
        return
    end
    local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
    local allianceManager = AllianceManager:call("getInstance")
    if false == playerInfo:call("isInAlliance") then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("133032"))
        return
    end

    local CiviMiracleManager = require("game.allianceTerritory.civiMiracle.CiviMiracleManager")
    if CiviMiracleManager.isCiviMiracleExistForLua() then
        if CiviMiracleManager.isSacrificeLock() then
            CCCommonUtilsForLua:call("flyHint", "", "", getLang("250075"), 3, -888)
        else
            local view = Drequire("game.allianceTerritory.civiMiracle.CiviMiracleFunctionView"):create(ALLIANCE_STAR_SHOW) --联盟星盘
            if view then
                PopupViewController:addPopupInView(view)
            end
        end
    else
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("250080"))             --todo. 没有文明奇迹
    end
end

JumpHandler[7][ "57" ] = function( goType, goItemId ) -- 蓝龙馈礼
    local params = {}
    params.firstViewKey = "integrateDragonGift"
    local view = Drequire("game.WelfareIntegrate.WelfareIntegrateMainView"):create(params)
    PopupViewController:addPopupInView(view)
    if view then
        if view and view.curLayer and view.curLayer.firstOpenToBlue then
            view.curLayer:firstOpenToBlue(true)
            view.curLayer:makeAddPic(2)
        end
    end
end
JumpHandler[7]["58"] = function () --招募之神
    local view = Drequire("game.hero.NewUI_v2.HeroRecruitRankView"):create()
    if view then
       PopupViewController:addPopupInView(view)
    end	
end

JumpHandler[7]["59"] = function ( goType, goItemId ) -- 商旅商城
    local view = Drequire("game.commercialDarts.CommercialStoreView"):create()
    PopupViewController:addPopupInView(view)
end

JumpHandler[7]["60"] = function ( goType, goItemId ) -- 新版皮肤商城
    require('game.LiBao.AvatarShop.AvatarShopV1Mgr').getInstance():showMainView()
end

JumpHandler[7]["61"] = function ( goType, goItemId ) -- 跳转夜市
    require("game.FestivalActivities.TreasureMap.TreasureMapActCtr").openUI()
end

JumpHandler[7][ "62" ] = function( goType, goItemId ) --跳转到日常 --神之恩赐
    local params = {}
    params.firstViewKey = "integrateGodGift"
    local view = Drequire("game.WelfareIntegrate.WelfareIntegrateMainView"):create(params)
    PopupViewController:addPopupInView(view)
end

JumpHandler[7][ "63" ] = function( goType, goItemId ) --跳转到 列王资讯
    local ancCtrl = require("game.association.AssociationNewController").getInstance()
    if CCCommonUtilsForLua:isFunOpenByKey("mail_binding") 
    and ancCtrl:isEntranceOpen() then
        local view = Drequire("game.association.AssociationNewView"):create()
        PopupViewController:addPopupInView(view)
    else
       CCCommonUtilsForLua:call("flyHint", "", "", getLang("102192"))
    end
end

JumpHandler[7][ "64" ] = function( goType, goItemId ) --储藏箱宝石页签
    if require("game.equipment.gem.EquipmentGemController").getInstance():isOpen() then
        local dict1 = CCDictionary:create()
        dict1:setObject(CCString:create("EquipmentBagView"), "name")
        dict1:setObject(CCBool:create(false), "isFromWorkshop")
        dict1:setObject(CCString:create("2"), "defaultTab")
        LuaController:call("openPopViewInLua", dict1)
    end
end

JumpHandler[7][ "65" ] = function( goType, goItemId ) --打开宝石挖掘界面
    if require("game.equipment.gem.EquipmentGemController").getInstance():isOpen() then
        require("game.equipment.gem.EquipmentGemController").getInstance():openDigView()
    end
end

JumpHandler[7][ "66" ] = function( goType, goItemId ) --通用商店里的英雄商店页签
    local view = Drequire("game.shop.AllStoreView"):create()
    if view then 
        view:setCurrentPage("116")
        PopupViewController:addPopupInView(view)
    end
end

JumpHandler[7][ "67" ] = function( goType, goItemId ) --阵法总览（阵法背包）
    local ctrl = FormationTrainCtr:getInstance()
    local isLoadDone = ctrl:getBagModel():isLoadDone()--数据是否加载完成
    if not isLoadDone then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("E100091"))
        return
    end
    ctrl:jumpView('bag')
end

JumpHandler[7][ "68" ] = function( goType, goItemId ) --阵法演练（抽卡）
    local ctrl = FormationTrainCtr:getInstance()
    local isLoadDone = ctrl:getBagModel():isLoadDone()--数据是否加载完成
    if not isLoadDone then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("E100091"))
        return
    end
    FormationTrainCtr:getInstance():jumpView('luck')
end

JumpHandler[7][ "69" ] = function( goType, goItemId ) --流亡者之塔--英灵殿
    local view = Drequire("game.revive2.ReviveDeadRankView").create()
    if view then 
        PopupViewController:addPopupInView(view)
    end
end

JumpHandler[7][ "70" ] = function( goType, goItemId ) -- 联盟 - 联盟旗帜
    local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
    local allianceManager = AllianceManager:call("getInstance")
    if false == playerInfo:call("isInAlliance") then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("133032"))
        return
    end

    require("game.alliance.AllianceFlag.AllianceFlagMgr").getInstance():requestInfo()
end

JumpHandler[7][ "71" ] = function( goType, goItemId ) -- 联盟 - 古迹列表
    local DarkCivListView = Drequire('game.darkCivilization.DarkCivListView')
    local view = DarkCivListView:create(2)
    PopupViewController:addPopupView(view)
end

JumpHandler[7][ "72" ] = function( goType, goItemId ) --跳转到新神器活动界面
    local params = {}
    params.firstViewKey = "FreyrShip"
    local view = Drequire("game.WelfareIntegrate.WelfareIntegrateMainView"):create(params)
    PopupViewController:addPopupInView(view)
end

JumpHandler[7][ "73" ] = function( goType, goItemId ) --节日打卡
    local params = {}
    params.firstViewKey = "FestivalSigned"
    local view = Drequire("game.WelfareIntegrate.WelfareIntegrateMainView"):create(params)
    PopupViewController:addPopupInView(view)
end


JumpHandler[7][ "74" ] = function( goType, goItemId ) --狂欢绘本
    local params = {}
    params.firstViewKey = "CarnivalPictureBook"
    local view = Drequire("game.WelfareIntegrate.WelfareIntegrateMainView"):create(params)
    PopupViewController:addPopupInView(view)
end

JumpHandler[7][ "75" ] = function( goType, goItemId ) --末影龙·黑斯塔尔
    if require("game.WelfareIntegrate.shadowDragon.integrateShadowDragonMgr").getInstance():checkOpen() then
        local params = {}
        params.firstViewKey = "shadowDragon"
        local view = Drequire("game.WelfareIntegrate.WelfareIntegrateMainView"):create(params)
        PopupViewController:addPopupInView(view)
    else
        LuaController:flyHint("", "", getLang("52246961"))--52246961=还未发现末影龙踪迹，过一会再来搜寻吧~
    end
end

JumpHandler[7][ "76" ] = function( goType, goItemId )-- 部队详情：普通编队
    local view = Drequire("game.soldier.NewTroopsView"):create(0)
    PopupViewController:addPopupInView(view)
end

JumpHandler[7][ "77" ] = function( goType, goItemId )-- 龙韵石
    local view = Drequire("game.CommonPopup.Knight.BedgeComposeView"):create(1)
    PopupViewController:addPopupInView(view)
end

JumpHandler[7 ][ "78" ] = function(goType, goItemId)   -- 永夜城：契约召唤
    require("game.NightCity.nightPet.NCPetConTractCall.NCPetConTractCallCtl").getInstance():showPopView()
end

JumpHandler[7][ "79" ] = function(goType, goItemId)   -- 国王大厅
	require('game.kingrights.KingRightsController'):getInstance():openKingRightsView()
end

JumpHandler[7 ][ "80" ] = function(goType, goItemId)   -- 跳转骑士大厅
    local KnightActivityController = require("game.knightActivity.KnightActivityController"):getInstance()
    KnightActivityController:openMainView()
end

JumpHandler[7 ][ "81" ] = function(goType, goItemId)   -- 远征捐献
    local view = Drequire("game.fortress.donate.ExpeditionDonateView"):create()
	if view then
		PopupViewController:addPopupInView(view)
	end
end
JumpHandler[7 ][ "100" ] = function(goType, goItemId)   -- 卡塔尔赛事

    
    if not CCCommonUtilsForLua:isFunOpenByKey("gamble_cartel_worldcup") then
        -- body
        LuaController:flyHint("", "", getLang("168108"))
        return 
    end

    local view = Drequire("game.CommonPopup.QuizBet.view.QuizBetMainView"):create()

	if view then
		PopupViewController:addPopupInView(view)
	end

end
JumpHandler[7 ][ "101" ] = function(goType, goItemId)   -- 主题导航
    
    local  ThemePage2023Ctl = require("game.activity.ThemePage2023.ThemePage2023Ctl").getInstance()
    ThemePage2023Ctl:showPopView()

    -- if CCCommonUtilsForLua:isFunOpenByKey("theme_guide_open") == false then 
    --     LuaController:flyHint("", "", getLang("168108"))
    --     return 
    -- end 

    -- local  ThemeGuideCtl = require("game.ThemeGuide.ThemeGuideCtl").getInstance()
    -- ThemeGuideCtl:showPopViewByShop()

end

JumpHandler[7 ][ "102" ] = function(goType, goItemId)   -- 黑五抢购
    

    require("game.KpiFestival2020.NewYearDay2020.NewYearDay2020Mgr").getInstance():showMainView()
    -- local  ThemeGuideCtl = require("game.activity.BlindBox.BlindBoxCtl").getInstance()
    -- BlindBoxCtl:showPopView()

end

JumpHandler[7 ][ "103" ] = function(goType, goItemId)   -- 忙盒
    
    local  BlindBoxCtl = require("game.activity.BlindBox.BlindBoxCtl").getInstance()
    BlindBoxCtl:showPopView()

end

JumpHandler[7 ][ "104" ] = function(goType, goItemId)   -- 飞区
    
    if not CCCommonUtilsForLua:isFunOpenByKey('server_transfer_testmode') then 
        LuaController:flyHint("", "", getLang("168108"))
        return 
    end 
    local view = Drequire("game.CommonPopup.ChangeServer.ChangeServerDescView"):create()
	PopupViewController:addPopupInView(view)

end

JumpHandler[7 ][ "105" ] = function(goType, goItemId)   -- 飞区
    
    
    local view = myRequire("game.LiBao.LibaoCommonPopupView"):create(nil, goItemId)
	if view then
	   PopupViewController:call("addPopupView", view)
	end
end
JumpHandler[7 ][ "106" ] = function(goType, goItemId)   -- 文明圣殿声望界面
    CivilizationController:fireCommonEvent("openPrestigeMainView")
end
JumpHandler[7 ][ "107" ] = function(goType, goItemId)   -- 龙商店
    DragonManager.openDragonBag(2)
end



JumpHandler[7 ][ "108" ] = function(goType, goItemId)   -- 新春活动

    local  SpringFestivalThemeCtl = require("game.SpringFestivalTheme.SpringFestivalThemeCtl").getInstance()
    SpringFestivalThemeCtl:showPopView()
	SpringFestivalThemeCtl:requestThemenData()
end
JumpHandler[7 ][ "109" ] = function(goType, goItemId)   -- 双旦主题页
    local  ThemePage2023Ctl = require("game.activity.ThemePage2023.ThemePage2023Ctl").getInstance()
    ThemePage2023Ctl:showPopView()
end

JumpHandler[7][ "110" ] = function( goType, goItemId ) 
    LuaController:call("openBagView", 1)
 end

 JumpHandler[7][ "111" ] = function( goType, goItemId ) 
    if require("game.equipment.gem.EquipmentGemController").getInstance():isOpen() then
        require("game.equipment.gem.EquipmentGemController").getInstance():openEquipmentGemRefineView()
    end
end

JumpHandler[7][ "112" ] = function( goType, goItemId ) 
    if not require("game.equipment.gem.EquipmentGemController").getInstance():isOpen() then
        LuaController:flyHint("", "", getLang("52792244"))
        return
    end
    require("game.equipment.gem.EquipmentGemController").getInstance():openEquipmentGemRefineView(3)
end

JumpHandler[7][ "113" ] = function( goType, goItemId ) 
    if require("game.equipment.gem.EquipmentGemController").getInstance():isOpen() then
        local dict = CCDictionary:create()
        dict:setObject(CCString:create("EquipmentBagView"), "name")
        dict:setObject(CCString:create("0"), "isFromWorkshop")
        dict:setObject(CCString:create("2"), "defaultTab")
        LuaController:call("openPopViewInLua", dict)
    end
end

JumpHandler[7][ "114" ] = function( goType, goItemId ) 
    if require("game.equipment.gem.EquipmentGemController").getInstance():isOpen() then
        require("game.equipment.gem.EquipmentGemController").getInstance():openEquipmentGemRefineView(3)
    end
end

JumpHandler[7][ "115" ] = function( goType, goItemId ) -- 贤者之塔
    if not BattleBookCtl.getInstance():isOpen() then
        LuaController:flyHint("", "", getLang("52792244"))
        return
    end 
    local view = Drequire("game.BattleBook.BattleBookMainView"):create()
    PopupViewController:call("addPopupInView", view)
end

JumpHandler[7][ "116" ] = function( goType, goItemId ) 
    local view = Drequire("game.shop.UnstableShop.UnstableShopView"):create()
    PopupViewController:addPopupInView(view)
end

JumpHandler[7][ "117" ] = function( goType, goItemId ) -- 打造护身符
    HeroBadgeController:getInstance():loadBadgeRes()
    CCLoadSprite:call("loadDynamicResourceByName", "hero_badge2_face")
    local view = Drequire('game.hero.badge.HeroBadgeBagView'):create()
    PopupViewController:addPopupInView(view)
    view:onClickBadge()
end

JumpHandler[7][ "118" ] = function( goType, goItemId ) 
    local view = Drequire("game.NewDragon.DragonSkillOwn.DragonSkillOwnView"):create()
    PopupViewController:addPopupInView(view)
end

JumpHandler[7][ "119" ] = function( goType, goItemId ) --跳转到申购商城
    local params = {}
    params.firstViewKey = "SkyCityShopClub"
    local view = Drequire("game.WelfareIntegrate.WelfareIntegrateMainView"):create(params)
    PopupViewController:addPopupInView(view)
 end
-- 旧航海贸易界面
JumpHandler[7][ "120" ] = function( goType, goItemId ) 
    local view = Drequire("game.SeaTrade.SeaTradeView"):create()
    PopupViewController:call("addPopupInView", view)
end

JumpHandler[7][ "121" ] = function( goType, goItemId ) --永夜城-阿卡姆炼金工厂
    local buildId = FunBuildController:call("getMaxLvBuildByType", FUN_BUILD_KNIGHT)
    if buildId <= 0 then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("102192"))
        return
    end
    if ArkhamFactoryController:isOpen() then
        ArkhamFactoryController:open()
    end
end

JumpHandler[7][ "122" ] = function( goType, goItemId ) 
    if not checkBuildIsOpen(FUN_BUILD_KNIGHT) then
        return
    end
    local view = Drequire("game.CommonPopup.DLSCode.ui.DLSCodeView"):create()
    PopupViewController:addPopupInView(view)  
end

JumpHandler[7][ "123" ] = function( goType, goItemId ) --冒险岛
    local view = Drequire("game.activity.MapleStory.ActivityMapleStoryMainView"):create()
    if view ~= nil then
        PopupViewController:addPopupInView(view)
    end
end

JumpHandler[7][ "124" ] = function( goType, goItemId ) 
    if not checkBuildIsOpen(SPE_BUILD_SHIP) then
        return
    end
    if not CCCommonUtilsForLua:isFunOpenByKey("starry_sky") or not NightCityController:getInstance():isOpen() then
         LuaController:flyHint("", "", getLang("52792244"))
        return 
    end
    local view = Drequire("game.NightCity.StarrySky.view.StarrySkyMainUI"):create()
    PopupViewController:addPopupView(view)
end
-- 新航海贸易界面
JumpHandler[7][ "125" ] = function( goType, goItemId ) 
    local NewNavigationCtl = require('game.NewNavigation.NewNavigationCtl'):getInstance()
    NewNavigationCtl:showPopView(1)
end

-- 新航海贸易界面
JumpHandler[7][ "126" ] = function( goType, goItemId ) 
    if not checkBuildIsOpen(FUN_BUILD_FORGE) then
        return
    end
    if  require("game.equipment.gem.EquipmentGemController").getInstance():isOpen() and FunOpenController:isShow("fun_gemDig") 
    and not CCCommonUtilsForLua:isFunOpenByKey("gem_hide_features") then
        require("game.equipment.gem.EquipmentGemController").getInstance():openDigView()
    
    else
        LuaController:flyHint("", "", getLang("52792244"))
    end
   
end

-- 祷告礼堂
JumpHandler[7][ "127" ] = function( goType, goItemId ) 
    if not checkBuildIsOpen(FUN_BUILD_NEWARMY_IMPROVE) then
        return
    end

    if ImperialSceneLuaManager.getInstance():isLeftSceneOpened() == false then
        LuaController:flyHint("", "", getLang("52792244"))
        return
    end
    
    local _buildId = FunBuildController:call("getMaxLvBuildByType", FUN_BUILD_NEWARMY_IMPROVE)
    local buildInfo = FunBuildController:call("getInstance"):call("getFunbuildForLua", _buildId)
    local gloryUnlockType = buildInfo:getProperty("gloryUnlockType")
    local gloryUnlockValue = buildInfo:getProperty("gloryUnlockValue")
    local gloryUnlock = buildInfo:getProperty("gloryUnlock")

    -- gloryUnlock 可能来自后端：bool / 0/1 / "true"/"false" 等，统一转成 Lua boolean
    local gloryUnlockFlag = gloryUnlock
    if type(gloryUnlockFlag) == "string" then
        gloryUnlockFlag = (gloryUnlockFlag == "true" or gloryUnlockFlag == "1")
    elseif type(gloryUnlockFlag) == "number" then
        gloryUnlockFlag = gloryUnlockFlag ~= 0
    end

    if (gloryUnlockFlag == false) and gloryUnlockType ~= "" and gloryUnlockValue ~= "" then
        LuaController:flyHint("", "", getLang("52792244"))
        return
    end
    local view = Drequire("game.Glory6.Glory6StrengthenView"):create()
    PopupViewController:addPopupInView(view)
end
-- 暗夜礼堂
JumpHandler[7]["128"] = function (goType, goItemId)
    if DynamicResourceController2:call("checkDynamicResource", "glory6") then
        local unlock = false
        local _buildId = FunBuildController:call("getMaxLvBuildByType", FUN_BUILD_NEWARMY_IMPROVE)
        if _buildId > 0 then
            local _buildInfo = FunBuildController:call("getInstance"):call("getFunbuildForLua", _buildId)
            if _buildInfo then
                local gloryUnlockType = _buildInfo:getProperty("gloryUnlockType")
                local gloryUnlockValue = _buildInfo:getProperty("gloryUnlockValue")
                local gloryUnlock = _buildInfo:getProperty("gloryUnlock")
                --获取祷告礼堂士兵的强化信息
                if not (gloryUnlock == false and gloryUnlockType ~= "" and gloryUnlockValue ~= "") then
                    unlock = true
                end
            end
        end

        if unlock then
            local view = Drequire("game.NightCity.church.NCChurchView").new()
            PopupViewController:addPopupInView(view)
        else
            LuaController:flyHint("", "", getLang("52227032"))
        end
    else
        LuaController:flyHint("", "", getLang("E100091"))
        DynamicResourceController2:call("bringFront", "glory6")
            
    end
end

JumpHandler[7]["129"] = function(goType, goItemId)    -- 跳转天空之境 
    if not CCCommonUtilsForLua:isFunOpenByKey("sky_on") then 
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("169042"))
        return
    end
    if isCrossServerNow() then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("137705"))
        return
    end
    local levelLimit = atoi(CCCommonUtilsForLua:call("getPropByIdGroup","building",tostring(FUN_BUILD_THEHEAVENS),"open"))
	if levelLimit > 0 and FunBuildController:call("getMainCityLv") < levelLimit then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("101603",levelLimit))
		return
	end
    if CCCommonUtilsForLua:isFunOpenByKey("sky_on") 
    and CCCommonUtilsForLua:isFunOpenByKey("sky_door_nolimit") and not isCrossServerNow() then
        local view = Drequire("game.TheHeavens.TheHeavensMainView"):create()
        PopupViewController:addPopupInView(view)
    end
end

JumpHandler[7]["130"] = function(goType, goItemId) --龙晶
    local buildId = FunBuildController:call("getMaxLvBuildByType", FUN_BUILD_KNIGHT)
    if buildId <= 0 then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("102192"))
        return
    end
    local colorPage = 1
    local uuid = EquipmentController:call("FindOnEquipBySite", 6)
    local tinfo = EquipmentController:call("getMyEquipInfoByUuid", uuid)
    if tinfo then
        colorPage = tinfo:call("getColor")
    end

    local view = Drequire("game.longjing.EquipLongjingView"):create(colorPage)
    PopupViewController:addPopupInView(view)
end

JumpHandler[7]["131"] = function(goType, goItemId)--白金贸易行
    if not checkBuildIsOpen(SPE_BUILD_MERCHANTE) then
        return
    end

     if isCrossServerNow() or not isFunOpenByKey("formation_train_auction") then
        LuaController:flyHint("", "", getLang("6100015"))
        return
    end
    local view = Drequire('game.formationTrain.auction.FTAuctionView'):create();
    PopupViewController:addPopupInView(view);
    --LogController:sendUserBehaviorEvent("building", 2, buildType, "trainAuction")
end

JumpHandler[7]["132"] = function(goType, goItemId)--学院
    local buildId = FunBuildController:call("getMaxLvBuildByType", FUN_BUILD_SCIENE)
    if buildId <= 0 then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("108866"))
        return
    end
    local dict = CCDictionary:create() 
    dict:setObject(CCString:create("ScienceListView"), "name")
    LuaController:call("openPopViewInLua", dict)
end

JumpHandler[7][ "133" ] = function( goType, goItemId ) --跳转到日常的每日任务
    PopupViewController:call("removeAllPopupView")
    local params = {}
    if CCCommonUtilsForLua:isFunOpenByKey("new_daily_active_switch_2025") then
        params.firstViewKey = "integrateDailyActive2025"
    else
        params.firstViewKey = "integrateDailyActive"
    end
    local view = Drequire("game.WelfareIntegrate.WelfareIntegrateMainView"):create(params)
    PopupViewController:addPopupInView(view)
end

JumpHandler[7][ "134" ] = function( goType, goItemId ) --跳转到日常的聚落之战
    PopupViewController:call("removeAllPopupView")
    local params = {}
    params.firstViewKey = "ClashSettlement"
    local view = Drequire("game.WelfareIntegrate.WelfareIntegrateMainView"):create(params)
    PopupViewController:addPopupInView(view)
end

JumpHandler[7][ "135" ] = function( goType, goItemId ) --跳转到新神器界面
    PopupViewController:call("removeAllPopupView")
    if CCCommonUtilsForLua:isFunOpenByKey('magic_weapon') then
        if DynamicResourceController2:call("checkDynamicResource", "MagicWeapon_face") then
            require("game.MagicWeapon.MagicWeaponController").getInstance():openMagicWeaponView()
        else
            DynamicResourceController2:call("bringFront", "MagicWeapon_face")
            CCCommonUtilsForLua:call("flyHint", "", "", getLang("E100091"))
        end
    else
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("102192"))
    end
end

--LiBaoCouponController = Drequire("game.LiBao.LiBaoCouponController")
-------------------------------
JumpHandler[ 8 ] = function( goType, goItemId ) --打开指定活动
	ActivityController.getInstance():shouActUIById(goItemId)
end

JumpHandler[ 9 ] = function( goType, goItemId )
	-- node in ImperialScene
	local scene = ImperialScene:call("getInstance")
	if nil ~= scene then
	   scene:call("onMoveToNodeAndPlay", tonumber(goItemId))
	end
end

JumpHandler[ 10 ] = function( goType, goItemId )
	--调用道具获取途径窗口
	local view = Drequire("game.CommonPopup.ItemGetMethodView"):create(goItemId)
	PopupViewController:call("addPopupView", view)
end

JumpHandler[ 11 ] = function ( goType, goItemId )
    goItemId = atoi(goItemId)
    -- 跳转到世界index
    PopupViewController:call("forceClearAll", true)
    local point = WorldController:call('getPointByIndex', goItemId)
    local sceneid = SceneController:call("getCurrentSceneId")
    local scene = WorldMapView:call("instance")
    if sceneid == SCENE_ID_WORLD and scene ~= nil then
        scene:call("gotoTilePoint", point)
    else
        SceneController:call("gotoScene", SCENE_ID_WORLD, false, true, goItemId)
    end
end

JumpHandler[ 12 ] = function( goType, goItemId,currentSceneId,delayNode,moveToBuildByTypeAndId )
	local function findAMonster()
	   local currentMonsterLevel = WorldController:call("getInstance"):getProperty("currentMonsterLevel")
	   dump(currentMonsterLevel, "currentMonsterLevel")
	   local cmd = Drequire("game.command.IFFindResTileCmd").create(
		   6, 
		   tonumber(currentMonsterLevel or 0) + 1
	   )
	   cmd:send()
	end

	if SceneController:call("getCurrentSceneId") == 11 then
		findAMonster()
	else
		PopupViewController:call("forceClearAll", true)
		require("game.CommonPopup.CommonEventController"):once("msgSceneChangeFinish", function () 
			if SceneController:call("getCurrentSceneId") == 11 then
				findAMonster()
			end
		end)
		SceneController:call("gotoScene", 11)
	end
end

JumpHandler[ 13 ] = function(goType, goItemId)
    if SceneController:call("getCurrentSceneId") == SCENE_ID_NIGHTCITY then
        require("game.NightCity.NightCityScene").getInstance():moveToBuildAndOpen(goItemId)
        PopupViewController:call("forceClearAll", true)
    else
        NightCityController.getInstance():gotoScene(goItemId)
	end

end

JumpHandler[14] = function(goType, goItemId)
    --跳转的指定建筑Id 先找空位，然后找建筑
    local scene = ImperialScene:call("getInstance")
	if nil == scene then
	   return
	end
    local buildid = tonumber(goItemId)
    local pos = FunBuildController:getPosByBuildid(buildid, false)
    if pos == -1 then
        pos = FunBuildController:getPosByBuildid(buildid, true)
    end
    scene:call("onMoveToBuildAndPlay",pos)
end

JumpHandler[15] = function(goType, goItemId)
    --跳转指定pos
    local scene = ImperialScene:call("getInstance")
    if nil == scene then
        return
    end
    local pos = tonumber(goItemId)
    scene:call("onMoveToBuildAndPlay",pos)
end

-- goType = 16 打开大地图搜索栏 搜索cell是从0开始的
JumpHandler[16]["2"] = function( goType, goItemId ) --跳转粮食采集
    local cellIndex = tonumber(goItemId) - 1
    goFindResTileView(cellIndex)  
end

JumpHandler[16]["7"] = function( goType, goItemId ) --跳转巨型狮鹫
    local cellIndex = tonumber(goItemId) - 1
    goFindResTileView(cellIndex)  
end

JumpHandler[16]["8"] = function( goType, goItemId ) --跳转普通怪
    local cellIndex = tonumber(goItemId) - 1
    goFindResTileView(cellIndex)  
end

JumpHandler[16]["10"] = function( goType, goItemId ) --跳转奇迹宝藏
    local cellIndex = tonumber(goItemId) - 1
    goFindResTileView(cellIndex)  
end

JumpHandler[16]["11"] = function( goType, goItemId ) --跳转超级营地
    local cellIndex = tonumber(goItemId) - 1
    goFindResTileView(cellIndex)  
end

JumpHandler[ 17 ] = function( goType, goItemId,currentSceneId,delayNode,moveToBuildByTypeAndId )
    PopupViewController:call("forceClearAll", true)
   if currentSceneId == SCENE_ID_MAIN then
        moveToBuildByTypeAndId(false,goItemId)
   else
        SceneController:call("gotoScene", SCENE_ID_MAIN)
        runTimeDelayFunc(delayNode,function()
            moveToBuildByTypeAndId(false,goItemId)
        end,2)
   end        
end

JumpHandler[ 100 ] = function( goType, goItemId ) --100以后打开比较不通用的特殊UI 如拼图
   require("game.ThreeYearsActivity.ActivityPintuView")
   local view = ActivityPintuView.create(goItemId) --"6900203"
   PopupViewController:call("addPopupView", view)
end

JumpHandler[ 101 ] = function( goType, goItemId ) --打开福袋
	   ActivityTYController:getInstance():openActivityThreeYearPopupView()
end

JumpHandler[ 102 ] = function( goType, goItemId ) --打开背包跳转到道具
	local tinfo = ToolController:call("getToolInfoForLua", goItemId)
	if nil == tinfo then --没有该道具弹出购买界面
		local ItemGetMethodView = Drequire("game.CommonPopup.ItemGetMethodView")
		PopupViewController:call("addPopupView", ItemGetMethodView:create(goItemId))
		return 
	end
	PopupViewController:call("removeAllPopupView")
	ToolController:call("setBagFocusItemId", goItemId)
	LuaController:call("openBagView", 0)
end

JumpHandler[ 103 ] = function( goType, goItemId ) --英雄殿堂
	local dialog = CCCommonUtilsForLua:call("getPropByIdGroup", "subcity_npc", "181000", "dialog")
	dialog = getLang(dialog)
	local icon = "sijiaolou.png"
	local title = getLang("169601")
	require "game.CommonPopup.NewFunTipsView"
	local view =  NewFunTipsView.create(title, icon, dialog)
	if nil ~= view then
		PopupViewController:call("addPopupView", view)
	end
end

JumpHandler[ 105 ] = function( goType, goItemId ) --跳转联盟帮助
    local isInAlliance = isInAlliance()
    if not isInAlliance then return end

    local dict = CCDictionary:create()
    dict:setObject(CCString:create("AllianceHelpView"), "name")
    LuaController:call("openPopViewInLua", dict)
end

JumpHandler[ 106 ] = function( goType, goItemId ) --跳转到联盟boss
    local isInAlliance = isInAlliance()
    if not isInAlliance then return end
	PopupViewController:call("addPopupInView", myRequire("game.allianceBoss.AllianceBossView").create()) 
end

JumpHandler[ 107 ] = function( goType, goItemId ) --跳转到联盟宝藏
    if CCCommonUtilsForLua:call("isKuaFu") then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("102531"))
        return
    end
    local isInAlliance = isInAlliance()
    if not isInAlliance then return end

    local mycitylv = FunBuildController:call("getMainCityLv")
    local limit = AllianceDailyController:call("getInstance"):getProperty("conditionPublishLevel")
    if limit and mycitylv < limit then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("134068", tostring(limit)))
        return
    end
    local dic = CCDictionary:create()
    dic:setObject(CCString:create("AllianceDailyPublishView"), "name")
    dic:setObject(CCString:create(2), "viewType")
    LuaController:call("openPopViewInLua", dic)
end

JumpHandler[ 108 ] = function( goType, goItemId ) --跳转到联盟任务
    local isInAlliance = isInAlliance()
    if not isInAlliance then return end

	local dic = CCDictionary:create()
	dic:setObject(CCString:create("AllianceQuestView"), "name")
	LuaController:call("openPopViewInLua", dic)
end

JumpHandler[ 109 ] = function( goType, goItemId ) --跳转到联盟科技
    local isInAlliance = isInAlliance()
    if not isInAlliance then return end

    if CCCommonUtilsForLua:call("isTestPlatformAndServer", "alliance_science_ui") then
        local view = Drequire("game.alliance.AllianceScienceView"):create()
        PopupViewController:addPopupInView(view)
    else
        local dic = CCDictionary:create()
        dic:setObject(CCString:create("AllianceScienceView"), "name")
        LuaController:call("openPopViewInLua", dic)
    end
end

JumpHandler[ 110 ] = function( goType, goItemId ) --跳转到联盟商店
    local isInAlliance = isInAlliance()
    if not isInAlliance then return end
    
   local dict = CCDictionary:create()
   dict:setObject(CCString:create("AllianceShopView"), "name")
   LuaController:call("openPopViewInLua", dict)
end

JumpHandler[ 111 ] = function( goType, goItemId ) --跳转到龙穴界面
		if goItemId ~= nil and goItemId ~= "" then --跳转到指定龙
		   if CCCommonUtilsForLua:isFunOpenByKey("dragon_new_ui_switch") then
			   local view = Drequire("game.NewDragon.NewDragon_V2.DragonListNewView"):create()  
			   PopupViewController:call("addPopupInView", view)
			   local dragonInfo = DragonController:call("getDragonInfoByUuid", tostring(goItemId))
			   if nil ~= view and nil ~= dragonInfo then                    
				   view:openDragonViewByUuid(goItemId,dragonInfo:call("getBaseId"))
			   end
			else
				local DragonCave_New = myRequire("game.NewDragon.DragonCave_New")
			   local view = DragonCave_New:create({uuid = goItemId})
			   PopupViewController:call("addPopupInView", view)
			end            
		   return 
		end
	   --跳转到龙列表
        local view = Drequire("game.NewDragon.NewDragon_V2.DragonListNewView"):create()          
        PopupViewController:call("addPopupInView", view)
end

JumpHandler[ 112 ] = function( goType, goItemId ) --我的联盟
	-- Dprint("go to my alliance+++ goType:", goType, "goItemId:", goItemId)
    local myAllianceId = goItemId
    if string.isNilOrEmpty(myAllianceId) then
        local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
        if playerInfo and playerInfo:call("isInAlliance") then
            myAllianceId = playerInfo:call("getAllianceId")
        end
    end
	local dict = CCDictionary:create()
	dict:setObject(CCString:create("AllianceInfoMembersView"), "name")
	dict:setObject(CCString:create(myAllianceId), "allianceId")
	dict:setObject(CCString:create(tostring(false)), "isApply")
	dict:setObject(CCString:create("0"), "clickType")
	LuaController:call("openPopViewInLua", dict)
end

JumpHandler[ 113 ] = function( goType, goItemId ) --月基金
	dump("go to MonthFundView+++")
	local view = Drequire("game.CommonPopup.MonthFundView.MonthFundView"):create()
	PopupViewController:call("addPopupInView", view)
end

JumpHandler[ 114 ] = function( goType, goItemId ) --夺宝活动
	dump("go to DuoBaoView+++")
	local view = Drequire("game.activity.DuoBaoActivity.DuoBaoActivityView"):create()
	PopupViewController:call("addPopupInView", view)
end

JumpHandler[ 115 ] = function( goType, goItemId ) -- 跳到礼包某一页
	local view = myRequire("game.LiBao.LibaoCommonPopupView"):create(nil, goItemId)
	if view then
	   PopupViewController:call("addPopupView", view)
	end
end

JumpHandler[ 116 ] = function( goType, goItemId ) -- 跳到小页签内种类礼包某一页
    if not string.isNilOrEmpty(goItemId) then
        --解决找不到礼包的问题，会找同组的默认的数据
        local baseLibaoData = LiBaoController.getInstance():getGoldExchangeItemById(goItemId)
        if (not table.isNilOrEmpty(baseLibaoData)) and (not string.isNilOrEmpty(baseLibaoData.priceGroup)) then
            local ModifyLibaoMgrInst = require("game.LiBao.ModifyLibaoMgrV1").getInstance()
            local sg = ModifyLibaoMgrInst:getSameGroupData(baseLibaoData)
            if not table.isNilOrEmpty(sg) then
                local sgChoose = ModifyLibaoMgrInst:chooseFirstShow(baseLibaoData.priceGroup,sg)
                goItemId = sgChoose.id
            end
        end
    end
	local view = Drequire("game.LiBao.LibaoTabGroupView_New"):create(goItemId)
	if view then
		PopupViewController:call("addPopupInView", view)
	end
end

JumpHandler[ 117 ] = function( goType, goItemId ) -- 跳到福利界面某一页
	local params = {}
	params.firstViewKey = goItemId
	local view = Drequire("game.WelfareIntegrate.WelfareIntegrateMainView"):create(params)
	PopupViewController:addPopupInView(view)
end

JumpHandler[ 118 ] = function( goType, goItemId ) -- 跳转到订阅页面
	require("game.LiBao.NewSubscribe.NewSubscribeMgr").getInstance():OpenView()
end

JumpHandler[ 119 ] = function( goType, goItemId ) --通用商店跳转
    local view = Drequire("game.shop.AllStoreView"):create()
    if view then 
        view:setCurrentPage(tostring(goItemId))
        PopupViewController:addPopupInView(view)
    end
end


JumpHandler[ gtblGoType.integrateMainView_MonthCard ] = function( goType, goItemId ) 
	local params = {}
	params.firstViewKey = "integrateMonthCard"
	local view = Drequire("game.WelfareIntegrate.WelfareIntegrateMainView"):create(params)
	PopupViewController:addPopupInView(view)
end
--跳转到 装扮商城中的某一页
JumpHandler[120] = function( goType, goItemId ) --  goItemId="1"-某一分页
    require('game.LiBao.AvatarShop.AvatarShopV1Mgr').getInstance():showMainView(tonumber(goItemId))
end

--新版皮肤商城 兑换商城某一页
JumpHandler[121] = function( goType, goItemId )
    if type(goItemId) == "string" and not string.isNilOrEmpty(goItemId) then
        goItemId = tonumber(goItemId)
    end
    require('game.LiBao.AvatarShop.AvatarShopV1Mgr').getInstance():showMainView(2, goItemId)
end

-- 英雄觉醒试炼
JumpHandler[122] = function( goType, goItemId )
    require("game.hero.Awaken.Trial.HeroAwakenTrialController").getInstance():openMainView()
end

-- 英雄天赋跳转
JumpHandler[123] = function( goType, goItemId )
    if not string.isNilOrEmpty(goItemId) then
        local info = HeroManager.getActiveSkillInfoById(goItemId)
        if nil == info then
            return
        end
        local heroInfo = info:getHeroInfo()
        if nil == heroInfo then
            return
        end
    
        local heroId = info:getHeroId()
        local general_ab = CCCommonUtilsForLua:call("getPropByIdGroup","general_base",heroId,"general_ab")
        local isTalent = false
        for i,v in ipairs(string.splitNSep(general_ab, ";") or {}) do
            local talent = CCCommonUtilsForLua:call("getPropByIdGroup","general_ab",v,"skill")
            if string.find(talent, goItemId) then
                isTalent = true
                break
            end
        end
        
        if isTalent then
            PopupViewController:call("removeAllPopupView")
            local view = Drequire("game.hero.NewUI_v2.HeroTalentView"):create(heroId, goItemId)
            PopupViewController:call("addPopupInView", view)
        end	
    end
end

--新海域跳转
JumpHandler[124] = function( goType, goItemId )
    if not CCCommonUtilsForLua:isFunOpenByKey("sa_war_map") then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("146313"))	--146313=功能暂未开放，敬请期待！
        return
    end
    
    local view = Drequire("game.seaWar.SW_MainView"):create()
	if view then
        PopupViewController:call("removeAllPopupView")
		PopupViewController:addPopupInView(view)
	end
end

JumpHandler[125] = function( goType, goItemId )
    if not CCCommonUtilsForLua:isFunOpenByKey("sky_on") then 
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("169042"))
        return
    end
    if isCrossServerNow() then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("137705"))
        return
    end
    local levelLimit = atoi(CCCommonUtilsForLua:call("getPropByIdGroup","building",tostring(FUN_BUILD_THEHEAVENS),"open"))
	if levelLimit > 0 and FunBuildController:call("getMainCityLv") < levelLimit then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("101603",levelLimit))
		return
	end
    -- 跳转天空之境
    local goPara = ""
    if goItemId then
        local pos = string.find(goItemId, "3_")
        if pos then
            local paramsTbl = string.split(goItemId,"_")
            goItemId = paramsTbl[1]
            goPara = paramsTbl[2]
        end
        goItemId = (goItemId == '2' or goItemId == '3') and 'discovery' or 'levelup'
    end
    PopupViewController:call("removeAllPopupView")
    local view = Drequire("game.TheHeavens.TheHeavensMainView"):create(goItemId, nil, goPara)
    PopupViewController:addPopupInView(view)
    return view
end

JumpHandler[126] = function( goType, goItemId) --跳转到 联盟 排行榜 1为联盟战斗力排行榜
    PopupViewController:call("removeAllPopupView")
    local view = Drequire("game.rank.AllianceRankView"):create(1)
	PopupViewController:addPopupInView(view)
end

JumpHandler[127] = function( goType, goItemId) --跳转到 傲视群雄
    PopupViewController:call("removeAllPopupView")
    local params = {}
	params.firstViewKey = "integratePowerRank"
	local view = Drequire("game.WelfareIntegrate.WelfareIntegrateMainView"):create(params)
	PopupViewController:addPopupInView(view)
end
JumpHandler[128 ] = function(goType, goItemId)    -- 跳转天空之境
    if not CCCommonUtilsForLua:isFunOpenByKey("sky_on") then 
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("169042"))
        return
    end
    if isCrossServerNow() then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("137705"))
        return
    end
    local levelLimit = atoi(CCCommonUtilsForLua:call("getPropByIdGroup","building",tostring(FUN_BUILD_THEHEAVENS),"open"))
	if levelLimit > 0 and FunBuildController:call("getMainCityLv") < levelLimit then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("101603",levelLimit))
		return
	end
    if CCCommonUtilsForLua:isFunOpenByKey("sky_on") 
    and CCCommonUtilsForLua:isFunOpenByKey("sky_door_nolimit") and not isCrossServerNow() then
        local view = Drequire("game.TheHeavens.TheHeavensMainView"):create(goItemId)
        PopupViewController:addPopupInView(view)
    end
end
JumpHandler[129 ] = function(goType, goItemId)    -- 跳转护身符
    local badgeControl = require('game.hero.badge.HeroBadgeController'):getInstance()
    if badgeControl:isOpenBadge() then
        badgeControl:checkBadgeData()
        HeroBadgeController:getInstance():loadBadgeRes()
        CCLoadSprite:call("loadDynamicResourceByName", "hero_badge2_face")
        local view = Drequire('game.hero.badge.HeroBadgeBagView'):create(tonumber(goItemId))
        PopupViewController:addPopupInView(view)
    end
end
JumpHandler[130 ] = function(goType, goItemId)    -- 跳转铁匠铺-锻造-黑曜石
    if GlobalDataCtr.checkIsGreenServer() and not CCCommonUtilsForLua:isFunOpenByKey("equipment_stone_green") then
        --怀旧服没有黑曜石入口
        return
    end
    local view = Drequire("game.equipment.SuitStoneView_v2021"):create(goItemId)
    PopupViewController:addPopupInView(view)
end

JumpHandler[ 131 ] = function(goType, goItemId)    --跳转世界地图，点击按钮
    
    local controller = require("game.activity.DunHuangBoss.DHBossController").getInstance()

    if  not controller:checkOpen() then
        -- body
        return 
    end 
    SceneController:call("gotoScene", SCENE_ID_WORLD)
    if not actionHander.delaySchedule then
        -- body
        local function func(dt)
            -- body
            if actionHander.delaySchedule then
                -- body
                cc.Director:getInstance():getScheduler():unscheduleScriptEntry(actionHander.delaySchedule)
                actionHander.delaySchedule = nil 
            end
            CCSafeNotificationCenter:postNotification("MSG_DHBOSS_OPENVIEW", nil) --刷新UI专用
        end
        actionHander.delaySchedule = cc.Director:getInstance():getScheduler():scheduleScriptFunc(func ,0.5, false)
    end

end

JumpHandler[ 132 ] = function(goType, goItemId)    --跳转世界地图，点击按钮
    
    SceneController:call("gotoScene", SCENE_ID_WORLD)
    if not actionHander.delaySchedule then
        -- body
        local function func(dt)
            -- body
            if actionHander.delaySchedule then
                -- body
                cc.Director:getInstance():getScheduler():unscheduleScriptEntry(actionHander.delaySchedule)
                actionHander.delaySchedule = nil 
            end
            
            local controller =  require("game.activity.DunhuangDragon.DHDragonController").getInstance()
            controller:openView() 
        end
        actionHander.delaySchedule = cc.Director:getInstance():getScheduler():scheduleScriptFunc(func ,0.5, false)
    end

end

JumpHandler[ 133 ] = function(goType, goItemId)
    if CCCommonUtilsForLua:isFunOpenByKey("unstable_atom_mall") and not isCrossServerNow() then
        local view = Drequire("game.shop.UnstableShop.UnstableShopView"):create()
        PopupViewController:addPopupInView(view)
    else
        LuaController:flyHint("", "", getLang("168108"))
    end    
end

JumpHandler[ 134 ] = function(goType, goItemId)
    if not isCrossServerNow() then -- 跨服不可以看到
        local obj = ActivityController:call("getActObj", "57567")
        if obj then
            local nowtime = tonumber(GlobalData:call("getWorldTime"))
            local sT = tonumber(obj:getProperty("startTime")) or 0
            local eT = tonumber(obj:getProperty("endTime")) or 0
            if nowtime >= sT and nowtime < eT then
                -- 商城
                local view = Drequire("game.equipment.EquipmentSmelt.EquipmentSmeltShopView"):create()
                PopupViewController:addPopupInView(view)
                return
            end
        end
    end

    --活动未开启
    LuaController:flyHint("", "", getLang("168108"))
end

JumpHandler[ 135 ] = function(goType, goItemId)
    local FactionCtrlIns = require('game.NewWorld.FactionController').getInstance()
    FactionCtrlIns:jumpToTargetView(tostring(goItemId))
end

-- pve任务相关跳转
JumpHandler[ 136 ] = function(goType, goItemId)
    PveSearchMgr.getInstance():getSearchCommond():reqTileFind(goItemId, 1, true)
end

JumpHandler[ 137 ] = function(goType, goItemId)
    local  OnlineDisconCtl  = require("game.OnlineDiscon.OnlineDisconCtl").getInstance()
    OnlineDisconCtl:openOnlineDisconView()
end

JumpHandler[ 145 ] = function(goType, goItemId)
    
    local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
    if false == playerInfo:call("isInAlliance") then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("133032"))
        return
    end

  
    PopupViewController:call("removeAllPopupView")
  
    local allianceInfo = playerInfo:getProperty("allianceInfo")

    local dict = CCDictionary:create()
    dict:setObject(CCString:create("AllianceInfoView"), "name")
    dict:setObject(allianceInfo, "info")
    dict:setObject(CCString:create("false"), "bRef")
    LuaController:call("openPopViewInLua", dict)

end

JumpHandler[ 150 ] = function(goType, goItemId)
    
    SceneController:call("gotoScene", SCENE_ID_WORLD)
    if not actionHander.delaySchedule then
        -- body
        local function func(dt)
            -- body
            if actionHander.delaySchedule then
                -- body
                cc.Director:getInstance():getScheduler():unscheduleScriptEntry(actionHander.delaySchedule)
                actionHander.delaySchedule = nil 
            end
            
            local control = FireEagleBossController:getInstance()
            local stage = control:getServerConfigData('stage') or '1'
            LogController:postEventLog(LOG_TUTORIAL_CLICK, {stage = stage})
            control:openView()
        end
        actionHander.delaySchedule = cc.Director:getInstance():getScheduler():scheduleScriptFunc(func ,0.5, false)
    end
end

JumpHandler[160] = function( goType, goItemId ) --回归招募
    if not CCCommonUtilsForLua:isFunOpenByKey("backserver_recruit") then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("146313"))	--146313=功能暂未开放，敬请期待！
        return
    end
    PopupViewController:call("removeAllPopupView")
    local ctl = require("game.activity.backserver.recruit.BackServerRecruitController").getInstance()
	ctl:openView()
end

JumpHandler[161] = function( goType, goItemId ) --联盟新商店
    if not GlobalData:call("getPlayerInfo"):call("isInAlliance") then 
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("111138"))	--146313=功能暂未开放，敬请期待！
        return
    end
    
    local  ctl  = require("game.NewAllianceStore.NewAllianceStoreCtl").getInstance()
	ctl:openAllianceStoreView(tonumber(goItemId))
end

JumpHandler[162] = function( goType, goItemId ) --战场与活动
    local view = Drequire("game.activityCenter.ActivityAndCrossServerView"):create(tonumber(goItemId))
	PopupViewController:call("addPopupInView", view)
end

JumpHandler[163] = function( goType, goItemId ) 
    PopupViewController:call("removeAllPopupView")
    NightCityController:getInstance():gotoScene()
    local scene = cc.Director:sharedDirector():getRunningScene()
    runTimeDelayFunc(scene,function()
        ArkhamFactoryController:open()
    end,2)
end

JumpHandler[164] = function( goType, goItemId ) 
    TournamentControllerInst:showRacingExchange(1)
end

JumpHandler[165] = function( goType, goItemId )
    local view = JumpHandler[125]( goType, goItemId )
    view:onSwitchToTag3()
end

JumpHandler[166] = function( goType, goItemId )
    goItemId = tostring(goItemId)
    if goItemId == "57777" then -- 龙焰启礼
        local ctrl = require("game.anniversary11.DragonFire.DragonFireController").getInstance()
        local isFunOpen = CCCommonUtilsForLua:isFunOpenByKey("anniversary12_draw")
        local isActOpen = ActivityController.getInstance():isActivityOpenWithTime(ctrl.activityId)
        if not isFunOpen or not isActOpen then
            YesNoDialog:show(getLang("168108"))
            return
        end

        if not DynamicResourceController2:call("checkDynamicResource", "DragonFire_face") then
            CCLoadSprite:call("loadDynamicResourceByName", "DragonFire_face")
            LuaController:flyHint("", "", getLang("E100091"))
            return
        end
    end

    local params = {}
    params.firstViewKey = goItemId
    local path = "game.anniversary11.Anniversary11NewArmyMainView"
    if not string.isNilOrEmpty(goItemId) then
        local t = string.split(goItemId, ";")
        params.firstViewKey = string.isNilOrEmpty(t[2]) and t[1] or t[2]
        if t[1] == "57726" then
            path = "game.anniversary11.Anniversary11MainView"
        end
    end
    local view = Drequire(path):create(params)
    PopupViewController:addPopupInView(view)
end

JumpHandler[167] = function( goType, goItemId ) -- 打开联盟领地对应栏
    local index = atoi(goItemId)
    GlobalData:call("shared"):setProperty("alliance_territory_index", index)

    local selfPoint = WorldController:call("getInstance"):getProperty("selfPoint")
    local selfIndex = WorldController:call("getIndexByPoint", selfPoint)
    local isInTheWorld = true
    if SceneController:call("getCurrentSceneId") == SCENE_ID_MAIN then
        isInTheWorld = false
    end
    local dict = CCDictionary:create()
    dict:setObject(CCString:create("AllianceTerritoryView"), "name")
    dict:setObject(CCString:create(tostring(selfIndex)), "index")
    dict:setObject(CCString:create(tostring(isInTheWorld)), "isInTheWorld")
    LuaController:call("openPopViewInLua", dict)
end

JumpHandler[ 168 ] = function(goType, configId) -- 列王传指定书页跳转
    local buildId = FunBuildController:call("getMaxLvBuildByType", FUN_BUILD_STABLE)
    if buildId <= 0 then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("115676"))
        return
    end
    if require("game.activity.KingBiography.KingBiographyController").isOpen() then
        local view = Drequire("game.activity.KingBiography.KingBiographyBookView"):create(configId)
        if view then
            PopupViewController:call("addPopupInView", view)
        end
    else
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("102192"))
    end
end

JumpHandler[ 169 ] = function(goType, configId) -- 寒霜战场
    local control = require("game.holyland.ctrl.HolyLandController").getInstance()
    control:openMainView()
end 

JumpHandler[ 170 ] = function(goType, configId) -- 装备详情
    --   local uuid = EquipmentController:call("FindOnEquipBySite", 0)
    --   local tinfo = EquipmentController:call("getMyEquipInfoByUuid", uuid)
        local dict = {}
        dict.site = 0
        local view = Drequire("game.hero.NewUI_v2.NewEquipNewUseView_v2025"):create(dict)
        PopupViewController:addPopupInView(view)
    --   if tinfo then
    --     local dict = {}
    --     dict.heroId = tinfo:call("getHeroId")
    --     dict.site = tinfo:call("getSite")
    --     dict.fromView = 1

    --     local view = Drequire("game.hero.NewUI_v2.NewEquipNewUseView_v2025"):create(dict)
    --     PopupViewController:addPopupInView(view)
    --   else 
    --         local dict = {}
    --         dict.heroId = ""
    --         dict.site = tinfo:call("getSite")
    --         dict.fromView = 1

    --     local view = Drequire("game.hero.NewUI_v2.NewEquipNewUseView_v2025"):create(dict)
    --     PopupViewController:addPopupInView(view)
    --   end 

end

JumpHandler[ 171 ] = function(goType, configId) -- 神器

end

JumpHandler[ 172 ] = function(goType, configId) -- 未来文明
    if not checkBuildIsOpen(SPE_BUILD_PRESTIGE) then
        return
    end
    ForeignCiviTechController:showView()

end                                                                  

JumpHandler[ 173 ] = function(goType, configId) --贤者之塔
  local HighTechBookView = Drequire("game.HighTech.HighTechView")
	local view = HighTechBookView.create()
	PopupViewController:call("addPopupInView", view)
end

JumpHandler[ 174 ] = function(goType, configId) --天空家园科技
  
end
JumpHandler[ 175 ] = function(goType, configId) --永夜城-魔宠物
    local buildId = FunBuildController:call("getMaxLvBuildByType", FUN_BUILD_KNIGHT)
    if buildId <= 0 then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("102192"))
        return
    end
    local view = Drequire('game.NightCity.nightPet.view.NCPetListView'):create()
    PopupViewController:addPopupInView(view)
end
JumpHandler[ 176 ] = function(goType, configId) --领主资料
    local dict = CCDictionary:create()
        dict:setObject(CCString:create("RoleInfoView_WithType"), "name")
        dict:setObject(CCInteger:create(1), "type")
        LuaController:call("openPopViewInLua", dict)
end

JumpHandler[177 ] = function(goType, goItemId,currentSceneId,delayNode)    -- 跳转天空之境 家园
    if not CCCommonUtilsForLua:isFunOpenByKey("sky_on") then 
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("169042"))
        return
    end
    if isCrossServerNow() then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("137705"))
        return
    end
    local levelLimit = atoi(CCCommonUtilsForLua:call("getPropByIdGroup","building",tostring(FUN_BUILD_THEHEAVENS),"open"))
	if levelLimit > 0 and FunBuildController:call("getMainCityLv") < levelLimit then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("101603",levelLimit))
		return
	end
    if CCCommonUtilsForLua:isFunOpenByKey("sky_on") 
    and CCCommonUtilsForLua:isFunOpenByKey("sky_door_nolimit") and not isCrossServerNow() then
        local view = Drequire("game.TheHeavens.TheHeavensMainView"):create()
        PopupViewController:addPopupInView(view)

        runTimeDelayFunc(delayNode,function()
            CCSafeNotificationCenter:postNotification("Msg_SkySwitch_OpenView", nil)
        end,2)
    end
end

JumpHandler[178] = function( goType, goItemId ) --文明奇迹
    local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
    local allianceManager = AllianceManager:call("getInstance")
    if false == playerInfo:call("isInAlliance") then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("133032"))
        return
    end

    local CiviMiracleManager = require("game.allianceTerritory.civiMiracle.CiviMiracleManager")
    if CiviMiracleManager.isCiviMiracleExistForLua() then
        if CiviMiracleManager.isSacrificeLock() then
            CCCommonUtilsForLua:call("flyHint", "", "", getLang("250075"), 3, -888)
        else
            local view = Drequire("game.allianceTerritory.civiMiracle.CiviMiracleFunctionView"):create(tonumber(goItemId))
            if view then
                PopupViewController:addPopupInView(view)
            end
        end
    else
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("133032"))             --todo. 没有文明奇迹
    end
end

JumpHandler[179] = function( goType, goItemId )--兵营 训练
    if not checkBuildIsOpen(goItemId) then
        return
    end
    local _buildId = FunBuildController:call("getMaxLvBuildByType", tonumber(goItemId))
    if CCCommonUtilsForLua:call("isFunOpenByKey", "SoldierRecruitment_NewUi") then 
        local view = Drequire("game.productionSoldier.ProductionSoldierView_v2025"):create(_buildId)
        PopupViewController:call("addPopupInView", view)
    else 
        local view = Drequire("game.productionSoldier.ProductionSoldierView"):create(_buildId)
        PopupViewController:call("addPopupInView", view)
    end 

end

JumpHandler[180] = function( goType, goItemId )--兵种进阶
    local dict = CCDictionary:create()
    dict:setObject(CCInteger:create(goItemId), "buildType")
    require("game.army.ArmyController"):fireEventRef("openUI", dict)
end

JumpHandler[181] = function( goType, goItemId )--铁匠铺锻造
    local buildId = FunBuildController:call("getMaxLvBuildByType", FUN_BUILD_FORGE)
    if buildId <= 0 then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("106225"))
        return
    end
    local forgeControl = require('game.equipment.newUI.forge.EquipForgeController'):getInstance()
    if forgeControl:isOpen() then
        local param = nil
        if goItemId then
            param = {forgeId = goItemId}
        end    
        forgeControl:openMainView(param)
        return
    end
    local vipView = Drequire("game.equipment.NewEquip.NewEquipMainView"):create()
    PopupViewController:addPopupInView(vipView)
end

JumpHandler[182] = function( goType, goItemId )--龙语
    local buildId = FunBuildController:call("getMaxLvBuildByType", FUN_BUILD_KNIGHT)
    if buildId <= 0 then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("53152919"))
        return
    end
    if isFunOpenByKey("dl_words") then
        if CCCommonUtilsForLua:isFunOpenByKey("new_dragon_words") then
            local view = Drequire("game.CommonPopup.Knight.KnightListViewNew"):create()
            PopupViewController:addPopupInView(view)
        else
            local view = Drequire("game.CommonPopup.Knight.KnightListView"):create()
            PopupViewController:addPopupInView(view)
        end 
    else
        CCCommonUtilsForLua:call("flyHint", "", "", _lang("160266"));
    end
end

JumpHandler[183] = function( goType, goItemId )--领主技能
    local abilityId = ""
    local skillId = ""
    if goItemId then
        local t = string.split(goItemId, ",")
        abilityId = t[1]
        skillId = t[2]
    end
    local isLua = CCCommonUtilsForLua:isFunOpenByKey("general_skill_new")
    if isLua then
        local t = {}
        t.abilityId = abilityId
        t.skillId = skillId
        PopupViewController:call("removeAllPopupView")
        onFireEvent("open_GeneralSkillListPopUpView", t)
    else
        local dic = CCDictionary:create()
        dic:setObject(CCString:create("GeneralSkillListPopUpView"), "name")
        dic:setObject(CCString:create(abilityId), "abilityId")
        dic:setObject(CCString:create(skillId), "skillId")
        PopupViewController:call("removeAllPopupView")
        LuaController:call("openPopViewInLua", dic)
    end
end

JumpHandler[184] = function( goType, goItemId )--学院科技
    local buildId = FunBuildController:call("getMaxLvBuildByType", FUN_BUILD_SCIENE)
    if buildId <= 0 then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("108866"))
        return
    end
    local scienceType = ""
    local scienceId = ""
    if goItemId then
        local t = string.split(goItemId, ",")
        scienceType = t[1]
        scienceId = t[2]
    end
    if string.isNilOrEmpty(scienceType) then
        return
    end
    local dict = CCDictionary:create()
    dict:setObject(CCString:create("ScienceView"), "name")
    dict:setObject(CCString:create(scienceType), "ScienceType")
    dict:setObject(CCString:create(scienceId), "ScienceId")
    LuaController:call("openPopViewInLua", dict)
end

JumpHandler[185] = function( goType, goItemId )--酒馆数字门关卡跳转
    if isFunOpenByKey("parkour_game_main") then --小游戏入口
        PopupViewController:call("removeAllPopupView")
        local PaoKuController = require("game.paoku.PaoKuController").getInstance()
        PaoKuController:loadPaoKuResByName("PaoKuGame_face")
        PaoKuController:playGame("ParkourGame_3")
    else
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("169042"))
    end
end

JumpHandler[186] = function( goType, goItemId ) --建造建筑跳转空地
    if tonumber(goItemId) <= 0 then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("108866"))
        return
    end
    if SceneController:call("getCurrentSceneId") ~= SCENE_ID_MAIN then
        SceneController:call("gotoScene", SCENE_ID_MAIN)
    else
        local scene = ImperialScene:call("getInstance")
        scene:call("onMoveToPosAndOpenCreate", tonumber(goItemId), true); 
    end
end

JumpHandler[187] = function( goType, goItemId ) -- 跳转内城
    goMainScene()
end


JumpHandler[ 1001 ] = function(goType, configId) -- 封装
    local controller =  require("game.ThemeGuide.ThemeGuideCtl").getInstance()
    controller:JumpChangeView(configId,false)
end

JumpHandler[ 1002 ] = function(goType, configId) -- 封装
    gNotifierCenter:trigger(configId)
end
--------------------------------------局部函数定义------------------------------------------
showReviveOpenView =  function()
    if CCCommonUtilsForLua:isFunOpenByKey("revive2_fun_new") then 
        require("game.revive2.ReviveController").getInstance():openView()
    else
        Drequire "revive.ReviveOpenViewPlus"
        local view = ReviveOpenView:create()
        if view ~= nil then
            PopupViewController:addPopupInView(view)
        end
    end
end

showReviveView = function()
    if CCCommonUtilsForLua:isFunOpenByKey("revive2_fun_new") then 
        require("game.revive2.ReviveController").getInstance():openView()
    else
        local view = Drequire("revive.ReviveViewPlus"):create()
        if view ~= nil then
            PopupViewController:addPopupInView(view)
        end
    end
end

checkBuildIsOpen = function(buildingId)
    local hint = getLang("52792244")

    local buildType = tonumber(buildingId) or buildingId

    -- 特殊建筑：龙洞节点（CITY_NODE_DRAGON = 9990500）
    -- 不走普通建筑表结构，优先按主城场景节点判断，再用主城等级兜底。
    if buildType == 9990500 then
        local scene = ImperialScene:call("getInstance")
        if scene then
            local realDragon = scene:getChildByName("m_realDragon")
            local dragonCaveGlow = scene:getChildByName("m_dragonCaveGlow")
            if realDragon ~= nil or dragonCaveGlow ~= nil then
                return true
            end
        end

        if (FunBuildController:call("getMainCityLv") or 0) >= 6 then
            return true
        end

        LuaController:flyHint("", "", hint)
        return false
    end

    -- 特殊建筑：文明圣殿（SPE_BUILD_PRESTIGE = 9990027）
    -- getBuildById 未覆盖该特殊建筑，直接检测主城节点是否已创建。
    if buildType == SPE_BUILD_PRESTIGE then
        if not CCCommonUtilsForLua:isFunOpenByKey("civilization") then
            LuaController:flyHint("", "", hint)
            return false
        end

        local scene = ImperialScene:call("getInstance")
        if scene then
            local buildNode = scene:call("getBuildById", SPE_BUILD_PRESTIGE)
            if buildNode ~= nil then
                return true
            end
        end

        LuaController:flyHint("", "", hint)
        return false
    end

    local _buildId = FunBuildController:call("getMaxLvBuildByType", buildType)
    local buildInfo = nil
    if _buildId and _buildId > 0 then
        buildInfo = FunBuildController:call("getInstance"):call("getFunbuildForLua", _buildId)
    end

    -- 特殊建筑：优先走 buildInfo 判断，取不到时再看主城场景节点是否已创建
    if not buildInfo  then
        local scene = ImperialScene:call("getInstance")
        if scene then
            local buildNode = scene:call("getBuildById", tonumber(buildingId))
            if buildNode ~= nil then
                return true
            end
        end
        LuaController:flyHint("", "", hint)
        return false
    end

    if not buildInfo then
        LuaController:flyHint("", "", hint)
        return false
    end

    local buildState = buildInfo:getProperty("state")
    if buildState == FUN_BUILD_LOCK then
        LuaController:flyHint("", "", hint)
        return false
    end

    return true
end

return JumpHandler
