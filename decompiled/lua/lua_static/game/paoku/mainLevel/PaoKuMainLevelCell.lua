local PaoKuMainLevelCell = class("PaoKuMainLevelCell",function() return cc.Node:create() end)

function PaoKuMainLevelCell:create()
    local cell = PaoKuMainLevelCell.new()
    Drequire("game.paoku.mainLevel.PaoKuMainLevelCell_ui"):create(cell)
    if cell:initView() == false then
        return nil
    end
    return cell	
end

function PaoKuMainLevelCell:initView()

    return true
end

function PaoKuMainLevelCell:refreshCell(info, list)
    self.m_cellData = {}
    self.m_cellPos = {}
    self.ui.m_node:removeAllChildren()
    self.m_load = false

    for index, data in ipairs(info) do
        local area = data.area

        self.m_bgName = "paoku_mainLevel_bg_"..area..".png"
        self.m_ccbiName = "PaoKuMainLevelNode_"..area..".ccbi"
        local sp = CCLoadSprite:call("loadResource", self.m_bgName)
        local ccbiName = "PaoKuMainLevelNode_"..area..".ccbi"
        local parentNode = self.ui.m_node

        if self.m_load == false then
            self.ui.m_bg:setSpriteFrame(sp)
            utils.getExtendClass("Template_ui"):create(parentNode, ccbiName,0,nil,true,nil)
            self.m_load = true
        end

        local node = parentNode.ui["m_pNode"..tostring(index)]
        local cell = Drequire("game.paoku.mainLevel.PaoKuMainLevelNodeCell"):create()
        cell:refreshData(data)
        cell:setLocalZOrder(index)
        node:addChild(cell)
        self.m_cellData[index] = cell
        local x,y = node:getPosition()
        self.m_cellPos[index] = y
        list[tonumber(data.level)] = cell
    end
end

return PaoKuMainLevelCell