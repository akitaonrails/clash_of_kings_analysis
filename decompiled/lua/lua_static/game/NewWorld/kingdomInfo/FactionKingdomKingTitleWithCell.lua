local FactionCtrIns = require("game.NewWorld.FactionController").getInstance()
local FactionKingdomKingTitleWithCell = class('FactionKingdomKingTitleWithCell', cc.Layer)

function FactionKingdomKingTitleWithCell:create(dataInfo, param)
    local view = FactionKingdomKingTitleWithCell.new()
    if view:initView(dataInfo, param) then
        return view
    end
end

function FactionKingdomKingTitleWithCell:ctor()
    utils.getExtendClass( "Template_ui" ):create(self,"FactionKingdomKingTitleWithCell.ccbi", 0, nil,true,{
		}
	)
end

function FactionKingdomKingTitleWithCell:initView(dataInfo, param)
    registerTouchHandler(self)
    self:setSwallowsTouches(false)
    self.m_data = dataInfo
    self.m_param = param
    local viewWidth = 640

    if param.titleName then
        self.ui.m_titleLbl:setString(param.titleName)
    else
        self.ui.m_titleLbl:setVisible(false)
        self.ui.m_titleBg:setVisible(false)
        self.ui.m_cellNode:setPositionY(0)
    end

    if param.hideCellBg then
        self.ui.m_cellBg:setVisible(false)
    end

    if param.desTxt then
        self.ui.m_txtDes:setString(param.desTxt)
    end

    local luaCell = Drequire("game.NewWorld.kingdomInfo.FactionKingdomPublicityCell")
    local kingCell = luaCell:create(1)
    local cellSize = kingCell:getContentSize()
    local cellBgSize = self.ui.m_cellBg:getContentSize()
    
    local offset = cellSize.width 
    -- local baseNode = cc.Node:create()
    local posY = -10
    local index = 1
    local startPosX = (viewWidth - 5 * cellSize.width ) / 2
    local posX = startPosX 
    local offsetY = cellSize.height
    self.cellList = {}
    for i, info in pairs(dataInfo) do
        local cell = luaCell:create(i)
        cell:refreshCell(info, i)
        cell:setPosition(ccp(posX, posY - cellSize.height))
        posX = posX + offset
        if posX > cellBgSize.width then
            posX = startPosX
            posY = posY - cellSize.height
            offsetY = 0
        else
            offsetY = cellSize.height
        end
        self.ui.m_cellNode:addChild(cell)
        self.cellList[i] = {
            cell = cell,
            index = i,
            info = info,
        }
    end

    local newHeight = 10 - posY + offsetY
    self.ui.m_cellBg:setContentSize(CCSize(cellBgSize.width, newHeight))
    newHeight = newHeight - self.ui.m_cellNode:getPositionY()
    self.ui.m_baseNode:setPositionY(newHeight)
    self:setContentSize(CCSize(viewWidth, newHeight))

    return true
end

function FactionKingdomKingTitleWithCell:onEnter( ... )
end

function FactionKingdomKingTitleWithCell:onExit( ... )
end

function FactionKingdomKingTitleWithCell:onTouchBegan(x, y)
    self.touchType = nil
    if self:isVisible(true) and touchInside(self.ui.m_cellBg, x, y) then
        for i, data in pairs(self.cellList) do
            if touchInside(data.cell, x, y) then
                self.touchType = i
                self.touchPos = ccp(x, y)
                return true
            end
        end
    end
    return false
end

function FactionKingdomKingTitleWithCell:onTouchMoved(x, y)
    if self.touchType and ccpSquareDistance(self.touchPos, ccp(x, y)) > 100 then
        self.touchType = nil
    end
end

function FactionKingdomKingTitleWithCell:onTouchEnded(x, y)
    if self.touchType then
        local data = self.cellList[self.touchType]
        if data and touchInside(data.cell, x, y) then
            self.m_param.touchFunc(data.info)
            if data.info.showPaticle and FactionCtrIns:checkShowPaticleState(true) then
                data.info.showPaticle = false
                data.cell:refreshCell(data.info, data.index)
            end
            return
        end
    end
end


return FactionKingdomKingTitleWithCell