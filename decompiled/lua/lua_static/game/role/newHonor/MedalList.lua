-- @Author: yanwei
-- @Date: 2021-01-06 10:07:32
-- @Last Modified by:   yanwei
-- @Last Modified time: 2021-01-06 10:07:32
-- 新的印章界面
local MedalList = class('MedalList', PopupBaseView)

function MedalList:create()
    CCLoadSprite:call("loadDynamicResourceByName", "WallOfHonor_face")
    CCLoadSprite:call("loadDynamicResourceByName", "medal")
    CCLoadSprite:call("doResourceByCommonIndex", 310, true)
    CCLoadSprite:call("doResourceByCommonIndex", 503, true)
    CCLoadSprite:call("doResourceByCommonIndex", 101, false)
    local view = MedalList.new()
    Drequire("game.role.newHonor.MedalList_ui"):create(view, 1)
    if view:initView() then
        return view
    end
end

function MedalList:initView()
    self.control = Drequire('game.role.newHonor.AchievementController'):getInstance()
    self.m_MedalData = self.control:getMedalData()
    self.m_tvMedal = self:createTableView(self.ui.m_listNode)
    self.m_tvMedal:reloadData()
    local strProgress = self.control:call('getMedalComCnt')..'/'..self.control:call('getMedalTotalCnt')
    self.ui.m_lblDesc:setString(getLang('683132', strProgress))--683132=成就达指定星级解锁印记。\n已获得印记：{0}
    return true
end

function MedalList:createTableView( parent, direction )
	local tableView = cc.TableView:create(parent:getContentSize())
	tableView:setDirection(direction or cc.SCROLLVIEW_DIRECTION_VERTICAL)
	tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
	tableView:setDelegate()
	tableView:registerScriptHandler(function(tab, idx) return self:cellSizeForTable(tab, idx) end, cc.TABLECELL_SIZE_FOR_INDEX)
	tableView:registerScriptHandler(function(tab, idx) return self:tableCellAtIndex(tab, idx) end, cc.TABLECELL_SIZE_AT_INDEX)
	tableView:registerScriptHandler(function(tab) return self:numberOfCellsInTableView(tab) end, cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
	parent:addChild(tableView)
	return tableView
end

function MedalList:cellSizeForTable( tab, idx )
	return 640, 240
end

function MedalList:tableCellAtIndex( tab, idx )
	local cell = tab:dequeueCell()
    if not cell then
        cell = Drequire('game.role.newHonor.MedalListCell'):create()
    end
    cell:refreshCell(self.m_MedalData[idx+1], idx)
	return cell
end

function MedalList:numberOfCellsInTableView( tab, idx )
	return #self.m_MedalData
end

function MedalList:onClickHonor()
    PopupViewController:call('removeAllPopupView')
    local view = Drequire('game.role.newHonor.HonorView'):create()
    PopupViewController:addPopupInView(view)
end

function MedalList:onMedalSave(saveMedalId)
    local medalInfos = AchievementController:call("getInstance"):toTable("m_myMedalInfos")
    medalInfos = medalInfos["m_myMedalInfos"]
    local medalInfo = medalInfos[saveMedalId]
    if medalInfo then
        local name = medalInfo:getProperty("name")
        local info = getLang("137407", name)
        CCCommonUtilsForLua:call("flyHint", "", "", info)
    end
    
    local Utils = Drequire('game.formationTrain.utils.Utils')
    Utils.reloadData(self.m_tvMedal)
end

function MedalList:onEnter()
    gNotifierCenter:listen(Events.AchievementMedalSave, self.onMedalSave, self)
end

function MedalList:onExit()
    gNotifierCenter:ignoreScope(self)
end

return MedalList