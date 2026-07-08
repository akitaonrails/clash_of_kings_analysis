-- 巨龙s8 竞猜加注界面
local DragonBattleS8QuizBetAddChipsView = class("DragonBattleS8QuizBetAddChipsView",
	function()
		return PopupBaseView:create()
	end
)

function DragonBattleS8QuizBetAddChipsView:create(params)
	local view = DragonBattleS8QuizBetAddChipsView.new()
	Drequire("game.dragonBattle.S8.QuizBet.DragonBattleS8QuizBetAddChipsView_ui"):create(view, 1)
	if view:initView(params) then
		return view
	end
end

function DragonBattleS8QuizBetAddChipsView:initView(params)
	self.dbs8QBCtrl = require("game.dragonBattle.S8.QuizBet.DragonBattleS8QuizBetController").getInstance()
	local touchLayer = cc.Layer:create()
	self:addChild(touchLayer)

	local function touchHandle( eventType, x, y )
		if eventType == "began" then
			return self:onTouchBegan(x, y)
		elseif eventType == "moved" then
		
		else
			self:onTouchEnded(x, y)
		end
	end
	touchLayer:registerScriptTouchHandler(touchHandle)
	touchLayer:setTouchEnabled(true)
	touchLayer:setSwallowsTouches(false)

	self.data = params.data
	self.type = params.type -- 0:普通投注，1:冠军投注
	self.side = params.side -- type == 0 有side字段 0:左边，1:右边
	if self.type == 0 then
		self.ui.m_desLabel1:setString(getLang(self.data.dialog or ""))
		if self.side == 0 then
			self.ui.m_desLabel2:setString(self.data.left.txt or "")
			self.ui.m_desLabel3:setString(getLang("10200691") .. ":" .. self:getPriceNum(self.data.left.price))
		else
			self.ui.m_desLabel2:setString(self.data.right.txt or "")
			self.ui.m_desLabel3:setString(getLang("10200691") .. ":" .. self:getPriceNum(self.data.right.price))
		end
	else
		self.ui.m_desLabel1:setString(getLang("10200679"))
		self.ui.m_desLabel2:setString(self.data.txt or "")
		self.ui.m_desLabel3:setString(getLang("10200691") .. ":" .. self:getPriceNum(self.data.price))
	end
	
	self.dbs8QBCtrl = require("game.dragonBattle.S8.QuizBet.DragonBattleS8QuizBetController").getInstance()
	self.dbs8ShopCtrl = require("game.dragonBattle.S8.shop.DragonBattleS8ShopController").getInstance()
	self.m_curNum = 0
	self.ui.m_btnAdd:setEnabled(self.m_curNum > 0)
	self.m_maxNum = self.dbs8QBCtrl:getDBS8ItemNum(self.dbs8ShopCtrl:getCurrenceId(1))
	self.ui.m_numMaxText:setString("/" .. self.m_maxNum)
	self.m_controlSlider = self.dbs8QBCtrl:initSliderBar(self.ui.m_barNode, 0, self.m_maxNum, self.m_editBox)
    self.m_editBox = self.dbs8QBCtrl:initEditBox(self.ui.m_editNode, 1, self.m_controlSlider, self.ui.m_btnAdd)

    local function valueChanged (pSender)
        if nil == pSender then
            return
        end           
        local pControl = pSender
		local changedInt = math.ceil(pControl:getValue())
		self.m_curNum = changedInt
		self.ui.m_btnAdd:setEnabled(self.m_curNum > 0)
        self.m_editBox:setText(tostring(changedInt))
    end
    self.m_controlSlider:addHandleOfControlEvent(valueChanged, 256)

	return true
end

function DragonBattleS8QuizBetAddChipsView:getPriceNum(price)
	local priceNum = tonumber(price) or 0
	return self.dbs8QBCtrl:getQuizRate(priceNum)
end

function DragonBattleS8QuizBetAddChipsView:onAddClick()
    if self.m_curNum < self.m_maxNum then
        self.m_curNum = self.m_curNum + 1
        self.m_editBox:setText(tostring(self.m_curNum))
        self.m_controlSlider:setValue(self.m_curNum)
    end
end

function DragonBattleS8QuizBetAddChipsView:onSubClick()
	if self.m_curNum > 0 then
        self.m_curNum = self.m_curNum - 1
        self.m_editBox:setText(tostring(self.m_curNum))
        self.m_controlSlider:setValue(self.m_curNum)
    end
end

function DragonBattleS8QuizBetAddChipsView:onClickAdd()
	if self.m_curNum > 0 then
		local function fun0()
			utils.requestServer('dragonBattleGamble.bet', 
			{{"uuid",CCString:create(self.data.uuid)}, 
			 {"cost",CCInteger:create(self.m_curNum)},
			 {"choose",CCInteger:create(self.side+1)}}, nil, function ( tbl )
					-- dump(tbl, "dragonBattleGamble.bet", 10)
			end )
			postNotification("MsgDragonBattleS8QuizBetQuestionView")
			postNotification("MsgDragonBattleS8QuizBetMainView")
			self:call("closeSelf")
		end
		local function fun1()
			utils.requestServer('dragonBattleGamble.championBet', 
			{{"allianceId",CCString:create(self.data.allianceId)}, 
			 {"cost",CCInteger:create(self.m_curNum)}}, nil, function ( tbl )
					-- dump(tbl, "dragonBattleGamble.championBet", 10)
			end )
			postNotification("MsgDragonBattleS8QuizBetChampionView")
			postNotification("MsgDragonBattleS8QuizBetMainView")
			self:call("closeSelf")
		end

		YesNoDialog:call("show", getLang("10200692"), cc.CallFunc:create(self.type == 0 and fun0 or fun1))
	end
end

function DragonBattleS8QuizBetAddChipsView:onEnter( )

end

function DragonBattleS8QuizBetAddChipsView:onExit( )
	
end

function DragonBattleS8QuizBetAddChipsView:onTouchBegan(x, y)
	if not isTouchInside(self.ui.m_touchNode, x, y) then
		self.m_tp = ccp(x, y)
		self.m_tt = GlobalData:call("getTimeStamp")
		return true
	end

	return false
end

function DragonBattleS8QuizBetAddChipsView:onTouchEnded(x, y)
	if ccpDistance(self.m_tp, ccp(x, y)) > 10 then return end
	if self.m_tt - GlobalData:call("getTimeStamp") > 0 then return end
	self:call("closeSelf")
end

function DragonBattleS8QuizBetAddChipsView:onCloseButtonClick()
	self:call("closeSelf")
end

return DragonBattleS8QuizBetAddChipsView