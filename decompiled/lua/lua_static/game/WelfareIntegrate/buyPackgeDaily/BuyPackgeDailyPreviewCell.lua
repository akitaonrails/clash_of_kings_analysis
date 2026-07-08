-- @Author:fenghaibin 
-- @Date: 2019-12-25
-- @Description: 日进斗金奖励预览cell

local BuyPackgeDailyPreviewCell = class("BuyPackgeDailyPreviewCell",
    function()
        return cc.Layer:create()
    end
)
BuyPackgeDailyPreviewCell.__index = BuyPackgeDailyPreviewCell

local iconCellWidth = 80
local lineNums = 5
local LibaoCommonFunc = Drequire("game.LiBao.LibaoCommonFunc")
local dialogTbl =   {
                        ["0"] = "9461275",  -- 9461275=第一斗金
                        ["1"] = "9461276",  -- 9461276=第二斗金
                        ["2"] = "9461277",  -- 9461277=第三斗金
                        ["3"] = "9461278",  -- 9461278=第四斗金
                        ["4"] = "9461279",  -- 9461279=第五斗金
                    }

function BuyPackgeDailyPreviewCell:create(idx, viewSize)
    local ret = BuyPackgeDailyPreviewCell.new()
    Drequire("game.WelfareIntegrate.buyPackgeDaily.BuyPackgeDailyPreviewCell_ui"):create(ret,0,viewSize)
    ret.viewSize = viewSize
    ret:initSize()
    ret:initOffset()
    return ret
end

function BuyPackgeDailyPreviewCell:refreshCell(info , idx)
    self.info = info
    -- 奖励物品
    local itemData = LiBaoController.getInstance():getGoldExchangeItemById(self.info.exchangeId)
    -- utils.dump( itemData, "BuyPackgeDailyPreviewCell:refreshCell" )
    self.ui.m_iconNode:removeAllChildren()
    if not table.isNilOrEmpty( itemData ) then
        local p_arr = string.splitNSep( itemData.item, "|;" )
        local itemBlingNum = 0
        if itemData.para3 then 
            itemBlingNum = tonumber(itemData.para3) 
        end
        local rewardData = {}
        for k,v in ipairs(p_arr) do
            local isItemBling = false
            if k <= itemBlingNum then 
                isItemBling = true
            end
            local data = {
                            type = v[3] and tonumber(v[3]) or 0,
                            itemId = tostring(v[1]),
                            num = tostring(v[2]),
                            isBling = isItemBling
                         }
            table.insert(rewardData,data)
        end
        
        local rewardNum = #rewardData
        local cellOffset = 20
        for i, reward in pairs(rewardData) do
            local itemNode = self:createItemNode(reward)
            local x = iconCellWidth * 0.5 + (i-1) % lineNums * (iconCellWidth + cellOffset)
            local y = self.itemNodeSize.height * 0.5 - math.floor((i - 1)/lineNums) * (iconCellWidth + cellOffset)
            itemNode:setPosition(cc.p(x, y))
            self.ui.m_iconNode:addChild(itemNode)
        end

        if self.ui.m_priceNode and self.ui.m_priceLabel then
            local newPrice = LuaController:call("getDollarString", itemData.dollar, itemData.product_id)  -- 支付价格
            self.ui.m_priceNode:setVisible(true)
            self.ui.m_priceLabel:setVisible(true)
            self.ui.m_priceLabel:setString(newPrice)
        end
    end

    self.ui.m_LvPreviewDes:setString(getLang(dialogTbl[self.info.level]))
end

function BuyPackgeDailyPreviewCell:createItemNode(reward)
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
    numLabel:setColor(cc.c3b(254, 255, 217))
    numLabel:setPosition(cc.p(iconCellWidth*0.5 - 5, 14 - iconCellWidth*0.5))
    numLabel:setAnchorPoint(cc.p(1, 0.5))
    baseNode:addChild(numLabel)
    LibaoCommonFunc.createItemInfoShow(reward, iconNode, iconCellWidth-10, nil, numLabel, nil, true)

    return baseNode
end

function BuyPackgeDailyPreviewCell:initSize()
    self.ui.m_bg1:setContentSize( self.viewSize )
    self.ui.m_rootNode:setPositionY( self.viewSize.height )
end

function BuyPackgeDailyPreviewCell:initOffset()
    self.itemNodeSize = self.ui.m_iconNode:getContentSize()
end

return BuyPackgeDailyPreviewCell