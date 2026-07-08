local GoldGroupBuyCell = class("GoldGroupBuyCell",
    function()
        return cc.Layer:create()
    end
)
GoldGroupBuyCell.__index = GoldGroupBuyCell
local LibaoCommonFunc = require("game.LiBao.LibaoCommonFunc")
function GoldGroupBuyCell:create(idx)
    local ret = GoldGroupBuyCell.new()
    Drequire("game.activity.GoldGroupBuy.GoldGroupBuyCell_ui"):create(ret)
    registerTouchHandler(ret)
    ret:setTouchEnabled(true)
    ret:setSwallowsTouches(false)

    return ret
end

function GoldGroupBuyCell:refreshCell(info , idx)
    self.m_info = info
    local shopData = info.data
    self.ui.m_goldNum:setString(shopData.m_value1)
    local createDataItemType = 0
    if info.data.m_type2 == 2 then --装备
        createDataItemType = 1
    end

    local itemData = {
        type = createDataItemType,
        itemId = shopData.m_item_id,
        num = 1
    }
    LibaoCommonFunc.createDataItemTouchNode({
        itemData = itemData,
        iconNode = self.ui.m_iconNode,
        iconSize = 70,
        })

    if info.couponData == nil then
        self.ui.m_desLbl2:setVisible(false)
    else
        self.ui.m_desLbl2:setVisible(true)
        if table_is_empty(info.couponData) then
            self.ui.m_desLbl2:setString(getLang("9440012"))
        else
            self.ui.m_desLbl2:setString(getLang("9440011"))
        end
    end
    local canBuyNum = shopData:getBuyCount()
    local hasBuyNum = shopData.m_todayBuy
    local m_buy_times_daily = shopData.m_buy_times_daily
    local text = ""
    if m_buy_times_daily > 0 then
        -- text = getLang("180065", hasBuyNum.."/"..m_buy_times_daily)
        text = getLang("169746", hasBuyNum, m_buy_times_daily)
        if  hasBuyNum >= m_buy_times_daily then
            self.ui.m_desOkButton:setEnabled(false)
        else
            self.ui.m_desOkButton:setEnabled(true)
        end
    else
        text = getLang("180065", "")
        self.ui.m_desOkButton:setEnabled(true)
    end
    -- CCCommonUtilsForLua:setButtonTitle(self.ui.m_desOkButton, text)
    self.ui.m_desLbl:setString(text)

    -- 折扣进度显示
    local rateList = {}
    local tmp = string.split(shopData.m_discount, "|")
    for _, rateData in pairs(tmp) do
        if rateData ~= "" then
            local tmp2 = string.split(rateData, ";")
            if #tmp2 == 2 then
                rateList[#rateList +1] = {count = tonumber(tmp2[1]), rate = tonumber(tmp2[2])}
            end
        end
    end
    table.sort(rateList, function(a, b)
            return a.count < b.count
        end)

    local curNum = shopData.m_now_upperlimit
    -- curNum = 200
    -- dump(rateList, "GoldGroupBuyCell:refreshCell  rateList is: ")
    self.m_curRate = 0
    local pro = 0
    for i = 1, 5 do
        local upLbl = self.ui["m_upLabel"..i]
        local downLbl = self.ui["m_downLabel"..i]
        if rateList[i] then
            upLbl:setVisible(true)
            downLbl:setVisible(true)
            upLbl:setString("-"..rateList[i].rate.."%")
            downLbl:setString(rateList[i].count)

            if curNum >= rateList[i].count then
                upLbl:setColor(cc.c3b(245, 228, 158))
                downLbl:setColor(cc.c3b(245, 228, 158))
                self.m_curRate = 100- rateList[i].rate
                if i == #rateList then
                    pro = (i-1)/4
                else
                    local lastMAxNum = rateList[i].count
                    local nowMaxNum = rateList[i + 1].count
                    pro = ((i-1) + (curNum - lastMAxNum)/(nowMaxNum - lastMAxNum))/4
                end
            else
                upLbl:setColor(cc.c3b(127, 127, 127))
                downLbl:setColor(cc.c3b(127, 127, 127))
            end
        else
            upLbl:setVisible(false)
            downLbl:setVisible(false)
        end
    end

    self.ui.m_progessSprite:setScaleX(pro)

    local origleValue = tonumber(shopData.m_value1)
    local rateCount = math.floor(self.m_curRate * 100*origleValue/10000)
    self.ui.m_goldNum:setString(tostring(rateCount))
    self.ui.m_btnLabel:setString(shopData.m_value1)
    local size = self.ui.m_btnLabel:getContentSize()
    self.ui.m_lineSprite:setContentSize(cc.size(size.width+10, 2))
end

function GoldGroupBuyCell:onTouchBegan(x, y)
    return false
end

function GoldGroupBuyCell:onTouchMoved(x, y)

end
function GoldGroupBuyCell:onTouchEnded(x, y)

end

function GoldGroupBuyCell:onEnter()
end

function GoldGroupBuyCell:onExit()
end

function GoldGroupBuyCell:onDesOkButtonClick()
    local shopData = self.m_info.data
    local itemBuyNum = shopData:getBuyCount()

    local view = Drequire("game.activity.GoldGroupBuy.GoldGroupBuyConfirmDialog").create({
            shopData = shopData,
            couponData = self.m_info.couponData,
            buyConfirm = self.m_info.buyConfirm,
            rate = self.m_curRate
        })
    PopupViewController:call("addPopupView", view)
end
return GoldGroupBuyCell



