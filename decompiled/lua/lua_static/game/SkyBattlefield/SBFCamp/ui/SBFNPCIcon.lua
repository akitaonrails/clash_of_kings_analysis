local SBFNPCIcon = class("SBFNPCIcon", Drequire("game.UIComponent.CommonTouchScaleNode"))



local  SkyBattlefieldController = require("game.SkyBattlefield.SBFInnerController.SkyBattlefieldController").getInstance()
local ccud = cc.UserDefault:getInstance()

local  NpcSpineData ={
    ["1"] = {
        fileName = "sk_holyLightRanger",
        offestX = 0,
        offestY = 128,
        name = "52661179",
    },
    
    ["2"] = {
        fileName = "sk_skyGuardian",
        offestX = 0,
        offestY = 128,
        name = "52661180", --52661180
    },

    ["3"] = {
        fileName = "sk_justiceHunter",
        offestX = 0,
        offestY = 128,
        name = "52661181",
    },

}

function SBFNPCIcon.create(nodeSize, contentSize)
    local view = SBFNPCIcon.new(nodeSize) 
    CCLoadSprite:call("loadDynamicResourceByName", "skyGuide_face")	
    CCLoadSprite:call("loadDynamicResourceByName", "skyBattlefield_build_face")	
    CCLoadSprite:call("loadDynamicResourceByName", "skyBattlefield_build1_face")	
    CCLoadSprite:call("loadDynamicResourceByName", "skyBattlefield_face2")	
    Drequire("game.SkyBattlefield.SBFCamp.ui.SBFNPCIcon_ui"):create(view, 0)

    if view:initView(nodeSize, contentSize) then  
        return view
    end

    return false
end

function SBFNPCIcon:initView(nodeSize, contentSize)  
    self:setContentSize(nodeSize)

    self.ui.m_pLabelTittle:setString(getLang("52661239"))

    self.isViewbutton = false 

    self.isAction = false 

    self.npcMap = SkyBattlefieldController:getPNCConfig()
    -- -- 背景
    

    for  k, value in pairs(self.npcMap) do 
        local data = NpcSpineData[k]
       self.ui["m_pLabelName"..k] :setString(getLang(data.name))
    end 
    self.ui["m_pLabelName"..4] :setString(getLang("52661109"))
    
    Dprint("")
    -- local bg = CCLoadSprite:createSprite("new_iconBg.png")
    -- bg:setPosition(nodeSize.width*0.5, nodeSize.height*0.5)
    -- bg:setScale(0.8)
    -- bg:setZOrder(-1000)

    -- --头像
    -- local sound =  ccud:getBoolForKey("isBGMusicOn",true)

    -- local icon = sound and  "music.png" or   "musicoff.png"
    -- self.m_icon = getSafeSprite(icon, "music.png")
    -- self.m_icon:setPosition(nodeSize.width*0.5, nodeSize.height*0.5)
    -- self.m_icon:setScale(0.6)
    -- self:addChild(self.m_icon)
    -- self.m_icon:setZOrder(-999)

    -- --文字背景
    -- self.m_labelBg = CCLoadSprite:createSprite("frame_02png.png")
    -- self.m_labelBg:setAnchorPoint(cc.p(0.5, 0.5))
    -- self.m_labelBg:setScale(0.5)
    -- self.m_labelBg:setPosition(nodeSize.width*0.5, nodeSize.height*0.5 - 30)
    -- self:addChild(self.m_labelBg)

    -- --文字
    -- self.m_label = cc.Label:createWithSystemFont(getLang("105242"), "Helvetica", 16, cc.size(0.0,0))
    -- self.m_label:setColor(ccWhite)
    -- self.m_label:setPosition(nodeSize.width*0.5, nodeSize.height*0.5 - 30)

    -- self:addChild(bg)
    -- self:addChild(self.m_label)

     self.sceneId = SceneController:call("getCurrentSceneId")
     self:updateView()
     self:refreshRed()
    return true
end

function SBFNPCIcon:onEnter()
    LuaScriptGuideController:getInstance():addUI("SkyBattle_PUW_2", self.ui.m_pControlButton2)
    LuaScriptGuideController:getInstance():addUI("SkyBattle_INF_HERO", self.ui.m_pSpriteIcon)
    registerScriptObserver(self, self.refreshRed, "sky_refresh_red")
    -- registerScriptObserver(self, self.soundUpdateView, "skySoundUpdate")
end

function SBFNPCIcon:onExit()
    LuaScriptGuideController:getInstance():rmUI("SkyBattle_PUW_2")
    LuaScriptGuideController:getInstance():rmUI("SkyBattle_INF_HERO")
    unregisterScriptObserver(self, "sky_refresh_red")
    -- unregisterScriptObserver(self, "skySoundUpdate")
end
-- 刷新红点
function SBFNPCIcon:refreshRed()
    local red = SBFCampCtrl.getInstance():checkCampTaskRed()
    self.ui.m_red:setVisible(red == "1")
    self.ui.m_taskRed:setVisible(red == "1")
end



function SBFNPCIcon:onSceneChanged(sceneId)
    self.sceneId = sceneId
    self:updateView()
end


