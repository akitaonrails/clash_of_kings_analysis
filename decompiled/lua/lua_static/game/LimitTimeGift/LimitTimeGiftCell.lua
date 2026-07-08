-- 限时礼包Cell

local LimitTimeGiftCell = class("LimitTimeGiftCell", function() return CCTableViewCell:new() end)
local LimitTimeGiftController = require("game.LimitTimeGift.LimitTimeGiftController").getInstance()

function LimitTimeGiftCell:create()
    local cell = LimitTimeGiftCell.new()
    Drequire("game.LimitTimeGift.LimitTimeGiftCell_ui"):create(cell)
    if cell:initView() == false then
        return nil
    end
    return cell
end

function LimitTimeGiftCell:onEnter()
    self.m_entry = tonumber(self:getScheduler():scheduleScriptFunc(function(dt)
        self:refreshTime()
    end, 1, false))
    registerScriptObserver(self, self.onPaySuccess, PAYMENT_COMMAND_RETURN)
end

function LimitTimeGiftCell:onExit()
    if self.m_entry then
        self:getScheduler():unscheduleScriptEntry(self.m_entry)
        self.m_entry = nil
    end
    unregisterScriptObserver(self, PAYMENT_COMMAND_RETURN)
end

-- 倒计时刷新：info["end"] 为结束时间，self.m_time 显示文本
function LimitTimeGiftCell:refreshTime()
    if not self.m_info then return end
    local endTime = tonumber(self.m_info["end"]) or 0
    local leftTime = endTime - getTimeStamp()
    if leftTime <= 0 then
        -- 时间结束：关闭定时器，通知 view reload
        if self.m_entry then
            self:getScheduler():unscheduleScriptEntry(self.m_entry)
            self.m_entry = nil
        end
        CCSafeNotificationCenter:postNotification("LimitTimeGiftView_reload")
        return
    end
    self.ui.m_time:setString(CC_SECTOA(leftTime))
end

function LimitTimeGiftCell:initView()
    -- 加粗（白色描边模拟）
    self.ui.m_giftName:enableShadow(cc.c4b(255, 255, 255, 255), cc.size(0.9, 0), 0)
    self.ui.m_time:enableShadow(cc.c4b(255, 255, 255, 255), cc.size(0.9, 0), 0)
    -- 适配
    local height = cc.Director:getInstance():getIFWinSize().height
    if height < 1313 then
        local scale = height / 1313
        local disHeight = (1313 - height) / 2
        self.ui.m_bg:setScale(scale)
        self.ui.m_bg:setPositionY(self.ui.m_bg:getPositionY() - disHeight / 2)
    end
    return true
end

function LimitTimeGiftCell:setData(info, idx)
    self.m_info = info
    dump(info, "LimitTimeGiftCell:setData")
    self:refreshTime()
    
    self.ui.m_giftName:setString(getLang(info.name) or "")
    self.ui.m_discount:setString(tostring(info.percent) .. "%")
    self.ui.m_getGoldNumText:setString(info.gold_doller or "")
    self.ui.m_giftDes:setString(getLang(info.m_slogan) or "")

    local newPrice = LuaController:call("getDollarString", info.dollar, info.product_id)
    self.ui.m_price:setString(newPrice)

    local oldPrice = LuaController:call("getDollarString", info.oldprice, "")
    self.ui.m_oldPrice:setString(oldPrice)

    -- 背景图
    local spName = info.popup_image.."_1.png"
    local spBG = CCLoadSprite:call("getSF", spName)
    if spBG then
        self.ui.m_topBg:setSpriteFrame(spBG)
    end

    -- 道具列表
    self:refreshItemList(info.item)
end

-- 解析 info.item（格式 "id1;num1|id2;num2|..."），在 m_listNode 内纵向滚动展示道具
function LimitTimeGiftCell:refreshItemList(itemStr)
    if not itemStr or itemStr == "" then return end
    local listNode = self.ui.m_listNode
    if not listNode then return end

    local items = string.split(itemStr, "|")

    -- 创建/复用垂直 ScrollView
    if not self.m_itemScrollView then
        local viewSize = listNode:getContentSize()
        self.m_itemScrollView = cc.ScrollView:create()
        self.m_itemScrollView:setViewSize(viewSize)
        self.m_itemScrollView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
        self.m_itemScrollView:setClippingToBounds(true)
        self.m_itemScrollView:setBounceable(false)
        self.m_itemScrollView:setPosition(cc.p(0, 0))
        listNode:addChild(self.m_itemScrollView)
    end
    self.m_itemScrollView:getContainer():removeAllChildren()

    local ItemCell = Drequire("game.LimitTimeGift.LimitTimeGiftItemCell")
    local viewSize = listNode:getContentSize()
    -- 先创建所有 cell，累计总高度
    local cells = {}
    local totalH = 0
    for i, v in ipairs(items) do
        if v ~= "" then
            local pair = string.split(v, ";")
            local cell = ItemCell:create()
            if cell then
                cell:setData(pair[1], pair[2])
                local ch = cell:getContentSize().height
                if ch <= 0 then ch = 120 end
                cells[#cells + 1] = {cell = cell, h = ch}
                totalH = totalH + ch
            end
        end
    end
    -- 从上到下排列（content 总高度不小于 viewSize）
    local contentH = math.max(totalH, viewSize.height)
    local curY = contentH
    for i, info in ipairs(cells) do
        curY = curY - info.h
        info.cell:setAnchorPoint(cc.p(0, 0))
        info.cell:setPosition(0, curY)
        self.m_itemScrollView:addChild(info.cell)
    end
    self.m_itemScrollView:setContentSize(cc.size(viewSize.width, contentH))
    -- 默认滚动到顶部
    if totalH > viewSize.height then
        self.m_itemScrollView:setContentOffset(cc.p(0, -(contentH - viewSize.height)))
    end
end

function LimitTimeGiftCell:onClickClose()
    CCSafeNotificationCenter:postNotification("LimitTimeGiftView_onClose")
end

function LimitTimeGiftCell:onClickBuy()
    self.ui.m_buyBtn:setEnabled(false)
    LiBaoController.getInstance():callPayment(self.m_info.id)
end

-- 支付成功回调：通知 view 重新拉取 giftList 并刷新
function LimitTimeGiftCell:onPaySuccess()
    CCSafeNotificationCenter:postNotification("LimitTimeGiftView_reload")
end


return LimitTimeGiftCell
