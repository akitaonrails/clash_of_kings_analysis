local RacingExchangeSkillNode = class("RacingExchangeSkillNode", cc.Node)
local TournamentControllerInst = TournamentControllerInst
local cow = 1

function RacingExchangeSkillNode:create(viewSize,ctr)
    TournamentControllerInst = ctr
    local node = RacingExchangeSkillNode.new(viewSize)
    if node:initNode() then return node end
end

function RacingExchangeSkillNode:ctor(viewSize)
    self.viewSize = viewSize
    self.initFinish = false
end

function RacingExchangeSkillNode:initNode()
    local delegate = {}
    delegate.gridAtIndex = function(tab, idx) return self:gridAtIndex(tab, idx) end
    delegate.numberOfCellsInTableView = function(tab) return self:numberOfCellsInTableView(tab) end
    delegate.numberOfGridsInCell = function(tab) return self:numberOfGridsInCell(tab) end
    delegate.gridSizeForTable = function(tab, idx) return self:gridSizeForTable(tab, idx) end

    self.m_tableView = require("game.utility.TableViewMultiCol").new(self.viewSize)
    self.m_tableView:setDelegate(delegate)
    self.m_tableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
    self.m_tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
    self:addChild(self.m_tableView)

    registerNodeEventHandler(self)
    TournamentControllerInst:requestSkill()

    CCLoadSprite:call("doResourceByCommonIndex", 5, true)
    CCLoadSprite:call("loadDynamicResourceByName", "science")

    return true
end

function RacingExchangeSkillNode:updateNode(params)
    local data = dictToLuaTable(params)
    if data.skillArr then
        self.m_data = data.skillArr
        local ladder_wr_skil = TournamentControllerInst:getTableConfigName('ladder_wr_skil')
        local function sort(skill1, skill2) 
            local phase_limit1 = CCCommonUtilsForLua:call("getPropByIdGroup", ladder_wr_skil, skill1, "phase_limit")
            local phase_limit2 = CCCommonUtilsForLua:call("getPropByIdGroup", ladder_wr_skil, skill2, "phase_limit")
            return atoi(phase_limit1) < atoi(phase_limit2)
        end
        table.sort(self.m_data, sort)
        
        local originOffset 
        if self.initFinish == true then
            originOffset = self.m_tableView:getContentOffset()
        end
        self.m_tableView:reloadData()
        if originOffset then self.m_tableView:setContentOffset(originOffset) end

        self.initFinish = true
    end
end

function RacingExchangeSkillNode:onEnter()
    registerScriptObserver(self, self.updateNode, "ladder_skill_change")
end

function RacingExchangeSkillNode:onExit()
    unregisterScriptObserver(self, "ladder_skill_change")
end

function RacingExchangeSkillNode:gridAtIndex(tabView, idx)
	if idx >= #self.m_data then return end

	local cell = tabView:dequeueGrid()

	if cell then
        cell:refreshCell(self.m_data[idx + 1], idx)
	else
        cell = Drequire("game.tournament.RacingExchangeSkillCell"):create(TournamentControllerInst)
        cell:refreshCell(self.m_data[idx + 1], idx)
	end

	return cell
end

function RacingExchangeSkillNode:numberOfCellsInTableView(tabView)
	return math.ceil(#self.m_data / cow)
end

function RacingExchangeSkillNode:numberOfGridsInCell()
	return cow
end

function RacingExchangeSkillNode:gridSizeForTable(tabView, idx)
	return 630, 218
end

return RacingExchangeSkillNode

