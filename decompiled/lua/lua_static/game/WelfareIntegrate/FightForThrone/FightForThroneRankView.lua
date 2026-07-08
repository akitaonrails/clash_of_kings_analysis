local FightForThroneRankView = class("FightForThroneRankView", function ( )
    return PopupBaseView:create()
end)
local FightForThroneRankCell = class("FightForThroneRankCell", cc.TableViewCell)

function FightForThroneRankView:create() 
    local view = FightForThroneRankView.new()
    utils.getExtendClass( "Template_ui" ):create(view,"FightForThroneRankView.ccbi",0,nil,true,{'onClickClose','onClickTab','onClickMyPoint'})
    if view:initView() == false then
        return nil
    end
    return view
end

function FightForThroneRankView:initView()
    self.ctrl = require("game.WelfareIntegrate.FightForThrone.FightForThroneController").getInstance()
    self.curTag = -1
    registerTouchHandler(self)
    self.ui.m_titleLabel:setString(getLang("52793406"))
    self.ui.m_lbTitle1:setString(getLang("52793408"))
    self.ui.m_lbTitle2:setString(getLang("52793399"))
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_tabBtn1, getLang("52793407"))
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_tabBtn2, getLang("52793411"))

    self.showData = {}
    self:initTableView()
    self:refreshTabUI(1)
    self:refreshRankNode()
    return true
end

function FightForThroneRankView:initTableView()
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

function FightForThroneRankView:cellSizeForTable(tab, idx)
    return 540,95
end 

function FightForThroneRankView:tableCellAtIndex(tab, idx)
	if idx >= #self.showData then return end
    local luaIndex  = idx +1 
	local itemData =  self.showData[luaIndex]
	local cell = tab:dequeueCell()
	if not cell then
		cell = FightForThroneRankCell:create()
	end
	cell:refreshCell(luaIndex,itemData)
	return cell
end 

function FightForThroneRankView:numberOfCellsInTableView()
    return #self.showData
end 

function FightForThroneRankView:onTouchBegan(x, y)
    if not isTouchInside(self.ui.m_touchNode,x,y) then
        return true
    end
    return false
end

function FightForThroneRankView:onTouchMoved(x, y)
end

function FightForThroneRankView:onTouchEnded(x, y)
    if not isTouchInside(self.ui.m_touchNode,x,y) then
        self:onClickClose()
    end
end

function FightForThroneRankView:onClickTab(pSender, event)
    local tag = pSender:getTag()
    if tag == self.curTag then return end
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    self:refreshTabUI(tag)
    self.curTag = tag
end

function FightForThroneRankView:onClickMyPoint()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    local view = Drequire("game.WelfareIntegrate.FightForThrone.FightForThroneMyPointView"):create()
    PopupViewController:addPopupView(view)
end

function FightForThroneRankView:onClickClose()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    self:call("closeSelf")
end

function FightForThroneRankView:refreshTabUI(tabNum, isForce)
    if tabNum == self.curTag and not isForce then return end
    if self.curTag == -1 then
        self.curTag = tabNum
    end
    for index = 1, 2 do
        self.ui["m_tabBtn" .. index]:setEnabled(index ~= tabNum)
    end
    self.ui.m_tilteBg:setVisible(tabNum == 1)
    self.ui.m_lbTitle1:setVisible(tabNum == 1)
    self.ui.m_lbTitle2:setVisible(tabNum == 1)
    self.showData = {}
    if tabNum == 1 then
        self.showData = self.ctrl.m_rankList
    else
        self.showData = self.ctrl.m_rewardRank
    end
    local size = self.ui.m_nodeListRef:getContentSize()
    local height = tabNum == 2 and size.height or size.height-40
    self.ui.m_nodeList:setContentSize(cc.size(size.width,height))
    self.m_tableView:setViewSize(cc.size(size.width,height))
    self.m_tableView:reloadData()
end

