local Utils = Drequire('game.formationTrain.utils.Utils')

local HeroBadgeAdvanceSelectView = class('HeroBadgeAdvanceSelectView', PopupBaseView)

function HeroBadgeAdvanceSelectView:create(upgradeView)
    local view = HeroBadgeAdvanceSelectView.new()
    Drequire("game.hero.badge.HeroBadgeAdvanceSelectView_ui"):create(view, 1)
    if view:initView(upgradeView) then
        return view
    end
end

function HeroBadgeAdvanceSelectView:initView(upgradeView)
    self.m_upgradeView = upgradeView

    self.ui.m_btnSelect:setEnabled(false)
    self.control = HeroBadgeController:getInstance()
    self.badgeModel = self.control:getBadgeModel()
    self.configModel = self.control:getConfigModel()
    self.m_selects = {
        ids = {}
    }
    self.m_targets = {
        ids = {}
    }
    local config = self.configModel:getHeroBadgeAdvanceConfig()
    for i,v in pairs(config) do
        if tonumber(i) then
            self.m_selects.ids[v.material_id] = v
        end
    end
    self.m_itemArray = {}
    self.m_tableViewSize = self.ui.m_nodeList:getContentSize()
    self.m_tableViewY = self.ui.m_nodeList:getPositionY()
    self.m_badgeTableView = Utils.createMultiColTableView({parent = self.ui.m_nodeList, owner = self})

    self:refreshView()
    return true
end

function HeroBadgeAdvanceSelectView:refreshView()
    -- body
    self.m_badgeDataAll = self.badgeModel:getHeroBadgeBagList()
    self.m_badgeData = self.badgeModel:getFilterHeroBadge(self.m_badgeDataAll, self.m_selects)
    -- self.m_badgeData = self.m_badgeDataAll
    Utils.reloadData(self.m_badgeTableView.m_tableView)
end

function HeroBadgeAdvanceSelectView:gridAtIndex(tab, idx)
	-- 处理每一个gride
	local dataIdx = idx+1
	if dataIdx>#self.m_badgeData then
		return
	end
	local cell = tab:dequeueGrid()
	if not cell then
		cell = Drequire('game.hero.badge.HeroBadgeBagCell'):create()
        table.insert(self.m_itemArray, cell)
	end
	cell:refreshCell(self.m_badgeData[dataIdx], idx);
    cell.m_selectSpr:setVisible(self.m_currentIndex == idx + 1)
	return cell
end

