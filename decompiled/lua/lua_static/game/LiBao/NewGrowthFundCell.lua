--NewGrowthFundCell 
local NewGrowthFundCell = class("NewGrowthFundCell", function()
    return CCTableViewCell:new() 
end)
local itemCellSize = cc.size(580, 74)
local NewGrowthFundCellSize = CCSize(580, 100)
local offset = 50
function NewGrowthFundCell.getCellSize(rewardItemNum)
    local height = rewardItemNum*(itemCellSize.height) + offset + 10
    height = height + offset
    return cc.size(NewGrowthFundCell.width, height)
end

function NewGrowthFundCell:create(idx, param)
    local view = NewGrowthFundCell.new()
    utils.getExtendClass( "Template_ui" ):create(view,"NewbeeCastleRewardCell.ccbi",0,cellSize,true)
    -- view:refreshCell(param, idx)
    view:initView()
    return view
end

function NewGrowthFundCell:initView()
    self.ui.m_okBtn:setVisible(false)

    local statusLbl = cc.Label:createWithSystemFont("", "Helvetica", 24, cc.size(0.0,0))
    statusLbl:setColor(cc.c3b(245, 206, 158))
    statusLbl:setPosition(cc.p(itemCellSize.width *0.5, 25))
    statusLbl:setAnchorPoint(cc.p(0.5, 0.5))
    statusLbl:setHorizontalAlignment(cc.TEXT_ALIGNMENT_CENTER)
    self:addChild(statusLbl)
    self.m_statusLbl = statusLbl
end
function NewGrowthFundCell:refreshCell(param, idx)
    dump(param, "NewGrowthFundCell:refreshCell param is:", 10)
    --创建文字
    self.itemData = param.itemData
    self.parentNode = param.parent

    self.ui.m_lvLabel:setString(getLang("9401201", self.itemData.lv))
    local nums = #self.itemData.reward
    -- dump(self.itemData, "NewGrowthFundCell:refreshCell info is:")
    self.ui.m_infoListNode:removeAllChildren()
    for i, rewardData in pairs(self.itemData.reward) do
        local baseNode = self:createItemInfo(rewardData)
        self.ui.m_infoListNode:addChild(baseNode)
        baseNode:setTag(i)
        baseNode:setPositionY(0 - i * (itemCellSize.height))
    end
    local allHeight = nums * (itemCellSize.height) + offset + 10

    local allSize = cc.size(NewGrowthFundCellSize.width, allHeight)
    self.ui.m_sprBG:setContentSize(allSize)
    
    allHeight = allHeight + offset
    self:setContentSize(cc.size(NewGrowthFundCellSize.width, allHeight))
    self.ui.nodeccb:setPositionY(allHeight)
    -- 682186=已领取
    -- 133088=未达成
    if param.hasBuy == false or param.curLevel < tonumber(self.itemData.lv) then
        self.m_statusLbl:setString(getLang("133088"))
    else
        self.m_statusLbl:setString(getLang("682186"))
    end
end

function NewGrowthFundCell:createItemInfo(itemData)
    local baseNode = cc.Node:create()
    baseNode:setContentSize(itemCellSize)
    local startX = 50
    local halfItemSizeWidth = 30
    local halfHeight = itemCellSize.height*0.5

    -- 底框
    local itemkuang = CCLoadSprite:call("createSprite", "new_title_bg.png")
    baseNode:addChild(itemkuang)
    itemkuang:setPosition(cc.p(itemCellSize.width*0.5, halfHeight))
    itemkuang:setScaleX(1.8)
    itemkuang:setScaleY(0.8)

    local kuangSize = 68
    -- 物品框
    local itemkuang = CCLoadSprite:call("createSprite", "icon_kuang.png")
    baseNode:addChild(itemkuang)
    itemkuang:setPosition(cc.p(startX, halfHeight))
    CCCommonUtilsForLua:call("setSpriteMaxSize", itemkuang, kuangSize, true)
    -- 物品node
    local iconNode = cc.Node:create()
    baseNode:addChild(iconNode)
    iconNode:setPosition(cc.p(startX, halfHeight))

    local nameLabel = cc.Label:createWithSystemFont("", "Helvetica", 18, cc.size(0.0,0))
    nameLabel:setColor(cc.c3b(245, 206, 158))
    nameLabel:setPosition(cc.p(itemCellSize.width*0.5, halfHeight))
    nameLabel:setAnchorPoint(cc.p(0.5, 0.5))
    nameLabel:setDimensions(350, 0)
    baseNode:addChild(nameLabel)

    local numLabel = cc.Label:createWithSystemFont("", "Helvetica", 18, cc.size(0.0,0))
    numLabel:setColor(cc.c3b(245, 206, 158))
    numLabel:setPosition(cc.p(itemCellSize.width - startX, halfHeight))
    numLabel:setAnchorPoint(cc.p(0.5, 0.5))
    numLabel:setHorizontalAlignment(cc.TEXT_ALIGNMENT_CENTER)
    -- numLabel:setDimensions(350, 50)
    baseNode:addChild(numLabel)
    
    LibaoCommonFunc.createRewardItemTouchNode({
        reward = itemData,
        iconNode = iconNode,
        iconSize = 60,
        nameLabel = nameLabel,
        numLabel = numLabel,
        touchParentNode = self.parentNode,
        touchIcon = baseNode
    })
    return baseNode
end

return NewGrowthFundCell