function FightForThroneRankView:refreshRankNode()
    local info = self.ctrl:getSelfRankInfo()
    if table.isNilOrEmpty(info) then return end
    local rankStr = atoi(info.rank)
    local showRankSpr = rankStr <= 3 and rankStr > 0
    self.ui.m_rankSpr:setVisible(showRankSpr)
    self.ui.m_rank:setVisible(not showRankSpr)
    if showRankSpr then
        local pic = "Common666_hanshuang_icon_paiming"..rankStr..".png"
        local frame = cc.SpriteFrameCache:getInstance():getSpriteFrame(pic)
        if frame then
            self.ui.m_rankSpr:setSpriteFrame(frame)
        end
    end
    if rankStr <= 0 then
        rankStr = getLang("52793456")
    end
    self.ui.m_rank:setString(rankStr)
    local name = info.name or ""
    if info.abbr then
        name = string.format("[%s]%s",info.abbr, name)
    end
    self.ui.m_lbName:setString(name)
    self.ui.m_myPointTxt:setString(getLang("52793409"))
    self.ui.m_myPoint:setString(CC_CMDITOA(info.score))
    local lbTxtScoreSize = self.ui.m_myPointTxt:getContentSize()
    self.ui.m_myPoint:setPositionX(self.ui.m_myPointTxt:getPositionX() + lbTxtScoreSize.width + 5)

    local headNode = self.ui.m_headNode
    headNode:removeAllChildren()
    local head = CCCommonUtilsForLua:call("makeUserHeadIcon",info.uid, info.pic, info.picfraId, info.picVer, 55)
    headNode:addChild(head)
end

function FightForThroneRankView:refreshView()
    self:refreshTabUI(self.curTag, true)
    self:refreshRankNode()
end

function FightForThroneRankView:onEnter()
    self.ctrl:reqGetRank()
    registerScriptObserver(self, self.refreshView, 'MSG_FIGHTFORTHRONE_RANK')
end

function FightForThroneRankView:onExit()
    unregisterScriptObserver(self,  "MSG_FIGHTFORTHRONE_RANK")
end

----------------------------------------------------------------
function FightForThroneRankCell:create()
    local view = FightForThroneRankCell:new()
	utils.getExtendClass( "Template_ui" ):create(view,"FightForThroneRankCell.ccbi",0,nil,true,nil)
	if view:init() then
		return  view
	end 
	return nil 
end  

function FightForThroneRankCell:init()
	return true 
end 

function FightForThroneRankCell:refreshCell( idx,info )
    self.m_data = info
    local showType = info.rewardId and 2 or 1
    self.showType = showType
    for index = 1, 2 do
        self.ui["m_node"..index]:setVisible(index == showType)
    end
    if showType == 1 then
        self:refreshCellRank(info)
    else
        self.rewardId = info.rewardId
        self:refreshCellRankSpr(info)
        self:checkRewardId()
    end 
end

function FightForThroneRankCell:refreshCellRankSpr(info)
    local ranks = string.split(info.rank, '-')
    local rankStr = info.rank
    local rankNum =  atoi(ranks[1])
    local showRankSpr = (#ranks==1 and rankNum <= 3) or (#ranks>1 and atoi(ranks[2])<=3)
    local lbRank = self.ui["m_rank"..self.showType]
    local rankSpr = self.ui["m_rankSpr"..self.showType]
    rankSpr:setVisible(showRankSpr)
    lbRank:setVisible(not showRankSpr)
    if showRankSpr then
        local pic = "Common666_hanshuang_icon_paiming"..rankStr..".png"
        local frame = cc.SpriteFrameCache:getInstance():getSpriteFrame(pic)
        if frame then
            rankSpr:setSpriteFrame(frame)
        end
    end
    lbRank:setString(rankStr)
end

function FightForThroneRankCell:refreshCellRank(info)
    self:refreshCellRankSpr(info)
    self.ui.m_lbName:setString(string.format("[%s]%s",info.abbr, info.name))
    self.ui.m_lbPointTxt:setString(getLang("52793409"))
    self.ui.m_lbPoint:setString(CC_CMDITOA(info.score))
    local lbTxtScoreSize = self.ui.m_lbPointTxt:getContentSize()
    self.ui.m_lbPoint:setPositionX(self.ui.m_lbPointTxt:getPositionX() + lbTxtScoreSize.width + 5)

    local headNode = self.ui.m_headNode
    headNode:removeAllChildren()
    local head = CCCommonUtilsForLua:call("makeUserHeadIcon",info.uid, info.pic, info.picfraId, info.picVer, 55)
    headNode:addChild(head)
end

function FightForThroneRankCell:checkRewardId()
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

function FightForThroneRankCell:refreshRewardView(rwdData)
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

return FightForThroneRankView