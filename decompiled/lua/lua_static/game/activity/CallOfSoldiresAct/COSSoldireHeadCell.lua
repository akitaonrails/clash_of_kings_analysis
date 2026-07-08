local COSSoldireHeadCell = class("COSSoldireHeadCell",function()
    return cc.Layer:create()
end)

COSSoldireHeadCell.__index = COSSoldireHeadCell

function COSSoldireHeadCell:create(info)
    local cell  = COSSoldireHeadCell.new()
    Drequire("game.activity.CallOfSoldiresAct.COSSoldireHeadCell_ui"):create(cell)
    if cell:initCell(info) then
        return cell
    end
end

function COSSoldireHeadCell:initCell(info)
    self.ui.m_armyNode1:setVisible(false)
    self.ui.m_armyNode2:setVisible(false)
    for index, data in pairs(info) do
        self.ui["m_headNode"..index]:removeAllChildren()
        self.ui["m_armyNode"..index]:setVisible(true)
        local id = data.armyId
        local num = data.free
        local name  = CCCommonUtilsForLua:getPropByIdGroup("arms",id, "name")
        self.ui["m_name"..index]:setString(getLang(name))
        self.ui["m_num"..index]:setString(CC_CMDITOAL(num))
        local picName = ArmyController:call("getArmyIconById", id)
        local headIcon = CCLoadSprite:call("createSprite", picName)
        CCCommonUtilsForLua:setSpriteMaxSize(headIcon, 115, true)
        self.ui["m_headNode"..index]:addChild(headIcon)
    end    
    return true
end


return COSSoldireHeadCell