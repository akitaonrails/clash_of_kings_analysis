-- 世界杯S4 胜者组和败者组对阵图
local S4ChampionMatchFlowView = class("S4ChampionMatchFlowView",
	function()
		return PopupBaseView:create()
	end
)
S4ChampionMatchFlowView.__index = S4ChampionMatchFlowView

local CELL_HEIGHT2 = 66
local CELL_WIDTH2 = 155

function S4ChampionMatchFlowView:create(params)
	local view = S4ChampionMatchFlowView.new()
	Drequire("game.dragonWorldCup.S4.Against.S4ChampionMatchFlowView_ui"):create(view, 0)
	if view:initView(params) then
		return view
	else
		return nil
	end
end

function S4ChampionMatchFlowView:initView(params)
	self.isWin = params.win
	self.dwcs4Ctrl = require("game.dragonWorldCup.S4.DragonWorldCupS4Controller").getInstance()
	self:getData()
	return true
end

function S4ChampionMatchFlowView:onEnter()
	UIComponent:call("showPopupView", 1)
end

function S4ChampionMatchFlowView:onExit()
	
end

function S4ChampionMatchFlowView:getData(params)
	if self.isWin == 1 then
		utils.requestServer('worldcup.winGroup', 
		nil, nil, function ( tbl )
			dump(tbl, "worldcup.winGroup", 10)
			if not table.isNilOrEmpty(tbl.teams) then
				self:createWinView(self:sortData(tbl.teams))
			end
		end )
	else
		utils.requestServer('worldcup.loseGroup', 
		nil, nil, function ( tbl )
			-- dump(tbl, "worldcup.loseGroup", 10)
			if not table.isNilOrEmpty(tbl.teams) then
				self:createLoseView(self:sortData(tbl.teams))
			end
		end )
	end
end

function S4ChampionMatchFlowView:sortData(data)
	for k, v in ipairs(data or {}) do
		table.sort( v, function (a, b)
			return atoi(a.sign) < atoi(b.sign)
		end )
	end
	return data or {}
end

function S4ChampionMatchFlowView:setDataDetail(data)
	for k=#data, 1, -1 do
		if data[k+1] then
			for s=1, #data[k] do
				for t=1, #data[k+1] do
					if data[k][s].sign == data[k+1][t].sign then
						data[k][s].isWin = true
					end
				end
			end
		end
	end
	return data
end

function S4ChampionMatchFlowView:dealWinData(data)
	for k=#data, 1, -1 do
		local preData = clone(data[k])
		local nextData = clone(data[k+1])
		if nextData and #nextData > 0 and #preData / 2 > #nextData then
			for s=1, #preData / 2 do
				data[k+1][s] = {}
			end
			for s=1, #nextData do
				for t=1, #preData do
					if nextData[s].sign == preData[t].sign then
						data[k+1][math.floor((t-1)/2)+1] = nextData[s]
					end
				end
			end
		end
	end
	return data
end

function S4ChampionMatchFlowView:createWinView(winData)
	winData = self:dealWinData(winData)
	winData = self:setDataDetail(winData)
	local node = Drequire("game.dragonWorldCup.S4.Against.S4ChampionWinFlowNode"):create(winData)
	self.ui.m_layerContent:addChild(node)
	self.ui.m_labelTitle:setString(getLang("10200402"))
end

function S4ChampionMatchFlowView:createLoseView(loseData)
	loseData = self:setDataDetail(loseData)
	local scrollView = cc.ScrollView:create()
	local viewSize = self.ui.m_layerContent:getContentSize()
	scrollView:setViewSize(viewSize)
	scrollView:setPosition(CCPoint(0,0))
	scrollView:setScale(1.0)
	scrollView:ignoreAnchorPointForPosition(true)
	scrollView:setDirection(0)
	scrollView:setClippingToBounds(true)
	scrollView:setBounceable(true)
	self.ui.m_layerContent:addChild(scrollView)
	self.m_loseScrollView = scrollView

	local baseNum = 16
	local numMax = self.dwcs4Ctrl.allPlayerNum / 4  -- 败者组人数
	local height = viewSize.height
	for k1, v1 in ipairs(loseData) do
		local tempH = CELL_HEIGHT2
		local startY = height / 2 + #v1 / 2 * tempH
		for k2, v2 in ipairs(v1) do
			if k2 %2 == 1 then
				v2.isVs = true
				if baseNum == numMax or numMax == 2 then
					v2.isLast = #v1 == 1
				end
			end
			local cell = Drequire("game.dragonWorldCup.S4.Against.S4ChampionFlowCell3"):create(v2, k2)
			scrollView:addChild(cell)
			cell:setPosition(ccp(20 + (k1-1)*CELL_WIDTH2, startY - k2*tempH))
		end
	end

	scrollView:setContentSize(cc.size(20+#loseData*155, viewSize.height))
	self.ui.m_labelTitle:setString(getLang("10200403"))
end

function S4ChampionMatchFlowView:onClickBtnBack()
	self:call("closeSelf")
end

function S4ChampionMatchFlowView:onBtnReward()
	self.dwcs4Ctrl:openRoundRewardView()
end

return S4ChampionMatchFlowView