-- SKY_OVER = -2,             -- 结束
-- SKY_OFF = -1,              -- 关闭
-- SKY_REGISTRATION = 1,      -- 报名
-- SKY_PUBLICITY = 2,         -- 公示
-- SKY_COMPENSATE = 3,        -- 补偿
-- SKY_ELECT = 4,             -- 领袖选举
-- SKY_RESET = 5,             -- 休息阶段
-- SKY_DAILY = 6,             -- 日常阶段
-- SKY_ESCORT = 7,            -- 护送阶段      
-- SKY_RESET_2 = 8,           -- 休息阶段
-- SKY_DAILY_2 = 9,           -- 日常阶段
-- SKY_WAR = 10,              -- 大战阶段                       
-- SKY_RESULT = 11,           -- 结算阶段
-- SKY_SEASON = 12,           -- 赛季展示

function SBFNPCIcon:updateView()
    
    if self.sceneId == SCENE_ID_WORLD then
        self:setVisible(true)
   --新手引导部分         
       if  SkyBattlefieldController.currentStage ==  SkyStageType.SKY_DAILY or SkyBattlefieldController.currentStage == SKY_DAILY_2 then 
        LuaScriptGuideController:getInstance():push("54073533")
       elseif SkyBattlefieldController.currentStage ==  SkyStageType.SKY_ESCORT then 
        LuaScriptGuideController:getInstance():push("54073534")
       elseif SkyBattlefieldController.currentStage ==  SkyStageType.SKY_WAR then 
        LuaScriptGuideController:getInstance():push("54073535")
       end 
     
    else
        self.ui.m_pNodeButton:setScaleX(0)
        self:setVisible(false)
        self.isViewbutton = false 
    end

   self:checkAngleBtn()
end

function SBFNPCIcon:checkAngleBtn()
    self.ui.m_pScale9Sprite6:setContentSize(cc.size(350,80))
    self.ui.m_pNodeNpc4:setVisible(false)
    local marchs =  SBFMController.getInstance().marchInfos
    for _,car in pairs(marchs or {}) do 
        if car:isDarts() and car.type == 3 and tonumber(car.campId)  ==  tonumber(SkyBattlefieldController.myCampId)  then 
            self.ui.m_pNodeNpc4:setVisible(true)
            self.ui.m_pScale9Sprite6:setContentSize(cc.size(450,80))
        end
    end
    self.ui.m_icon4:setVisible(true)
 
end

function SBFNPCIcon:onControlButton1()
    
  
    
    local index =  tonumber(self.npcMap["1"].index) 
    self:closeButton()
    self:gotoPoint(index)

end 

function SBFNPCIcon:closeButton()
    self.isViewbutton   =  false 

    self.ui.m_pControlButton1:setEnabled(false)
    self.ui.m_pControlButton2:setEnabled(false)
    self.ui.m_pControlButton3:setEnabled(false)
    self.isAction = true 

    local scale_back =  self.isViewbutton and cc.ScaleTo:create(0.2,1,1) or cc.ScaleTo:create(0.2,0,1)
    
    local function callBack()
        self.ui.m_pControlButton1:setEnabled(self.isViewbutton)
        self.ui.m_pControlButton2:setEnabled(self.isViewbutton)
        self.ui.m_pControlButton3:setEnabled(self.isViewbutton)
        self.isAction = false 
    end
    local callFunc1 = cc.CallFunc:create(callBack)
    local seq = cc.Sequence:create(scale_back,callFunc1)
    self.ui.m_pNodeButton:runAction(seq)
end 
function SBFNPCIcon:gotoPoint(index)
    local pt = WorldController:call("getPointByIndex", index)

    if WorldController:call("isInMap", pt.x, pt.y) then
        local instance = WorldMapView:call("instance")
        if instance then
            instance:call("removeCover")
            instance:call("gotoTilePoint", pt, self.currentServerId)
        end
    end     
end 

function SBFNPCIcon:onControlButton2()
    local index =  tonumber(self.npcMap["2"].index) 
    self:closeButton()
    self:gotoPoint(index)
end 

function SBFNPCIcon:onControlButton3()

    local index =  tonumber(self.npcMap["3"].index) 
    self:closeButton()
    self:gotoPoint(index)
end 




function SBFNPCIcon:touchEvent()
    
    
    if   self.isAction then 
        return 
    end 

    self.isViewbutton   =  not self.isViewbutton
    

    self.ui.m_pControlButton1:setEnabled(false)
    self.ui.m_pControlButton2:setEnabled(false)
    self.ui.m_pControlButton3:setEnabled(false)
    self.isAction = true 

    local scale_back =  self.isViewbutton and cc.ScaleTo:create(0.2,1,1) or cc.ScaleTo:create(0.2,0,1)
    
    local function callBack()
        self.ui.m_pControlButton1:setEnabled(self.isViewbutton)
        self.ui.m_pControlButton2:setEnabled(self.isViewbutton)
        self.ui.m_pControlButton3:setEnabled(self.isViewbutton)
        self.isAction = false 
    end
    local callFunc1 = cc.CallFunc:create(callBack)
    local seq = cc.Sequence:create(scale_back,callFunc1)
    self.ui.m_pNodeButton:runAction(seq)

    self:checkAngleBtn()
end

function SBFNPCIcon:onControlButton4()

    SkyBattlefieldController:jumpCampGodds()
    self:closeButton()
   -- self:gotoPoint(index)

end 


return SBFNPCIcon
