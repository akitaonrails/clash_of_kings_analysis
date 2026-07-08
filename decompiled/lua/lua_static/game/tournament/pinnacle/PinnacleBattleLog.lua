-- @Author: yanwei
-- @Date: 2021-03-02 17:16:15
-- @Last Modified by:   yanwei
-- @Last Modified time: 2021-03-02 17:16:15
-- 巅峰竞技场战斗日志二级菜单
local PinnacleBattleLog = class('PinnacleBattleLog', PopupBaseView)
function PinnacleBattleLog:create(info, ctr)
    CCLoadSprite:call("loadDynamicResourceByName", "AllPeopleAct_face")
    local view = PinnacleBattleLog.new()
    Drequire("game.tournament.pinnacle.PinnacleBattleLog_ui"):create(view, 1)
    if view:initView(info, ctr) then
        return view
    end
end

function PinnacleBattleLog:initView(info, ctr)
    self.m_info = info
    self.control = ctr
    self.m_mailUids = self.m_info.mailUid or {}
    self.m_tableView = self:createTableView(self.ui.m_nodeList)
    self.m_tableView:reloadData()
    return true
end

function PinnacleBattleLog:createTableView(parent)
    local tableView = cc.TableView:create(parent:getContentSize())
    tableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
    tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
    tableView:setDelegate()
    tableView:registerScriptHandler(function(tab, idx) return self:cellSizeForTable(tab, idx) end, cc.TABLECELL_SIZE_FOR_INDEX)
    tableView:registerScriptHandler(function(tab, idx) return self:tableCellAtIndex(tab, idx) end, cc.TABLECELL_SIZE_AT_INDEX)
    tableView:registerScriptHandler(function(tab) return self:numberOfCellsInTableView(tab) end, cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
    parent:addChild(tableView)
    return tableView
end

function PinnacleBattleLog:cellSizeForTable( tab, idx )
	return 570,150
end

function PinnacleBattleLog:tableCellAtIndex( tab, idx )
    local cell = tab:dequeueCell()
    if not cell then
        cell = Drequire('game.tournament.pinnacle.PinnacleBattleLogCell'):create(self.control)
    end
    cell:refreshCell(self.m_info, self.m_mailUids[idx+1], idx)
	
	return cell
end

function PinnacleBattleLog:numberOfCellsInTableView( tab, idx )
	return #self.m_mailUids
end

function PinnacleBattleLog:onClickClose()
    self:call('closeSelf')
end

function PinnacleBattleLog:onReadMail()
    -- 读邮件
    self:call('closeSelf')
end

function PinnacleBattleLog:onEnter()
    self.control:getBattleLogEvent():add(self.onReadMail,self)
end

function PinnacleBattleLog:onExit()
    self.control:getBattleLogEvent():remove(self.onReadMail,self)
end

return PinnacleBattleLog