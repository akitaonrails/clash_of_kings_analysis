-- @Author: yanwei
-- @Date: 2021-02-25 15:21:08
-- @Last Modified by:   yanwei
-- @Last Modified time: 2021-03-25 16:45:15
-- 英雄信物背包Node
local HeroBadgeBagNode = class('HeroBadgeBagNode', cc.Node)
local Utils = Drequire('game.formationTrain.utils.Utils')
local save_key = "HeroBadgeBagFilterNode_save_select"

function HeroBadgeBagNode:create(conSize)
    local view = HeroBadgeBagNode.new()
    CCBLoadFile('HeroBadgeBagNode', view, conSize)
    if view:initView() then
        return view
    end
end

function HeroBadgeBagNode:initView()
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
    self.m_selects = {} -- 筛选
    self.m_badgeTableView = Utils.createMultiColTableView({parent = self.m_nodeList, owner = self})
    -- CCCommonUtilsForLua:setButtonTitle(self.m_btnFilter, getLang('115014'))
    CCCommonUtilsForLua:setButtonTitle(self.m_btnBreak, getLang('9711882'))
    self:initSearch()
    LuaScriptGuideController:getInstance():addUI("AmuletWH_INF_2", self.m_btnBreak)
    return true
end

function HeroBadgeBagNode:refreshView(fromFilter)
    self:onSearch()
    Utils.reloadData(self.m_badgeTableView.m_tableView)
end

function HeroBadgeBagNode:gridAtIndex(tab, idx)
	-- 处理每一个gride
	local dataIdx = idx+1
	if dataIdx>#self.m_badgeData then
		return
	end
	local cell = tab:dequeueGrid()
	if not cell then
		cell = Drequire('game.hero.badge.HeroBadgeBagCell'):create()
	end
	cell:refreshCell(self.m_badgeData[dataIdx], idx);
	return cell
end

function HeroBadgeBagNode:numberOfCellsInTableView(tab)
	-- 一共多少cell
	return math.ceil(#self.m_badgeData/3)
end

function HeroBadgeBagNode:numberOfGridsInCell(tab)
	-- 一个cell有几个grade
	return 3
end

function HeroBadgeBagNode:gridSizeForTable(tab, idx)
	-- 每个grade的size
	return 200, 190
end

function HeroBadgeBagNode:initSearch()
    local FilterModelCtrl = Drequire("game.filter.OwnerFilter").FilterModelCtrl
    self.m_modelCtrl = FilterModelCtrl.new() 
    -- 设置筛选数据
    self.m_modelCtrl:setXmlMode("hero_badge_select")
    self:setFilterModel()
    self.m_modelCtrl:loadSelect(save_key)
    
    local FilterModel = Drequire("game.filter.OwnerFilter").FilterModel
   
    local node = Drequire("game.filter.OwnerFilterNode"):create()
    self.m_selectNode:addChild(node)
    self.m_selectNode:setVisible(false)
    node:setOnClickConfirmCallback(function()
        self.m_selectNode:setVisible(false)
        self:refreshView(true)
    end)
    node:setOnClickBgCallback(function()
        self:OnClickBgCbFilter()
    end)
    node:refreshNode(self.m_modelCtrl:getModels(), self.m_modelCtrl)
end

function HeroBadgeBagNode:OnClickBgCbFilter()
    self.m_selectNode:setVisible(not self.m_selectNode:isVisible())
end

function HeroBadgeBagNode:onSearch()
    self.m_badgeDataAll = self.badgeModel:getHeroBadgeBagList()
    if self.m_modelCtrl:isAll() then
        self.m_badgeData = self.m_badgeDataAll
    else
        self.m_badgeData = self.m_modelCtrl:filter(self.m_badgeDataAll)
    end
end

function HeroBadgeBagNode:onClickFilter(pSender, event)
    if utils.delayClickBtn( pSender, 0.1 ) then
        return
    end
    self.m_selectNode:setVisible(not self.m_selectNode:isVisible())
end

function HeroBadgeBagNode:addOneModelByData(param)
    local iconNode = {}
    for index, value in ipairs(param.names) do
        local icon_node = CCNode:create()
        local nameLab = cc.Label:create()
        nameLab:setAnchorPoint(cc.p(0, 0.5))
        nameLab:setSystemFontSize(20)
        nameLab:setColor( cc.c3b(255, 255, 255))
        nameLab:setString(getLang(value))
        local offSetX = param.nameLabX or -15
        nameLab:setPositionX(offSetX)
        icon_node:addChild(nameLab)
        table.insert(iconNode, icon_node)
    end
    local data = {
        title = param.title,
        key = param.key,
        getValue = Filter_GetValueType.FromData,
        compare = Filter_ConditionType.Equal,
        value = param.value,
        iconNode = iconNode,
        hide = false,
        showAll = param.showAll,
        tag = param.tag,
    }
    self.m_modelCtrl:addModelByData(data)
end

function HeroBadgeBagNode:setFilterModel()
    self:addOneModelByData({title = "671754", key = "star",value = {"6","5","4","3","2","1"},names={"682306","682305","682304","682303","682302","682301"},showAll=true,tag=1,nameLabX=-15})
    self:addOneModelByData({title = "671755", key = "special",value = {1,0},names={"682370","682329"},showAll=true,tag=1,nameLabX=-15})
    self:addOneModelByData({title = "190010", key = "canAdvance",value = {1,0},names={"52512327","52512328"},showAll=true,tag=1,nameLabX=-15})
end

function HeroBadgeBagNode:onClickBreak()
    -- 全部分解
    local view = Drequire('game.hero.badge.HeroBadgeBreakAll'):create(self.m_badgeData)
    PopupViewController:addPopupView(view)
end

function HeroBadgeBagNode:onBreak(tbl)
    self:refreshView()
end

function HeroBadgeBagNode:onClickItem(idx)
    -- 点击cell
    local view = Drequire('game.hero.badge.HeroBadgeDetailView'):create(self.m_badgeData[idx])
    view:showArrow(self.m_badgeData)
    PopupViewController:addPopupInView(view)
end

function HeroBadgeBagNode:onEnter()
    gNotifierCenter:listen(Events.HeroBadgeOnBreak, self.onBreak, self)
    gNotifierCenter:listen(Events.HeroBadgeSelectBagItem, self.onClickItem, self)
    gNotifierCenter:listen(Events.HeroBadgeOperateBadge, self.refreshView, self)
    self:refreshView()
end

function HeroBadgeBagNode:onExit()
    gNotifierCenter:ignoreScope(self)
end

return HeroBadgeBagNode