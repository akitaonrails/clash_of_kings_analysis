-- 国库信息node
local KingdomResNode = class("KingdomResNode", cc.Node)
local KingdomTaxRecordCell = class("KingdomTaxRecordCell", cc.TableViewCell)

local KINGDOM_RES_MSG_UPDATA = "kingdom.res.msg.updata"
local KINGDOM_TAX_MSG_UPDATA = "kingdom.tax.msg.updata"

function KingdomResNode:ctor(params)
	Drequire("game.kingrights.KingdomResNode_ui"):create(self, 0)
end

function KingdomResNode:create(params)
    local node = KingdomResNode.new(params)
	if node:initNode(params) then return node end
end

function KingdomResNode:initNode(params)
    self.ctrl = require("game.kingrights.KingRightsController").getInstance()
    CCLoadSprite:call("doResourceByCommonIndex", 7, true)

    self.params = params
    self.m_recordData = {}
	self:initTableView()

    self.ui.m_info1Label:setString(_lang("170113"))
    self.ui.m_info2Label:setString(_lang("170129"))
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_allotBtn, _lang("170111"))
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_allotRecordBtn, _lang("170112"))
    
    self:refreshNode()
    
    return true
end

function KingdomResNode:refreshNode()
    self.m_beKing = GlobalData:call("getPlayerInfo"):getProperty("officer") == KINGDOM_KING_ID
    if not self.m_beKing then
        self.ui.m_allotBtn:setVisible(false)
        self.ui.m_allotRecordBtn:setPositionX(320)
    end
    self.ui.m_woodLabel:setString(CCCommonUtilsForLua:call("getResourceNameByType",WorldResourceType.Wood))
    self.ui.m_foodLabel:setString(CCCommonUtilsForLua:call("getResourceNameByType",WorldResourceType.Food))
    self.ui.m_ironLabel:setString(CCCommonUtilsForLua:call("getResourceNameByType",WorldResourceType.Iron))
    self.ui.m_stoneLabel:setString(CCCommonUtilsForLua:call("getResourceNameByType",WorldResourceType.Stone))
    self.ctrl:reqKingdomResInfo()
    self:retData()
    self:retTaxData(true)
end

