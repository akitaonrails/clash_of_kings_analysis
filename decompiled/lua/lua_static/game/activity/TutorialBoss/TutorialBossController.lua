-- @Author: yanwei
-- @Date: 2022-07-21 17:40:13
-- @Last Modified by:   yanwei
-- @Last Modified time: 2022-07-21 17:40:13
-- 新手boss
local TutorialBossController = class('TutorialBossController')
local instance = nil

function TutorialBossController:getInstance()
    if not instance then
        instance = TutorialBossController.new()
        guiCommonGlobal.controllerAutoPurge(instance)
        instance:init()
    end
    return instance
end

function TutorialBossController:purge()
    instance = nil
end

function TutorialBossController:ctor()
    self.m_activityId = '57686'
    self.m_openKey = 'tutorial_world_boss'--开关
    self.TUTORIAL_KEY_POP = 'tutorial_key_pop'--单选是否每次弹出key
    self.TUTORIAL_KEY_TIME = 'tutorial_key_time'--弹窗key
    self.m_bossMarch = nil
    self.m_firstPoped = false
    self.m_serverConfig = nil --{bossId, stage, endTime}
    -- 区别的一些配置
    self.m_innerConfig = {
        --排行参数
        rank_name = "TutorialBossSyncRank",
        rank_id = "35366078",
        --dataconfig
        dataconfig_stage2 = "tutorial_world_boss2",

    tittle_name = "52575394",
    bossSpineId = "930047",
    loadface = "TutorialBoss_face",
    dialog1 = {
        ["m_lbState"] =  "52567002",
        ["m_lblTime1"] =  "52567004",
        ["m_lb3"] =  "52567007",   
        ["des"] = "52567003"
   },
    dialog2 = {
        ["m_lbState"] =  "52567018",
        ["m_lb1"] =  "52567010",
        ["m_lbBlood"] =  "52567011",
        ["m_lblTitle"] =  "52567012",
        ["m_lb3"] =  "52567017",
        ["m_lb4"] =  "52567016",
        ["m_lblBox"] =  "52567015",
        
   },
   firstPop = {
        ["m_lblWarn"] =  "52567034",
        ["m_lblDesc"] =  "52567035",
   }

    }
end

function TutorialBossController:init()
    self.m_bossModel = require('game.activity.TutorialBoss.TutorialBossModel'):create()
    self.m_bossModel:init(self)
end

function TutorialBossController:reqBossData(callback)
    -- 请求数据
    local params = nil
    utils.requestServer('new_server_boss.data', params, nil, function ( tbl )
        self.m_bossModel:parse(tbl)
        gNotifierCenter:trigger(Events.TutorialBossOnData, tbl)
        if callback then
            callback(tbl)
        end
	end )
end

function TutorialBossController:pushTutorialBossData(data)
    -- 推送数据
    self.m_bossModel:parsePushBossData(data)
    gNotifierCenter:trigger(Events.TutorialBossOnPushData, data)
    self:createBossMarch()
end

function TutorialBossController:parseServerConfig(dict)
    if dict then
        local item = dict:objectForKey("newServerBossLoginInfo")
        if item then
            self.m_serverConfig = dictToLuaTable(item)
        end
	end
end

function TutorialBossController:getBossModel()
    return self.m_bossModel
end

function TutorialBossController:getActivityId()
    return self.m_activityId
end

function TutorialBossController:isOpen()
    local open = isFunOpenByKey(self.m_openKey)
    local flag = ActivityController.getInstance():isActivityOpenWithTime( self.m_activityId )
    open = open and flag
    open = open and not isCrossServerNow()
    return open
end

function TutorialBossController:openView(direct)
    if not self:isOpen() then
        return
    end
    local scene = cc.Director:sharedDirector():getRunningScene()
    local function showView()
        local view = Drequire('game.activity.TutorialBoss.TutorialBossView'):create(false, self)
        PopupViewController:addPopupInView(view)
    end
    local function callBack()
        CCCommonUtilsForLua.jumpToTarget(11,tonumber(self.m_bossModel:getBossDataByKey('curPoint')))
        runTimeDelayFunc(scene, showView, 0.5)
    end
    if direct then
        self:reqBossData(showView)
    else
        self:reqBossData(callBack)
    end
end

function TutorialBossController:getIconConfig()
    return { iconName = "game.activity.TutorialBoss.TutorialBossIcon", iconType = 5, order = 2 }
 end

function TutorialBossController:tryCreateIcon()
    UiCompoentControoller.getIconEvent():emit({icon_cfg = self:getIconConfig(), eventType = "create"})
end

function TutorialBossController:tryDestroyIcon()
    UiCompoentControoller.getIconEvent():emit({icon_cfg = self:getIconConfig(), eventType = "destroy"})
end

function TutorialBossController:onSceneChangeFinish(sceneId)
    local isInWorld = sceneId == SCENE_ID_WORLD
    if not isInWorld then
        self:clearBossMarch()
    end
    if not self:isOpen() and self._isCreateIcon then
        self:tryDestroyIcon()
        return
    end
    if not self:isOpen() then
        return
    end
    
    if isInWorld and not self._isCreateIcon then
        self:tryCreateIcon()
        self._isCreateIcon = true
        self:reqBossData(function ()
            self:createBossMarch()
        end)
    end
    if isInWorld then
        self:createBossMarch()
    end
