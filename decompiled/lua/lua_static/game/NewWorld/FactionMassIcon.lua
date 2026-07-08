local FactionMassIcon = class("FactionMassIcon", Drequire("game.UIComponent.CommonTouchScaleNode"))
local FactionCtrlIns = require("game.NewWorld.FactionController").getInstance()
function FactionMassIcon.create(nodeSize, contentSize)
    if not FactionCtrlIns:isFactionOpen() then
        return false
    end
    local view = FactionMassIcon.new(nodeSize) --get Node
    if view:initView(nodeSize, contentSize) then --设置view的尺寸属性
        return view
    end
    return false
end

function FactionMassIcon:initView(nodeSize, contentSize) --view初始化函数
    self:setVisible(false)
    gNotifierCenter:listen(FactionCtrlIns.m_refreshClashDataKey, self.updateUI, self)
    self:setContentSize(nodeSize)
    local bg = CCLoadSprite:createSprite("new_iconBg.png")
    bg:setPosition(nodeSize.width * 0.5, nodeSize.height * 0.5)
    bg:setScale(0.8)
    self:addChild(bg)
    CCLoadSprite:call("loadDynamicResourceByName", "goods")
    local sprName = FactionCtrlIns:getStateViewEnterSprName()
    local sprBg = getSafeSprite(sprName, "dragonBattleBtn.png")
    if sprBg then
        sprBg:setPosition(cc.p(nodeSize.width * 0.5, nodeSize.height * 0.5))
        sprBg:setScale(0.8)
        self:addChild(sprBg)
    end
    
    self.label = cc.Label:createWithSystemFont("", "Helvetica", 16, cc.size(0.0, 0))
    if self.label then
        self.label:setColor(cc.c3b(255, 255, 255))
        self.label:setPosition(cc.p(nodeSize.width * 0.5, 5))
        self:addChild(self.label)
        self.label:setString(getLang("52248028"))
    end
    return true
end

function FactionMassIcon:onCleanup()
	gNotifierCenter:ignoreScope(self)
end

function FactionMassIcon:checkVisible()
end

function FactionMassIcon:updateEvent()
end

function FactionMassIcon:onSceneChanged()
    self:updateUI()
end

function FactionMassIcon:updateUI()
    if FactionCtrlIns:checkStateIconShow() then
        self:setVisible(true)
    else
        self:setVisible(false)
    end
end

function FactionMassIcon:touchEvent()
    FactionCtrlIns:showView()
end

return FactionMassIcon
