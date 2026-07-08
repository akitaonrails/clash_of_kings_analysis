-- 世界杯S4 竞猜加注界面
local S4QuizBetAddChipsView = class("S4QuizBetAddChipsView",
	function()
		return PopupBaseView:create()
	end
)

function S4QuizBetAddChipsView:create(params)
	local view = S4QuizBetAddChipsView.new()
	Drequire("game.dragonWorldCup.S4.QuizBet.S4QuizBetAddChipsView_ui"):create(view, 1)
	if view:initView(params) then
		return view
	end
end

function S4QuizBetAddChipsView:initView(params)
	self.dwcs4QBCtrl = require("game.dragonWorldCup.S4.QuizBet.S4QuizBetController").getInstance()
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
	
	self.dwcs4QBCtrl = require("game.dragonWorldCup.S4.QuizBet.S4QuizBetController").getInstance()
	self.m_curNum = 0
	self.ui.m_btnAdd:setEnabled(self.m_curNum > 0)
	self.m_maxNum = self.dwcs4QBCtrl:getDBS8ItemNum("36007954")
	self.ui.m_numMaxText:setString("/" .. self.m_maxNum)
	self.m_controlSlider = self.dwcs4QBCtrl:initSliderBar(self.ui.m_barNode, 0, self.m_maxNum, self.m_editBox)
    self.m_editBox = self.dwcs4QBCtrl:initEditBox(self.ui.m_editNode, 1, self.m_controlSlider, self.ui.m_btnAdd)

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

function S4QuizBetAddChipsView:getPriceNum(price)
	local priceNum = tonumber(price) or 0
	return self.dwcs4QBCtrl:getQuizRate(priceNum)
end

function S4QuizBetAddChipsView:onAddClick()
    if self.m_curNum < self.m_maxNum then
        self.m_curNum = self.m_curNum + 1
        self.m_editBox:setText(tostring(self.m_curNum))
        self.m_controlSlider:setValue(self.m_curNum)
    end
end

function S4QuizBetAddChipsView:onSubClick()
	if self.m_curNum > 0 then
        self.m_curNum = self.m_curNum - 1
        self.m_editBox:setText(tostring(self.m_curNum))
        self.m_controlSlider:setValue(self.m_curNum)
    end
end

function S4QuizBetAddChipsView:onClickAdd()
	if self.m_curNum > 0 then
		local function fun0()
			utils.requestServer('worldcup.bet', 
			{{"uuid",CCString:create(self.data.uuid)}, 
			 {"cost",CCInteger:create(self.m_curNum)},
			 {"choose",CCInteger:create(self.side+1)}}, nil, function ( tbl )
					-- dump(tbl, "worldcup.bet", 10)
			end )
			postNotification("MsgS4QuizBetQuestionView")
			postNotification("MsgS4QuizBetMainView")
			self:call("closeSelf")
		end
		local function fun1()
			utils.requestServer('worldcup.championBet', 
			{{"allianceId",CCString:create(self.data.allianceId)}, 
			 {"cost",CCInteger:create(self.m_curNum)}}, nil, function ( tbl )
					-- dump(tbl, "worldcup.championBet", 10)
			end )
			postNotification("MsgS4QuizBetChampionView")
			postNotification("MsgS4QuizBetMainView")
			self:call("closeSelf")
		end

		YesNoDialog:call("show", getLang("10200692"), cc.CallFunc:create(self.type == 0 and fun0 or fun1))
	end
end

function S4QuizBetAddChipsView:onEnter( )

end

function S4QuizBetAddChipsView:onExit( )
	
end

function S4QuizBetAddChipsView:onTouchBegan(x, y)
	if not isTouchInside(self.ui.m_touchNode, x, y) then
		self.m_tp = ccp(x, y)
		self.m_tt = GlobalData:call("getTimeStamp")
		return true
	end

	return false
end

function S4QuizBetAddChipsView:onTouchEnded(x, y)
	if ccpDistance(self.m_tp, ccp(x, y)) > 10 then return end
	if self.m_tt - GlobalData:call("getTimeStamp") > 0 then return end
	self:call("closeSelf")
end

function S4QuizBetAddChipsView:onCloseButtonClick()
	self:call("closeSelf")
end

return S4QuizBetAddChipsView