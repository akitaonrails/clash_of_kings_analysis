-- 巨龙s8 竞猜投注 cell
local DragonBattleS8QuizBetQuestionCell = class("DragonBattleS8QuizBetQuestionCell",
	function()
		return cc.Layer:create()
	end
)

function DragonBattleS8QuizBetQuestionCell:create(idx)
	local cell = DragonBattleS8QuizBetQuestionCell.new()
	Drequire("game.dragonBattle.S8.QuizBet.DragonBattleS8QuizBetQuestionCell_ui"):create(cell)
	cell:initView(idx)
	return cell
end

function DragonBattleS8QuizBetQuestionCell:initView(idx)
	self.dbs8QBCtrl = require("game.dragonBattle.S8.QuizBet.DragonBattleS8QuizBetController").getInstance()
    registerTouchHandler(self)
    self:setTouchEnabled(true)
    self:setSwallowsTouches(false)
end

function DragonBattleS8QuizBetQuestionCell:refreshCell(data, idx)
	self.data = data
	self.uuid = data.uuid or ""
	self.ui.m_lblQuestion:setString(getLang(data.dialog or ""))
	self.canBet = data.canBet
	self.result = data.result
	self.ui.m_sprGet1:setVisible(data.result == "1")
	self.ui.m_sprGet2:setVisible(data.result == "2")
	self.ui.m_sprCost1:setVisible(atoi(data.left.cost) > 0)
	self.ui.m_sprCost2:setVisible(atoi(data.right.cost) > 0)
	self.ui.m_lblDes1_3:setVisible(atoi(data.left.cost) > 0)
	self.ui.m_lblDes2_3:setVisible(atoi(data.right.cost) > 0)
	self.ui.m_lblDes1_1:setString(data.left.txt or "")
	local leftPrice = 0
	local rightPrice = 0
	if data.left.price1 and data.right.price1 then
		leftPrice = tonumber(data.left.price1)
		rightPrice = tonumber(data.right.price1)
	else
		leftPrice = tonumber(data.left.price)
		rightPrice = tonumber(data.right.price)
	end
	self.ui.m_lblDes1_2:setString(getLang("10200691") .. ":" .. self.dbs8QBCtrl:getQuizRate(leftPrice))
	self.ui.m_lblDes2_2:setString(getLang("10200691") .. ":" .. self.dbs8QBCtrl:getQuizRate(rightPrice))
	self.ui.m_lblDes1_3:setString(getLang("10200693", data.left.cost or ""))
	self.ui.m_lblDes2_1:setString(data.right.txt or "")
	self.ui.m_lblDes2_3:setString(getLang("10200693", data.right.cost or ""))
end

function DragonBattleS8QuizBetQuestionCell:onTouchBegan(x, y)
    self.touchx = x
    self.touchy = y
    self.touchMoved = false
	if isTouchInside(self.ui.m_spr9Touch1, x, y) then
		self.ui.m_bg1:setScale(0.95)
        return true
	end
	
	if isTouchInside(self.ui.m_spr9Touch2, x, y) then
		self.ui.m_bg2:setScale(0.95)
        return true
	end
	
    return false
end

function DragonBattleS8QuizBetQuestionCell:onTouchMoved(x, y)
    if self.touchMoved == false then
        if ccpSquareDistance(cc.p(self.touchx, self.touchy), cc.p(x, y)) > 50 then
            self.touchMoved = true
        end
    end
end

function DragonBattleS8QuizBetQuestionCell:onTouchEnded(x, y)
	if isTouchInside(self.ui.m_spr9Touch1, x, y) then
		self.ui.m_bg1:setScale(1)
	end
	
	if isTouchInside(self.ui.m_spr9Touch2, x, y) then
		self.ui.m_bg2:setScale(1)
	end

    if self.touchMoved then
        return
	end
	
	if self.canBet == "1" and self.result == "-1" then --能竞猜并且竞猜未出结果
		if isTouchInsideVis(self.ui.m_spr9Touch1, x, y) then
			local view = Drequire("game.dragonBattle.S8.QuizBet.DragonBattleS8QuizBetAddChipsView"):create({data=self.data ,side = 0, type=0})
			PopupViewController:addPopupView(view)
		elseif isTouchInsideVis(self.ui.m_spr9Touch2, x, y) then
			local view = Drequire("game.dragonBattle.S8.QuizBet.DragonBattleS8QuizBetAddChipsView"):create({data=self.data ,side = 1, type=0})
			PopupViewController:addPopupView(view)
		end
	end
end

function DragonBattleS8QuizBetQuestionCell:onEnter( ... )

end

function DragonBattleS8QuizBetQuestionCell:onExit( ... )

end

return DragonBattleS8QuizBetQuestionCell