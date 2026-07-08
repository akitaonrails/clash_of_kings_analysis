local ResExchangeResCell = class("ResExchangeResCell",
    function()
        return cc.Layer:create()
    end
)
ResExchangeResCell.__index = ResExchangeResCell
local LibaoCommonFunc = Drequire("game.LiBao.LibaoCommonFunc")
local cellWidth = 640
local cellHeight = 150
local iconCellWidth = 84
local lineNums = 5
function ResExchangeResCell:create(idx)
    local ret = ResExchangeResCell.new()
    Drequire("game.activity.ResExchangeRes.ResExchangeResCell_ui"):create(ret)
    ret:initOffset()
    return ret
end

function ResExchangeResCell:refreshCell(info , idx)
	dump(info, "ResExchangeResCell:refreshCell is: ", 10)
    self.m_info = info
    local data = info.data
    if data.type == 1 then
        local nums = string.format("%.0f", data.stageValue/3600)
        self.ui.m_nameLabel:setString(getLang("9440182", nums, data.itemName))
    else
        self.ui.m_nameLabel:setString(getLang("9440183", data.stageValue, data.itemName))
    end
    -- self.ui.m_nameLabel:setString("@王巍逸 这个是写，第"..data.type.."类型，当前分数"..data.sumNum)

    local rewardNum = #data.rwdData
    local offset = math.floor((rewardNum -1)/lineNums) * iconCellWidth
    self.ui.m_bg1:setContentSize(cc.size(self.bg1Size.width, self.bg1Size.height + offset))
    self.ui.m_bg2:setContentSize(cc.size(self.bg2Size.width, self.bg2Size.height + offset))
    self.ui.m_nameLabel:setPositionY(self.namePosY + offset)

    -- 奖励物品
    self.ui.m_iconNode:removeAllChildren()
    local cellOffset = 0
    for i, reward in pairs(data.rwdData) do
        local itemNode = self:createItemNode(reward)
        local x = iconCellWidth * 0.5 + (i-1) % lineNums * (iconCellWidth + cellOffset)
        local y = self.itemNodeSize.height * 0.5 + offset - math.floor((i - 1)/lineNums) * (iconCellWidth + cellOffset)
        itemNode:setPosition(cc.p(x, y))
        self.ui.m_iconNode:addChild(itemNode)
    end
    self.ui.m_Button1:setVisible(false)

    if data.getAward == 0 then
        -- 不可领取          
        CCCommonUtilsForLua:setButtonTitle(self.ui.m_Button2, getLang("138029"))
        self.ui.m_Button2:setEnabled(false)
    elseif data.getAward == 1 then
        -- 可领取
        self.ui.m_Button2:setEnabled(true)
        CCCommonUtilsForLua:setButtonTitle(self.ui.m_Button2, getLang("138029"))
    elseif data.getAward == 2 then
        -- 已领取
        self.ui.m_Button2:setEnabled(false)
        CCCommonUtilsForLua:setButtonTitle(self.ui.m_Button2, getLang("140238"))      
    end
end

function ResExchangeResCell:createItemNode(reward)
    local baseNode = cc.Node:create()

    local itemkuang = CCLoadSprite:call("createSprite", "icon_kuang.png")
    baseNode:addChild(itemkuang)
    CCCommonUtilsForLua:call("setSpriteMaxSize", itemkuang, iconCellWidth, true)

    -- 物品node
    local iconNode = cc.Node:create()
    baseNode:addChild(iconNode)

    local bg = CCLoadSprite:call("createScale9Sprite", "technology_11.png")
    bg:setContentSize(cc.size(100, 24))
    bg:setPositionY(14-iconCellWidth*0.5)
    baseNode:addChild(bg)

    local numLabel = cc.Label:createWithSystemFont("", "Helvetica", 18, cc.size(0.0,0))
    numLabel:setColor(cc.c3b(255, 255, 255))
    numLabel:setPosition(cc.p(iconCellWidth*0.5 - 5, 14 - iconCellWidth*0.5))
    numLabel:setAnchorPoint(cc.p(1, 0.5))
    baseNode:addChild(numLabel)

    LibaoCommonFunc.createRewardItemTouchNode({
        reward = reward,
        iconNode = iconNode,
        iconSize = iconCellWidth - 10,
        numLabel = numLabel,
        -- beTouch = true,   默认可以触摸
        touchParentNode = self.m_info.parent,
        })

    return baseNode
end

function ResExchangeResCell:initOffset()
    self.bg1Size = self.ui.m_bg1:getContentSize()
    self.bg2Size = self.ui.m_bg2:getContentSize()
    self.namePosY = self.ui.m_nameLabel:getPositionY()
    self.itemNodeSize = self.ui.m_iconNode:getContentSize()
end

function ResExchangeResCell:onButton1Click()
    if self.m_info.data.type == 1 then
        -- 科研加速，跳转至科研界面
        local dict = CCDictionary:create() 
        dict:setObject(CCString:create("ScienceListView"), "name")
        LuaController:call("openPopViewInLua", dict)
    end
end

function ResExchangeResCell:onButton2Click()
    self.ui.m_Button2:setEnabled(false)
    self.m_info.getRewardFun(self.m_info.data)
end

return ResExchangeResCell



