local UserRewardView = class("UserRewardView",
    function()
        return PopupBaseView:create()
    end
)
UserRewardView.__index = UserRewardView
-- functionOn pay_user_reward
function UserRewardView:create()
    local view = UserRewardView.new()
    Drequire("game.activity.UserReward.UserRewardView_ui"):create(view, 0)
    if view:initView() then
        return view
    end
end

function UserRewardView:initView()
    CCLoadSprite:call("loadDynamicResourceByName", "ArtUseRes")

    local icon = CCLoadSprite:call("createSprite","UserDragonReward.png")
    if icon then
        self.ui.m_BGNode:addChild(icon)
    end
    local scene = cc.Director:sharedDirector():getRunningScene()
    dump(scene, "getRunningScene is: ")
    self:registerTouchFuncs()

    self.dataController = UserRewardController

    local  proxy = cc.CCBProxy:create()
    local ccbiURL = ""

    ccbiURL = "ccbi/UserRewardViewBoxCell.ccbi"
    self.m_boxCellTbl = {}
    local boxCellWihth = 72
    for i = 0, 6 do
        -- UserRewardViewBoxCell
        local nodeccb = CCBReaderLoad(ccbiURL,proxy, self)
        self.ui.m_boxListNode:addChild(nodeccb)
        local name = 9401204 + i
        nodeccb:setPositionX(boxCellWihth * (i))
        local baseNode = nodeccb:getChildByTag(1)
        self.m_boxCellTbl[i] = nodeccb 

        local parNode = baseNode:getChildByTag(5)
        self.ui.m_boxListNode:addChild(parNode)
        local par1 = ParticleController:call("createParticle", "Rose_3")
        parNode:addChild(par1)
        local par2 = ParticleController:call("createParticle", "VIPGlow_3")
        parNode:addChild(par2)

        baseNode:getChildByTag(1):setString(getLang(tostring(name)))
    end
    -- dump(self.m_boxCellTbl)

    local descNode = CommonItemDescNode:call("create", "", "", false)
    self.ui.m_topNode:addChild(descNode)
    self.desStartY = self.ui.m_topNode:getPositionY()
    descNode:setVisible(false)
    self.descNode = descNode

    self.ui.m_titleLabel:setString(getLang("9401203"))
    self.ui.m_tipsLabel:setString(getLang("176755"))

    return true
end

function UserRewardView:onEnter()
    -- 获取数据
    self.dataController:getDataInfo()
    registerScriptObserver(self, self.getDataBack, self.dataController.getDataInfoKey)
    registerScriptObserver(self, self.getRewardBack, self.dataController.getRewardInfoKey)
    registerScriptObserver(self, self.payFinished, PAYMENT_COMMAND_RETURN)
end

function UserRewardView:onExit()
    -- self:getScheduler():unscheduleScriptEntry(self.m_entryId)
    unregisterScriptObserver(self, self.dataController.getDataInfoKey)
    unregisterScriptObserver(self, self.dataController.getRewardInfoKey)
    unregisterScriptObserver(self, PAYMENT_COMMAND_RETURN)
end

function UserRewardView:update(dt)
end

function UserRewardView:onTouchBegan(x, y)
    dump("UserRewardView onTouchBegan")
    self.touchType = nil
    if touchInside(self.ui.m_bg, x, y)==false then
        self.touchType = -1
        return true
    else
        for i = 0, 6 do
            if i ~= self.m_curSelect  
                and touchInside(self.m_boxCellTbl[i], x, y)
                then
                self.touchType = i
                return true
            end
        end
    -- elseif self.descNodeShow and touchInside(self.descNode, x, y) == false then
    --     self.descNodeShow = false
    --     self.descNode:setVisible(false)
    --     return true
    end
    return false
end

function UserRewardView:onTouchMoved(x, y)

end

function UserRewardView:onTouchEnded(x, y)
    -- dump("UserRewardView onTouchEnded ~~~~~~~~")
    if self.touchType == -1 and touchInside(self.ui.m_bg, x, y)==false then
        PopupViewController:call("removeLastPopupView")
    else
        if self.touchType >= 0 
            and self.touchType <= 6 
            and touchInside(self.m_boxCellTbl[self.touchType], x, y)
            then
            self.m_curSelect = self.touchType
            self:initRewardList()
        end
    end
end

function UserRewardView:onBuyButtonClick()
    -- dump("UserRewardView:onGetButtonClick() ~~~~~~~")
    self.ui.m_buyButton:setEnabled(false)
    LiBaoController.getInstance():callPayment(self.m_exchangeId)
end

function UserRewardView:onGetButtonClick()
    -- dump("UserRewardView:onGetButtonClick() ~~~~~~~")
    self.ui.m_getButton:setEnabled(false)
    self.dataController:getReward()
end

-- 界面初始化数据


function UserRewardView:getDataBack()
    dump(self.class, "UserRewardView:getDataBack()")
    self:initData()
end

function UserRewardView:getRewardBack()
    -- dump("UserRewardView:getRewardBack()")
    local showData = self.dataController.m_data
    self.m_curDay = tonumber(showData.curDay)
    self.m_showData[self.m_curDay].flag = 1
    self.m_curSelect = self.m_curDay
    self:initRewardList()
    -- local rwdArr = luaToArray(self.m_showData[self.m_curDay].rewards)    
    -- PortActController:call("flyReward", rwdArr, true)
    -- local rwdInfo = RewardController:call("retReward", rwdArr)
