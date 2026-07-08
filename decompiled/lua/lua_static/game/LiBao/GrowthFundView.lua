local GrowthFundView = class("GrowthFundView", 
    function() 
        return PopupBaseView:create()
    end
)
GrowthFundView.__index = GrowthFundView

function GrowthFundView:create()
    -- body
    local view = GrowthFundView.new()
    -- Drequire("game.activity.57133.ActivityView_57133_new_ui"):create(view, 1)
    Drequire("game.LiBao.GrowthFundView_ui"):create(view, 0)
    if view:initView() then
        return view
    end
end

function GrowthFundView:initView()
    -- 初始化数据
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

    local title = self.m_data.tblCurTitleTips.title
    local tip1 = self.m_data.tblCurTitleTips.tip1
    local tip2 = self.m_data.tblCurTitleTips.tip2
    -- dump(self.m_data,"tip2+++",10)
    self:setTitleName(title)
    self.ui.m_detailLabel1:setString(tip1)
    self.ui.m_detailLabel:setString(tip2)
    self.ui.m_awardLabel:setString(getLang("105848"))

    -- 背景
    local icon = CCCommonUtilsForLua:getPropById("2906007", "pic")..".png"
    local sf = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(icon)
    if not sf then
        sf = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("daily_activity_1.png")
    end
    if sf then
        self.ui.m_picSprite:setSpriteFrame(sf)
    end
    local descNode = CommonItemDescNode:call("create", "", "", false)
    self:addChild(descNode)
    descNode:setVisible(false)
    self.descNode = descNode
    self.descNode:setPositionX(320)

    -- registerTouchHandler(self)
    -- self:registerTouchFuncs()
    local function onTouch(eventType, x, y)  
        if eventType == "began" then  
            return self:onTouchBegan(x, y)  
        elseif eventType == "moved" then  
            return self:onTouchMoved(x, y)  
        else  
            return self:onTouchEnded(x, y)  
        end
    end
    self.ui.m_touchLayer:registerScriptTouchHandler(onTouch)
    self.ui.m_touchLayer:setTouchEnabled(true)
    self.ui.m_touchLayer:setSwallowsTouches(true)
    return true 
end

function GrowthFundView:initDataInfo()
    dump("GrowthFundView:initDataInfo+++")
    self.curExchangeId = GrowthFundController:getExchangeId()
    self.m_data = GrowthFundController:getDataInfo()
    if self.saveBuyState == nil then
        self.saveBuyState = GrowthFundController:getIsBuy()
    end
    -- self.m_data.exchangeId = "759239"
    if self.m_data then
        local beShowPay = true
        if GrowthFundController:getIsBuy() then
            beShowPay = false
        else
            local goldList = LiBaoController.getInstance():getGoldExchangeList()
            if not goldList[self.curExchangeId] then
                -- 礼包不存在
                dump("error, libao not found+++")
                beShowPay = false
            else
                self.m_itemData = goldList[self.curExchangeId]
                local label = LuaController:call("getDollarString", self.m_itemData.dollar, self.m_itemData.product_id)
                CCCommonUtilsForLua:setButtonTitle(self.ui.m_buyButton, label)
            end
        end
        self.ui.m_buyButton:setVisible(beShowPay)
    end
end

function GrowthFundView:onEnter()
    -- dump("GrowthFundView:onEnter() ~~~~~~~~~~~~~~~~ ")
    registerScriptObserver(self, self.onPayFinished, PAYMENT_COMMAND_RETURN)
    registerScriptObserver(self, self.onPayFailed, MSG_PAY_FAILED)
    registerScriptObserver(self, self.onGetReward, GrowthFundController.getRewardKey)
end

function GrowthFundView:onExit()
    -- dump("GrowthFundView:onExit() ~~~~~~~~~~~~~~~~ ")
    unregisterScriptObserver(self, PAYMENT_COMMAND_RETURN)
    unregisterScriptObserver(self, MSG_PAY_FAILED)
    unregisterScriptObserver(self, GrowthFundController.getRewardKey)
end


function GrowthFundView:onTouchBegan(x, y)
    -- dump("GrowthFundView:onTouchBegan ~~~~~~~~~~")
    if not touchInside(self.ui.m_infoList, x, y) then
        return true
    end
end

function GrowthFundView:onTouchMoved(x, y)
    -- dump("GrowthFundView:onTouchMoved ~~~~~~~~~~")
end

function GrowthFundView:onTouchEnded(x, y)
    -- dump("GrowthFundView:onTouchEnded ~~~~~~~~~~")
end

function GrowthFundView:onPayFinished(data)
    local key = data:getCString()
    dump("GrowthFundView:onPayFinished key is: "..tostring(key))
    if key == GrowthFundController:getExchangeId() then
        GrowthFundController:setGoldItemBuy()
        self:initDataInfo()
        self:initRewardList()
    end
end

function GrowthFundView:onGetReward()
    self:initDataInfo()
    self:initRewardList()
end

function GrowthFundView:onPayFailed()
    self.ui.m_buyButton:setEnabled(true)
end

function GrowthFundView:onBuyButtonClick(index)
    if GrowthFundController:getIsBuy() then
        return
    elseif CCCommonUtilsForLua:isFunOpenByKey("new_growth_fund") then
        return
    elseif not self.m_itemData then
        return
    end

    self.ui.m_buyButton:setEnabled(false)
    LuaController:call("callPayment", self.m_itemData.id)
end

--处理下方奖励部分逻辑
function GrowthFundView:initRewardList()
    self.curConfArr = GrowthFundController:getCurConfArr()
    -- dump(self.curConfArr, "self.curConfArr+++",10)
    if not self.curConfArr then 
        dump("error, curConfArr is nil166+++")
        return
    end
    local offset = nil
    if self._rewardViewList then
        offset = self._rewardViewList:getContentOffset()
    end
    local rewardCell = Drequire("game.LiBao.GrowthFundRewardCell")
    dump(GrowthFundController:getIsBuy(), "isBuy+++")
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
            return item:create({
                itemData = self.curConfArr[index + 1],
                isBuy = false,
                hasGot = {},
                touchFunc   = _touchFunc,
            })
        end

        local function refreshFunc(cell, index)
            cell:refresh({
                itemData = self.curConfArr[index + 1],
                isBuy = false,
                hasGot = {},
                })
        end

        local function cellSizeFunc(view, index)
            return rewardCell.getCellSize(#(self.curConfArr[index + 1].reward))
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
                offset = offset + rewardCell.getCellSize(#(self.curConfArr[index].reward)).height
            end
        end
        dump(" offset is: "..tostring(offset))
        local curOffset = self._rewardViewList:getContentOffset()
         dump(" curOffset is: "..tostring(curOffset.y))
        self._rewardViewList:setContentOffset(cc.p(0, curOffset.y + offset))
        self._rewardViewList:checkOffsetRange()
    end
end

return GrowthFundView






