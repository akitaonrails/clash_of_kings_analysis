NewAllianceBossRank = class("NewAllianceBossRank", PopupBaseView)


NewAllianceBossRankCell = class("NewAllianceBossRankCell", cc.Layer)

function NewAllianceBossRankCell:ctor()
    Drequire("game.allianceBossNew.NewAllianceBossRankCell_ui"):create(self, 1)
    --self:createTableView()
end

-- function NewAllianceBossRankCell:initView()
-- 	local touchLayer = cc.Layer:create()
-- 	self:addChild(touchLayer)
-- 	--self.aaCtrl = require("game.AllianceActive.AllianceActiveController").getInstance()
	
-- 	return true
-- end

function NewAllianceBossRankCell:onEnter( )

end

function NewAllianceBossRankCell:onExit( )
	
end

function NewAllianceBossRankCell:refreshCell(info, idx)
	self.m_info = info.u_info
	local rankNum = info.rank
	local ret = CCLoadSprite:call("getSF", "hanshuang_icon_paiming"..(rankNum)..".png")
	if ret then
		self.ui.m_sprRank:setVisible(true)
		self.ui.m_rankLabel:setVisible(false)
		self.ui.m_sprRank:setSpriteFrame(ret)
	else
		self.ui.m_sprRank:setVisible(false)
		self.ui.m_rankLabel:setVisible(true)
		self.ui.m_rankLabel:setString(tostring(rankNum))
	end

	local head = self.m_info.pic or "g044"
	head = head .. ".png"
	local uid = self.m_info.uid
	local picVer = self.m_info.picVer
	local picfraId = self.m_info.picfraId
	-- 头像缓存：uid 相同时跳过重建
	if self._cachedUid ~= uid or self._cachedPicVer ~= picVer then
		self.ui.m_headNode:removeAllChildren()
		local picSpr = CCCommonUtilsForLua:call("makeUserHeadIcon", uid, head, picfraId, picVer, 70)
		self.ui.m_headNode:addChild(picSpr)
		self._cachedUid = uid
		self._cachedPicVer = picVer
	end

	self.ui.m_name:setString(self.m_info.name or "")
    self.ui.m_damagPpoints:setString(getLang("52793254"))
	self.ui.m_damageValue:setPositionX(self.ui.m_damagPpoints:getPositionX() + self.ui.m_damagPpoints:getContentSize().width+5)
	self.ui.m_damageValue:setString((CC_CMDITOA(tonumber(info.score)) or "0"))
end



NewAllianceBossRewardCell = class("NewAllianceBossRewardCell", cc.Layer)

function NewAllianceBossRewardCell:ctor()
    Drequire("game.allianceBossNew.NewAllianceBossRewardCell_ui"):create(self, 1)
    self:createTableView()
end

