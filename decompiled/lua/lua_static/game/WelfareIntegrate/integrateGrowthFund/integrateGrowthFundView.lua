local integrateGrowthFundView = class("integrateGrowthFundView", 
    function() 
        return cc.Layer:create()
    end
)
integrateGrowthFundView.__index = integrateGrowthFundView

function integrateGrowthFundView:create(viewSize)
    -- body
    local view = integrateGrowthFundView.new()
    Drequire("game.WelfareIntegrate.integrateGrowthFund.integrateGrowthFundView_ui"):create(view, 0, viewSize)
    if view:initView() then
        return view
    end
end

function integrateGrowthFundView:initView()
    dump("integrateGrowthFundView:initView+++")
    -- 初始化数据
    self.payButton =  Drequire("game.LiBao.BullionPayment.NewPaymentButton"):create({rootNode = self.ui.m_pLabelPrice,hideNodeName = "m_pLabelPrice",parent = self.ui})
    self:initDataInfo()
    if self.m_data == nil then
        return false
    end
   


    self.listViewSize = self.ui.m_infoList:getContentSize()
    self:initRewardList()
    if not self.curConfArr then 
        dump("error, curConfArr is nil28+++")
        return true
    end

    local tblCurTitleTips = GrowthFundController:getTblCurTitleTips()
    if tblCurTitleTips then
        self.ui.m_detailLabel:setString(tblCurTitleTips.tip2)
    end
    self.ui.m_awardLabel:setString(getLang("105848"))

    local descNode = CommonItemDescNode:call("create", "", "", false)
    self:addChild(descNode)
    descNode:setVisible(false)
    self.descNode = descNode
    self.descNode:setPositionX(320)

    return true 
end

function integrateGrowthFundView:initDataInfo()
    self.curExchangeId = GrowthFundController:getExchangeId()
    self.m_data = GrowthFundController:getDataInfo()
    if self.saveBuyState == nil then
        self.saveBuyState = GrowthFundController:getIsBuy()
    end
    if self.m_data then
        local beShowPay = true
        if GrowthFundController:getIsBuy() then
            beShowPay = false
        elseif CCCommonUtilsForLua:isFunOpenByKey("new_growth_fund") then
            beShowPay = false
        else
            local goldList = LiBaoController.getInstance():getGoldExchangeList()
            if not goldList[self.curExchangeId] then
                -- 礼包不存在
                beShowPay = false
                dump("error, libao not found+++")
            else
                self.m_itemData = goldList[self.curExchangeId]
                local label = LuaController:call("getDollarString", self.m_itemData.dollar, self.m_itemData.product_id)
               -- CCCommonUtilsForLua:setButtonTitle(self.ui.m_buyButton, label)

                self.ui.m_pLabelPrice:setString(label)
                if  self.payButton then 
                    local  bullionPrice = math.ceil(tonumber(self.m_itemData.dollar or 0))
                    self.payButton:setString(bullionPrice)
                end 

            end
        end
        self.ui.m_buyButton:setVisible(beShowPay)
    end
end

function integrateGrowthFundView:onEnter()
    registerScriptObserver(self, self.onPayFinished, PAYMENT_COMMAND_RETURN)
    registerScriptObserver(self, self.onPayFailed, MSG_PAY_FAILED)
    registerScriptObserver(self, self.onGetReward, GrowthFundController.getRewardKey)
end

function integrateGrowthFundView:onExit()
    unregisterScriptObserver(self, PAYMENT_COMMAND_RETURN)
    unregisterScriptObserver(self, MSG_PAY_FAILED)
    unregisterScriptObserver(self, GrowthFundController.getRewardKey)
end

function integrateGrowthFundView:onPayFinished(data)
    local key = data:getCString()
    dump("integrateGrowthFundView:onPayFinished key is: "..tostring(key))
    if key == GrowthFundController:getExchangeId() then
        GrowthFundController:setGoldItemBuy()
        self:initDataInfo()
        self:initRewardList()
    end
end

function integrateGrowthFundView:onGetReward()
    self:initDataInfo()
    self:initRewardList()
end

function integrateGrowthFundView:onPayFailed()
    self.ui.m_buyButton:setEnabled(true)
end

