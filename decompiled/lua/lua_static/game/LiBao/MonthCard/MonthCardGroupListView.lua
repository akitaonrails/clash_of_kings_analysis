local MonthCardGroupListView = class("MonthCardGroupListView",
    function()
        return PopupBaseView:create()
    end
)
MonthCardGroupListView.__index = MonthCardGroupListView

local LibaoCommonFunc = Drequire("game.LiBao.LibaoCommonFunc")
local LibaoGroupShowView = Drequire("game.LiBao.LibaoGroupShowView")

local LuaGoldExchangeCommonCell = Drequire("game.LiBao.LuaGoldExchangeCommonCell")

function MonthCardGroupListView:create(itemData, name, dollar)
	local view = MonthCardGroupListView.new()
	if view:initView(itemData, name, dollar) == false then
		return nil
	end
  	return view
end

function MonthCardGroupListView:initView(itemData, name, dollar)
	if self:init(true, 0) == false then
    	return false	
	end

	self:setHDPanelFlag(true)
	callItSelfCallFunc(LuaController, "doResourceByCommonIndex", 513, true)
	self.m_bIsPad = CCCommonUtilsForLua:isIosAndroidPad()
	local  proxy = cc.CCBProxy:create()
	local ccbiURL = ""
	ccbiURL = "ccbi/lua_LibaoGroupMoreListView.ccbi"
  	local nodeccb = CCBReaderLoad(ccbiURL,proxy, self)
	if nodeccb == nil then
		return false
	end
	local realSize = cc.Director:getInstance():getIFWinSize()
	self:setContentSize(realSize)
  	self:addChild(nodeccb)

  	local scale
  	local offset = 0
  	local viewSize = nodeccb:getContentSize()
  	if self.m_bIsPad then
  		nodeccb:setScale(2)
  	end

  	self.ccbNode = nodeccb
	local function onNodeEvent(event)
		if event == "enter" then
			self:onEnter()
		elseif event == "exit" then
			self:onExit()
		end
	end
  	self.ccbNode:registerScriptHandler(onNodeEvent)

  	self:registerTouchFuncs()

    -- 月卡数据
  	self.m_data = itemData
    self.m_dollar = dollar
    self.m_name = name
  	self:initViewData()
    return true
end

function MonthCardGroupListView:onEnter()
	self.m_entryId = self:getScheduler():scheduleScriptFunc(function(dt) self:update(dt) end, 1, false)
end

function MonthCardGroupListView:onExit()
	self:getScheduler():unscheduleScriptEntry(self.m_entryId)
end

function MonthCardGroupListView:onTouchBegan(x, y)
	-- print("MonthCardGroupListView onTouchBegan")
	self.touchType = 0
	if not touchInside(self.m_buildBG, x, y) then
		self.touchType = -1
    else
        for key, nodeList in pairs(self.groupNodeList) do
            if touchInside(nodeList.touchNode, x, y) then
                self.touchType = key
                self.touchX = x
                self.touchY = y
                self.touchMoved = false
            end
        end
	end

	return true
end
function MonthCardGroupListView:onTouchMoved(x, y)
	-- print("MonthCardGroupListView onTouchMoved")
    if self.touchType > 0 then
        if not self.touchMoved and ccpSquareDistance(cc.p(self.touchX, self.touchY), cc.p(x, y)) > 200 then
            self.touchMoved = true
        end
    end
end

function MonthCardGroupListView:onTouchEnded(x, y)
	-- print("MonthCardGroupListView onTouchEnded ")
	if self.touchType == -1 and not touchInside(self.m_buildBG, x, y) then
		CCSafeNotificationCenter:call("postNotification", GOLDEXCHANGE_ADVERTISING_SCROLL)
		PopupViewController:call("removePopupView", self)
    elseif self.touchType > 0 and self.touchMoved == false then
        self:touchSelectGroup(self.touchType)
	end
end

function MonthCardGroupListView:update(dt)
end

