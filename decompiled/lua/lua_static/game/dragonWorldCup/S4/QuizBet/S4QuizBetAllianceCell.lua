-- 世界杯S4 冠军竞猜联盟Cell
local S4QuizBetAllianceCell = class("S4QuizBetAllianceCell",
	function()
		return cc.Layer:create()
	end
)

function S4QuizBetAllianceCell:create(info, idx)
	local view = S4QuizBetAllianceCell.new()
    Drequire("game.dragonWorldCup.S4.QuizBet.S4QuizBetAllianceCell_ui"):create(view)
    view:initView(info, idx)
	return view
end

function S4QuizBetAllianceCell:initView(info, idx)
    self.dwcs4Ctrl = require("game.dragonWorldCup.S4.DragonWorldCupS4Controller").getInstance()
    self.dwcs4QBCtrl = require("game.dragonWorldCup.S4.QuizBet.S4QuizBetController").getInstance()
    registerTouchHandler(self)
    self:setTouchEnabled(true)
    self:setSwallowsTouches(false)
	self:refreshCell(info, idx)
end

function S4QuizBetAllianceCell:refreshCell(info, idx)
	self.info = info
    self.idx = idx
    
    local rate = tonumber(info.rate) or 0
    self.ui.m_lbl1:setString(getLang("10200691") .. ":" .. self.dwcs4QBCtrl:getQuizRate(rate))
    self.ui.m_lbl2:setString(string.format( "%s  %s",info.serverId or "", info.abbr or ""))
    self.ui.m_lbl3:setVisible(atoi(info.cost) > 0)
    self.ui.m_lbl3:setString(getLang("10200693", atoi(info.cost)))
    self.ui.m_sprCost:setVisible(atoi(info.cost) > 0)
    self.dwcs4Ctrl:setAllianceFlag(info.icon, self.ui.m_nodeFlag, 85)

    self.data = {
        allianceId = info.allianceId,
        txt = info.abbr,
        price = info.rate,
    }
end

function S4QuizBetAllianceCell:onTouchBegan(x, y)
    self.touchx = x
    self.touchy = y
    self.touchMoved = false
    if isTouchInside(self.ui.m_spr9Touch, x, y) then
        return true
    end
    return false
end

function S4QuizBetAllianceCell:onTouchMoved(x, y)
    if self.touchMoved == false then
        if ccpSquareDistance(cc.p(self.touchx, self.touchy), cc.p(x, y)) > 50 then
            self.touchMoved = true
        end
    end
end

function S4QuizBetAllianceCell:onTouchEnded(x, y)
    if self.touchMoved then
        return
    end
    
    if self.info.isFinalBetEnd then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("10200704"))
    else
        local view = Drequire("game.dragonBattle.S8.QuizBet.DragonBattleS8QuizBetAddChipsView"):create({data=self.data , type=1})
        PopupViewController:addPopupView(view)
    end

end

function S4QuizBetAllianceCell:onEnter( ... )

end

function S4QuizBetAllianceCell:onExit( ... )

end

return S4QuizBetAllianceCell