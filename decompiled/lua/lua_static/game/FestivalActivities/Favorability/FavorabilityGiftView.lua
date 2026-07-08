local FavorabilityGiftView = class("FavorabilityGiftView", PopupBaseView)

function FavorabilityGiftView:create(actId)
    local view = FavorabilityGiftView.new(actId)
    Drequire("game.FestivalActivities.Favorability.FavorabilityGiftView_ui"):create(view, 1)
    if view:initView() then return view end
end

function FavorabilityGiftView:ctor(actId)
    self.actId = actId
    self.bRecieveGift = false
    self.ctrl = require("game.FestivalActivities.Favorability.FavorabilityController").getInstance()
end

function FavorabilityGiftView:initView()
    self.ctrl:reqGiftData(self.actId)
    registerTouchHandler(self)
    self:setTouchEnabled(true)
    self:call("setViewSwallowTouch", false)
    self.ui.m_msgLabel:setString(getLang("650177"))
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_sendBtn, getLang("650168"))
    local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("merchantNpc.png") 
	if frame then
		self.ui.m_pic:setSpriteFrame(frame)
    end
    self.ui.m_sendBtn:setEnabled(false)
    return true
end

function FavorabilityGiftView:updateUI()
    if self.bRecieveGift == true then return end
    local data = self.ctrl:getData(self.actId)
    if not data then return end

    self.ui.m_node1:setVisible(false)
    self.ui.m_node2:setVisible(false)
    self.ui.m_node3:setVisible(false)

    self.optionArray = data.optionArray or {}
    self.optionCount = #self.optionArray
    for index = 1, self.optionCount, 1 do
        self.ui["m_node" .. index]:setVisible(true)
        self.ui["m_selectSp" .. index]:setVisible(false)
    end
    self:initOption()
end

function FavorabilityGiftView:initOption()
    for index = 1, self.optionCount, 1 do
        local itemNode = self.ui["m_itemNode" .. index]
        local txt = self.ui["m_numTxt" .. index]
        local itemId = atoi(self.optionArray[index].giftItem)
        local itemNum = atoi(self.optionArray[index].giftNum)
        
        local isPad = CCCommonUtilsForLua:isIosAndroidPad()
        LibaoCommonFunc.createDataItemTouchNode(
            {
                itemData = {
                                type = 0,
                                itemId = atoi(itemId),
                                desScale = isPad and 1.8 or 1,
                            },
                iconNode = itemNode,
                iconSize = 88,
                beTouch = true,
            }
        )

        local tInfo = ToolController:call("getToolInfoForLua", atoi(itemId))
        if tInfo then
            local count = tInfo:call("getCNT")
            txt:setString(CC_CMDITOA(itemNum) .. "/" .. CC_CMDITOA(count))
        end
    end
end

function FavorabilityGiftView:recieveGift()
    local data = self.ctrl:getData(self.actId)
    if data and data.rewardArray then
        self.bRecieveGift = true
        self.rewardArray = data.rewardArray
        self.ui.m_msgLabel:setString(getLang("650178"))
        CCCommonUtilsForLua:setButtonTitle(self.ui.m_sendBtn, getLang("650169"))
        self.ui.m_sendBtn:setEnabled(true)
        
        --只展示一个奖励
        self.ui.m_node1:setVisible(false)
        self.ui.m_node2:setVisible(true)
        self.ui.m_node3:setVisible(false)
        self.ui.m_selectBg:setVisible(false)

        local index = 2
        local itemNode = self.ui["m_itemNode" .. index]
        itemNode:removeAllChildren()
        local txt = self.ui["m_numTxt" .. index]
        local itemId = atoi(self.rewardArray[1].value.itemId)
        local itemNum = atoi(self.rewardArray[1].value.rewardAdd)

        local isPad = CCCommonUtilsForLua:isIosAndroidPad()
        LibaoCommonFunc.createDataItemTouchNode(
            {
                itemData = {
                                type = 0,
                                itemId = atoi(itemId),
                                desScale = isPad and 1.8 or 1,
                            },
                iconNode = itemNode,
                iconSize = 88,
                beTouch = true,
            }
        )
        txt:setString(CC_CMDITOA(itemNum))
    
        self.haveUse = data.haveUse
        self.refreshTime = data.refreshTime
    end
end

function FavorabilityGiftView:onEnter()
    local function callback(ref)
		local tbl = dictToLuaTable(ref)
		if tbl.activityId == self.actId then
			self:updateUI()
		end
	end
	local handler = self:registerHandler(callback)
    CCSafeNotificationCenter:registerScriptObserver(self, handler, "MSG_FESTIVAL_ACTIVITIES_DATA")

    registerScriptObserver(self, self.recieveGift, "MSG_FESTIVAL_ACTIVITIES_GIFTDATA")
end

function FavorabilityGiftView:onExit()
    CCSafeNotificationCenter:unregisterScriptObserver(self, "MSG_FESTIVAL_ACTIVITIES_DATA")
    unregisterScriptObserver(self, "MSG_FESTIVAL_ACTIVITIES_GIFTDATA")
end

function FavorabilityGiftView:onTouchBegan(x, y)
    self.touchPoint = ccp(x, y)
    return true
end

function FavorabilityGiftView:onTouchEnded(x, y)
    if ccpDistance(self.touchPoint, ccp(x, y)) > 10 then return end
    if not isTouchInsideVis(self.ui.m_touchNode, x, y) then
        self:call("closeSelf")
    end

    for index = 1, 3 do
        if isTouchInside(self.ui["m_pNode" .. index], x, y) then
            self["onClickNode" .. index](self)
        end
    end
end

function FavorabilityGiftView:onClickNode1()
    if self.ui.m_node1:isVisible(true) == false then return end
    self.ui.m_selectSp1:setVisible(true)
    self.ui.m_selectSp2:setVisible(false)
    self.ui.m_selectSp3:setVisible(false)
    self.optionId = self.optionArray[1].optionId
    self.ui.m_sendBtn:setEnabled(true)
end

function FavorabilityGiftView:onClickNode2()
    if self.ui.m_node2:isVisible(true) == false then return end
    if self.bRecieveGift then return end
    self.ui.m_selectSp1:setVisible(false)
    self.ui.m_selectSp2:setVisible(true)
    self.ui.m_selectSp3:setVisible(false)
    self.optionId = self.optionArray[2].optionId
    self.ui.m_sendBtn:setEnabled(true)
end

function FavorabilityGiftView:onClickNode3()
    if self.ui.m_node3:isVisible(true) == false then return end
    self.ui.m_selectSp1:setVisible(false)
    self.ui.m_selectSp2:setVisible(false)
    self.ui.m_selectSp3:setVisible(true)
    self.optionId = self.optionArray[3].optionId
    self.ui.m_sendBtn:setEnabled(true)
end

function FavorabilityGiftView:onClickSend()
    if self.bRecieveGift then
        local rwdArr = luaToArray(self.rewardArray)
        PortActController:call("flyReward", rwdArr, true)
        -- local rwdInfo = RewardController:call("retReward", rwdArr)
        -- CCCommonUtilsForLua:call("flyHint", "", "", rwdInfo)

        self:call("closeSelf")
    else
        if self.haveUse and self.refreshTime and self.refreshTime > 0 then
            local remain = self.refreshTime - getTimeStamp()
            if remain > 0 then
                YesNoDialog:call("showTimeWithDes", getLang("173295"), getLang("108659"), remain)
                return
            end
        end
        self.ctrl:sendGift(self.actId, self.optionId)
    end
end

return FavorabilityGiftView