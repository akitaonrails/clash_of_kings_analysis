-- 联盟锦标赛排行榜cell
local ConferenceTournamentRankCell = class("ConferenceTournamentRankCell",
    function()
        return cc.Layer:create()
    end
)

ConferenceTournamentRankCell.__index = ConferenceTournamentRankCell

function ConferenceTournamentRankCell:create(data)
    local ret = ConferenceTournamentRankCell.new()
	Drequire("game.ConferenceTournament.ConferenceTournamentRankCell_ui"):create(ret)
	if ret:initView(data) then
		return ret
    end
    return nil
end

function ConferenceTournamentRankCell:initView(data)
    registerTouchHandler(self)
    self:setTouchEnabled(true)
    self:setSwallowsTouches(false)
    return true
end

function ConferenceTournamentRankCell:refreshCell(data, idx)
    -- dump(data, "ConferenceTournamentRankCell:refreshCell", 10)
    self.data = data
    self.idx = idx
    self.type = data.type
    self.ui.m_bg:setVisible(idx % 2 == 1)

    if self.type == 1 then
        self.ui.m_ownNode:setVisible(true)
        if data.role == 0 then
            self.ui.m_lblOwnDes1:setString(data.index)
        elseif data.role == 1 then
            self.ui.m_lblOwnDes1:setString(getLang("52248352", data.index))
        else
            self.ui.m_lblOwnDes1:setString(getLang("52248353", data.index))
        end
        self.ui.m_lblOwnDes2:setString(data.name)
        if self.ui.m_lblOwnDes2:getContentSize().width > 240 then
            self.ui.m_lblOwnNameLine:setPreferredSize(cc.size(2, 240))
            self.ui.m_lblOwnDes2:setDimensions(240, 0)
        else
            local size = self.ui.m_lblOwnDes2:getContentSize()
            self.ui.m_lblOwnNameLine:setPreferredSize(cc.size(2, size.width))
        end
        self.ui.m_lblOwnDes3:setString(data.power)
    else
        self.ui.m_allNode:setVisible(true)
        self.ui.m_lblAllDes1:setString(idx+1)
        self.ui.m_lblAllDes2:setString(data.score)
        self.ui.m_lblAllDes3:setString(data.serverName)
        self.ui.m_lblAllDes4:setString(data.name)
        self.ui.m_lblAllDes5:setString(data.power)
    end
end

function ConferenceTournamentRankCell:onTouchBegan(x, y)
    if isTouchInsideVis(self.ui.m_touchLayer, x, y) 
    and self.type == 1 then
        self.touchPoint = ccp(x, y)
        return true
    end
    return false
end

function ConferenceTournamentRankCell:onTouchEnded(x, y)
    if ccpDistance(self.touchPoint, ccp(x, y)) > 10 then return end    
    local data = {
        name = self.data.name,
        uid = self.data.uid
    }
    local view = Drequire("game.ConferenceTournament.ConferenceTournamentSoldierView"):create(data)
    PopupViewController:addPopupView(view)
end

function ConferenceTournamentRankCell:onEnter()
    
end

function ConferenceTournamentRankCell:onExit()
    
end

return ConferenceTournamentRankCell
