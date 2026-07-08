-- 通用排行奖励
local CommonRankRewardView = class("CommonRankRewardView", PopupBaseView)
local CommonRankRewardCell = class("CommonRankRewardCell", cc.TableViewCell)

function CommonRankRewardView:create(params) 
    local view = CommonRankRewardView.new()
    utils.getExtendClass( "Template_ui" ):create(view,"CommonRankRewardView.ccbi",0,nil,true,{'onClickClose'})
    if view:initView(params) == false then
        return nil
    end
    return view
end

function CommonRankRewardView:initView(params)
	self.params = params
	self.m_rewardData = {}
	local title = self.params.title or getLang("350405")
	self.ui.m_titleLabel:setString(title)
	self.ui.m_lbRankTxt:setString(getLang("170008"))
	self.ui.m_lbRewardTxt:setString(getLang("102139"))
	self.ui.m_lbTip:setString(self.params.tip or getLang("101275"))
	self:refreashData()
	self:initTableView()

    registerTouchHandler(self)

    return true
end

function CommonRankRewardView:refreashData()
    local temp = {}
	local rankRewardStr = self.params and self.params.rankReward or ""
	if string.isNilOrEmpty(rankRewardStr) then
		Dprint("CommonRankRewardView:refreashData rankRewardStr is nil or empty")
		return
	end
    local rewardTemp = string.splitNSep(rankRewardStr,"|;")
    for i,v in ipairs(rewardTemp) do
        local info = {index = i,rankStr = v[1],rewardId = v[2]}
        temp[i] = info
    end
	self.m_rewardData = temp
end

function CommonRankRewardView:initTableView()
    if not self.m_tableView then 
        self.m_tableView = cc.TableView:create(self.ui.m_listNode1:getContentSize())
        self.m_tableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
        self.m_tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
        self.m_tableView:setDelegate()
        self.m_tableView:registerScriptHandler(function(tab, idx) return self:cellSizeForTable(tab, idx) end, cc.TABLECELL_SIZE_FOR_INDEX)
        self.m_tableView:registerScriptHandler(function(tab, idx) return self:tableCellAtIndex(tab, idx) end, cc.TABLECELL_SIZE_AT_INDEX)
        self.m_tableView:registerScriptHandler(function(tab) return self:numberOfCellsInTableView(tab) end, cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
        self.ui.m_listNode1:addChild(self.m_tableView)
    end 
	self.m_tableView:reloadData()
end 

function CommonRankRewardView:cellSizeForTable(tab, idx)
    return 546,83
end 

function CommonRankRewardView:tableCellAtIndex(tab, idx)
	if idx >= #self.m_rewardData then return end
    local luaIndex  = idx +1 
	local itemData =  self.m_rewardData[luaIndex]
	local cell = tab:dequeueCell()
	if not cell then
		cell = CommonRankRewardCell:create()
	end
	cell:refreshCell(luaIndex,itemData)
	return cell
end 

function CommonRankRewardView:numberOfCellsInTableView()
    return #self.m_rewardData
end 

function CommonRankRewardView:onTouchBegan(x, y)
    if not isTouchInside(self.ui.m_touchNode,x,y) then
        return true
    end
    return false
end

function CommonRankRewardView:onTouchMoved(x, y)
end

function CommonRankRewardView:onTouchEnded(x, y)
    if not isTouchInside(self.ui.m_touchNode,x,y) then
        self:call("closeSelf")
    end
end

function CommonRankRewardView:onClickClose()
	self:call("closeSelf")
end

----------------------------------------------------------------
function CommonRankRewardCell:create()
    local view = CommonRankRewardCell:new()
	utils.getExtendClass( "Template_ui" ):create(view,"CommonRankRewardCell.ccbi",0,nil,true,nil)
	if view:init() then
		return  view
	end 
	return nil 
end  

function CommonRankRewardCell:init()
	return true 
end 

function CommonRankRewardCell:refreshCell( idx,info )
    self.m_data = info
    self.m_index = idx
    local key = 0
    local str = ""
    if not string.isNilOrEmpty(info.rankStr) then
        local keyTmp = string.split(info.rankStr, "-")
        key = keyTmp and atoi(keyTmp[1]) or 0
        if key > 3 then 
            str = info.rankStr
            if #keyTmp == 2 and keyTmp[1] == keyTmp[2] then 
                str = keyTmp[1]
            end
        end
    end
    local rankNum = atoi(info.index)
    for i=1,3 do
        self.ui["m_numspr"..i]:setVisible(rankNum == i and key == i)
    end
    self.ui.m_numText:setString(str)

    self.rewardId = info.rewardId
    self:checkRewardId()
end

function CommonRankRewardCell:checkRewardId()
    local reward = GlobalData:call("getCachedRewardData", tostring(self.rewardId))
    if reward == nil then
        GlobalData:call("requestRewardData", self.rewardId)

        local function onGetRewardDetailBack(ref)
            local rewardId = ""
            if ref then rewardId = ref:getCString() end
            if self.rewardId and self.rewardId == rewardId then
                CCSafeNotificationCenter:unregisterScriptObserver(self, "MSG_GET_REWARD_DETAIL_BACK")
                local reward = GlobalData:call("getCachedRewardData", tostring(self.rewardId))
                local rwdData = arrayToLuaTable(reward)
                self:refreshRewardView(rwdData)
            end
        end
    
        local handler = self:registerHandler(onGetRewardDetailBack)
        CCSafeNotificationCenter:registerScriptObserver(self, handler, "MSG_GET_REWARD_DETAIL_BACK")
	else
        local rwdData = arrayToLuaTable(reward)
        self:refreshRewardView(rwdData)
    end
end

function CommonRankRewardCell:refreshRewardView(rwdData)
    self.m_rewards = {}
    for k, v in pairs(rwdData) do
        self.m_rewards[#self.m_rewards + 1] = v
    end	
    self.ui.m_iconNode:removeAllChildren()
    local width = self.ui.m_iconNode:getContentSize().width
    local tn = utils.getMultiRewardNode(self.m_rewards,{width,"icon_kuang.png",
    80,75,0.68,{cc.c3b(255, 255, 255),18},-5})
    self.ui.m_iconNode:addChild(tn)
end
----------------------------------------------------------------

return CommonRankRewardView