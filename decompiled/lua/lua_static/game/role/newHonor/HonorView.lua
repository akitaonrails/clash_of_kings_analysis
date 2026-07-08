-- @Author: yanwei
-- @Date: 2021-01-05 15:22:09
-- @Last Modified by:   yanwei
-- @Last Modified time: 2021-01-05 15:22:09
-- 新的荣誉墙
local HonorView = class('HonorView', PopupBaseView)
local ACHIEVEMENT_STATE_CHAGE = "achievementStateChange"

function HonorView:create()
    --test yanwei
    -- require "game.role.WallOfHonor"
    -- local view = WallOfHonor:create(openType)
    -- if true then
    --     return view
    -- end
    CCLoadSprite:call("loadDynamicResourceByName", "WallOfHonor_face")
    CCLoadSprite:call("loadDynamicResourceByName", "medal")
    CCLoadSprite:call("doResourceByCommonIndex", 310, true)
    CCLoadSprite:call("doResourceByCommonIndex", 503, true)
    CCLoadSprite:call("doResourceByCommonIndex", 101, false)
    local view = HonorView.new()
    Drequire("game.role.newHonor.HonorView_ui"):create(view, 1)
    if view:initView() then
        return view
    end
end

function HonorView:initView()
    self.control = Drequire('game.role.newHonor.AchievementController'):getInstance()
    self.m_tvMedal = self:createTableView(self.ui.m_listNodeTop, cc.SCROLLVIEW_DIRECTION_HORIZONTAL)
    self.m_tvAchievement = self:createTableView(self.ui.m_listNode)
    return true
end

function HonorView:refreshView()
    if isFunOpenByKey("new_medal") then
        self.m_medalData = self.control:getEquipmentMedal()
    else
        self.m_medalData = self.control:getEquipmentMedalOld()
    end
    self.m_achievementData = self.control:getTypePages()
    self.m_tvMedal:reloadData()
    self.m_tvAchievement:reloadData()
end

function HonorView:createTableView( parent, direction )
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

function HonorView:cellSizeForTable( tab, idx )
    if tab == self.m_tvMedal then
        return 167, 200
    end
	return 640, 170
end

function HonorView:tableCellAtIndex( tab, idx )
	local cell = tab:dequeueCell()
    if tab == self.m_tvMedal then
        if not cell then
            cell = Drequire('game.role.newHonor.HonorMedalCell'):create()
        end
        cell:refreshCell(self.m_medalData[idx+1], idx)
    else
        if not cell then
            cell = Drequire('game.role.newHonor.HonorAchievementCell'):create()
        end
        cell:refreshCell(self.m_achievementData[idx+1], idx)
    end
	return cell
end

function HonorView:numberOfCellsInTableView( tab, idx )
    if tab == self.m_tvMedal then
        return #self.m_medalData
    end
	return #self.m_achievementData
end

function HonorView:onClickModel()
    -- 印记
    self.control:jumpMedalListView()
end

function HonorView:onStateChange()
    self:refreshView()
end

function HonorView:onMedalUnLocking()
    -- 印记解锁
    self.m_medalData = self.control:getEquipmentMedal()
    self.m_tvMedal:reloadData()
end

function HonorView:onEnter()
    registerScriptObserver(self, self.onStateChange, ACHIEVEMENT_STATE_CHAGE)
    gNotifierCenter:listen(Events.AchievementMedalUnLocking, self.onMedalUnLocking, self)
    UIComponent:call("getInstance"):call("showPopupView", 9)
    self:call("setTitleName", getLang("137400"))
    local isDataBack = AchievementController:call("getInstance"):getProperty("isDataBack")
	if (isDataBack) then
		self:refreshView()
	else
		AchievementController:call("getInstance"):call("getDataFromServer")
	end
end

function HonorView:onExit()
    -- body
    gNotifierCenter:ignoreScope(self)
    unregisterScriptObserver(self, ACHIEVEMENT_STATE_CHAGE)
    local node = UIComponent:call("getInstance"):getProperty("m_googlePlayNode")
	node:setVisible(false)
end

return HonorView