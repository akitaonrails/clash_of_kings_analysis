
-- 巨龙s8 龙鳞币明细view
local DragonBattleS8QuizBetItemDetailView = class("DragonBattleS8QuizBetItemDetailView",
	function()
		return PopupBaseView:create()
	end
)

function DragonBattleS8QuizBetItemDetailView:create(params)
	local view = DragonBattleS8QuizBetItemDetailView.new()
	Drequire("game.dragonBattle.S8.QuizBet.DragonBattleS8QuizBetItemDetailView_ui"):create(view, 1)
	if view:initView(params) then
		return view
	end
end

function DragonBattleS8QuizBetItemDetailView:initView(params)
	self:setHDPanelFlag(true)
	if CCCommonUtilsForLua:isIosAndroidPad() then
		self.ui.nodeccb:setScale(2.0)
	end

	local touchLayer = cc.Layer:create()
	self:addChild(touchLayer)

	local function touchHandle( eventType, x, y )
		-- print("touchHandle", eventType, x, y)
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
	
	self.dbs8ShopCtrl = require("game.dragonBattle.S8.shop.DragonBattleS8ShopController").getInstance()
	self.ui.m_sprItem:setSpriteFrame(utils.getSafeSpriteFrame(self.dbs8ShopCtrl:getCurrenceIcon(1)))

	utils.requestServer('dragonBattleGamble.history', 
    nil, nil, function ( tbl )
			-- dump(tbl, "dragonBattleGamble.history", 10)
			local this = self
            this:refreshView(tbl)
	end )

	return true
end

function DragonBattleS8QuizBetItemDetailView:refreshView(tbl)
    if tbl.history then
		local sourceData = tbl.history
		table.sort( sourceData, function (a, b)
			if atoi(a.type) == (b.type) then
				return tonumber(a.time) > tonumber(b.time)
			else
				return atoi(a.type) > atoi(b.type)
			end
		end )
		self.ui:setTableViewDataSource("m_listTableView", sourceData)
	end
end

function DragonBattleS8QuizBetItemDetailView:onEnter( )
	
end

function DragonBattleS8QuizBetItemDetailView:onExit( )
	
end

function DragonBattleS8QuizBetItemDetailView:onTouchBegan(x, y)
	if not isTouchInside(self.ui.m_touchNode, x, y) then
		self.m_tp = ccp(x, y)
		self.m_tt = GlobalData:call("getTimeStamp")
		return true
	end

	return false
end

function DragonBattleS8QuizBetItemDetailView:onTouchEnded(x, y)
	if ccpDistance(self.m_tp, ccp(x, y)) > 10 then return end
	if self.m_tt - GlobalData:call("getTimeStamp") > 0 then return end
	self:call("closeSelf")
end

function DragonBattleS8QuizBetItemDetailView:onCloseButtonClick()
	self:call("closeSelf")
end

return DragonBattleS8QuizBetItemDetailView