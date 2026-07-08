--  天空战场集结
local NewAllianceBossWarMassIcon = class("NewAllianceBossWarMassIcon", 
    function() return cc.Node:create() end
    )

local IconWidth = 90
local IconHeight = 80
local IconOffset = 15

function NewAllianceBossWarMassIcon.create(nodeSize, contentSize)
    local view = NewAllianceBossWarMassIcon.new() --get Node
    if view:initView(nodeSize, contentSize) then  --设置view的尺寸属性
        return view
    end

    return false
end

function NewAllianceBossWarMassIcon:initView(nodeSize, contentSize)  --view初始化函数



    self:setContentSize(nodeSize)

    self:reset_kingdomJiJie_Node()
    
    local sceneId = SceneController:call("getCurrentSceneId")
	self:setVisible(false)

    return true
end

function NewAllianceBossWarMassIcon:updateWarInfo(isView)
    self:setVisible(isView)
end 
function NewAllianceBossWarMassIcon:onEnter()
    -- if self.timerId then
    --     XEvtTimer:cancelTimer(self.timerId)
    --     self.timerId = nil
    -- end
    -- self.timerId = XEvtTimer:intervalTimer(0.5, function()
    --     self:refreshTimeCounter()
    -- end)
    gNotifierCenter:listen("NewAllianceBossWarMassIcon_view", self.updateWarInfo, self)
end

function NewAllianceBossWarMassIcon:onExit()
    gNotifierCenter:ignore("NewAllianceBossWarMassIcon_view", self.updateWarInfo, self)
    -- if self.timerId then
    --     XEvtTimer:cancelTimer(self.timerId)
    --     self.timerId = nil
    -- end
end

function NewAllianceBossWarMassIcon:onSceneChanged()
    self:updateView()
   
end

function NewAllianceBossWarMassIcon:updateView()
     local sceneId = SceneController:call("getCurrentSceneId")
	-- self:setVisible(sceneId == SCENE_ID_WORLD)
    --self:setVisible(false)
    if sceneId == SCENE_ID_WORLD then
        local warCtl =  require("game.SkyBattlefield.SBFView.SBFIView.controler.SkyCampWarController").getInstance()
        warCtl:reqSkyCampWar()
    end
   
end

function NewAllianceBossWarMassIcon:refreshTimeCounter()

    local sceneId = SceneController:call("getCurrentSceneId")
    if self.m_kingdomJiJie_node and sceneId == SCENE_ID_WORLD  then
        if UiCompoentControoller.skyBattleTeamEndTime > 0 or self:isVisible() then
            local now = GlobalData:call("getTimeStamp")
            local lastTime = UiCompoentControoller.skyBattleTeamEndTime - now
            if lastTime > 0 then
                self:setVisible(true)
                self.m_kingdomJiJie_timeLabel:setString(format_time(lastTime))
            else
                self:setVisible(false)
                UiCompoentControoller.skyBattleTeamEndTime = 0
            end
        end
    else
        self:setVisible(false)
    end
end

function NewAllianceBossWarMassIcon:touchEvent()
   
	local warCtl =  require("game.SkyBattlefield.SBFView.SBFIView.controler.SkyCampWarController").getInstance()
	warCtl:openSkyCampWarView()
end

function NewAllianceBossWarMassIcon:checkToAddView()
    if (require("game.dragonWorldCup.DragonWorldCupManager").isDragonGlobalServer()) or GlobalData:call("shared"):getProperty("obing") then
    	return false
    end

    return true
end

function NewAllianceBossWarMassIcon:reset_kingdomJiJie_Node()
    MyPrint("NewAllianceBossWarMassIcon:reset_kingdomJiJie_Node")
    if not self.m_kingdomJiJie_node then
        self.m_kingdomJiJie_node = cc.Node:create()
        self.m_kingdomJiJie_node:setContentSize(cc.size(IconWidth, IconHeight))
        self:addChild(self.m_kingdomJiJie_node)
        self.m_kingdomJiJie_node:setPosition(cc.p(IconWidth*0.5, IconHeight*0.5));
        self.m_kingdomJiJie_node:setAnchorPoint(cc.p(0.5, 0.5));

        local bg = CCLoadSprite:createSprite("Common666_new_iconBg_BG.png")
        self.m_kingdomJiJie_node:addChild(bg)
        bg:setPosition(cc.p(IconWidth*0.5, IconHeight*0.5))

        local iconSpr = CCLoadSprite:createSprite("allianceWar.png")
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
        local label = cc.Label:createWithSystemFont(getLang("80000263"), "Helvetica", 16, cc.size(0.0,0))
        --self.m_kingdomJiJie_timeLabel = label
        timeNode:addChild(label)

        for i = 0, 2 do
            local resName = string.format("QueueGlow_%d", i)
            local particle = ParticleController:call("createParticle", resName)
            if particle then
                particle:setPosition(ccp(IconWidth * 0.5, IconHeight * 0.5)) 
                self:addChild(particle)
            end
        end
        self:setVisible(false)
    else
        return
    end
end

return NewAllianceBossWarMassIcon
