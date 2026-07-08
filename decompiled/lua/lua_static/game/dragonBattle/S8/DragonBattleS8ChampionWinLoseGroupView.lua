-- s8冠军场 二级界面第二页
local DragonBattleS8ChampionWinLoseGroupView = class("DragonBattleS8ChampionWinLoseGroupView",
	function()
		return PopupBaseView:create()
	end
)
DragonBattleS8ChampionWinLoseGroupView.__index = DragonBattleS8ChampionWinLoseGroupView

function DragonBattleS8ChampionWinLoseGroupView:create(params)
	local view = DragonBattleS8ChampionWinLoseGroupView.new()
	Drequire("game.dragonBattle.S8.DragonBattleS8ChampionWinLoseGroupView_ui"):create(view, 0)
	if view:initView(params) then
		return view
	else
		return nil
	end
end

function DragonBattleS8ChampionWinLoseGroupView:initView(params)
	local touchLayer = cc.Layer:create()
	self:addChild(touchLayer)
	local function touchHandle( eventType, x, y )
		if eventType == "began" then
			return self:onTouchBegan(x, y)
		elseif eventType == "moved" then
			self:onTouchMoved(x, y)
		else
			self:onTouchEnded(x, y)
		end
	end
	touchLayer:registerScriptTouchHandler(touchHandle)
	touchLayer:setTouchEnabled(true)
	touchLayer:setSwallowsTouches(false)

	self.dbs8Ctrl = require("game.dragonBattle.S8.DragonBattleS8Controller").getInstance()
	self.page = params.page
	self.state = params.state
	self.ui.m_btnRecord:setVisible(self.state > DragonBattleState.champion_group_end)
	self.dbs8Ctrl:setTabPoint(self.ui.m_nodePage, self.page)
	if self.state > DragonBattleState.champion_draw then
		self:getData()
	else
		self.ui.m_lblTitle3:setVisible(true)
	end
	
	return true
end

function DragonBattleS8ChampionWinLoseGroupView:onEnter()
	UIComponent:call("showPopupView", 1)  
end

function DragonBattleS8ChampionWinLoseGroupView:onExit()
	
end

function DragonBattleS8ChampionWinLoseGroupView:getDivideData(tbl)
	local divideData = {}
	local vv = {}
	if not table.isNilOrEmpty(tbl) then
		table.sort( tbl, function (a, b)
			return atoi(a.sign) < atoi(b.sign)
		end )
		for k, v in ipairs(tbl or {}) do
			v.index = k
			table.insert( vv, #vv+1, v )
			if k % 2 == 0 or k == #tbl then
				table.insert( divideData, #divideData+1, vv )
				vv = {}
			end
		end
	end
	
	return divideData
end

function DragonBattleS8ChampionWinLoseGroupView:getData()
	utils.requestServer('dragonBattle8.winLoseGroup', 
	nil, nil, function ( tbl )
		-- dump(tbl, "dragonBattle8.winLoseGroup", 10)

		if not table.isNilOrEmpty(tbl.finalWinner) then -- 冠军信息
			self.ui.m_lblTitle3:setVisible(true)
			self.ui.m_lblTitle3:setString(getLang("10200579", "#" .. (tbl.finalWinner.serverId or ""), string.format( " (%s)", tbl.finalWinner.abbr or "" )))
		else
			local win = self:getDivideData(tbl.win)
			local lose = self:getDivideData(tbl.lose)
			if table.isNilOrEmpty(tbl.lose) 
			and not table.isNilOrEmpty(tbl.win) then
				self.ui.m_layerContent:setVisible(true)
				self.ui.m_layerWin:setVisible(false)
				self.ui.m_layerLose:setVisible(false)
				self.ui:setTableViewDataSource("m_listTableView", win)
			else
				self.ui.m_layerContent:setVisible(false)
				self.ui.m_layerWin:setVisible(true)
				self.ui.m_layerLose:setVisible(true)
				self.ui:setTableViewDataSource("m_listTableView1", win)
				self.ui:setTableViewDataSource("m_listTableView2", lose)
			end
		end
	end )
end

function DragonBattleS8ChampionWinLoseGroupView:onClickBtnBack()
	self:call("closeSelf")
end

function DragonBattleS8ChampionWinLoseGroupView:onClickRecordBtn()
	local view = Drequire("game.dragonBattle.S8.DragonBattleS8ChampionRecordView"):create(2)
	PopupViewController:addPopupInView(view)
end

function DragonBattleS8ChampionWinLoseGroupView:onClickRewardBtn()
	local view = Drequire("game.dragonBattle.DragonBattleRewardView"):create()
	PopupViewController:addPopupInView(view)
end

function DragonBattleS8ChampionWinLoseGroupView:onBtnReward()
	self.dbs8Ctrl:openRoundRewardView()
end

function DragonBattleS8ChampionWinLoseGroupView:onTouchBegan(x, y)
    self.touchx = x
    self.touchy = y
    self.touchMoved = false
	if isTouchInsideVis(self.ui.m_layerTouch, x, y) then
        return true
    end
    return false
end

function DragonBattleS8ChampionWinLoseGroupView:onTouchMoved(x, y)
	if self.touchMoved == false then
		if math.abs( self.touchx - x) > math.abs( self.touchy - y) 
		and math.abs( self.touchx - x) > 50 then
            self.touchMoved = true
        end
    end
end

function DragonBattleS8ChampionWinLoseGroupView:onTouchEnded(x, y)
	if self.touchMoved then
		local page = self.dbs8Ctrl:getPageByMove(self.page, self.touchx - x > 0)
		self.dbs8Ctrl:getChampionViewByPage(page, self.state)
		self:call("closeSelf")
        return
    end
end

return DragonBattleS8ChampionWinLoseGroupView
