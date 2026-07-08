local Music_Sfx_click_button = "ui_confirm"
local LibaoCommonFunc = Drequire("game.LiBao.LibaoCommonFunc")
local message = "Stamp_ShopBuy_Message"

local AllStoreStampCell = class("AllStoreStampCell", function()
    return cc.Layer:create()
end)

function AllStoreStampCell:create(listNode)
    local ret = AllStoreStampCell.new(listNode)
    Drequire("game.shop.stampShop.AllStoreStampCell_ui"):create(ret, 0)
    return ret
end

function AllStoreStampCell:refreshCell(data , idx)
    self.m_info = data.m_info
    if not self.m_info then
        return
    end
    self.m_id = self.m_info.targetId
   
	self.m_index = idx
    if self.m_info and self.m_info.itemId and self.m_info.itemNum then 
        local bestItemId = self.m_info.itemId
        self.m_nowItemId = bestItemId
        self.m_nowItemNum = tonumber(self.m_info.itemNum)
        self.ui.m_picNode:removeAllChildren()
        self.ui.m_costItemNode:removeAllChildren()

        local iconType = 0
        if self:isEquipment(bestItemId) then  
            iconType = 1
        end
        -- 显示图标（带tip）
        local itemData = {
            type = iconType,
            itemId = self.m_info.itemId,
            num = self.m_nowItemNum 
        }
        LibaoCommonFunc.createDataItemTouchNode({
            itemData = itemData,
            iconNode = self.ui.m_picNode,
            iconSize = 90,
            numLabel = self.ui.m_bestName,
        })
    end
    -- 显示购买按钮的状态
    -- priceicon
    if self.m_info.currType then
        self.m_priceType = tonumber(self.m_info.currType)
        local iconStr = CCCommonUtilsForLua:call("getIcon", tostring(self.m_info.currId))
        self.m_priceIcon = iconStr
        local pic = CCLoadSprite:call("createSprite", iconStr)
        if (pic ~= nil) then
            CCCommonUtilsForLua:call("setSpriteMaxSize", pic, 35, true)
            self.ui.m_costItemNode:addChild(pic)
        end
    end
    -- price
    if self.m_info.price then
        self.m_singlePrice = tonumber(self.m_info.price)
        self.ui.m_bestNowPrice:setString(CC_ITOA_K(tonumber(self.m_info.price)))
    end
end

function AllStoreStampCell:isEquipment( itemId )
    local name = CCCommonUtilsForLua:call("getPropByIdGroup", "equipment", itemId, "name")
    if name and name ~= "" then 
         return true
    end
    return false
 end

function AllStoreStampCell:onClickBuy(  )
    if not self.m_info then
        return
    end
    local itemInfo = ToolController:call("getToolInfoByIdForLua", tonumber(self.m_info.currId))
	self.curNum = itemInfo:comFunc("getCNT", 0):getValue()
    if self.curNum < self.m_singlePrice then
        LuaController:flyHint("", "", getLang("165105")) 
        return
    end

    SoundController:call("sharedSound"):call("playEffects", Music_Sfx_click_button)
    local StoreBuyConfirmDialogForLua = Drequire("game.CommonPopup.StoreBuyConfirmDialogForLua")
    local params = {}
    params.itemId = self.m_nowItemId
    params.maxNum = tonumber(self.m_nowItemNum)
    params.messagePosted = message
    params.singlePoint = self.m_singlePrice
    params.moneyIcon = self.m_priceIcon
    params.id = self.m_id
    params.isShowSelect = 0
    params.index = self.m_index
    params.priceType = self.m_priceType
    local view = StoreBuyConfirmDialogForLua:create(params)
    PopupViewController:addPopupView(view)
end

return AllStoreStampCell