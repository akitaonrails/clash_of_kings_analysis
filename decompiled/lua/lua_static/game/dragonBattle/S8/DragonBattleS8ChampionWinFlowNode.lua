local DragonBattleS8ChampionWinFlowNodeCell = class("DragonBattleS8ChampionWinFlowNodeCell", function()
    return cc.Layer:create()
end)
function DragonBattleS8ChampionWinFlowNodeCell:create()
    local ret = DragonBattleS8ChampionWinFlowNodeCell.new()
    Drequire("game.dragonBattle.S8.DragonBattleS8ChampionWinFlowNodeNewCell_ui"):create(ret)
    return ret
end
function DragonBattleS8ChampionWinFlowNodeCell:initCell(data, line, index)
	if not data or not data.serverId then
		return
	end
	if data.isWin then
		self.ui.m_bg:setSpriteFrame(CCLoadSprite:loadResource("di01.png"))
	else
		self.ui.m_bg:setSpriteFrame(CCLoadSprite:loadResource("di01hui.png"))
	end
	self.ui.m_lbIndex:setString(data.sign)
	self.ui.m_lbName:setString(string.format( "#%s\n%s", data.serverId or "",  data.abbr or "0"))
end

local DragonBattleS8ChampionWinFlowNodeLineCell = class("DragonBattleS8ChampionWinFlowNodeLineCell", function()
    return cc.Layer:create()
end)
function DragonBattleS8ChampionWinFlowNodeLineCell:create(line, setScale)
    local ret = DragonBattleS8ChampionWinFlowNodeLineCell.new()
    Drequire("game.dragonBattle.S8.DragonBattleS8ChampionWinFlowNodeLineCell_ui"):create(ret)
	ret:initCell(line, setScale)
    return ret
end
function DragonBattleS8ChampionWinFlowNodeLineCell:initCell(line, setScale)
	self.currentLine = self.ui["m_line" .. line]
	self.currentLine:setVisible(true)
	if setScale then
		self.currentLine:setScaleY(-1)
	end
end	
function DragonBattleS8ChampionWinFlowNodeLineCell:setWin(index)
	self.currentLine:getChildren()[index]:setVisible(true)
end

local DragonBattleS8ChampionWinFlowNodeFinalCell = class("DragonBattleS8ChampionWinFlowNodeFinalCell", function()
    return cc.Layer:create()
end)
function DragonBattleS8ChampionWinFlowNodeFinalCell:create()
    local ret = DragonBattleS8ChampionWinFlowNodeFinalCell.new()
    Drequire("game.dragonBattle.S8.DragonBattleS8ChampionWinFlowNodeFinalCell_ui"):create(ret)
    return ret
end
function DragonBattleS8ChampionWinFlowNodeFinalCell:initCell(array)
	for i,v in ipairs(array or {}) do
		if array[i].isWin then
			self.ui["m_win" .. i]:setVisible(true)
			self.ui["m_sp" .. i]:setSpriteFrame(CCLoadSprite:loadResource("DBS11_taotai_duizhentu_bg_02.png"))
		else
			self.ui["m_sp" .. i]:setSpriteFrame(CCLoadSprite:loadResource("DBS11_taotai_duizhentu_bg_01.png"))
		end
		self.ui["m_name" .. i]:setString(array[i].abbr or "0")
		self.ui["m_server" .. i]:setString(string.format( "#%s", array[i].serverId or "0"))
		self.ui["m_lbIndex" .. i]:setString(v.sign)
	end
end


-- 巨龙s8胜者组流程图layer
local DragonBattleS8ChampionWinFlowNode = class("DragonBattleS8ChampionWinFlowNode",
	function() 
		return cc.Layer:create()
	end
)

function DragonBattleS8ChampionWinFlowNode:create(params, size)
	local view = DragonBattleS8ChampionWinFlowNode.new()
	Drequire("game.dragonBattle.S8.DragonBattleS8ChampionWinFlowNodeNew_ui"):create(view, 0)
	if view:initView(params, size) then
		return view
	end
	return view
end

