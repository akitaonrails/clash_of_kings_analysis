-- @Author: yanwei
-- @Date: 2021-01-05 20:13:39
-- @Last Modified by:   haoyanwei
-- @Last Modified time: 2021-01-19 15:40:47
-- 成就任务
local AchievementTask = class('AchievementTask', PopupBaseView)
local ACHIEVEMENT_STATE_CHAGE = "achievementStateChange"

function AchievementTask:create(info)
    CCLoadSprite:call("loadDynamicResourceByName", "WallOfHonor_face")
    CCLoadSprite:call("loadDynamicResourceByName", "medal")
    CCLoadSprite:call("doResourceByCommonIndex", 310, true)
    CCLoadSprite:call("doResourceByCommonIndex", 503, true)
    CCLoadSprite:call("doResourceByCommonIndex", 101, false)
    local view = AchievementTask.new()
    Drequire("game.role.newHonor.AchievementTask_ui"):create(view, 1)
    if view:initView(info) then
        return view
    end
end

function AchievementTask:initView(info)
    self.control = Drequire('game.role.newHonor.AchievementController'):getInstance()
    self.m_info = info
    self.precessData = {}
    self.m_achievementDataAll = info.data
    self.m_achievementData = self.control:checkVisibleAchievement(self.m_achievementDataAll)
    self.m_typePage = info.config.type_page
    self:updateProgressView()
    self.m_tvAchievement = self:createTableView(self.ui.m_listNode)
    self.m_tvAchievement:reloadData()
    self.ui.m_lblEmpty:setVisible(#self.m_achievementData<=0)

    self.ui.m_lblStar:setString(info.nowProgress..'/'..info.maxProgress)
    self.ui.m_titleTxt:setString(getLang(info.config.name))
    return true
end

function AchievementTask:updateProgressView()
    -- 进度奖励
    local _precessData = self.control:getStageRewardByPage(self.m_typePage, self.m_achievementDataAll)
    for i,v in ipairs(_precessData) do
        v.getRewardFunc = function ()
            self:getReward(v)
        end
    end

    if _precessData and #(_precessData) > 0 then
        local _view = Drequire("game.CommonPopup.CommonProgressView").create(_precessData, 600)
        if _view then
            self.ui.m_progressNode:removeAllChildren()
            self.ui.m_progressNode:addChild(_view)
        end
    end

    --星级
    local now, max = self.control:getProgressByPageData(self.m_achievementData)
    self.ui.m_lblStar:setString(now..'/'..max)
end

function AchievementTask:getReward(data)
    -- 点击领奖
    local target = data.target --阶段
    self.control:reqAchieveStageReward(self.m_typePage, target)
end

function AchievementTask:createTableView( parent, direction )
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

function AchievementTask:cellSizeForTable( tab, idx )
	return 640, 120
end

function AchievementTask:tableCellAtIndex( tab, idx )
	local cell = tab:dequeueCell()
    if not cell then
        cell = Drequire('game.role.newHonor.AchievementTaskCell'):create()
    end
    cell:refreshCell(self.m_achievementData[idx+1], idx)
	return cell
end

function AchievementTask:numberOfCellsInTableView( tab, idx )
	return #self.m_achievementData
end

function AchievementTask:onStateChange()
    -- 成就数据变化
    local Utils = Drequire('game.formationTrain.utils.Utils')
    self:removeChildByName('pop_descNode')
    Utils.reloadData(self.m_tvAchievement)
    self:updateProgressView()
end

function AchievementTask:onStageReward(params)
    -- 阶段奖励
    self:updateProgressView()
end

function AchievementTask:onEnter()
    registerScriptObserver(self, self.onStateChange, ACHIEVEMENT_STATE_CHAGE)
    registerScriptObserver(self, self.onStageReward, MessageType.MSG_ACHIEVEMENT_STAGEREWARD)
end
function AchievementTask:onExit()
    unregisterScriptObserver(self, ACHIEVEMENT_STATE_CHAGE)
    unregisterScriptObserver(self, MessageType.MSG_ACHIEVEMENT_STAGEREWARD)
end

return AchievementTask