function NewAllianceBossRewardCell:createTableView()
    local tableView = cc.TableView:create(self.ui.m_pNodeList:getContentSize())
    self.ui.m_pNodeList:addChild(tableView)
    tableView:setDirection(cc.SCROLLVIEW_DIRECTION_HORIZONTAL)
    tableView:setDelegate()
    tableView:registerScriptHandler(function(tab, idx) return self:cellSizeForTable(tab, idx) end, cc.TABLECELL_SIZE_FOR_INDEX)
    tableView:registerScriptHandler(function(tab, idx) return self:cellAtIndex(tab, idx) end, cc.TABLECELL_SIZE_AT_INDEX)
    tableView:registerScriptHandler(function(tab, idx) return self:numberOfCellsInTableView(tab, idx) end, cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
    tableView:reloadData()

    self.tableView = tableView
end

function NewAllianceBossRewardCell:cellSizeForTable(tab, idx)
    return 90, 60
end

function NewAllianceBossRewardCell:cellAtIndex(tab, idx)
    idx = idx + 1
    local info = self.rewardData[idx]
    local cell = tab:dequeueCell()
    if not cell then
        cell = cc.Layer:create()
        Drequire("game.chapter.ChapterRewardCell_ui"):create(cell)
        cell:setScale(0.6)
    end
    LibaoCommonFunc.createRewardItemInfo(info, cell.ui.m_picNode, 96, nil, nil, nil, true)
    cell.ui.m_numLabel:setString('x'..(info.value.count or info.value.num))
    return cell
end

function NewAllianceBossRewardCell:numberOfCellsInTableView(tab, idx)
    if self.rewardData then
        return #self.rewardData
    end
    return 0
end

function NewAllianceBossRewardCell:refreshCell(data,idx,score)
    -- if data.first == data.last then
    --     self.ui.m_numLab:setVisible(false)
    --     self.ui.m_pRankSp:setVisible(true)
    --     self.ui.m_pRankSp:setSpriteFrame(string.format("hanshuang_icon_paiming%d.png", data.first))
    -- else
        self.ui.m_numLab:setVisible(true)
       -- self.ui.m_pRankSp:setVisible(false)
       local str = data.last == nil and getLang("52793323",CC_ITOA_K_INT(tonumber(data.first))) or string.format("%s-%s", CC_ITOA_K_INT(tonumber(data.first)), CC_ITOA_K_INT(tonumber(data.last)))
        self.ui.m_numLab:setString(str)
    --end
    local reward = GlobalData:call("getCachedRewardData", data.reward)
    if reward and self._cachedRewardKey ~= data.reward then
        self._cachedRewardKey = data.reward
        self.rewardData = arrayToLuaTable(reward)
        self.tableView:reloadData()
    end
    local last = data.last and tonumber(data.last) or tonumber(data.first)
    self.ui.m_select:setVisible(score > tonumber(data.first) and score <= last)
	
end

function NewAllianceBossRank:ctor(data)
    self.m_data = data
    Drequire("game.allianceBossNew.NewAllianceBossRank_ui"):create(self, 0)
    self.ui.m_titleLabel:setString(getLang("52793237")..data.index..getLang("350405"))
    self.ctl = NewAllianceBossController.getInstance()
    self.tabIndex = 1
    self.m_myScore = 0
    for i = 1, 2, 1 do
        self.ui["m_tab"..i]:setEnabled(self.tabIndex ~= i)
    end
    
    self.rankRewardConfig = {}
    --local xmlData = luaXmlController:getGroupByKey("san_camp_rank_reward")
    local config = self.ctl:territoryConfigByIndex(self.m_data.index)
    local bossConfig = self.ctl:getBossConfigById(config.boss_id)
	local damage_value = string.split(bossConfig.damage_value,"|")
    local damage_reward = string.split(bossConfig.damage_reward,"|")
    for i = 1, #damage_value, 1 do
        local range = string.split(damage_value[i], ",")
        table.insert(self.rankRewardConfig, { reward=damage_reward[i], first=tonumber(range[1]), last=tonumber(range[2])})

        local reward = GlobalData:call("getCachedRewardData", damage_reward[i])
        if not reward then
            GlobalData:call("requestRewardData", damage_reward[i])
        end
    end
    table.sort(self.rankRewardConfig, function(a,b)
        return a.first < b.first
    end)
    if self.m_data.id ~= nil then
        self.ctl:getCmdManager():reqRank(self.m_data.id)
    end
    
end

function NewAllianceBossRank:onEnter()
    gNotifierCenter:listen("allianceNewBoss.rank", self.updateView, self)
end

function NewAllianceBossRank:onExit()
    gNotifierCenter:ignoreScope(self)

end

function NewAllianceBossRank:createTableView()
    if self.rewardsTableView then
        -- 已存在则复用，只刷新数据
        self.rewardsTableView:reloadData()
        return
    end
    local tableView = cc.TableView:create(self.ui.m_pTableViewNode:getContentSize())
    self.ui.m_pTableViewNode:addChild(tableView)
    tableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
    tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
    tableView:setDelegate()
    tableView:registerScriptHandler(function(tab, idx) return self:cellSizeForTable(tab, idx) end, cc.TABLECELL_SIZE_FOR_INDEX)
    tableView:registerScriptHandler(function(tab, idx) return self:cellAtIndex(tab, idx) end, cc.TABLECELL_SIZE_AT_INDEX)
    tableView:registerScriptHandler(function(tab, idx) return self:cellsInRewardsTableView(tab, idx) end, cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
    tableView:reloadData()
    self.rewardsTableView = tableView
end

function NewAllianceBossRank:cellSizeForTable(tab, idx)
    return 534,110
end

function NewAllianceBossRank:cellAtIndex(tab, idx)
    idx = idx + 1
    local cell = tab:dequeueCell()
    if not cell then
        if self.tabIndex == 1 then
            cell = NewAllianceBossRankCell.new()
        else
            cell = NewAllianceBossRewardCell.new()
        end
        
    end
    if self.tabIndex == 1 then
         cell:refreshCell(self.m_rankData[idx],idx)
    else
         cell:refreshCell(self.rankRewardConfig[idx],idx,tonumber(self.m_myScore))
    end
   
    return cell
end

function NewAllianceBossRank:cellsInRewardsTableView(tab, idx)
    local count = 0 
    if self.tabIndex == 1 and self.m_rankData then
        count = #self.m_rankData
    elseif self.tabIndex == 2 and self.rankRewardConfig then
        count = #self.rankRewardConfig
    end

    return count
end

function NewAllianceBossRank:onCloseButtonClick()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    self:closeSelf()
end

function NewAllianceBossRank:onTabClick(pSender, event)
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    local tag = pSender:getTag()
    self:changeTab(tag)
end

function NewAllianceBossRank:changeTab( index )
	if self.tabIndex==index then
		return
	end
	self.tabIndex = index

    for i = 1, 2, 1 do
        self.ui["m_tab"..i]:setEnabled(index ~= i)
    end

    -- Tab切换时销毁旧TableView（Cell类型不同，不能复用）
    self.ui.m_pTableViewNode:removeAllChildren()
    self.rewardsTableView = nil
    self:refreshView()
end

function NewAllianceBossRank:updateView(params)
    if table.isNilOrEmpty(params) then
		return
	end
    self.m_rankData = {}
    self.myRank = {}
    self.m_myScore = 0
    if params.rank then
       self.m_rankData = params.rank
    end
    if params.myRank then
        self.myRank = params.myRank
        self.m_myScore = params.myRank.score and params.myRank.score or 0
    end
    self:refreshView()
end

function NewAllianceBossRank:refreshView()
    self:createTableView()

    self.ui.m_pLabelTTF35:setString("")
    if self.tabIndex == 1 then
        if table.isNilOrEmpty( self.m_rankData) then
             self.ui.m_pLabelTTF35:setString(getLang("145036"))
        end
        self.ui.m_pRankLabel:setString(getLang("170008"))
        self.ui.m_pRewardsLabel:setString(getLang("52793254"))
       -- 
    else
         self.ui.m_pRankLabel:setString(getLang("52793254"))
        self.ui.m_pRewardsLabel:setString(getLang("52793253"))
    end

    self.ui.m_selfNode:setVisible(false)
    if self.myRank and  self.myRank.rank then
        self:selfInfo()
        self.ui.m_selfNode:setVisible(true)
    else
       
    end
    -- createTableView 内部已 reloadData，无需重复调用
end

function NewAllianceBossRank:selfInfo()
    local rankNum = self.myRank.rank
    local u_info = self.myRank.u_info
	local ret = CCLoadSprite:call("getSF", "hanshuang_icon_paiming"..(rankNum)..".png")
	if ret then
		self.ui.m_sprRank:setVisible(true)
		self.ui.m_rankLabel:setVisible(false)
		self.ui.m_sprRank:setSpriteFrame(ret)
	else
		self.ui.m_sprRank:setVisible(false)
		self.ui.m_rankLabel:setVisible(true)
		self.ui.m_rankLabel:setString(tostring(rankNum))
	end

    if self.tabIndex == 2 then
        self.ui.m_name:setPositionX(153)
        self.ui.m_damagPpoints:setPositionX(153)
        self.ui.m_sprRank:setVisible(false)
		self.ui.m_rankLabel:setVisible(false)
        self.ui.m_headNode:setPositionX(self.ui.m_rankLabel:getPositionX())
        self.ui.m_headBg:setPositionX(self.ui.m_rankLabel:getPositionX())
    else
        self.ui.m_name:setPositionX(183)
        self.ui.m_damagPpoints:setPositionX(183)
        self.ui.m_headNode:setPositionX(124)
        self.ui.m_headBg:setPositionX(124)
    end

	local head = u_info.pic or "g044"
	head = head .. ".png"
	local uid = u_info.uid
	local picVer = u_info.picVer
	local picfraId = u_info.picfraId
	-- 头像缓存：uid 相同时跳过重建
	if self._cachedSelfUid ~= uid or self._cachedSelfPicVer ~= picVer then
		self.ui.m_headNode:removeAllChildren()
		local picSpr = CCCommonUtilsForLua:call("makeUserHeadIcon", uid, head, picfraId, picVer, 70)
		self.ui.m_headNode:addChild(picSpr)
		self._cachedSelfUid = uid
		self._cachedSelfPicVer = picVer
	end

	self.ui.m_name:setString(u_info.name or "")
    self.ui.m_damagPpoints:setString(getLang("52793254"))
	self.ui.m_damageValue:setPositionX(self.ui.m_damagPpoints:getPositionX() + self.ui.m_damagPpoints:getContentSize().width+5)
	self.ui.m_damageValue:setString((CC_ITOA_2K(tonumber(self.myRank.score)) or "0"))

    
end

return NewAllianceBossRank