function MonthCardGroupListView:initViewData()
    local itemData = self.m_data

    self.m_titleLabel:setString(getLang(self.m_name))
    if self.m_dollar then
        self.m_costBtn:setVisible(true)
        CCCommonUtilsForLua:call("setButtonSprite", self.m_costBtn, "btn_green3.png")
        CCCommonUtilsForLua:setButtonTitle(self.m_costBtn, self.m_dollar)
    else
        self.m_costBtn:setVisible(false)
    end

    local listViewSize = self.m_infoList:getContentSize()

     -- 基本信息描述滑动
    local scrollView = cc.ScrollView:create()
    scrollView:setViewSize(listViewSize)
    scrollView:setPosition(CCPoint(0,0))
    scrollView:setScale(1.0)
    scrollView:ignoreAnchorPointForPosition(true)
    scrollView:setDirection(kCCScrollViewDirectionVertical)
    scrollView:setClippingToBounds(true)
    scrollView:setBounceable(true)
    self.m_infoList:addChild(scrollView)
    self.m_scrollView = scrollView

    local height = 2
    local offsetH = 10

    -- 组合礼包
    self.groupItemlist = self:getGroupItemList()
    
    -- 具体内容部分
    self.groupNodeList = {}
    
    for key = #self.groupItemlist, 1, -1 do
        local groupList = self.groupItemlist[key]
        -- 先构建底框
        local touchNode = cc.Node:create()
        touchNode:setAnchorPoint(cc.p(0, 0))
        local nodeList = {}
        self.groupNodeList[key] = nodeList
        nodeList.touchNode = touchNode
        self.m_scrollView:addChild(touchNode)
        touchNode:setPositionY(height)

        local groupHeight = 6
        -- for i, group_item in pairs(groupList) do
        for i = #groupList, 1, -1 do
            local group_item = groupList[i]
            local cell = LuaGoldExchangeCommonCell.new({itemData = group_item, showType = 1})
            touchNode:addChild(cell)
            cell:refresh({itemData = group_item})
            local cellSize = cell:getContentSize()
            
            cell:setPositionX((listViewSize.width - cellSize.width)*0.5)
            cell:setPositionY(groupHeight)
            groupHeight = groupHeight + cellSize.height
        end

        -- 创建按钮
        local groupBtn = LibaoGroupShowView.createGetMoreGroupBtn(1)
        CCCommonUtilsForLua:call("setButtonTitle", groupBtn, getLang("9450000", "#"..key))
        touchNode:addChild(groupBtn)
        groupBtn:setEnabled(false)
        nodeList.groupBtn = groupBtn
        groupBtn:addHandleOfControlEvent(function(eventName,sender)
            self:touchSelectGroup(key)
        end, CCControlEventTouchUpInside)
        groupBtn:setPosition(cc.p(listViewSize.width*0.5, groupHeight + 35))
        groupHeight = groupHeight + 70
        groupHeight = groupHeight + 10

        local showBg = CCLoadSprite:call("createScale9Sprite", "bg_grey.png")
        showBg:setContentSize(cc.size(listViewSize.width, groupHeight))
        showBg:setPosition(cc.p(listViewSize.width*0.5, groupHeight*0.5))
        touchNode:addChild(showBg, -1)

        local showColorBg = CCLoadSprite:call("createScale9Sprite", "scale9ColorFrame.png")
        showColorBg:setContentSize(cc.size(listViewSize.width, groupHeight))
        showColorBg:setPosition(cc.p(listViewSize.width*0.5, groupHeight*0.5))
        local cbf1 = cc.blendFunc(gl.SRC_ALPHA, gl.ONE) --GL_ONE, can't find
        showColorBg:setBlendFunc(cbf1)
        
        -- showColorBg:setColor(cc.c3b(87, 146, 243))
        -- showColorBg:setColor(cc.c3b(0, 96, 255))
        showColorBg:setColor(cc.c3b(54, 235, 255))
        touchNode:addChild(showColorBg)
        showColorBg:setVisible(false)
        nodeList.showColorBg = showColorBg

        -- 将touchNode设置大小
        touchNode:setContentSize(cc.size(listViewSize.width, groupHeight))
        height = height + groupHeight + offsetH
    end


    -- 文字提示部分，底加描述
    local tipsNode = cc.Node:create()
    self.m_scrollView:addChild(tipsNode)
    local img = CCLoadSprite:call("createScale9Sprite", "bg_grey.png")
    tipsNode:addChild(img)

    local tipsContent = cc.Label:createWithSystemFont(getLang("9400929"), "Helvetica", 20, cc.size(0.0,0))
    tipsContent:setColor(cc.c3b(255, 213, 117))
    tipsContent:setAnchorPoint(cc.p(0, 1))
    tipsContent:setDimensions(listViewSize.width-20, 0)
    tipsNode:addChild(tipsContent)
    tipsContent:setPosition(cc.p(10, -10))
    local tipsSize = tipsContent:getContentSize()
    img:setContentSize(cc.size(listViewSize.width, tipsSize.height+20))
    img:setPosition(cc.p(listViewSize.width*0.5, 0 - tipsSize.height*0.5 - 10))
    height = height + (tipsSize.height+10) + offsetH
    tipsNode:setPositionY(height)

    scrollView:setContentSize(cc.size(listViewSize.width, height))
    if height > listViewSize.height then
        scrollView:setContentOffset(cc.p(0, listViewSize.height - height))
    else
        scrollView:setContentOffset(cc.p(0, listViewSize.height - height))
        scrollView:setTouchEnabled(false)
    end

    self:touchSelectGroup()
end

function MonthCardGroupListView:touchSelectGroup(index)
    if index == nil then
        index = LibaoCommonFunc.getGroupIndexById(self.m_data.mItemId)
        self.initIndex = index
    end
    if self.selectGroupIndex ~= index then
        if self.selectGroupIndex then
            self.groupNodeList[self.selectGroupIndex].showColorBg:setVisible(false)
            self.groupNodeList[self.selectGroupIndex].groupBtn:setEnabled(true)
        end
        self.groupNodeList[index].showColorBg:setVisible(true)
        self.groupNodeList[index].groupBtn:setEnabled(false)
        self.selectGroupIndex = index
    end
end

function MonthCardGroupListView:onClickCostBtn()
    if self.selectGroupIndex then
        
        if self.selectGroupIndex ~= self.initIndex then
            LibaoCommonFunc.setGroupIndexById(self.m_data.mItemId, self.selectGroupIndex)
        end

        LuaController:call("callPayment", self.m_data.mItemId, self.selectGroupIndex-1)

        PopupViewController:call("removePopupView", self)
    end
end

function MonthCardGroupListView:getGroupItemList()
    local itemList = {}
    
    for key, rewardList in pairs(self.m_data.options) do
        local itemTmpList = {}
        for _, reward in pairs(rewardList) do
            local newTbl = {}
            newTbl.type = 0
            local rewardType = tonumber(reward.type)
            if rewardType == RewardTypeConfig.R_GOODS then
                newTbl.itemId = reward.value.id
                newTbl.num = reward.value.num
            elseif rewardType == RewardTypeConfig.R_EQUIP then
                newTbl.itemId = reward.value.id
                newTbl.num = reward.value.num
                newTbl.type = 1
            else
                newTbl.num = reward.value
                newTbl.itemId = reward.type
            end
            itemTmpList[#itemTmpList + 1] = newTbl
        end
        itemList[key] = itemTmpList
    end
    return itemList
end
--------------------------------------------- 月卡模块End ---------------------------------------------------------
return MonthCardGroupListView



