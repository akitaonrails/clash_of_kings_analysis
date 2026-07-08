
local FactionKingdomDeclareView = class('FactionKingdomDeclareView', cc.Layer)
local TableViewSmoker = Drequire("Editor.TableViewSmoker")

local NUM_CELLS = 5
local CELL_WIDTH = 120
local CELL_HEIGHT = 150
function FactionKingdomDeclareView:create(dataInfo, viewSize)
    local view = FactionKingdomDeclareView.new(viewSize)
    if view:initView(dataInfo) then
        return view
    end
end

function FactionKingdomDeclareView:ctor(viewSize)
    utils.getExtendClass( "Template_ui" ):create(self,"FactionKingdomDeclareView.ccbi", 0, viewSize,true,{
		}
	)
end

function FactionKingdomDeclareView:initView(dataInfo)
    self.m_ctrl = require("game.NewWorld.FactionController").getInstance()
    gNotifierCenter:listen(self.m_ctrl.m_refreshDeclareInfoKey, self.refreshView, self)
    self:initTableView()
    self:refreshView()
    return true
end

function FactionKingdomDeclareView:refreshView()
    self.m_data = self.m_ctrl:getFactionKingdomInfoData()
    local function _callBack(info)
        self:cellTouchFunc(info)
    end
    local matchLeaderObj = self.m_data.matchLeaderObj
    local fightMax = matchLeaderObj.fightMax
    self.ui.m_declareNumLbl:setString(getLang("671991")..fightMax)
    fightMax = tonumber(fightMax)
    if fightMax > 0 then
        self.m_cellData = {}
        for i = 1, fightMax do
            local tbl = {
                index = i,
                info = matchLeaderObj.fightInfoArr[i],
                callBack = _callBack,
            }
            table.insert(self.m_cellData, tbl)
        end
        local offset = self.m_infoList:getContentOffset()
        self.m_infoList:reloadData()
        if not self.m_hadInit then
            self.m_hadInit = true
        else
            self.m_infoList:setContentOffset(offset)
        end
    end
end

function FactionKingdomDeclareView:onEnter( ... )
end

function FactionKingdomDeclareView:onExit( ... )
end

function FactionKingdomDeclareView:onCleanup()
	gNotifierCenter:ignoreScope(self)
end

function FactionKingdomDeclareView:cellTouchFunc(info)
    local view = Drequire("game.NewWorld.kingdomInfo.FactionKingdomDeclareSelectView"):create(self.m_data)
    PopupViewController:addPopupView(view)
end

function FactionKingdomDeclareView:initTableView( )
	local delegate = {}
    delegate.gridAtIndex = function(tab, idx) return self:gridAtIndex(tab, idx) end
    delegate.numberOfCellsInTableView = function(tab) return self:numberOfCellsInTableView(tab) end
    delegate.numberOfGridsInCell = function(tab) return self:numberOfGridsInCell(tab) end
    delegate.gridSizeForTable = function(tab, idx) return self:gridSizeForTable(tab, idx) end

    self.ui.m_listNode:removeAllChildren()
    local size = self.ui.m_listNode:getContentSize()
    self.m_infoList = Drequire("game.utility.TableViewMultiCol").new(size)
    self.m_infoList:setDelegate(delegate)
    self.m_infoList:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
    self.m_infoList:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
    self.ui.m_listNode:addChild(self.m_infoList)
end

function FactionKingdomDeclareView:gridAtIndex(tab, idx)
    if table.isNilOrEmpty(self.m_cellData) then
        return
    end
    local luaIdx = idx + 1
    if luaIdx > #self.m_cellData then return end

    local cell = tab:dequeueGrid()
    if not cell then 
        cell = Drequire("game.NewWorld.kingdomInfo.FactionKingdomKingCell"):create() 
    end
    cell:refreshCell(self.m_cellData[luaIdx], idx)
    return cell
end

function FactionKingdomDeclareView:numberOfCellsInTableView()
    return self.m_cellData and math.ceil(#self.m_cellData / NUM_CELLS) or 1
end

function FactionKingdomDeclareView:numberOfGridsInCell()
    return NUM_CELLS
end

function FactionKingdomDeclareView:gridSizeForTable(tab, idx)
    return CELL_WIDTH, CELL_HEIGHT
end

return FactionKingdomDeclareView