-- 奖励预览
local Anniversary11BoxInfoView = class("Anniversary11BoxInfoView", PopupBaseView)
local Anniversary11BoxInfoCell = class("Anniversary11BoxInfoCell", cc.TableViewCell)
local LibaoCommonFunc = Drequire("game.LiBao.LibaoCommonFunc")

function Anniversary11BoxInfoView:create(params) 
    local view = Anniversary11BoxInfoView.new()
    Drequire("game.anniversary11.Anniversary11BoxInfoView_ui"):create(view, 0)
    if view:initView(params) == false then
        return nil
    end
    return view
end

function Anniversary11BoxInfoView:initView(params)
	self.ui.m_titleTTF:setString(getLang("52512566"))
	self.ui.m_msgLabel:setString(getLang("4249115"))
	self.reward = {}
	self:initTableView()

	self.rewardId = params.rewardId
    self:checkRewardId()
	return true
end

function Anniversary11BoxInfoView:initTableView()
    if not self.m_tableView then 
        self.m_tableView = cc.TableView:create(self.ui.m_listNode:getContentSize())
        self.m_tableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
        self.m_tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
        self.m_tableView:setDelegate()
        self.m_tableView:registerScriptHandler(function(tab, idx) return self:cellSizeForTable(tab, idx) end, cc.TABLECELL_SIZE_FOR_INDEX)
        self.m_tableView:registerScriptHandler(function(tab, idx) return self:tableCellAtIndex(tab, idx) end, cc.TABLECELL_SIZE_AT_INDEX)
        self.m_tableView:registerScriptHandler(function(tab) return self:numberOfCellsInTableView(tab) end, cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
        self.ui.m_listNode:addChild(self.m_tableView)
    end 
	self.m_tableView:reloadData()
end 

function Anniversary11BoxInfoView:checkRewardId()
    local reward = GlobalData:call("getCachedRewardData", tostring(self.rewardId))
    if reward == nil then
        GlobalData:call("requestRewardData", self.rewardId)

        local function onGetRewardDetailBack(ref)
            local rewardId = ""
            if ref then rewardId = ref:getCString() end
            if self.rewardId and self.rewardId == rewardId then
                CCSafeNotificationCenter:unregisterScriptObserver(self, "MSG_GET_REWARD_DETAIL_BACK")
                local reward = GlobalData:call("getCachedRewardData", tostring(self.rewardId))
                self.reward = arrayToLuaTable(reward)
        		self.m_tableView:reloadData()
            end
        end
    
        local handler = self:registerHandler(onGetRewardDetailBack)
        CCSafeNotificationCenter:registerScriptObserver(self, handler, "MSG_GET_REWARD_DETAIL_BACK")
	else
        self.reward = arrayToLuaTable(reward)
        self.m_tableView:reloadData()
    end
end

function Anniversary11BoxInfoView:cellSizeForTable(tab, idx)
    return 640,80
end 

function Anniversary11BoxInfoView:tableCellAtIndex(tab, idx)
	if idx >= #self.reward then return end
    local luaIndex = idx +1 
	local itemData = self.reward[luaIndex]
	local cell = tab:dequeueCell()
	if not cell then
		cell = Anniversary11BoxInfoCell:create()
	end
	cell:refreshCell(luaIndex,itemData)
	return cell
end 

function Anniversary11BoxInfoView:numberOfCellsInTableView()
    return #self.reward
end 

function Anniversary11BoxInfoView:onOkClick()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
	if self._callBack then
        self._callBack()
    end
    self:doCloseAction()
end

function Anniversary11BoxInfoView:doCloseAction()
	PopupViewController:call("removePopupView", self)
end

function Anniversary11BoxInfoView:onTouchBegan(x, y)
	self.m_touchPoint = ccp(x, y)
	return true
end

function Anniversary11BoxInfoView:onTouchEnded(x, y)
	if ( (not isTouchInside(self.m_touchNode, x, y)) and (ccpDistance(ccp(x, y), self.m_touchPoint) < 20) ) then
		self:doCloseAction()
	end
end

function Anniversary11BoxInfoView:onCloseButtonClick()
	SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
	self:doCloseAction()
end

----------------------------------------------------------------
function Anniversary11BoxInfoCell:create()
    local view = Anniversary11BoxInfoCell:new()
	utils.getExtendClass( "Template_ui" ):create(view,"Anniversary11BoxInfoCell.ccbi",0,nil,true,{})
	if view:init() then
		return view
	end 
	return nil 
end  

function Anniversary11BoxInfoCell:init()
	return true 
end 

function Anniversary11BoxInfoCell:refreshCell(idx,info)
    self.m_index = idx
	self.ui.m_infoTTF:setString("")
	self.ui.m_numTTF:setString("")
	LibaoCommonFunc.createRewardItemInfo(info, self.ui.m_iconSpNode, 57, self.ui.m_infoTTF, self.ui.m_numTTF)
end 
----------------------------------------------------------------

return Anniversary11BoxInfoView