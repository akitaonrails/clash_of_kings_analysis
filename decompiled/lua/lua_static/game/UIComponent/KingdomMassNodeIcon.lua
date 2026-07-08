-- 王国集结
local KingdomMassNodeIcon = class("KingdomMassNodeIcon", 
    function() return cc.Node:create() end
    )

local IconWidth = 90
local IconHeight = 80
local IconOffset = 15

local nwCtl = require("game.NationalWar.NationalWarController").getInstance()

function KingdomMassNodeIcon.create(nodeSize, contentSize)
    local view = KingdomMassNodeIcon.new() --get Node
    if view:initView(nodeSize, contentSize) then  --设置view的尺寸属性
        return view
    end

    return false
end

function KingdomMassNodeIcon:initView(nodeSize, contentSize)  --view初始化函数

    if not self:checkToAddView() then
        return false
    end

    self:setContentSize(nodeSize)

    self:reset_kingdomJiJie_Node()
    

    return true
end

function KingdomMassNodeIcon:onEnter()
    if self.timerId then
        XEvtTimer:cancelTimer(self.timerId)
        self.timerId = nil
    end
    self.timerId = XEvtTimer:intervalTimer(0.5, function()
        self:refreshTimeCounter()
    end)
end

function KingdomMassNodeIcon:onExit()
    if self.timerId then
        XEvtTimer:cancelTimer(self.timerId)
        self.timerId = nil
    end
end

function KingdomMassNodeIcon:onSceneChanged()
    self:updateView()
end

function KingdomMassNodeIcon:updateView()
    self:setVisible(false)
end

function KingdomMassNodeIcon:refreshTimeCounter()
    if self.m_kingdomJiJie_node then
        if UiCompoentControoller.kingdomBattleTeamEndTime > 0 or self:isVisible() then
            local now = GlobalData:call("getTimeStamp")
            local lastTime = UiCompoentControoller.kingdomBattleTeamEndTime - now
            if lastTime > 0 then
                self:setVisible(true)
                self.m_kingdomJiJie_timeLabel:setString(format_time(lastTime))
            else
                self:setVisible(false)
                UiCompoentControoller.kingdomBattleTeamEndTime = 0
            end
        end
    else
        self:setVisible(false)
    end
end

function KingdomMassNodeIcon:touchEvent()
    Dprint("KingdomMassNodeIcon:touchEvent")
    if UiCompoentControoller.kingdomBattleTeamUid ~= "" then
        local dict = CCDictionary:create()
        dict:setObject(CCString:create("AllianceWarDetailView"), "name")
        dict:setObject(CCString:create(tostring(UiCompoentControoller.massType)), "specialMass")
        dict:setObject(CCString:create(tostring(UiCompoentControoller.kingdomBattleTeamUid)), "teamUuid")
        LuaController:call("openPopViewInLua", dict)
    end
end

function KingdomMassNodeIcon:checkToAddView()
    if (require("game.dragonWorldCup.DragonWorldCupManager").isDragonGlobalServer()) or GlobalData:call("shared"):getProperty("obing") then
    	return false
    end

    return true
end

function KingdomMassNodeIcon:reset_kingdomJiJie_Node()
    MyPrint("KingdomMassNodeIcon:reset_kingdomJiJie_Node")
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
        local label = cc.Label:createWithSystemFont("", "Helvetica", 16, cc.size(0.0,0))
        self.m_kingdomJiJie_timeLabel = label
        timeNode:addChild(label)

        self:setVisible(false)
    else
        return
    end
end

return KingdomMassNodeIcon
