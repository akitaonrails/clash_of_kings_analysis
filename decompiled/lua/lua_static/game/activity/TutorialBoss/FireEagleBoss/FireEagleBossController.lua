-- @Author: yanwei
-- @Date: 2023-01-05 15:16:18
-- @Last Modified by:   yanwei
-- @Last Modified time: 2023-01-05 15:16:18
-- 火鹰boss
local BaseController = TutorialBossController
local FireEagleBossController = class('FireEagleBossController', BaseController)
local instance = nil
function FireEagleBossController:getInstance()
    if not instance then
        instance = FireEagleBossController.new()
        guiCommonGlobal.controllerAutoPurge(instance)
        instance:init()
    end
    return instance
end

function FireEagleBossController:purge()
    instance = nil
end

------------override-----------
function FireEagleBossController:ctor()
    CCLoadSprite:call("loadDynamicResourceByName", "FireBoss_face")
    BaseController.ctor(self)
    self.m_activityId = '57701'
    self.m_openKey = 'ramadan_firehawk'
    self.TUTORIAL_KEY_POP = 'firehawk_key_pop'--单选是否每次弹出key
    self.TUTORIAL_KEY_TIME = 'firehawk_key_time'--弹窗key
    --区分
    self.m_innerConfig = {
        --排行参数
        rank_name = "TutorialBossSyncRank",
        rank_id = "35366078",
        --dataconfig
        dataconfig_stage2 = "firehawk_world_boss2",
        fullView = true,
        hideTop = true,
        loadface = "FireBoss_face",
        ccb1 = "TutorialBossStage1_firehawk",
        ccb2 = "TutorialBossStage2_2",

        nameKey = "firehawk_world_boss",

        TreasureCCb = "TutorialBossTreasure_firehawk",
        FirstPopCCb = "TutorialBossFirstPop_firehawk",
        tittle_name = "52575194",
       
        bossSpineId = "930053",
       
        helpTitle = "52575194",
        dialog1 = {
            ["m_lbState"] =  "52575195",
            ["m_lblTime1"] =  "52575197",
            ["m_lb3"] =  "52575200",  
            ["des"] = "52575196" 
       },
        dialog2 = {
             ["m_lbState"] =  "52575201",
             ["m_lb1"] =  "52575202",
             ["m_lbBlood"] =  "52575203",
             ["m_lblTitle"] =  "52575201",
             ["m_lb3"] =  "52575209",
             ["m_lb4"] =  "52575208",
             ["m_lblBox"] =  "52575207",
             
        },
        dialogTreasure = {
            ['leftNum'] = "52575265",
        },
        firstPop = {
            ["m_lblWarn"] =  "52575286",
            ["m_lblDesc"] =  "52575287",
       },
        BI = {
            ["PULLENTER"] = "BI_RAMADAN_ACTIVITY_FIREHAWK_PULLENTER",
            ["GATHER"] = "BI_RAMADAN_ACTIVITY_FIREHAWK_GATHER",
            ["JOIN"] = "BI_RAMADAN_ACTIVITY_FIREHAWK_JOIN",
        }
    }

    
end

function FireEagleBossController:reqBossData(callback)
    -- 请求数据
    local params = nil
    utils.requestServer('firehawk_boss.data', params, nil, function ( tbl )
        self.m_bossModel:parse(tbl)
        gNotifierCenter:trigger(Events.TutorialBossOnData, tbl)
        if callback then
            callback(tbl)
        end
	end )
end

function FireEagleBossController:pushTutorialBossData(data)
    -- 推送数据
    self.m_bossModel:parsePushBossData(data)
    gNotifierCenter:trigger(Events.TutorialBossOnPushData, data)
    self:createBossMarch()
end

function FireEagleBossController:parseServerConfig(dict)
    if dict then
        local item = dict:objectForKey("FirehawkBossLoginInfo")
        if item then
            self.m_serverConfig = dictToLuaTable(item)
        end
	end
end

function FireEagleBossController:getIconConfig()
    return { iconName = "game.activity.TutorialBoss.FireEagleBoss.FireEagleBossIcon", iconType = 5, order = 2 }
 end

 function FireEagleBossController:onSceneChangeFinish(sceneId)
    local isInWorld = sceneId == SCENE_ID_WORLD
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
    end
end

------------override end-----------

return FireEagleBossController