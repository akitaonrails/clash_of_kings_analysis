-- s8冠军场 二级界面第一页
local DragonBattleS8ChampionAreaView = class("DragonBattleS8ChampionAreaView",
	function()
		return PopupBaseView:create()
	end
)
DragonBattleS8ChampionAreaView.__index = DragonBattleS8ChampionAreaView

local CELL_HEIGHT = 66

function DragonBattleS8ChampionAreaView:create(params)
	local view = DragonBattleS8ChampionAreaView.new()
	Drequire("game.dragonBattle.S8.DragonBattleS8ChampionAreaView_ui"):create(view, 0)
	if view:initView(params) then
		return view
	else
		return nil
	end
end

function DragonBattleS8ChampionAreaView:initView(params)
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
	self:setData(params)
	return true
end

function DragonBattleS8ChampionAreaView:onEnter()
	UIComponent:call("showPopupView", 1)
end

function DragonBattleS8ChampionAreaView:onExit()
	
end

function DragonBattleS8ChampionAreaView:setData(params)
	self.params = params
	self.page = atoi(params.page)
	self.state = atoi(params.state)
	self.teams = {}
	local tempTbl = {}
	if not table.isNilOrEmpty(params.areaInfo.teams) then
		local teams = params.areaInfo.teams
		table.sort( teams, function (a, b)
			return atoi(a.sign) < atoi(b.sign)
		end)
		for k=1, #(teams or {}) do
			if k % 2 == 0 or k == #teams then
				table.insert( tempTbl, #tempTbl+1, teams[k])
				table.insert( self.teams, #self.teams+1, tempTbl)
				tempTbl = {}
			else
				table.insert( tempTbl, #tempTbl+1, teams[k])
			end
		end

		local emptyNum = self.dbs8Ctrl.allPlayerNum / 4 - #self.teams
		for k=1, emptyNum do
			table.insert( self.teams, #self.teams+1, {{},{}})
		end
	else -- 第一场未抽签时 
		for k=1, self.dbs8Ctrl.allPlayerNum / 4 do
			table.insert( self.teams, #self.teams+1, {{},{}})
		end
	end

	self.winVersion = atoi(params.areaInfo.winVersion)
	self:setView()
end

function DragonBattleS8ChampionAreaView:onClickBtnBack()
	self:call("closeSelf")
end

function DragonBattleS8ChampionAreaView:onClickWinBtn()
	local view = Drequire("game.dragonBattle.S8.DragonBattleS8ChampionMatchFlowView"):create({win=1})
	PopupViewController:addPopupInView(view)
end

function DragonBattleS8ChampionAreaView:onClickLoseBtn()
	local view = Drequire("game.dragonBattle.S8.DragonBattleS8ChampionMatchFlowView"):create({win=0})
	PopupViewController:addPopupInView(view)
end

function DragonBattleS8ChampionAreaView:onBtnReward()
	self.dbs8Ctrl:openRoundRewardView()
end

function DragonBattleS8ChampionAreaView:setView()
	self.ui.m_btnWin:setEnabled(self.winVersion > 1)
	self.ui.m_btnLose:setEnabled(self.winVersion > 1)
	self.dbs8Ctrl:setTabPoint(self.ui.m_nodePage, self.page)
	local perAdd = #self.teams == 16 and 0 or 320
	local height = self.ui.m_layerContent:getContentSize().height
	local startY = height - (CELL_HEIGHT+perAdd)
	for k, v in ipairs(self.teams) do
		local cell = Drequire("game.dragonBattle.S8.DragonBattleS8ChampionFlowCell1"):create(v, k)
		self.ui.m_layerContent:addChild(cell)
		cell:setPosition(ccp(0, startY - (k-1)*(CELL_HEIGHT+perAdd)))
	end

	if #self.teams == 2 then 
		self.ui.m_btnLose:setPositionY(startY - (CELL_HEIGHT/2+perAdd))
	end
end

function DragonBattleS8ChampionAreaView:onTouchBegan(x, y)
    self.touchx = x
    self.touchy = y
    self.touchMoved = false
	if isTouchInsideVis(self.ui.m_layerContent, x, y) then
        return true
    end
    return false
end

function DragonBattleS8ChampionAreaView:onTouchMoved(x, y)
	if self.touchMoved == false then
		if math.abs( self.touchx - x) > math.abs( self.touchy - y) 
		and math.abs( self.touchx - x) > 50 then
            self.touchMoved = true
        end
    end
end

function DragonBattleS8ChampionAreaView:onTouchEnded(x, y)
	if self.touchMoved then
		local page = self.dbs8Ctrl:getPageByMove(self.page, self.touchx - x > 0)
		self.dbs8Ctrl:getChampionViewByPage(page, self.state)
		self:call("closeSelf")
        return
    end
end

return DragonBattleS8ChampionAreaView