end

function TutorialBossController:createBossMarch()
    local sceneId = SceneController:call("getCurrentSceneId")
    local isInWorld = sceneId == SCENE_ID_WORLD
    if not isInWorld then
        return
    end
    if self.m_bossMarch then
        return
    end
    if not self.m_bossModel:isLoadData() then
        return
    end
    if self.m_bossModel:getBossDataByKey('stage') ~= "3" then
        return
    end
    self.m_bossMarch = Drequire('game.activity.TutorialBoss.TutorialBossMarch'):create()
end

function TutorialBossController:clearBossMarch()
    if self.m_bossMarch then
        self.m_bossMarch:clearMarch()
        self.m_bossMarch = nil
    end
end

function TutorialBossController:getDataConfig(id,key)
    --前端固定配置
    return CCCommonUtilsForLua:getPropByIdGroup("data_config", id, key)
end

function TutorialBossController:addBossSpine(bossId,parent,isUI)
    local Utils = Drequire('game.formationTrain.utils.Utils')
    local jsonName = CCCommonUtilsForLua:getPropByIdGroup("worldboss", bossId, "monster_update")
    local atlasName = CCCommonUtilsForLua:getPropByIdGroup("worldboss", bossId, "atlas")
    local skinconfig = CCCommonUtilsForLua:getPropByIdGroup('worldboss', bossId, 'skinconfig')
    local aniname = "dj"
    local isloop = true
    
    local ani = nil
    if not string.isNilOrEmpty(skinconfig) then
        ani = Drequire("game.avatar.AvatarFaceShowView").new(skinconfig)
        parent:addChild(ani)
    elseif not string.isNilOrEmpty(atlasName) then
        ani = Utils.createSpine( jsonName,aniname,atlasName)
        if ani then
            parent:addChild(ani)
        end
    end
    if not ani then
        --默认
        ani = IFSkeletonAnimation:call("create", "Spine/World/rm.json","World/World_3.atlas")
        if ani then 
            ani:setToSetupPose()
            ani:setAnimation(0, aniname, isloop) --初始状态都是待机
            parent:addChild(ani)
        end
    end
    if isUI then
        local stage = self.m_bossModel:getBossDataByKey('stage') or '1'
        local id = 'tutorial_world_boss'..stage
        local scale = tonumber(self:getDataConfig(id, 'ui_scale')) or 1
        ani:setScale(tonumber(scale))
        local pos = self:getDataConfig(id, 'ui_pos')
        pos = string.split(pos, ',')
        if(#pos>=2) then
            ani:setPosition(cc.p(tonumber(pos[1]) or 0, tonumber(pos[2]) or 0))
        end
    end
    return ani
end

function TutorialBossController:getTutorialTimeKey()
    local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
    local myUid = playerInfo:getProperty("uid")
    local key = self.TUTORIAL_KEY_TIME..'_'..myUid
    local value = cc.UserDefault:getInstance():getStringForKey(key, "0")
    return tonumber(value)
end

function TutorialBossController:setTutorialTimeKey(time)
    local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
    local myUid = playerInfo:getProperty("uid")
    local key = self.TUTORIAL_KEY_TIME..'_'..myUid
    cc.UserDefault:getInstance():setStringForKey(key, tostring(time))
end

function TutorialBossController:getTutorialCheckKey()
    local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
    local myUid = playerInfo:getProperty("uid")
    local key = self.TUTORIAL_KEY_POP..'_'..myUid
    local value = cc.UserDefault:getInstance():getStringForKey(key, "0")
    return value
end

function TutorialBossController:setTutorialCheckKey(state)
    local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
    local myUid = playerInfo:getProperty("uid")
    local key = self.TUTORIAL_KEY_POP..'_'..myUid
    cc.UserDefault:getInstance():setStringForKey(key, tostring(state))
end

function TutorialBossController:canFirstPopup()
    -- 判断首弹
    if not self:isOpen() then
        return
    end

    if table.isNilOrEmpty(self.m_serverConfig) then
        return
    end
    local tbl = self.m_serverConfig
    local stage = tonumber(tbl.stage) or -1
    if stage ~= 2 then
        return
    end
    if self.m_firstPoped then
        return
    end
    local now = getWorldTime()
    if self:getTutorialCheckKey() == "1" then
        -- check time
        local oldTime = self:getTutorialTimeKey()
        if(now-oldTime)/3600<24 then
            return false
        end
    end
    self:setTutorialTimeKey(now)

    local view = Drequire('game.activity.TutorialBoss.TutorialBossFirstPop'):create(self)
    PopupViewController:addPopupView(view)
    self.m_firstPoped = true
    return true
end

function TutorialBossController:getServerConfigData(key)
    if not self.m_serverConfig then
        return nil
    end
    return self.m_serverConfig[key]
end

function TutorialBossController:getInnerCfgByKey(key)
    return self.m_innerConfig[key]
end

return TutorialBossController