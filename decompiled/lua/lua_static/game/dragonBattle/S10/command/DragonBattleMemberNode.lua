-- 巨龙S10 新出战管理node
local DragonBattleMemberNode = class("DragonBattleMemberNode", cc.Layer)

function DragonBattleMemberNode:create(param)
    local node = DragonBattleMemberNode.new()
    node:initNode(param)
    return node
end

function DragonBattleMemberNode:initNode(param)
    local function onNodeEvent( event )
		if event == "enter" then
			self:onEnter()
	    elseif event == "exit" then
			self:onExit()
	    end
	end
    self:registerScriptHandler(onNodeEvent)
    
    self.parent = param.parent
    self.parent:addChild(self)
    self:setAnchorPoint(ccp(0, 0))
    self:createTableView()
end

function DragonBattleMemberNode:createTableView()
	self.showData = {}
	local viewSize = self.parent:getContentSize()
	local cellSizeForTable = function(tab, idx) return self:cellSizeForTable(tab, idx) end
    local tableCellAtIndex = function(tab, idx) return self:tableCellAtIndex(tab, idx) end
    local tableCellTouched = function(tab, cell) self:tableCellTouched(tab, cell) end
    local numberOfCellsInTableView = function(tab) return self:numberOfCellsInTableView(tab) end
    
    self.m_tabView = cc.TableView:create(viewSize)
    self.m_tabView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
    self.m_tabView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
    self.m_tabView:setDelegate()
    self.m_tabView:registerScriptHandler(cellSizeForTable,cc.TABLECELL_SIZE_FOR_INDEX)
    self.m_tabView:registerScriptHandler(numberOfCellsInTableView,cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
    self.m_tabView:registerScriptHandler(tableCellAtIndex,cc.TABLECELL_SIZE_AT_INDEX)
    self.m_tabView:registerScriptHandler(tableCellTouched, cc.TABLECELL_TOUCHED)
    self.parent:addChild(self.m_tabView)
    self.isFirst = true
end

function DragonBattleMemberNode:cellSizeForTable(tab, idx)
    return 640, 140
end

function DragonBattleMemberNode:numberOfCellsInTableView(tab)
    return #self.showData
end

function DragonBattleMemberNode:tableCellAtIndex(tab, idx)
    if idx >= #self.showData then return end

    local cell = tab:dequeueCell()
    if not cell then
        cell = Drequire("game.dragonBattle.S10.command.DragonBattleMemberCellNew"):create()
    end
    cell:setData(self.showData[idx + 1], idx)
    return cell
end

function DragonBattleMemberNode:tableCellTouched(tab, cell)
	
end

function DragonBattleMemberNode:getMemberData(tbl)
    if not table.isNilOrEmpty(tbl.list) then
        self.showData = tbl.list 
        for k, v in ipairs (tbl.list) do
            if atoi(v.fight) > 2 then
                v.fightNum = - atoi(v.fight)
            else
                v.fightNum = atoi(v.fight)
            end
        end

        table.sort(self.showData, function (a, b)
            if atoi(a.fightNum) == atoi(b.fightNum) then
                if atoi(a.commandTeamId) == atoi(b.commandTeamId) then
                    if atoi(a.commandTroopType) == atoi(b.commandTroopType) then
                        if atoi(a.rank) == atoi(b.rank) then
                            return atoi(a.power) > atoi(b.power)
                        else
                            return atoi(a.rank) > atoi(b.rank)
                        end
                    else
                        return atoi(a.commandTroopType) > atoi(b.commandTroopType)
                    end
                else
                    return atoi(a.commandTeamId) < atoi(b.commandTeamId)
                end
            else
                return atoi(a.fightNum) > atoi(b.fightNum)
            end
        end)

        if self.m_tabView ~= nil then
            self.m_tabView:setTouchEnabled(true)
            if self.isFirst then
                self.m_tabView:reloadData()
                self.isFirst = false
            else
                local offset = self.m_tabView:getContentOffset()
                self.m_tabView:reloadData()
                self.m_tabView:setContentOffset(offset)
            end
            
        end
    end
end

function DragonBattleMemberNode:onEnter()
    gNotifierCenter:listen("MsgDragonBattleS10GetTeamMember", self.getMemberData, self)
    
end

function DragonBattleMemberNode:onExit()
    gNotifierCenter:ignoreScope(self)
end

return DragonBattleMemberNode