function DragonBattleS8ChampionWinFlowNode:initView(params, size)
	self.dbs8Ctrl = Drequire("game.dragonBattle.S8.DragonBattleS8Controller").getInstance()
	self.m_params = params

	if not params or #params == 0 then
		return true
	end

	if self.dbs8Ctrl.allPlayerNum > 0 then
		self.ui.m_layer16:setVisible(true)
		local layerSize = self.ui.m_nodeSize:getContentSize()
		layerSize = cc.size(layerSize.width, layerSize.height)
		local scrollView = cc.ScrollView:create()
		scrollView:setViewSize(size)
		scrollView:setContentSize(layerSize)
		scrollView:ignoreAnchorPointForPosition(true)
		scrollView:setPosition(cc.p(0,0))
		scrollView:setDirection(1)
		scrollView:setClippingToBounds(true)
		scrollView:setBounceable(true)
		self.ui.m_layer16:getParent():addChild(scrollView)
		self.ui.m_layer16:removeFromParentAndCleanup(false)
		scrollView:addChild(self.ui.m_layer16)
		scrollView:setContentOffset(scrollView:minContainerOffset())

		if size.height > layerSize.height then
			scrollView:setTouchEnabled(false)
			scrollView:setPositionY(size.height/2 - layerSize.height/2)
		elseif size.height > layerSize.height - 40 then
			scrollView:setTouchEnabled(false)
			-- scrollView:setPositionY(size.height/2 - (layerSize.height)/2)
		end

		self.m_items = {}
		self.m_lines = {}
		local count = 16
		for k1 = 1, 4 do
			local arrayCell = {}
			local arrayLine = {}
			if k1 >= 4 then
				local cell = DragonBattleS8ChampionWinFlowNodeFinalCell:create()
				local x, y = self.ui.m_final:getPosition()
				self.ui.m_parent:addChild(cell)
				cell:setPosition(cc.p(x, y))
				table.insert(arrayCell, cell)
			else
				local lineCount = 1
				for k2 = 1, count do
					local node = self.ui["m_nodeItem" .. k1]:getChildren()[k2]
					local x, y = node:getPosition()
					local cell = DragonBattleS8ChampionWinFlowNodeCell:create()
					self.ui.m_parent:addChild(cell)
					cell:setPosition(cc.p(x, y))
					cell:setVisible(false)
					table.insert(arrayCell, cell)

					if k2 % 2 ~= 0 then
						node = self.ui["m_nodeLine" .. k1]:getChildren()[lineCount]
						x, y = node:getPosition()
						local line = DragonBattleS8ChampionWinFlowNodeLineCell:create(k1, k2 > count/2)
						self.ui.m_parent:addChild(line)
						line:setPosition(cc.p(x, y))
						lineCount = lineCount + 1
						table.insert(arrayLine, line)
						line:setVisible(false)
					end
				end
			end
			count = count / 2
			table.insert(self.m_items, arrayCell)
			table.insert(self.m_lines, arrayLine)
		end

		local show_data = {
			last_round = 4,
			line_index = 1
		}
		if self.dbs8Ctrl.allPlayerNum == 64 then
			show_data.last_round = 4
			show_data.line_index = 1
		elseif self.dbs8Ctrl.allPlayerNum == 16 then
			show_data.last_round = 2
			show_data.line_index = 3
		elseif self.dbs8Ctrl.allPlayerNum == 32 then
			show_data.last_round = 3
			show_data.line_index = 2
		elseif self.dbs8Ctrl.allPlayerNum == 8 then
			show_data.last_round = 1
			show_data.line_index = 4
		end
		if show_data.line_index > 1 then
			for i=1, show_data.line_index do
				self.ui["m_vs"..i]:setVisible(false)
			end
		end

		for k1, v1 in ipairs(self.m_params) do
			if k1 >= show_data.last_round then
				local cell = self.m_items[4][1]
				cell:initCell(v1)
				cell:setVisible(true)
				break
			end

			local lineCount = 1
			local lastLine = nil
			for k2, v2 in ipairs (v1) do
				local cell = self.m_items[show_data.line_index][k2]
				cell:initCell(v2, k1, k2)
				cell:setVisible(true)

				if k2 % 2 ~= 0 then
					local line = self.m_lines[show_data.line_index][lineCount]
					line:setVisible(true)
					if v2.isWin then
						line:setWin(1)
					end
					lineCount = lineCount + 1
					lastLine = line
				else
					if v2.isWin then
						lastLine:setWin(2)
					end
				end
			end
			show_data.line_index = show_data.line_index + 1
		end
	else
		local cData = self.dbs8Ctrl.allPlayerNum == 64 and self.m_params[4] or self.m_params[1]
		self.ui.m_layer4:setVisible(true)
		local cell = DragonBattleS8ChampionWinFlowNodeFinalCell:create()
		cell:initCell(cData)
		self.ui.m_layer4:addChild(cell)
		cell:setPosition(cc.p(size.width/2 + 10, size.height*2/3))
	end 

	return true
end

function DragonBattleS8ChampionWinFlowNode:onEnter()
	
end

function DragonBattleS8ChampionWinFlowNode:onExit()
	
end

return DragonBattleS8ChampionWinFlowNode