local superClass = Drequire("game.TradeCaravan.TradeCaravanTroopNode")

local TradeCaravanTroopNode3 = class("TradeCaravanTroopNode3", superClass)

function TradeCaravanTroopNode3:create(data, isSelf)
    CCLoadSprite:call("loadDynamicResourceByName", "BattleBook_face")
	local view = TradeCaravanTroopNode3.new()
    Drequire("game.TradeCaravan.TradeCaravanTroopNode3_ui"):create(view, isSelf)
    view:initView(data, isSelf)
	return view
end

function TradeCaravanTroopNode3:initView(data, isSelf)   
    if not data.soldiers then
        self.m_uuid = data.uuid
        self:refreshTroopChange(self.m_uuid)
    else
        self:refreshTroopUIOther(data, isSelf)

        if self.ui.m_nodeLeft1 and not isSelf then
            self.ui.m_nodeLeft1:setPositionY(-43)
            self.ui.m_nodeLeft2:setPositionY(-28)
            self.ui.m_spLeft1:setScale(0.35)
            self.ui.m_spLeft2:setScale(0.9)
        end
    end
end

function TradeCaravanTroopNode3:refreshTroopUIOther(data, isSelf)
    local array = string.split(data.soldiers, "|")
    local total = 0
    for index, value in ipairs(array) do
        local temp = string.split(value, ";")
        total = total + atoi(temp[2])
    end
    self.ui.m_lbNum:setString(CC_CMDITOA(total))
    local generalId = data.generalId or data.general
    self:setHeroIcon(generalId)

    if isSelf then
        local dragonId = data.dragonUuid
        self:setDragon(dragonId)
    else
        local dragonId = data.dragonUid
        self:setDragonOther(dragonId)
    end

    local bookId = data.tacticsBookId or data.tacticsBook
    self:setBattleBook(bookId)

    if data.power then
        self.ui.m_lbPower:setString(CC_CMDITOA(atoi(data.power)))
    end

    self.m_soldierNum = total
end

function TradeCaravanTroopNode3:setDragonOther(baseId)
    self.ui.m_spDragonBg:removeAllChildren()
    if baseId and baseId ~= "" then
        local dragonInfo = DragonController:call("getDragonInfoByDragonBaseId", baseId)
        local picName = dragonInfo:call("getHeadPic")
        local headIcon = CCLoadSprite:call("createSprite", picName)
        headIcon:setAnchorPoint(cc.p(0.5, 0.5))
        headIcon:setScale(0.5)
        local size = self.ui.m_spDragonBg:getContentSize()
        headIcon:setPosition(cc.p(size.width / 2, size.height / 2))
        self.ui.m_spDragonBg:addChild(headIcon)
        if self.m_canTouch then
            self.ui.m_spJia2:setVisible(false)
        end
        self.ui.m_spKong2:setVisible(false)
    else
        if self.m_canTouch then
            self.ui.m_spJia2:setVisible(true)
        end
        self.ui.m_spKong2:setVisible(true)
    end
end

return TradeCaravanTroopNode3