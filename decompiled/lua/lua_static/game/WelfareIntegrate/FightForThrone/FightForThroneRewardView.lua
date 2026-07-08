local FightForThroneRewardView = class("FightForThroneRewardView", function ( )
    return PopupBaseView:create()
end)
local FightForThroneRewardCell = class("FightForThroneRewardCell", cc.TableViewCell)

function FightForThroneRewardView:create() 
    local view = FightForThroneRewardView.new()
    utils.getExtendClass( "Template_ui" ):create(view,"FightForThroneRewardView.ccbi",0,nil,true,{'onClickClose','onClickTab','onClickMyPoint'})
    if view:initView() == false then
        return nil
    end
    return view
end

function FightForThroneRewardView:initView()
    self.ctrl = require("game.WelfareIntegrate.FightForThrone.FightForThroneController").getInstance()
    self.curTag = -1
    registerTouchHandler(self)
    self.ui.m_titleLabel:setString(getLang("52793455"))
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_tabBtn1, getLang("52793438"))
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_tabBtn2, getLang("52793411"))

    self.showData = {}
    self:initTableView()
    self:refreshTabUI(1)
    return true
end

function FightForThroneRewardView:initTableView()
    if not self.m_tableView then 
        self.m_tableView = cc.TableView:create(self.ui.m_nodeList:getContentSize())
        self.m_tableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
        self.m_tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
        self.m_tableView:setDelegate()
        self.m_tableView:registerScriptHandler(function(tab, idx) return self:cellSizeForTable(tab, idx) end, cc.TABLECELL_SIZE_FOR_INDEX)
        self.m_tableView:registerScriptHandler(function(tab, idx) return self:tableCellAtIndex(tab, idx) end, cc.TABLECELL_SIZE_AT_INDEX)
        self.m_tableView:registerScriptHandler(function(tab) return self:numberOfCellsInTableView(tab) end, cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
        self.ui.m_nodeList:addChild(self.m_tableView)
    end 
	self.m_tableView:reloadData()
end 

function FightForThroneRewardView:cellSizeForTable(tab, idx)
    return 540,95
end 

function FightForThroneRewardView:tableCellAtIndex(tab, idx)
	if idx >= #self.showData then return end
    local luaIndex  = idx +1 
	local itemData =  self.showData[luaIndex]
	local cell = tab:dequeueCell()
	if not cell then
		cell = FightForThroneRewardCell:create()
	end
	cell:refreshCell(luaIndex,itemData)
	return cell
end 

function FightForThroneRewardView:numberOfCellsInTableView()
    return #self.showData
end 

function FightForThroneRewardView:onTouchBegan(x, y)
    if not isTouchInside(self.ui.m_touchNode,x,y) then
        return true
    end
    return false
end

function FightForThroneRewardView:onTouchMoved(x, y)
end

function FightForThroneRewardView:onTouchEnded(x, y)
    if not isTouchInside(self.ui.m_touchNode,x,y) then
        self:onClickClose()
    end
end

function FightForThroneRewardView:onClickTab(pSender, event)
    local tag = pSender:getTag()
    if tag == self.curTag then return end
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    self:refreshTabUI(tag)
    self.curTag = tag
end

function FightForThroneRewardView:onClickClose()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    self:call("closeSelf")
end

function FightForThroneRewardView:refreshTabUI(tabNum, isForce)
    if tabNum == self.curTag and not isForce then return end
    for index = 1, 2 do
        self.ui["m_tabBtn" .. index]:setEnabled(index ~= tabNum)
    end
    if tabNum == 1 then
        self.showData = self.ctrl.m_rewardPoints
    elseif tabNum == 2 then
        self.showData = self.ctrl.m_rewardRank
    end
    self.m_tableView:reloadData()
end

----------------------------------------------------------------
function FightForThroneRewardCell:create()
    local view = FightForThroneRewardCell:new()
	utils.getExtendClass( "Template_ui" ):create(view,"FightForThroneRewardCell.ccbi",0,nil,true,nil)
	if view:init() then
		return  view
	end 
	return nil 
end  

function FightForThroneRewardCell:init()
	return true 
end 

function FightForThroneRewardCell:refreshCell( idx,info )
    self.m_data = info
    local showType = info.point and 1 or 2
    self.showType = showType
    self.ui.m_rankSpr:setVisible(showType == 2)
    self.rewardId = info.rewardId
    self:checkRewardId()
    if showType == 1 then
        self.ui.m_lbDesc:setString(getLang("52793405", info.point))
    elseif showType == 2 then
        self:refreshCellRankSpr(info)
    end 
end

function FightForThroneRewardCell:refreshCellRankSpr(info)
    local ranks = string.split(info.rank, '-')
    local rankStr = info.rank
    local rankNum =  atoi(ranks[1])
    local showRankSpr = (#ranks==1 and rankNum <= 3) or (#ranks>1 and atoi(ranks[2])<=3)
    local lbRank = self.ui.m_lbDesc
    local rankSpr = self.ui.m_rankSpr
    rankSpr:setVisible(showRankSpr)
    if showRankSpr then
        local pic = "Common666_hanshuang_icon_paiming"..rankStr..".png"
        local frame = cc.SpriteFrameCache:getInstance():getSpriteFrame(pic)
        if frame then
            rankSpr:setSpriteFrame(frame)
        end
    end
    if rankNum <= 0 then
        rankStr = getLang("52793456")
    end
    rankStr = not showRankSpr and rankStr or ""
    lbRank:setString(rankStr)
end

function FightForThroneRewardCell:checkRewardId()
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

function FightForThroneRewardCell:refreshRewardView(rwdData)
    self.m_rewards = {}
    for k, v in pairs(rwdData) do
        self.m_rewards[#self.m_rewards + 1] = v
    end	
    self.ui.m_rewardNode:removeAllChildren()
    local width = self.ui.m_rewardNode:getContentSize().width
    local tn = utils.getMultiRewardNode(self.m_rewards,{width,"icon_kuang.png",
    80,83,0.8,{cc.c3b(255, 255, 255),16},0})
    self.ui.m_rewardNode:addChild(tn)
end
----------------------------------------------------------------

return FightForThroneRewardView