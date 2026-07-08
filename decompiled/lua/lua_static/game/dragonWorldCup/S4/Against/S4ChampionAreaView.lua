-- 世界杯S4 二级界面第一页
local S4ChampionAreaView = class("S4ChampionAreaView",
	function()
		return PopupBaseView:create()
	end
)
S4ChampionAreaView.__index = S4ChampionAreaView

local CELL_HEIGHT = 66

function S4ChampionAreaView:create(params)
	local view = S4ChampionAreaView.new()
	Drequire("game.dragonWorldCup.S4.Against.S4ChampionAreaView_ui"):create(view, 0)
	if view:initView(params) then
		return view
	else
		return nil
	end
end

function S4ChampionAreaView:initView(params)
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

	self.dwcs4Ctrl = require("game.dragonWorldCup.S4.DragonWorldCupS4Controller").getInstance()
	self:setData(params)
	return true
end

function S4ChampionAreaView:onEnter()
	UIComponent:call("showPopupView", 1)
end

function S4ChampionAreaView:onExit()
	
end

function S4ChampionAreaView:setData(params)
	self.params = params
	self.page = atoi(params.page)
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

		local emptyNum = self.dwcs4Ctrl.allPlayerNum / 4 - #self.teams
		for k=1, emptyNum do
			table.insert( self.teams, #self.teams+1, {{},{}})
		end
	else -- 第一场未抽签时 
		for k=1, self.dwcs4Ctrl.allPlayerNum / 4 do
			table.insert( self.teams, #self.teams+1, {{},{}})
		end
	end

	self:setView()
end

function S4ChampionAreaView:onClickBtnBack()
	self:call("closeSelf")
end

function S4ChampionAreaView:onClickWinBtn()
	local view = Drequire("game.dragonWorldCup.S4.Against.S4ChampionMatchFlowView"):create({win=1})
	PopupViewController:addPopupInView(view)
end

function S4ChampionAreaView:onClickLoseBtn()
	local view = Drequire("game.dragonWorldCup.S4.Against.S4ChampionMatchFlowView"):create({win=0})
	PopupViewController:addPopupInView(view)
end

function S4ChampionAreaView:onBtnReward()
	self.dwcs4Ctrl:openRoundRewardView()
end

function S4ChampionAreaView:setView()
	self.ui.m_btnWin:setEnabled(atoi(self.params.areaInfo.winLose) > 0)
	self.ui.m_btnLose:setEnabled(atoi(self.params.areaInfo.winLose) > 0)
	self.dwcs4Ctrl:setTabPoint(self.ui.m_nodePage, self.page)
	local perAdd = #self.teams >= 16 and 0 or 320
	local height = self.ui.m_layerContent:getContentSize().height
	local startY = height - (CELL_HEIGHT+perAdd)
	for k, v in ipairs(self.teams) do
		local cell = Drequire("game.dragonWorldCup.S4.Against.S4ChampionFlowCell1"):create(v, k)
		self.ui.m_layerContent:addChild(cell)
		cell:setPosition(ccp(0, startY - (k-1)*(CELL_HEIGHT+perAdd)))
	end

	if #self.teams == 2 then 
		self.ui.m_btnLose:setPositionY(startY - (CELL_HEIGHT/2+perAdd))
	end
end

function S4ChampionAreaView:onTouchBegan(x, y)
    self.touchx = x
    self.touchy = y
    self.touchMoved = false
	if isTouchInsideVis(self.ui.m_layerContent, x, y) then
        return true
    end
    return false
end

function S4ChampionAreaView:onTouchMoved(x, y)
	if self.touchMoved == false then
		if math.abs( self.touchx - x) > math.abs( self.touchy - y) 
		and math.abs( self.touchx - x) > 50 then
            self.touchMoved = true
        end
    end
end

function S4ChampionAreaView:onTouchEnded(x, y)
	if self.touchMoved then
		local page = self.dwcs4Ctrl:getPageByMove(self.page, self.touchx - x > 0)
		self.dwcs4Ctrl:getChampionViewByPage(page)
		self:call("closeSelf")
        return
    end
end

return S4ChampionAreaView
