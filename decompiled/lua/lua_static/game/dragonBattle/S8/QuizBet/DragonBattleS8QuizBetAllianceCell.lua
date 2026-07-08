-- 巨龙s8 冠军竞猜联盟Cell
local DragonBattleS8QuizBetAllianceCell = class("DragonBattleS8QuizBetAllianceCell",
	function()
		return cc.Layer:create()
	end
)

function DragonBattleS8QuizBetAllianceCell:create(info, idx)
	local view = DragonBattleS8QuizBetAllianceCell.new()
    Drequire("game.dragonBattle.S8.QuizBet.DragonBattleS8QuizBetAllianceCell_ui"):create(view)
    view:initView(info, idx)
	return view
end

function DragonBattleS8QuizBetAllianceCell:initView(info, idx)
    self.dbs8Ctrl = require("game.dragonBattle.S8.DragonBattleS8Controller").getInstance()
    self.dbs8QBCtrl = require("game.dragonBattle.S8.QuizBet.DragonBattleS8QuizBetController").getInstance()
    registerTouchHandler(self)
    self:setTouchEnabled(true)
    self:setSwallowsTouches(false)
	self:refreshCell(info, idx)
end

function DragonBattleS8QuizBetAllianceCell:refreshCell(info, idx)
	self.info = info
    self.idx = idx
    
    local rate = tonumber(info.rate) or 0
    self.ui.m_lbl1:setString(getLang("10200691") .. ":" .. self.dbs8QBCtrl:getQuizRate(rate))
    self.ui.m_lbl2:setString(string.format( "%s  %s",info.serverId or "", info.abbr or ""))
    self.ui.m_lbl3:setVisible(atoi(info.cost) > 0)
    self.ui.m_lbl3:setString(getLang("10200693", atoi(info.cost)))
    self.ui.m_sprCost:setVisible(atoi(info.cost) > 0)
    self.dbs8Ctrl:setAllianceFlag(info.icon, self.ui.m_nodeFlag, 85)

    self.data = {
        allianceId = info.allianceId,
        txt = info.abbr,
        price = info.rate,
    }
end

function DragonBattleS8QuizBetAllianceCell:onTouchBegan(x, y)
    self.touchx = x
    self.touchy = y
    self.touchMoved = false
    if isTouchInside(self.ui.m_spr9Touch, x, y) then
        return true
    end
    return false
end

function DragonBattleS8QuizBetAllianceCell:onTouchMoved(x, y)
    if self.touchMoved == false then
        if ccpSquareDistance(cc.p(self.touchx, self.touchy), cc.p(x, y)) > 50 then
            self.touchMoved = true
        end
    end
end

function DragonBattleS8QuizBetAllianceCell:onTouchEnded(x, y)
    if self.touchMoved then
        return
    end
    
    if isTouchInsideVis(self.ui.m_spr9Touch, x, y) then
        if self.info.isFinalBetEnd then
            CCCommonUtilsForLua:call("flyHint", "", "", getLang("10200704"))
        else
            local view = Drequire("game.dragonBattle.S8.QuizBet.DragonBattleS8QuizBetAddChipsView"):create({data=self.data , type=1})
            PopupViewController:addPopupView(view)
        end
    end
end

function DragonBattleS8QuizBetAllianceCell:onEnter( ... )

end

function DragonBattleS8QuizBetAllianceCell:onExit( ... )

end

return DragonBattleS8QuizBetAllianceCell