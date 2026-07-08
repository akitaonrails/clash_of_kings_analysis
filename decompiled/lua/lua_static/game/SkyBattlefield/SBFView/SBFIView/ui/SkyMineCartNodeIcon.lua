--  天空战场矿车
local SkyMineCartNodeIcon = class("SkyMineCartNodeIcon", 
    function() return cc.Node:create() end
    )

local IconWidth = 90
local IconHeight = 80
local IconOffset = 15


local SkyBattlefieldController = require("game.SkyBattlefield.SBFInnerController.SkyBattlefieldController").getInstance()


function SkyMineCartNodeIcon.create(nodeSize, contentSize)
    local view = SkyMineCartNodeIcon.new() --get Node
    if view:initView(nodeSize, contentSize) then  --设置view的尺寸属性
        return view
    end

    return false
end

function SkyMineCartNodeIcon:initView(nodeSize, contentSize)  --view初始化函数
    CCLoadSprite:call("loadDynamicResourceByName", "skyBattlefield_inner_face")
    self:setContentSize(nodeSize)

    self:reset_kingdomJiJie_Node()
    
    local sceneId = SceneController:call("getCurrentSceneId")
	

    self.m_warCtl =  require("game.SkyBattlefield.SBFView.SBFIView.controler.SkyCampWarController").getInstance()
	self.m_startTime = 0
    self:updateView()
    return true
end

function SkyMineCartNodeIcon:setSelfVisible()
    local sceneId = SceneController:call("getCurrentSceneId")
	if sceneId == SCENE_ID_WORLD then 
        self.m_warCtl:tryShowIconCart(self.m_show)
    end 
end 
function SkyMineCartNodeIcon:updateCartInfo(data)
   -- self:setVisible(isView)
   --local data = dictToLuaTable(dict)
   if data.startTime == nil then
        return
   end
   self.m_endTime = tonumber(data.endTime)/1000
   self.m_startTime = tonumber(data.startTime)/1000 or 0
   self.m_noticeMinutes = tonumber(data.noticeMinutes) --提前通知的时间
   self.m_curEndTime = tonumber(data.curEndTime) or 0

   self.m_des = getLang("52661349")
   local now = GlobalData:call("getTimeStamp")
   local lastTime = self.m_startTime - now
  -- 
   self.m_show = true
   UiCompoentControoller.skyBattleCarEndTime = self.m_startTime
   -- 矿车进行中
   if now > self.m_startTime and now < self.m_endTime and self.m_curEndTime == 0 then
        --self.m_kingdomJiJie_timeLabel:setColor(cc.c3b(103,161,72))
        self.m_kingdomJiJie_timeLabel:setString(getLang("52661262"))
        self.m_des = getLang("52661350")
        UiCompoentControoller.skyBattleCarEndTime = 0
   -- 活动结束
   elseif now > self.m_endTime or self.m_curEndTime > 0 or now < (self.m_startTime - self.m_noticeMinutes*60) then
  --      self.m_warCtl:tryShowIconCart(false)
        self.m_show = false
        UiCompoentControoller.skyBattleCarEndTime = 0
   end
   self:setSelfVisible()
end

function SkyMineCartNodeIcon:onEnter()
    if self.timerId then
        XEvtTimer:cancelTimer(self.timerId)
        self.timerId = nil
    end
    self.timerId = XEvtTimer:intervalTimer(0.5, function()
        self:refreshTimeCounter()
    end)
    gNotifierCenter:listen("SkyMineCartNodeIcon_view", self.updateCartInfo, self)
    SBFMController.getInstance():reqMineData()
end

function SkyMineCartNodeIcon:onExit()
    gNotifierCenter:ignore("SkyMineCartNodeIcon_view", self.updateCartInfo, self)
    if self.timerId then
        XEvtTimer:cancelTimer(self.timerId)
        self.timerId = nil
    end
end

function SkyMineCartNodeIcon:onSceneChanged()
    self:updateView()
   
end

function SkyMineCartNodeIcon:updateView()

     
    local sceneId = SceneController:call("getCurrentSceneId")
	self:setVisible(sceneId == SCENE_ID_WORLD and self.m_show)
   -- self:setVisible(false)
end

