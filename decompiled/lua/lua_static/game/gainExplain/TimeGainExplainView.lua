-- 原始时间增益说明页
local TimeGainExplainView = class("TimeGainExplainView", function ( )
    return PopupBaseView:create()
end)
local TimeGainExplainCell = class("TimeGainExplainCell", cc.TableViewCell)
local RoleInfoAbilityInfoController = require("game.RoleInfo.RoleInfoAbilityInfoController").getInstance()

function TimeGainExplainView:create(param) 
    local view = TimeGainExplainView.new()
    utils.getExtendClass( "Template_ui" ):create(view,"TimeGainExplainView.ccbi",0,nil,true,{'onClickClose'})
    if view:initView(param) == false then
        return nil
    end
    return view
end

local groupNameList = {"102270","102276","102275","52630458","102277"}
function TimeGainExplainView:initView(param)
    CCLoadSprite:call("loadDynamicResourceByName", "ClashSettlement_face")
    self.ctrl = require("game.gainExplain.TimeGainExplainController").getInstance()
    self.m_param = param
    local groupNum = param.group
    self.groupNum = groupNum
    local data = self.ctrl:getShowGainExplainList(groupNum)
    if not data then return end

    registerTouchHandler(self)
    self.ui.m_titleLabel:setString(getLang("53167802"))
    local groupName = getLang(groupNameList[tonumber(groupNum)])
    local showDesc1 = CCCommonUtilsForLua:isFunOpenByKey("show_gain_explanation_per")
    self.ui.m_lbDesc:setVisible(showDesc1)
    local str2 = getLang("53167804",groupName)
    self.ui.m_lbDesc2:setString(str2)
    if not showDesc1 then
        local posY = self.ui.m_lbDesc:getPositionY()
        self.ui.m_lbDesc2:setPositionY(posY)
        local size = self.ui.m_nodeList:getContentSize()
        self.ui.m_nodeList:setContentSize(cc.size(size.width,size.height+30))
    else
        local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
        RoleInfoAbilityInfoController:getAllData(playerInfo)
        self:refreshRoleInfo()
    end
    
    self.showData = data or {}
    self:initTableView()
    return true
end

function TimeGainExplainView:initTableView()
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

function TimeGainExplainView:cellSizeForTable(tab, idx)
    return 560,86
end 

function TimeGainExplainView:tableCellAtIndex(tab, idx)
	if idx >= #self.showData then return end
    local luaIndex  = idx +1 
	local itemData =  self.showData[luaIndex]
	local cell = tab:dequeueCell()
	if not cell then
		cell = TimeGainExplainCell:create()
	end
	cell:refreshCell(luaIndex,itemData)
	return cell
end 

function TimeGainExplainView:numberOfCellsInTableView()
    return #self.showData
end

function TimeGainExplainView:onClickClose()
    self:call("closeSelf")
end

function TimeGainExplainView:refreshRoleInfo()
    local showDesc1 = CCCommonUtilsForLua:isFunOpenByKey("show_gain_explanation_per")
    if showDesc1 then 
        local per, perStrTail = RoleInfoAbilityInfoController:getTimeGainPerByType(self.groupNum, self.m_param.armyId)
        local groupName = getLang(groupNameList[tonumber(self.groupNum)])
        local str1 = getLang("53167803",groupName, per..perStrTail)
        self.ui.m_lbDesc:setString(str1)
    end
end

function TimeGainExplainView:onTouchBegan(x, y)
    if not isTouchInside(self.ui.m_touchNode,x,y) then
        return true
    end
    return false
end

function TimeGainExplainView:onTouchMoved(x, y)
end

function TimeGainExplainView:onTouchEnded(x, y)
    if not isTouchInside(self.ui.m_touchNode,x,y) then
        self:call("closeSelf")
    end
end

function TimeGainExplainView:onEnter()
    registerScriptObserver(self, self.onClickClose, 'msg_close_TimeGainExplain')
    registerScriptObserver(self, self.refreshRoleInfo, 'RoleInfoAbilityInfo.refreshAllData')
end

function TimeGainExplainView:onExit()
    unregisterScriptObserver(self, "msg_close_TimeGainExplain")
    unregisterScriptObserver(self, "RoleInfoAbilityInfo.refreshAllData")
end

----------------------------------------------------------------
function TimeGainExplainCell:create()
    local view = TimeGainExplainCell:new()
	utils.getExtendClass( "Template_ui" ):create(view,"TimeGainExplainCell.ccbi",0,nil,true,{'onClickBtnGo'})
	if view:init() then
		return  view
	end 
	return nil 
end  

function TimeGainExplainCell:init()
    self.ctrl = require("game.gainExplain.TimeGainExplainController").getInstance()
	return true 
end 

function TimeGainExplainCell:refreshCell( idx,info )
    self.m_data = info
    self.ui.m_lbDesc:setString(getLang(info.dialog))
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_goBtn, getLang("106228"))
end

function TimeGainExplainCell:onClickBtnGo()
    if self.m_data.isJumpUI == "1" then
        CCSafeNotificationCenter:postNotification("msg_close_TimeGainExplain")
    else
        PopupViewController:call("removeAllPopupView")
    end
    CCCommonUtilsForLua.jumpToTarget(self.m_data.gotype, self.m_data.go)
end
----------------------------------------------------------------

return TimeGainExplainView