local GatherMonsterActBoxTipNodeCell = class("GatherMonsterActBoxTipNodeCell", function()
    return cc.Node:create()
end)

function GatherMonsterActBoxTipNodeCell:create()
    local view = GatherMonsterActBoxTipNodeCell.new()
    Drequire("game.GatherMonsterAct.GatherMonsterActBoxTipNodeCell_ui"):create(view)
    return view
end

function GatherMonsterActBoxTipNodeCell:setData(data)
    local node = self:createItemNode(data)
    self.ui.m_itemNode:addChild(node)

    local name = CCCommonUtilsForLua:call("getNameById", tostring(data.value.id))
    local num = data.value.num
    self.ui.m_name:setString(name)

    self.ui.m_num:setString("x"..tostring(num))
end

function GatherMonsterActBoxTipNodeCell:createItemNode(itemData)
    local iconCellWidth = 100
    local baseNode = cc.Node:create()
    local nodeSize = cc.size(iconCellWidth, iconCellWidth)
    local itemkuang = CCLoadSprite:call("createSprite", "icon_kuang.png")
    itemkuang:setPosition(cc.p(nodeSize.width/2, nodeSize.height/2))
    baseNode:addChild(itemkuang)
    CCCommonUtilsForLua:call("setSpriteMaxSize", itemkuang, iconCellWidth, true)
    -- 物品node
    local iconNode = cc.Node:create()
    iconNode:setPosition(cc.p(nodeSize.width/2, nodeSize.height/2))
    iconNode:setTag(2)
    baseNode:addChild(iconNode)

    LibaoCommonFunc.createRewardItemInfo(itemData, iconNode, 80, nil, nil, nil, true)
    baseNode:setScale(0.84)
    local headBG2 = CCLoadSprite:createSprite("BG_zhuangbeiwaikuang.png")
    headBG2:setScale(1)
    headBG2:setPosition(cc.p(nodeSize.width/2, nodeSize.height/2))
    baseNode:addChild(headBG2)
    
    return baseNode
end


return GatherMonsterActBoxTipNodeCell