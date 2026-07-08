--[[ 
    引导
    @author: Awen
    @date: 2021-06-08
 ]]
local LuaGuideController = class("LuaGuideController")
local instance = instance or nil

function LuaGuideController.getInstance()
    if not instance then 
        instance = LuaGuideController.new() 
        guiCommonGlobal.controllerAutoPurge(instance)
    end
    return instance
end

function LuaGuideController:purge(  )
	self:cancelSchedule()
end

function LuaGuideController:fireEventRef( key, dict )
    if key == "getEternalNightData" then
        if self.dataEternalNight and self.dataEternalNight.pointId then
            dict:setObject(CCString:create(self.dataEternalNight.pointId), "point")
        end
    elseif key == "setNewUserProcessOrder" then   --设置前期执行顺序
        local order = dict:valueForKey("k1"):getCString()
        if string.isNilOrEmpty(order) == false then
            self.orderList = {}
            local list = string.splitNSep(order, "|")
            for i,v in ipairs(list or {}) do
                table.insert(self.orderList, string.splitNSep(v, ";"))
            end
        end
    elseif key == "runNewUserProcessOrder" then
        self:runNewUserProcessOrder(dict)
    elseif key == "playGuideAniInMap" then
        self:playGuideAniInMap(dict)
    elseif key == "playGuideAniInMiniMapWithTEW" then
        CCSafeNotificationCenter:postNotification("TerritorialWarMiniMapGuideAni", dict)
    elseif key == "playMoveMiniMapWithTEW" then
        CCSafeNotificationCenter:postNotification("TerritorialWarMiniMapGuideMovemap", dict)
    elseif key == "onStartPlayVideo" then
        LogController:sendBiEvent("new_user_process_order", {flag = "index_3_start"})
    elseif key == "onForceProcessStart" then
        LogController:sendBiEvent("new_user_process_order", {flag = "index_4_start"})
    elseif key == "onForceProcessEnd" then
        LogController:sendBiEvent("new_user_process_order", {flag = "index_4_end"})
    elseif key == "startCartoon" then
        local tbl = dictToLuaTable(dict)
        -- 引导动画
        if tbl.cartoon == "LUA_GoNCScene" then
            NightCityController:getInstance():gotoScene()
        end
    end
end

function LuaGuideController:reqEternalNight()
    --[[ 
        返回数据
	fightNpc		true表示已经打龙了
	pointId			龙的世界坐标id
	step1			A引导
	step2			B引导
	step3			C引导
	nowStep			当前阶段 -1 结束了，0未开始，1  2  3分别表示 A B C阶段
     ]]
    utils.requestServer("annua.data",nil,nil,function ( tbl )
        self.dataEternalNight = tbl

        if atoi(tbl.nowStep) > 0 then
            if self:canEternalNightGuide(1) then
                local scheduler = cc.Director:getInstance():getScheduler()
                self.entryId = scheduler:scheduleScriptFunc(function() 
                    if self:canEternalNightGuide(0) then
                        self:startEternalNightGuide()

                        if self.entryId then
                            scheduler:unscheduleScriptEntry(self.entryId)
                            self.entryId = nil
                        end
                    end
                end, 1, false)
            else
                self:startEternalNightGuide()
            end

            if atoi(tbl.pointId) > 0 and atoi(tbl.nowStep) == 1 then
                self:tryCreateEternalNightNpcIcon()
            end
        end
    end)
end

function LuaGuideController:canEternalNightGuide(type)
    local count = PopupViewController:call("getCurrViewCount")
    local var1 = count == 0
    if type > 0 then
        var1 = count > 0
    end
    local var2 = SceneController:call("getCurrentSceneId") == SCENE_ID_MAIN
    return var1 and var2
end

-- 开始永夜城前置引导
function LuaGuideController:startEternalNightGuide()
    if table.isNilOrEmpty(self.dataEternalNight) then
        return
    end
    local guideId = nil
    local nowStep = atoi(self.dataEternalNight.nowStep)
    if nowStep == 1 then
        guideId = self.dataEternalNight.step1
    elseif nowStep == 2 then
        guideId = self.dataEternalNight.step2
    end
    
    if string.isNilOrEmpty(guideId) == false then
        local key = string.format("guide%s", guideId)
        if not FunBuildController:call("IsHaveRecordeByKey", key) then
            FunBuildController:call("SendRecordeToServer", key)
            
            PopupViewController:call("removeAllPopupView")
        end
    end
end

function LuaGuideController:startEternalNightGuide3()
    if table.isNilOrEmpty(self.dataEternalNight) then
        return
    end
    if string.isNilOrEmpty(self.dataEternalNight.step3) == false then
        local key = string.format("guide%s", self.dataEternalNight.step1)
        if FunBuildController:call("IsHaveRecordeByKey", key) then
            return
        end
        key = string.format("guide%s", self.dataEternalNight.step2)
        if FunBuildController:call("IsHaveRecordeByKey", key) then
            return
        end

        key = string.format("guide%s", self.dataEternalNight.step3)
        if not FunBuildController:call("IsHaveRecordeByKey", key) then
            FunBuildController:call("SendRecordeToServer", key)
            
            PopupViewController:call("removeAllPopupView")
        end
    end