function integrateGrowthFundView:onBuyButtonClick(index)
    if GrowthFundController:getIsBuy() then
        return
    elseif CCCommonUtilsForLua:isFunOpenByKey("new_growth_fund") then
        return
    elseif not self.m_itemData then
        return
    end
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    self.ui.m_buyButton:setEnabled(false)
    LuaController:call("callPayment", self.m_itemData.id)
end

--处理下方奖励部分逻辑
function integrateGrowthFundView:initRewardList()
    self.curConfArr = GrowthFundController:getCurConfArr()
    if not self.curConfArr then 
        dump("error, curConfArr is nil117+++")
        return
    end
    local offset = nil
    if self._rewardViewList then
        offset = self._rewardViewList:getContentOffset()
    end
    local rewardCell = Drequire("game.WelfareIntegrate.integrateGrowthFund.integrateGrowthFundRewardCellNew")
    if GrowthFundController:getIsBuy() then
        self.ui.m_infoList:setContentSize(cc.size(self.listViewSize.width, self.listViewSize.height + 96))
        if self.saveBuyState == false then
            self._rewardViewList:removeFromParent()
            self._rewardViewList = nil
        end
        self.ui.m_buttonBGNode:setVisible(false)
    else
        self.ui.m_buttonBGNode:setVisible(true)
    end

    if self._rewardViewList then
        self._rewardViewList:reloadData()
    else
        local listViewSize = self.ui.m_infoList:getContentSize()
        local function _touchFunc(beShow, itemData, x, y)
            if beShow then
                self.descNode:setVisible(true)
                local itemId = itemData.value.id
                local name = CCCommonUtilsForLua:getPropById(itemId, "name")
                local content = CCCommonUtilsForLua:getPropById(itemId, "description")
                self.descNode:call("setItemNameAndContent", getLang(name), getLang(content))
                local contentSize = self.descNode:getContentSize()
                self.descNode:setPositionY(y + contentSize.height*0.5)
            else
                self.descNode:setVisible(false)
            end
        end


        local function createFunc(index)
            local item = rewardCell.new()
            local newItem = item:create({
                itemData = self.curConfArr[index + 1],
                touchFunc   = _touchFunc,
                parent = self.ui.m_infoList,
            })
            return newItem
        end

        local function refreshFunc(cell, index)
            cell:refresh({
                itemData = self.curConfArr[index + 1],
                })
        end

        local function cellSizeFunc(view, index)
            return rewardCell.getCellSize(#(self.curConfArr[index + 1].reward), GrowthFundController:getIsBuy())
        end

        local function _numFunc()
            return #self.curConfArr
        end

        self._rewardViewList = require("game.utility.TableViewExt").new({
            size        = listViewSize,
            direction   = kCCScrollViewDirectionVertical,
            createFunc  = createFunc,
            refreshFunc = refreshFunc,
            numFunc     = _numFunc,
            cellSizeFunc = cellSizeFunc,
        })
        self.ui.m_infoList:addChild(self._rewardViewList)
        self.m_rewardListSize = listViewSize
    end
    self:pushUpdateTipCountMsg()

    local acceptedStr = GrowthFundController:getAccepted()
    if acceptedStr == "" then 
        return 
    end
    if offset then
        self._rewardViewList:setContentOffset(offset)
    else
        local tbl = string.split(acceptedStr, ",")
        local accepted = {}
        for _, key in pairs(tbl) do
            accepted[key] = true
        end
        local hasAllReward = false
        local offset = 0
        for index, rewardData in pairs(self.curConfArr) do
            if not accepted[rewardData.lv] then
                -- 有未领的，跳转至此
                break
            else
                offset = offset + rewardCell.getCellSize(#(self.curConfArr[index].reward), GrowthFundController:getIsBuy()).height
            end
        end
        local curOffset = self._rewardViewList:getContentOffset()
        self._rewardViewList:setContentOffset(cc.p(0, curOffset.y + offset))
        self._rewardViewList:checkOffsetRange()
    end
    
end

function integrateGrowthFundView:pushUpdateTipCountMsg()
    local dict = CCDictionary:create()
    dict:setObject(CCString:create("integrateGrowthFund"), "1")
    CCSafeNotificationCenter:call("postNotification", MSG_UPDATE_TIP_COUNT, dict)
end

return integrateGrowthFundView