end

function UserRewardView:onClickCloseBtn()
    PopupViewController:call("removeLastPopupView")
end

local function addBlingInfo(rewards, goodsFlash)
    if goodsFlash and #goodsFlash > 0 then 
        for k,itemId in pairs(goodsFlash) do 
            for k1, rwd in pairs(rewards) do 
                if rwd.value and rwd.value.id and itemId == rwd.value.id then 
                    rwd.isBling = true
                    rwd.blingScale = 0.9
                end
            end
        end
    end
end 

function UserRewardView:initData()
    local showData = self.dataController.m_data
    -- dump(showData, "UserRewardView:initData showData is")
    self.m_curDay = tonumber(showData.curDay)
    self.m_exchangeId = showData.exchangeId
    self.m_isBuy = false
    if showData.isBuy == "1" then
        self.m_isBuy = true
    end
    self.m_showData = {}
    for i = 1, 7 do
        local day = tonumber(showData.confArr[i].day)
        self.m_showData[day] = {}
        self.m_showData[day].rewards = showData.confArr[i].rewards
        addBlingInfo(self.m_showData[day].rewards, showData.confArr[i].goods_flash)
        self.m_showData[day].flag = 0
    end

    for i = 1, 7 do
        if showData.acceptArr[i] then
            local day = tonumber(showData.acceptArr[i].day)
            self.m_showData[day].flag = tonumber(showData.acceptArr[i].flag)
        end
    end
    -- dump(self.m_showData, "UserRewardView:initData self.m_showData is")

    if self.m_curSelect == nil then
        self.m_curSelect = self.m_curDay
    end

    self:initRewardList()
end

function UserRewardView:initRewardList()
    for i = 0, 6 do
        local baseNode = self.m_boxCellTbl[i]:getChildByTag(1)
        local data = self.m_showData[i]
        if data.flag == 1 then
            baseNode:getChildByTag(3):setVisible(false)
            baseNode:getChildByTag(4):setVisible(true)
        else
            baseNode:getChildByTag(3):setVisible(true)
            baseNode:getChildByTag(4):setVisible(false)
        end
        if i == self.m_curSelect then
            baseNode:getChildByTag(6):setVisible(true)
        else
            baseNode:getChildByTag(6):setVisible(false)
        end

        if i < self.m_curDay then
            baseNode:getChildByTag(5):setVisible(false)
        elseif i > self.m_curDay then
            baseNode:getChildByTag(5):setVisible(true)
        else
            if data.flag == 1 then
                baseNode:getChildByTag(5):setVisible(false)
            else
                baseNode:getChildByTag(5):setVisible(true)
            end
        end
    end
    local function _touchFunc(beShow, itemData, x, y)
        if beShow then
            self.descNode:setVisible(true)
            local itemId = itemData.value.id
            local name = CCCommonUtilsForLua:getPropById(itemId, "name")
            local content = CCCommonUtilsForLua:getPropById(itemId, "description")
            self.descNode:call("setItemNameAndContent", getLang(name), getLang(content))
            local contentSize = self.descNode:getContentSize()
            self.descNode:setPositionY(y +50 + self.ui.m_listNode:getPositionY()+ contentSize.height*0.5)
        else
            self.descNode:setVisible(false)
        end
    end

    local showData = self.m_showData[self.m_curSelect]
    local rewards = showData.rewards
    for key, reward in pairs(rewards) do
        reward.parent = self.ui.m_listNode
        reward.touchFunc = _touchFunc
    end
    self.ui:setTableViewDataSource("m_listTableView", rewards)

    -- 按钮显示处理
    if self.m_isBuy == false then
        local goldList = LiBaoController.getInstance():getGoldExchangeList()
        if not goldList[self.m_exchangeId] then
            self.ui.m_buyButton:setVisible(false)
        else
            self.m_itemData = goldList[self.m_exchangeId]
            local label = LuaController:call("getDollarString", self.m_itemData.dollar, self.m_itemData.product_id)
            CCCommonUtilsForLua:setButtonTitle(self.ui.m_buyButton, label)
            self.ui.m_buyButton:setVisible(true)
        end
        self.ui.m_getButton:setVisible(false)
    else
        self.ui.m_buyButton:setVisible(false)
        self.ui.m_getButton:setVisible(true)
        if showData.flag == 1 then
            CCCommonUtilsForLua:setButtonTitle(self.ui.m_getButton, getLang("164236"))
            self.ui.m_getButton:setEnabled(false)
        else
            -- 未领取的，分天数，当天之前的提示
            if self.m_curSelect < self.m_curDay then
                -- 显示已过期
                self.ui.m_getButton:setEnabled(false)
                CCCommonUtilsForLua:setButtonTitle(self.ui.m_getButton, getLang("108805"))
            elseif self.m_curSelect > self.m_curDay then
                -- 显示已过期
                self.ui.m_getButton:setEnabled(false)
                CCCommonUtilsForLua:setButtonTitle(self.ui.m_getButton, getLang("9401347"))
            else
                self.ui.m_getButton:setEnabled(true)
                CCCommonUtilsForLua:setButtonTitle(self.ui.m_getButton, getLang("164234"))
            end
        end
    end
end



function UserRewardView:payFinished()
    -- 支付成功,刷新界面
    self.dataController:getDataInfo()
end

return UserRewardView



