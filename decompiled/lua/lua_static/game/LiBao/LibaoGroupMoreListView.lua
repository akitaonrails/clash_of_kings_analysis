local LibaoGroupMoreListView = class("LibaoGroupMoreListView",
    function()
        return PopupBaseView:create()
    end
)
LibaoGroupMoreListView.__index = LibaoGroupMoreListView

package.loaded["game.LiBao.LibaoCommonFunc"] = nil
local LibaoCommonFunc = require("game.LiBao.LibaoCommonFunc")
package.loaded["game.LiBao.LibaoGroupShowView"] = nil
local LibaoGroupShowView = require("game.LiBao.LibaoGroupShowView")

local LuaGoldExchangeCommonCell = Drequire("game.LiBao.LuaGoldExchangeCommonCell")

function LibaoGroupMoreListView:create(itemData)
	local view = LibaoGroupMoreListView.new()
	if view:initView(itemData) == false then
		return nil
	end
  	return view
end

function LibaoGroupMoreListView:initView(itemData)
	if self:init(true, 0) == false then
		print("LibaoGroupMoreListView init error")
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
		print("LibaoGroupMoreListView loadccb error")
		return false
	end
	local realSize = cc.Director:getInstance():getIFWinSize()
	self:setContentSize(realSize)
  	self:addChild(nodeccb)

  	local scale
  	self.nodeScale = 1
  	local offset = 0
  	local viewSize = nodeccb:getContentSize()
  	if self.m_bIsPad then
  		nodeccb:setScale(2)
  		self.nodeScale = 2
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

  	self.m_data = itemData
  	self:initViewData()

	CCSafeNotificationCenter:call("postNotification", GOLDEXCHANGE_ADVERTISING_STOP_SCROLL)
    return true
end

function LibaoGroupMoreListView:onEnter()
	self.m_entryId = self:getScheduler():scheduleScriptFunc(function(dt) self:update(dt) end, 1, false)
end

function LibaoGroupMoreListView:onExit()
	self:getScheduler():unscheduleScriptEntry(self.m_entryId)
end

function LibaoGroupMoreListView:onTouchBegan(x, y)
	-- print("LibaoGroupMoreListView onTouchBegan")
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
function LibaoGroupMoreListView:onTouchMoved(x, y)
	-- print("LibaoGroupMoreListView onTouchMoved")
    if self.touchType > 0 then
        if not self.touchMoved and ccpSquareDistance(cc.p(self.touchX, self.touchY), cc.p(x, y)) > 200 then
            self.touchMoved = true
        end
    end
end

function LibaoGroupMoreListView:onTouchEnded(x, y)
	-- print("LibaoGroupMoreListView onTouchEnded ")
	if self.touchType == -1 and not touchInside(self.m_buildBG, x, y) then
		CCSafeNotificationCenter:call("postNotification", GOLDEXCHANGE_ADVERTISING_SCROLL)
		PopupViewController:call("removePopupView", self)
    elseif self.touchType > 0 and self.touchMoved == false then
        self:touchSelectGroup(self.touchType)
	end
end

function LibaoGroupMoreListView:update(dt)
end

-- function LibaoGroupMoreListView:onClickCostBtn()
-- 	PopupViewController:call("getInstance"):call("removeAllPopupView")
--     LiBaoController.getInstance():callPayment(self.m_data.id)
-- end

function LibaoGroupMoreListView:initViewData()
    local itemData = self.m_data
    self.m_titleLabel:setString(getLang("9450001")) -- 9450001=更多组合
    CCCommonUtilsForLua:setButtonTitle(self.m_costBtn, getLang("190055"))  -- 190055=选择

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
    self.groupItemlist = LibaoCommonFunc.getGroupItemList(itemData)

    -- 具体内容部分
    self.groupNodeList = {}
    -- for key, groupList in pairs(self.groupItemlist) do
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
            cell:refresh({itemData = group_item, parentNode = self.m_infoList})
            -- cell:addGroupIconParticle()
            local cellSize = cell:getContentSize()
            dump("cellSize width:"..cellSize.width.." height:"..cellSize.height)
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

    local tipsContent = cc.Label:createWithSystemFont(getLang("9450002"), "Helvetica", 20, cc.size(0.0,0))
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

function LibaoGroupMoreListView:touchSelectGroup(index)
    if index == nil then
        index = LibaoCommonFunc.getGroupIndexById(self.m_data.id)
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

function LibaoGroupMoreListView:onClickCostBtn()
    if self.selectGroupIndex then
        if self.selectGroupIndex ~= self.initIndex then
            self.m_data.hasChangeGroup = true
            LibaoCommonFunc.setGroupIndexById(self.m_data.id, self.selectGroupIndex)
            CCSafeNotificationCenter:postNotification(GOLDEXCHANGE_SHOW_REFRESH)
            self.m_data.hasChangeGroup = false
        end
        CCSafeNotificationCenter:call("postNotification", GOLDEXCHANGE_ADVERTISING_SCROLL)
        PopupViewController:call("removePopupView", self)
    end
end

--------------------------------------------- 月卡模块End ---------------------------------------------------------
return LibaoGroupMoreListView



