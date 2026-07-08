-- @Author: yanwei
-- @Date: 2021-04-08 14:40:23
-- @Last Modified by:   yanwei
-- @Last Modified time: 2021-04-08 14:40:23
-- 信物抽卡界面
local HeroBadgeLuckyDraw = class('HeroBadgeLuckyDraw', cc.Node)
local Utils = Drequire('game.formationTrain.utils.Utils')

function HeroBadgeLuckyDraw:create(contentSize)
    local view = HeroBadgeLuckyDraw.new()
    CCBLoadFile('HeroBadgeLuckyDraw', view, contentSize)
    view:initView()
    return view
end

function HeroBadgeLuckyDraw:initView()
    local function onNodeEvent(event)
        if event == "enter" then
            self:onEnter()
        elseif event == "exit" then
            self:onExit()
        end
    end
    self:registerScriptHandler(onNodeEvent)
    self.control = HeroBadgeController:getInstance()
    self.badgeModel = self.control:getBadgeModel()
    self.configModel = self.control:getConfigModel()
    self.cmdManager = self.control:getCmdManager()
    self.m_poolInfo = {} -- 总数据
    self.m_poolList = {} -- table数据
    self.m_tableView = Utils.createTableView({parent = self.m_nodeList, owner = self})
end

function HeroBadgeLuckyDraw:refreshView()
    -- 刷新
    self.cmdManager:reqGetPoolInfo()
end

function HeroBadgeLuckyDraw:cellSizeForTable(tab, idx)
    local isUpgrade = false
    if table_is_empty(self.m_poolList[idx+1]) then
        isUpgrade = true
    end
    if isUpgrade then
        return 640, 259
    else
        return 640, 366
    end
end

function HeroBadgeLuckyDraw:tableCellAtIndex(tab, idx)
    local cell = tab:dequeueCell()
    local isUpgrade = false
    if table_is_empty(self.m_poolList[idx+1]) then
        isUpgrade = true
    end
    if not cell then
        cell = Drequire('game.hero.badge.HeroBadgeLuckyDrawCell'):create(self.m_heroId, isUpgrade)
    end
    if isUpgrade then
        cell:setUpgrade(true)
    else
        cell:refreshCell(self.m_poolList[idx+1], idx)
    end
    return cell
end

function HeroBadgeLuckyDraw:numberOfCellsInTableView()
    return #self.m_poolList
end

function HeroBadgeLuckyDraw:onGetPoolInfo(tbl)
    -- 奖池信息
    self.m_poolInfo = tbl
    self.m_poolList = self.badgeModel:getPoolList(tbl)
    if CCCommonUtilsForLua:isFunOpenByKey("hero_badge_advance") then
        table.insert(self.m_poolList, 1, {})
    end

    Utils.reloadData(self.m_tableView)
end

function HeroBadgeLuckyDraw:onDraw(tbl)
    -- 抽卡
    local gachaPanelId = tbl.gachaPanelId
    local config = self.configModel:getGachaPanelById(tbl.gachaPanelId)
	if config.gacha_type ==  "3" then
        local view = Drequire('game.hero.badge.HeroBadgeLuckyDrawReward'):create(tbl.reward, gachaPanelId)
        PopupViewController:addPopupView(view)
        self:refreshView()
       return 
    end
    local view = Drequire('game.hero.badge.HeroBadgeLuckyDrawAni'):create(tbl.reward, gachaPanelId)
    PopupViewController:addPopupView(view)
end

function HeroBadgeLuckyDraw:onEnter()
    gNotifierCenter:listen(Events.HeroBadgeOnGetPoolInfo, self.onGetPoolInfo, self)
    gNotifierCenter:listen(Events.HeroBadgeOnDraw, self.onDraw, self)
end

function HeroBadgeLuckyDraw:onExit()
    gNotifierCenter:ignoreScope(self)
end

return HeroBadgeLuckyDraw