function SkyMineCartNodeIcon:refreshTimeCounter()

    if self.m_startTime == 0 or  UiCompoentControoller.skyBattleCarEndTime <= 0 then
        return
    end
    local sceneId = SceneController:call("getCurrentSceneId")
    if self.m_kingdomJiJie_node   then
        if self.m_startTime > 0 or self:isVisible() then
            local now = GlobalData:call("getTimeStamp")
            local lastTime = self.m_startTime - now
            if lastTime > 0 and lastTime <= self.m_noticeMinutes*60 then
                --self:setVisible(true)
                local time = os.date("!%H:%M:%S",lastTime)
                self.m_kingdomJiJie_timeLabel:setString(time)
            else
                --self:setVisible(false)
                self.m_kingdomJiJie_timeLabel:setString(getLang("52661262"))
                self.m_des = getLang("52661350")
                UiCompoentControoller.skyBattleCarEndTime = 0
            end
        end
    else
        self:setVisible(false)
    end
end

function SkyMineCartNodeIcon:IsViewCarView()

    for _,car in pairs(SBFMController.getInstance().marchInfos or {}) do 

        if car:isDarts() and car.type ~= 3 then 
            
           return true
           
        end 
    end 
   
    return false 
end 
function SkyMineCartNodeIcon:touchEvent()
     

    if self:IsViewCarView() and SkyBattlefieldController.currentStage ~=  SkyStageType.SKY_WAR then 
        local view = Drequire("game.SkyBattlefield.SBFCamp.ui.SBFBattleStageIllustrateDaily"):create(self.m_des,{textColor=cc.c3b(184,172,132)})
        PopupViewController:addPopupInView(view)
    else 
        local view = Drequire("game.SkyBattlefield.SBFCamp.ui.SBFBattleStageIllustrate"):create(self.m_des,{textColor=cc.c3b(184,172,132)})
        PopupViewController:addPopupView(view)
    end 
   
end

function SkyMineCartNodeIcon:checkToAddView()
    if (require("game.dragonWorldCup.DragonWorldCupManager").isDragonGlobalServer()) or GlobalData:call("shared"):getProperty("obing") then
    	return false
    end

    return true
end

function SkyMineCartNodeIcon:reset_kingdomJiJie_Node()
    MyPrint("SkyMineCartNodeIcon:reset_kingdomJiJie_Node")
    if not self.m_kingdomJiJie_node then
        self.m_kingdomJiJie_node = cc.Node:create()
        self.m_kingdomJiJie_node:setContentSize(cc.size(IconWidth, IconHeight))
        self:addChild(self.m_kingdomJiJie_node)
        self.m_kingdomJiJie_node:setPosition(cc.p(IconWidth*0.5, IconHeight*0.5));
        self.m_kingdomJiJie_node:setAnchorPoint(cc.p(0.5, 0.5));

        local bg = CCLoadSprite:createSprite("Common666_new_iconBg_BG.png")
        self.m_kingdomJiJie_node:addChild(bg)
        bg:setPosition(cc.p(IconWidth*0.5, IconHeight*0.5))

        local iconSpr = CCLoadSprite:createSprite("tiankongzhanchangbuchong05.png")
        if iconSpr then
            self.m_kingdomJiJie_node:addChild(iconSpr)
            iconSpr:setPosition(cc.p(IconWidth*0.5, IconHeight*0.5))
            CCCommonUtilsForLua:setSpriteMaxSize(iconSpr, 70, true)
        end
        
        local timeNode = cc.Node:create()
        self.m_kingdomJiJie_node:addChild(timeNode)
        timeNode:setPosition(cc.p(IconWidth*0.5, 0))
        local bg = CCLoadSprite:call("createScale9Sprite", "technology_11.png")
        bg:setContentSize(cc.size(136, 24))
        timeNode:addChild(bg)
        --local label = cc.Label:createWithSystemFont(getLang("80000263"), "Helvetica", 16, cc.size(0.0,0))
        --label:setColor(cc.c3b(255,255,255))

        local label = cc.Marquee:createEasy(getLang("52661262"), {x=0, y=0, width=80, height=25}, 16, 8)
        --self:addChild(labelName, 2)
        label:setPosition(ccp(0, 0))
        label:setAnchorPoint(ccp(0.5, 0.5))
        self.m_kingdomJiJie_timeLabel = label
        timeNode:addChild(label)
       -- utils.attachBgToLabel(label)


        for i = 0, 2 do
            local resName = string.format("QueueGlow_%d", i)
            local particle = ParticleController:call("createParticle", resName)
            if particle then
                particle:setPosition(ccp(IconWidth * 0.5, IconHeight * 0.5)) 
                self:addChild(particle)
            end
        end
        --self:setVisible(false)
    else
        return
    end
end

return SkyMineCartNodeIcon