end

function LuaGuideController:tryCreateEternalNightNpcIcon()
    UiCompoentControoller.getIconEvent():emit({icon_cfg = self:getEternalNightNpcIconConfig(), eventType = "create"})
end

function LuaGuideController:getEternalNightNpcIconConfig()
	return {iconName = "game.guide.EternalNightNpcEnterIcon", iconType = 5}
end

function LuaGuideController:runNewUserProcessOrder(dict)
    
    local  ishasSmallGame = false 
    for _,v in ipairs(self.orderList or {}) do

        if v[1] == "6" or v[1] == "7" or v[1] == "8" then 
            ishasSmallGame = true 
        end 
    end 

    if ishasSmallGame then 
        dump("跑新的引导")
       self:runNewUserProcessOrder_new(dict)
    else  
        dump("跑旧的引导")
        self:runNewUserProcessOrder_old(dict)
    end 
end
function LuaGuideController:runNewUserProcessOrder_new(dict)
    if dict then
        if dict:valueForKey("imperial"):intValue() == 1 then
            if self._curIndex == "2" then
                return
            elseif self._curIndex == "3" then
                return
            elseif self._curIndex == "8" then
                return
            end
        end
    end
    if GlobalData:call("shared"):getProperty("playerInfo"):call("isFish") then
        for _,v in ipairs(self.orderList or {}) do
            self.processKey = "earlyOrder" .. v[1]
            if FunBuildController:call("IsHaveRecordeByKey", self.processKey) == false then
                dump(v)
                self._curIndex = v[1]
                if v[1] ~= "4" and v[1] ~= "8" and dict then
                    dict:setObject(CCString:create("1"), "isBlock")
                end

                if v[1] == "1" then     --播放cg视频
                    self:setProcessKey()
                    SceneController:call("setGuideVideoCallback", cc.CallFunc:create(function() 
	                    LogController:sendBiEvent("new_user_process_order", {flag = "index_1_end"})
                        self:runNewUserProcessOrder()
                    end))
                    LogController:sendBiEvent("new_user_process_order", {flag = "index_1_start"})
                    SceneController:call("playGuideVideo")
                    return
                elseif v[1] == "2" then    --选皮肤
                    require("game.civilization.CityStyle.CityStyleMgr").getInstance():showStyleView(0,true,v[2])
                    return
                elseif v[1] == "3" then    --背景视频
                    self:setProcessKey()
                    return
                elseif  v[1] == "6" then 
                   -- self:setProcessKey()
                    local BallGameCtl = require("game.SmallGame.BallGame.SmallBallGameCtl").getInstance()
                    BallGameCtl:createView(v[2])
                    return 
                elseif v[1] == "4" then    --前期剧情
                    if dict and dict:valueForKey("imperial"):intValue() > 0 then
                       self:startGuide(1, v[2])
                    end
                    return
                elseif  v[1] == "7" then 
                    self:setProcessKey()
                    local MiniGameCtl = require("game.guide.GuideMiniGameCtl").getInstance()
                    MiniGameCtl:openMiniGameForUser(tostring(v[2]))
                    return 
                elseif  v[1] == "8" then --新手村的脚本引导ID
                    if SceneController:call("getCurrentSceneId") ~= SCENE_ID_MAIN then
                        dump("开始脚本了，但不是主场景")
                        SceneController:call("gotoScene", SCENE_ID_MAIN)
                        -- UIComponent:call("getInstance"):call("setMainUiState", true)
                    end
                    self:setProcessKey()
                    LuaScriptGuideController:getInstance():push(tostring(v[2]))
                    return
                else
                    self:setProcessKey()
                    if dict and type(dict) ~= "string" then
                        dict:setObject(CCString:create("0"), "isBlock")
                    end
                end
            end
        end
    end

    if dict and dict:valueForKey("imperial"):intValue() > 0 then
        self:startGuide(0)
    end

    --当引导完成，且在新手村内，每次进主城都调用该脚本
    if BeginnerStoryMgr:isInBeginnerStory() and self.beginnerOnce == nil then 
        dump("默认执行引导")
        self.beginnerOnce = 1
        LuaScriptGuideController:getInstance():push("Msg_NewGuide_EnterCitySwitch")
    end
end

