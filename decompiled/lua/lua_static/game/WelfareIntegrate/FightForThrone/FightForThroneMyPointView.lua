local FightForThroneMyPointView = class("FightForThroneMyPointView", function ( )
    return PopupBaseView:create()
end)
local FightForThroneMyPointCell = class("FightForThroneMyPointCell", cc.TableViewCell)

function FightForThroneMyPointView:create() 
    local view = FightForThroneMyPointView.new()
    utils.getExtendClass( "Template_ui" ):create(view,"FightForThroneMyPointView.ccbi",0,nil,true,{'onClickClose'})
    if view:initView() == false then
        return nil
    end
    return view
end

function FightForThroneMyPointView:initView()
    self.ctrl = require("game.WelfareIntegrate.FightForThrone.FightForThroneController").getInstance()
    self.m_info = self.ctrl:getInfo()
    local scoreDetail = self.m_info.scoreDetail or {}
    if table.isNilOrEmpty(scoreDetail) then
        return false
    end
    local myPoint = atoi(scoreDetail.totalScore)
    registerTouchHandler(self)
    self.ui.m_titleLabel:setString(getLang("52793437"))
    self.ui.m_lbPointTxt:setString(getLang("52793428"))
    self.ui.m_lbPoint:setString(myPoint)
    local txtSizeW = self.ui.m_lbPointTxt:getContentSize().width
    local lbWidth = self.ui.m_lbPoint:getContentSize().width
    local totalWidth = txtSizeW + 10 + lbWidth
    self.ui.m_lbPoint:setPositionX(totalWidth*0.5)
    self.ui.m_lbPointTxt:setPositionX(-totalWidth*0.5)

    self.ui.m_lbDescTitle:setString(getLang("52793432"))
    self.ui.m_lbDesc:setString(getLang("52793433", atoi(scoreDetail.getDamageScoreMax)))
    self.showData = {
        {desc=getLang("52793429"), point=atoi(scoreDetail.killScore)},
        {desc=getLang("52793430"), point=atoi(scoreDetail.occupyScore)},
        {desc=getLang("52793431"), point=atoi(scoreDetail.damageScore)}
    }
    self:initTableView()
    return true
end

function FightForThroneMyPointView:initTableView()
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

function FightForThroneMyPointView:cellSizeForTable(tab, idx)
    return 540,80
end 

function FightForThroneMyPointView:tableCellAtIndex(tab, idx)
	if idx >= #self.showData then return end
    local luaIndex  = idx +1 
	local itemData =  self.showData[luaIndex]
	local cell = tab:dequeueCell()
	if not cell then
		cell = FightForThroneMyPointCell:create()
	end
	cell:refreshCell(luaIndex,itemData)
	return cell
end 

function FightForThroneMyPointView:numberOfCellsInTableView()
    return #self.showData
end 

function FightForThroneMyPointView:onTouchBegan(x, y)
    if not isTouchInside(self.ui.m_touchNode,x,y) then
        return true
    end
    return false
end

function FightForThroneMyPointView:onTouchMoved(x, y)
end

function FightForThroneMyPointView:onTouchEnded(x, y)
    if not isTouchInside(self.ui.m_touchNode,x,y) then
        self:onClickClose()
    end
end

function FightForThroneMyPointView:onClickClose()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    self:call("closeSelf")
end

function FightForThroneMyPointView:onEnter()
end

function FightForThroneMyPointView:onExit()
end

----------------------------------------------------------------
function FightForThroneMyPointCell:create()
    local view = FightForThroneMyPointCell:new()
	utils.getExtendClass( "Template_ui" ):create(view,"FightForThroneMyPointCell.ccbi",0,nil,true,nil)
	if view:init() then
		return  view
	end 
	return nil 
end  

function FightForThroneMyPointCell:init()
	return true 
end 

function FightForThroneMyPointCell:refreshCell( idx,info )
    self.m_data = info
    self.ui.m_lbDesc:setString(info.desc)
    self.ui.m_lbPoint:setString(info.point or "0")
end
----------------------------------------------------------------

return FightForThroneMyPointView