function KingdomResNode:initTableView()
    if self.params and self.params.noBottom == true then
        local size = self.ui.m_infoList2:getContentSize()
        self.ui.m_infoList:setContentSize(size)
        self.ui.node_waitInterface:setContentSize(size)
    end
    if not self.m_tableView then 
        self.m_tableView = cc.TableView:create(self.ui.m_infoList:getContentSize())
        self.m_tableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
        self.m_tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
        self.m_tableView:setDelegate()
        self.m_tableView:registerScriptHandler(function(tab, idx) return self:cellSizeForTable(tab, idx) end, cc.TABLECELL_SIZE_FOR_INDEX)
        self.m_tableView:registerScriptHandler(function(tab, idx) return self:tableCellAtIndex(tab, idx) end, cc.TABLECELL_SIZE_AT_INDEX)
        self.m_tableView:registerScriptHandler(function(tab) return self:numberOfCellsInTableView(tab) end, cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
        self.ui.m_infoList:addChild(self.m_tableView)
    end 
	self.m_tableView:reloadData()
end 

function KingdomResNode:cellSizeForTable(tab, idx)
    return 640,120
end 

function KingdomResNode:tableCellAtIndex(tab, idx)
	if idx >= #self.m_recordData then return end
    local luaIndex  = idx +1 
	local itemData =  self.m_recordData[luaIndex]
	local cell = tab:dequeueCell()
	if not cell then
		cell = KingdomTaxRecordCell:create()
	end
	cell:refreshCell(luaIndex,itemData)
	return cell
end 

function KingdomResNode:numberOfCellsInTableView()
    return #self.m_recordData
end

function KingdomResNode:retData()
    self.ui.m_woodNumLabel:setString(CC_CMDITOA(self.ctrl.m_Wood))
    self.ui.m_foodNumLabel:setString(CC_CMDITOA(self.ctrl.m_Food))
    self.ui.m_ironNumLabel:setString(CC_CMDITOA(self.ctrl.m_Iron))
    self.ui.m_stoneNumLabel:setString(CC_CMDITOA(self.ctrl.m_Stone))
    self.ui.m_silverLabel:setString(CC_CMDITOA(self.ctrl.m_SilverCoin))
end

function KingdomResNode:retTaxData(isInit)
    if self.m_waitInterface ~= nil then
        self.m_waitInterface:call("remove")
        self.m_waitInterface = nil
    end

    local taxRecordsArr = self.ctrl.m_TaxRecordsArr
    if isInit and #taxRecordsArr == 0 then
        local touchSize = self.ui.node_waitInterface:getContentSize()
        self.m_waitInterface = GameController:call("getInstance"):call("showWaitInterface1",self.ui.node_waitInterface)
        self.m_waitInterface:setPosition(ccp(0, -touchSize.height/2))
        self.ctrl:reqTaxRecords()
    end

    self.m_recordData = taxRecordsArr
    self.m_tableView:reloadData()
end

function KingdomResNode:onAllotClick()
    local dict = CCDictionary:create()
    dict:setObject(CCString:create("AllianceInviteView"), "name")
    dict:setObject(CCString:create('7'), "panelType")
    LuaController:call("openPopViewInLua", dict)
end

function KingdomResNode:onAllotRecordClick()
    if self.ctrl:getKingRightsInCurrentServerId() ~= nil and isFunOpenByKey("fight_throne_ui") then
        LuaController:flyHint("","",getLang("52793473"))
        return
    end
    local dict = CCDictionary:create()
    dict:setObject(CCString:create("KingdomAllotRecordView"), "name")
    LuaController:call("openPopViewInLua", dict)
end

function KingdomResNode:onEnter()
    registerScriptObserver(self, self.retData, KINGDOM_RES_MSG_UPDATA)
    registerScriptObserver(self, self.retTaxData, KINGDOM_TAX_MSG_UPDATA)
end

function KingdomResNode:onExit()
    unregisterScriptObserver(self,  KINGDOM_RES_MSG_UPDATA)
    unregisterScriptObserver(self,  KINGDOM_TAX_MSG_UPDATA)
end

----------------------------------------------------------------
function KingdomTaxRecordCell:create()
    local view = KingdomTaxRecordCell:new()
	utils.getExtendClass( "Template_ui" ):create(view,"KingdomTaxRecordCell.ccbi",0,nil,true,nil)
	if view:init() then
		return  view
	end 
	return nil 
end  

function KingdomTaxRecordCell:init()
	return true 
end 

function KingdomTaxRecordCell:refreshCell(idx,_info)
    self.m_index = idx
    self.m_info = _info
    self.m_uuid = _info.uid
    local timeInfo = CCCommonUtilsForLua:call("timeStampToYMD", atoi(_info.time)/1000)
    local name = _info.targetServerName or ""
    local serverId = _info.targetServerId or 0
    -- name = name .. "#" .. CC_ITOA(serverId)
    local wood = CC_CMDITOA(_info.wood)  or "0"
    local food = CC_CMDITOA(_info.food)  or "0"
    local iron = CC_CMDITOA(_info.iron)  or "0"
    local stone = CC_CMDITOA(_info.stone)  or "0"
    if _info.type == "1" then
        timeInfo = _lang_2("170114", timeInfo, name)
    else
        timeInfo = _lang_2("170115", timeInfo, name)
    end

    self.ui.m_timeLabel:setString(timeInfo)
    self.ui.m_woodLabel:setString(wood)
    self.ui.m_foodLabel:setString(food)
    self.ui.m_ironLabel:setString(iron)
    self.ui.m_stoneLabel:setString(stone)
end
----------------------------------------------------------------

return KingdomResNode