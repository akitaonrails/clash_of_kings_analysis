-- 集结打怪 - 兑换列表单元格
local GatherMonsterActExchangeCell = class("GatherMonsterActExchangeCell", function()
    return CCTableViewCell:new()
end)
local GatherMonsterActController = require("game.GatherMonsterAct.GatherMonsterActController").getInstance()

function GatherMonsterActExchangeCell:create()
    local cell = GatherMonsterActExchangeCell.new()
    Drequire("game.GatherMonsterAct.GatherMonsterActExchangeCell_ui"):create(cell)
    if cell:initView() == false then
        return nil
    end
    return cell	
end

function GatherMonsterActExchangeCell:initView()

    return true
end

function GatherMonsterActExchangeCell:refreshCell(info, idx)
    self.m_info = info or {}
    local targetItemId = tostring(self.m_info.itemId) 
    local count = tonumber(self.m_info.count) or 0
    local costItemId = tostring(GatherMonsterActController:getItemId())
    local curCount = GatherMonsterActController:getSummonItemCount()

    self.ui.m_itemNode2:removeAllChildren()
    if not string.isNilOrEmpty(targetItemId) then
        local t = {}
        t.type = "7"
        t.value = {}
        t.value.id = tostring(targetItemId)
        t.value.num = tostring(count)

        local node = self:createItemNode(t)
        self.ui.m_itemNode2:addChild(node)
    end

    self.ui.m_itemNode1:removeAllChildren()
    if not string.isNilOrEmpty(costItemId)  then
        local t = {}
        t.type = "7"
        t.value = {}
        t.value.id = costItemId
        t.value.num = tostring(curCount)

        local node = self:createItemNode(t, true)
        self.ui.m_itemNode1:addChild(node)
    end

    local canExchange = curCount > 0
    self.ui.m_exchangeBtn:setEnabled(canExchange)
end

function GatherMonsterActExchangeCell:createItemNode(itemData, isCost)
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
    local bg = CCLoadSprite:call("createScale9Sprite", "frame_03.png")
    bg:setAnchorPoint(cc.p(0, 0))
    bg:setContentSize(cc.size(176, 22))
    local scale = iconCellWidth / bg:getContentSize().width
    bg:setScaleX(-scale)
    bg:setPosition(cc.p(nodeSize.width, 0))
    -- bg:setFlipX(true)
    baseNode:addChild(bg)
    local numLabel = cc.Label:createWithSystemFont("", "Helvetica", 18, cc.size(0.0,0))
    numLabel:setColor(cc.c3b(254, 255, 217))
    numLabel:setPosition(cc.p(nodeSize.width-5, 2))
    numLabel:setAnchorPoint(cc.p(1, 0))
    numLabel:setTag(4)
    baseNode:addChild(numLabel)
    LibaoCommonFunc.createRewardItemInfo(itemData, iconNode, 100, nil, numLabel, nil, true)
    baseNode:setScale(0.84)
    local headBG2 = CCLoadSprite:createSprite("BG_zhuangbeiwaikuang.png")
    headBG2:setScale(1)
    headBG2:setPosition(cc.p(nodeSize.width/2, nodeSize.height/2))
    baseNode:addChild(headBG2)

    if isCost then
        if tonumber(itemData.value.num) == 0 then
            numLabel:setColor(cc.c3b(254, 255, 217))
            numLabel:setString("/1")

            local numLabel2 = cc.Label:createWithSystemFont(tostring(itemData.value.num), "Helvetica", 18, cc.size(0.0,0))
            numLabel2:setColor(cc.c3b(255, 0, 0))
            numLabel2:setPosition(numLabel:getPositionX() - numLabel:getContentSize().width - 2, 2)
            numLabel2:setAnchorPoint(cc.p(1, 0))
            baseNode:addChild(numLabel2)
        else
            numLabel:setString(tostring(itemData.value.num).."/1")
            numLabel:setColor(cc.c3b(254, 255, 217))
        end
    end
    
    return baseNode
end


function GatherMonsterActExchangeCell:onClickExchange()
    -- 点击兑换按钮
    local cmd = Drequire("game.GatherMonsterAct.GatherMonsterActCommand").createExchange(self.m_info.itemId)
    cmd:send()
    self.ui.m_exchangeBtn:setEnabled(false)
end


return GatherMonsterActExchangeCell