function LuaGuideController:runNewUserProcessOrder_old(dict)
    if dict then
        if dict:valueForKey("imperial"):intValue() == 1 then
            if self._curIndex == "2" then
                return
            elseif self._curIndex == "3" then
                return
            end
        end
    end
    if GlobalData:call("shared"):getProperty("playerInfo"):call("isFish") then
        for _,v in ipairs(self.orderList or {}) do
            self.processKey = "earlyOrder" .. v[1]
            if FunBuildController:call("IsHaveRecordeByKey", self.processKey) == false then
                self._curIndex = v[1]
                if v[1] ~= "4" and dict then
                    dict:setObject(CCString:create("1"), "isBlock")
                end

                if v[1] == "1" then     --播放cg视频
                    self:setProcessKey()
                    SceneController:call("setGuideVideoCallback", cc.CallFunc:create(function() 
	                    LogController:sendBiEvent("new_user_process_order", {flag = "index_1_end"})
                        self:runNewUserProcessOrder()
                    end))
                    LogController:sendBiEvent("new_user_process_order", {flag = "index_1_start"})
                    SceneController:call("playGuideVideo")
                    return
                elseif v[1] == "2" then    --选皮肤
                    require("game.civilization.CityStyle.CityStyleMgr").getInstance():showStyleView(0,false,v[2])
                    return
                elseif v[1] == "3" then    --背景视频
                    self:setProcessKey()
                    return
                elseif v[1] == "4" then    --前期剧情
                    if dict and dict:valueForKey("imperial"):intValue() > 0 then
                        self:startGuide(1, v[2])
                    end
                    return
                else
                    self:setProcessKey()
                    if dict and type(dict) ~= "string" then
                        dict:setObject(CCString:create("0"), "isBlock")
                    end
                end
            end
        end
    end

    if dict and dict:valueForKey("imperial"):intValue() > 0 then
        self:startGuide(0)
    end
end
function LuaGuideController:startGuide(type, guideId)
    self:cancelSchedule()
    local function callBack()
        self:cancelSchedule()
        if type == 1 then
            self:setProcessKey()
        end
    end
    self.m_entryId = cc.Director:getInstance():getScheduler():scheduleScriptFunc(function() callBack() end, 0.5, false)
end

function LuaGuideController:cancelSchedule()
    if self.m_entryId then  
        cc.Director:getInstance():getScheduler():unscheduleScriptEntry(self.m_entryId)              
        self.m_entryId = nil
    end
end

function LuaGuideController:setProcessKey()
    if not string.isNilOrEmpty(self.processKey) then
        FunBuildController:call("SendRecordeToServer", self.processKey)
    end
end
--在地图中guide层某坐标播放动画
function LuaGuideController:playGuideAniInMap(dict)
    local parent = dict:objectForKey("parent")
    local guideId = dict:valueForKey("guideId"):getCString()
    parent = tolua.cast(parent, "cc.Node")
    local para2 = CCCommonUtilsForLua:call("getPropByIdGroup","guide",guideId,"para2")
    --para2="xxx_face;dj;位置x,y;时间(S)"
    para2 = string.split(para2,";")
    local skinName = para2[1]
    local posStr =  string.split(para2[3],",")
    local tileP = not string.isNilOrEmpty(para2[3]) and ccp(tonumber(posStr[1]),tonumber(posStr[2])) or ccp(600,600)
    local pos = WorldController:call("getViewPointByTilePoint", tileP)
    local Utils = Drequire('game.formationTrain.utils.Utils')
    local ani =  Utils.createSpine(skinName,para2[2])
    if ani then
        parent:addChild(ani)
    else
        --默认
        ani = IFSkeletonAnimation:call("create", "Spine/World/guideMonster.json","World/World_3.atlas")
        if ani then 
            ani:setToSetupPose()
            ani:setAnimation(0, "yd_7", true) --初始状态都是待机
            parent:addChild(ani)
        end
    end
    ani:setPosition(pos)
    local function playEnd()
        if ani then
            ani:removeFromParent()
        end
    end
    local delaytime = not string.isNilOrEmpty(para2[4]) and tonumber(para2[4]) or 4
    runTimeDelayFunc(parent, playEnd, delaytime)
end

function LuaGuideController:triggerRelationGuide(relationId, notSave)
    -- relationId关联表id notSave不存储
    if (isFunOpenByKey("guide_lvlimit") == false) then
        return
    end
    
    local guideId = CCCommonUtilsForLua:getPropByIdGroup("guide_relation", relationId, "guideid")
    if (string.isNilOrEmpty(guideId)) then
        return
    end
    -- 判断等级
    local levelKey = CCCommonUtilsForLua:getPropByIdGroup("guide", guideId, "level_range")
    if (not string.isNilOrEmpty(levelKey)) then
        local levels = string.split(levelKey, ';')
        if (#levels >= 2) then
            if string.isNilOrEmpty(levels[1]) or string.isNilOrEmpty(levels[2]) then
                return
            end
            local mainCityLv = FunBuildController:call("getMainCityLv")
            if (mainCityLv > tonumber(levels[2]) or mainCityLv < tonumber(levels[1])) then
                return
            end
        end
    end
    
    return false;
end

return LuaGuideController