function HeroBadgeAdvanceSelectView:numberOfCellsInTableView(tab)
	-- 一共多少cell
	return math.ceil(#self.m_badgeData/3)
end

function HeroBadgeAdvanceSelectView:numberOfGridsInCell(tab)
	-- 一个cell有几个grade
	return 3
end

function HeroBadgeAdvanceSelectView:gridSizeForTable(tab, idx)
	-- 每个grade的size
	return 200, 190
end

function HeroBadgeAdvanceSelectView:onEnter()
    gNotifierCenter:listen(Events.HeroBadgeOnBreak, self.onBreak, self)
    gNotifierCenter:listen(Events.HeroBadgeSelectBagItem, self.onClickItem, self)
    gNotifierCenter:listen(Events.HeroBadgeOperateBadge, self.refreshView, self)
end

function HeroBadgeAdvanceSelectView:onExit()
    gNotifierCenter:ignoreScope(self)
end

function HeroBadgeAdvanceSelectView:onClickItem(idx)
    self.ui.m_btnSelect:setEnabled(true)
    self.m_currentIndex = idx
    for i,v in ipairs(self.m_itemArray) do
        v.m_selectSpr:setVisible(false)
        if v.m_idx + 1 == idx then
            v.m_selectSpr:setVisible(true)
        end
    end
    self.ui.m_spLine:setVisible(true)
    local offset = self.m_badgeTableView:getContentOffset()
    self.ui.m_detail:removeChildByTag(126)
    local HeroBadgeItemBase = Drequire('game.hero.badge.HeroBadgeItemBase')
    local params = {pos = 0, space = 30, bg = true}
    local prosNode, height, prosData = HeroBadgeItemBase:createBadgePros(self.m_badgeData[idx], params)
    self.ui.m_detail:addChild(prosNode)
    prosNode:setTag(126)
    self.ui.m_detail:setPositionY(self.m_tableViewY + height)
    height = height + 10
    self.m_badgeTableView:setContentSize(cc.size(self.m_tableViewSize.width, self.m_tableViewSize.height - height))
    self.ui.m_nodeList:setPositionY(self.m_tableViewY + height)
    Utils.reloadData(self.m_badgeTableView.m_tableView)
    local size = self.m_badgeTableView:getContentSize()
    if idx > 3 and size.height > self.m_tableViewSize.height - height  then
        self.m_badgeTableView:setContentOffset(offset)
    end
    local array = prosNode:getChildren()
    for i,v in ipairs(array) do
        local children = v.m_prosNode:getChildren()
        for i2,v2 in ipairs(children) do
            v2:hideAllButton()
        end
    end
end

function HeroBadgeAdvanceSelectView:onBreak(tbl)
    self:refreshView()
end

function HeroBadgeAdvanceSelectView:onClickSelect()
    local data = self.m_badgeData[self.m_currentIndex]
    local lock = data.lock
    local put = data.put
    -- if put ~= '0' then
    --     local function fun(  )
    --         local view = Drequire('game.hero.badge.HeroBadgeChangeView'):create(data.put)
    --         PopupViewController:addPopupInView(view)
    --     end
    --     YesNoDialog:call("show", getLang("52620226"), cc.CallFunc:create(fun)) 
    --     return
    -- elseif tonumber(lock) == 1 then
	-- 	--671769=请先解锁护身符后，再进行分解操作
    --     YesNoDialog:call("show", getLang("52620227")) 
	-- 	return
	-- end 

    local data = self.m_badgeData[self.m_currentIndex]
    local config = self.m_selects.ids[data.itemId]
    local targetCfg = self.configModel:getBadgeBaseById(config.target_id)
    local randomConfig = self.configModel:getHeroBadgeRandomConfig()
    -- local lvUpConfig = self.configModel:getHeroBadgeLvUpConfig()
    local upEXPConfig = self.configModel:getAttrUpEXPByGroup()
    -- local lvUp = {}
    -- local lvUp2 = {}
    -- for i,v in pairs(lvUpConfig) do
    --     if v.color == data.baseConfig.color then
    --         if tonumber(v.star) < tonumber(data.star) then
    --             table.insert(lvUp, v)
    --         elseif tonumber(v.star) == tonumber(data.star) then
    --             table.insert(lvUp2, v)
    --         end
    --     end
    -- end
    -- table.sort( lvUp2, function(a, b)
    --     return (tonumber(a.level) or 0) < (tonumber(b.level) or 0)
    -- end)
    -- local count_1 = 0
    -- for i,v in ipairs(lvUp2) do
    --     if tonumber(v.level) <= tonumber(data.level) then
    --         count_1 = count_1 + tonumber(v.exp)
    --     end
    -- end
    -- for i,v in ipairs(lvUp) do
    --     count_1 = count_1 + tonumber(v.exp)
    -- end

    local random = nil
    for i,v in pairs(randomConfig) do
        if targetCfg.type == v.type and v.star == "1" then
            random = v
        end
    end
    local attUpLevelArray = string.split(data.attUpLevel, "|")
    local random_ids = {}
    for i,v in pairs(attUpLevelArray) do
        local effect_id = string.split(v, ";")[1]
        table.insert(random_ids, randomConfig[effect_id].att_up_group)
    end
    local count_2 = 0
    for i,v in ipairs(attUpLevelArray) do
        local attUpLevel = tonumber(string.split(v, ";")[2])
        local group_index = random_ids[i]
        for i2,v2 in ipairs(upEXPConfig[group_index]) do
            if tonumber(v2.level) <= tonumber(attUpLevel) then
                local temp = tonumber(string.split(v2.cost, ";")[2])
                count_2 = count_2 + temp
            end
        end
    end

    local target = {
        level = "0",
        star = "1",
        lock = "0",
        put = "0",
        reforge = "",
        power = "",
        itemId = config.target_id,
        baseEffect = "",
        effect = random.id .. ";" .. random.value_min,
        attUpLevel = "",
        baseConfig = targetCfg
    }
    local rewardCfg = {
        -- math.floor(count_1 * config.upgrade_ratio / 100),
        -- math.floor(count_2 * config.cleanse_ratio / 100)
    }
    local nextState = self.badgeModel:getNextState(data)
    self.m_upgradeView:initPros({data, target}, config, rewardCfg, nextState)
    PopupViewController:call("goBackPopupView")
end

return HeroBadgeAdvanceSelectView