-- @Author:fenghaibin 
-- @Date: 2021-11-03
-- @Description: 翻倍活动 礼包cell

local FlopGiftLibaoCell = class("FlopGiftLibaoCell", cc.TableViewCell)

function FlopGiftLibaoCell:ctor()
    utils.getExtendClass( "Template_ui" ):create(self,"FlopGiftLibaoCell.ccbi",0,nil,true,
    {'onClickGet'})

    self.payButton =  Drequire("game.LiBao.BullionPayment.NewPaymentButton"):create({rootNode = self.ui.m_pLabelPrice ,hideNodeName = "m_pLabelPrice",parent = self.ui})

    self.libalListNodeSize = self.ui.m_iconNode:getContentSize()
end

function FlopGiftLibaoCell:getMgrIns()
    if not self.m_mgrIns then
        self.m_mgrIns = require("game.activity.FlopGift.FlopGiftMgr").getInstance()
    end
    return self.m_mgrIns
end

function FlopGiftLibaoCell:refreshCell( info, idx )
    self.m_info = info
    self:refreshLibaoIcons(info)
    if info.limit ~= '-1' then
        self.ui.m_process:setString(getLang('9800232', info.buyNum, info.limit))
    end
end

function FlopGiftLibaoCell:createIcons(rwdData, rootNode, nodeOriSize)
	local iconWidth = 75
	local iconCellWidth = 90
	local rewardNum = #rwdData
	local c_w = rewardNum * iconCellWidth
	local width = math.min(nodeOriSize.width,c_w)
	rootNode:removeAllChildren()
	local rwdIcons = utils.getMultiRewardNode(rwdData,{width,"icon_kuang.png",
    iconWidth,iconCellWidth,1,{cc.c3b(255, 255, 255),18} , 6})
	rootNode:setContentSize(width,nodeOriSize.height)
    rootNode:addChild(rwdIcons)
    rwdIcons:setBounceable(false)
    local allChildren = rwdIcons:getContainer():getChildren()
    for _,v in ipairs(allChildren) do
        local bg = CCLoadSprite:call("createSprite", "W_tongyongjianbian01.png")
        bg:setContentSize(cc.size(iconCellWidth, iconCellWidth / 4))
        bg:setScaleX(-1)
        bg:setAnchorPoint(ccp(1, 0))
        bg:setColor(cc.c3b(0,0,0))
        bg:setPosition(ccp(-iconCellWidth / 2 - 8, -iconCellWidth / 2 + 8))
        v.m_sprNode:addChild(bg)
    end
end

function FlopGiftLibaoCell:refreshLibaoIcons(data)
    local libaoId = data.exchangeId
    local itemData = LiBaoController.getInstance():getGoldExchangeItemById(libaoId)
    if table.isNilOrEmpty(itemData) then
        self.ui.m_pLabelPrice:setString(getLang('5600250'))
        self.ui.m_btnGet:setEnabled(false)

        if  self.payButton then 
            self.payButton:setString(getLang('5600250'),false)
        end 

    else
        self.exchangeData = itemData
        local newPrice = LuaController:call("getDollarString", itemData.dollar, itemData.product_id)
        -- CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnGet, newPrice)
        self.ui.m_pLabelPrice:setString(newPrice)
        if self.payButton then 
            local  bullionPrice = math.ceil(tonumber( itemData.dollar or 0))
            self.payButton:setString(bullionPrice)
        end 

        if data.limit ~= '-1' then
            self.ui.m_btnGet:setEnabled(atoi(data.limit) > atoi(data.buyNum))
        end
        local p_arr = string.splitNSep( itemData.item, "|;" )
        table.reverse(p_arr)
        local itemBlingNum = 0
        if itemData.para3 then 
            itemBlingNum = tonumber(itemData.para3) 
        end
        local itemsData = {}
        for k,v in ipairs(p_arr) do
            local isItemBling = false
            if itemBlingNum and k <= itemBlingNum then 
                isItemBling = true
            end
            local data = {
                type = v[3] or "7",
                value = {
                    id = v[1],
                    num = v[2] or "1"
                }
            }
            table.insert(itemsData,data)
        end
        self:createIcons(itemsData, self.ui.m_iconNode, self.libalListNodeSize)
    end
end

function FlopGiftLibaoCell:onClickGet()
    if not table.isNilOrEmpty(self.exchangeData) then
        LiBaoController.getInstance():callPayment(self.exchangeData.id)
    end
end


return FlopGiftLibaoCell