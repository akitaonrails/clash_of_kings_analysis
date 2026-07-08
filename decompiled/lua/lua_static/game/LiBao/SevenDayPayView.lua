local SevenDayPayView = class("SevenDayPayView",
    function()
        return PopupBaseView:create()
    end
)
SevenDayPayView.__index = SevenDayPayView

-- 获取controller数据
local controllerPath = "game.LiBao.SevenDayPayController"
package.loaded[controllerPath] = nil
local controller = require(controllerPath)

local function addTestColor(node, color)
	-- if not color then
	-- 	color = 127
	-- end
	-- local size = node:getContentSize()
 --    local layer = cc.LayerColor:create(cc.c4b(color, color, color, 127), size.width, size.height)
 --    node:addChild(layer, -1)
end

-------------------------------------------- SevenDayPayCell Start --------------------------------------------
local SevenDayPayCellSize = CCSize(640, 235)
local SevenDayPayCell = class("SevenDayPayCell", function()
    return CCTableViewCell:new()
end)

function SevenDayPayCell:create(param)
	dump(" SevenDayPayCell is ~~~~~~~ create ~~~")
	--初始化界面
	self:setContentSize(SevenDayPayCellSize)

    local layer = cc.Layer:create()
    self:addChild(layer)
    layer:setContentSize(SevenDayPayCellSize)
	-- addTestColor(self)
	local itemData = param.itemData

	local  proxy = cc.CCBProxy:create()
	local ccbiURL = ""
	callItSelfCallFunc(LuaController, "doResourceByCommonIndex", 513, true)
	ccbiURL = "ccbi/Lua_SevenDayPayCell.ccbi"
	self.rootNode1 = {}
	self.rootNode2 = {}
  	local cell1 = CCBReaderLoad(ccbiURL,proxy, self.rootNode1)
	if cell1 == nil then
		Dprint("Lua_SevenDayPayCell loadccb error")
		return false
	end

  	local cell2 = CCBReaderLoad(ccbiURL,proxy, self.rootNode2)
	if cell2 == nil then
		Dprint("Lua_SevenDayPayCell loadccb error")
		return false
	end

	self:addChild(cell1)
	self:addChild(cell2)
	cell1:setContentSize(320, 195)
	cell2:setContentSize(320, 195)
	self.cell1 = cell1
	self.cell2 = cell2
	cell2:setPositionX(320)
	cell2:setVisible(false)

	self.descNode = param.descNode

	for i = 1, 2 do
		self["rootNode"..i]["m_btnReward"]:addHandleOfControlEvent(function(eventName,sender)
	    	self:onPayClick(i)
	    end, CCControlEventTouchUpInside)
	end

  	function onTouch(eventType, x, y)  
        if eventType == "began" then  
            return self:onTouchBegan(x, y)  
        elseif eventType == "moved" then  
            return self:onTouchMoved(x, y)  
        else  
            return self:onTouchEnded(x, y)  
        end
    end
    layer:setTouchEnabled(true)
    layer:registerScriptTouchHandler(onTouch)

	local function onNodeEvent(event)
		if event == "enter" then
			self:onEnter()
		elseif event == "exit" then
			self:onExit()
		end
	end
  	self:registerScriptHandler(onNodeEvent)
	self:refresh(param)
	return self
end

function SevenDayPayCell:onEnter()
	dump("SevenDayPayCell:onEnter ~~~~~~~~~~~AAAAAAAAAAAAA")
    self.m_entryId = self:getScheduler():scheduleScriptFunc(function(dt) self:update(dt) end, 1, false)
end

function SevenDayPayCell:onExit()
	dump("SevenDayPayCell:onExit ~~~~~~~~~~~BBBBBBBBBBBBB")
	self:getScheduler():unscheduleScriptEntry(self.m_entryId)
end

function SevenDayPayCell:refresh(param)
	self.itemData = param.itemData
	self.dataInfo = param.dataInfo
	self.countdown  = tonumber(self.dataInfo.countdown or "0")
	self.itemTbl = {{}, {}}
	self:setItemInfo(1)
	self:setItemInfo(2)
end

function SevenDayPayCell:onPayClick(index)
	local data = self.itemData[index]
	if data then
		self["rootNode"..index]["m_btnReward"]:setEnabled(false)
		-- LuaController:call("callPayment", data.id)
		local newData = clone(data)
		newData.id = newData.exchangeid
		local dict = luaTableToDict(newData)
		dump(data, "data is: ")
		dump(dict, "dict ~~~~")
		local goldExchangeItem = GoldExchangeItem:call("create1", dict)
		PayController:call("getInstance"):call("callPayment", goldExchangeItem)
    end
end

function SevenDayPayCell:setItemInfo(index)
	local data = self.itemData[index]
	local baseNode = self["cell"..index]
	if data then
		baseNode:setVisible(true)
	else
		baseNode:setVisible(false)
		return	
	end
	local rootNode = self["rootNode"..index]

	rootNode.m_sellNode:setVisible(false)
    rootNode.m_btnReward:setEnabled(false)
    rootNode.m_timeNode:setVisible(false)
    rootNode.m_btnTxt1:setString("")
    rootNode.m_btnTxt2:setString("")
    rootNode.m_lineSpr:setVisible(false)

	local stage = tonumber(data.stage)
	local curstage = tonumber(self.dataInfo.curstage)
	local countdown = tonumber(self.dataInfo.countdown)
    local resetSize = false
    if self.dataInfo.countdown ~= "0" then
    	if stage == curstage + 1 then
    		resetSize = true
    	end
    end

    -- if resetSize then
    if false then
        rootNode.m_bgSpr:setScaleY(1)
        rootNode.m_contentNode:setPositionY(0)
    else
        rootNode.m_bgSpr:setScaleY(0.8)
        rootNode.m_contentNode:setPositionY(-46)
    end

    rootNode.m_cellTitleTxt:setString(getLang("9000028", data.stage))
    rootNode.m_cellTitleTxt:setString(getLang(data.name))
	-- resettime 
    
    -- 热卖
    if data.hot == "1" then
    	rootNode.m_sellNode:setVisible(true)
        rootNode.m_sellTxt:setString(getLang("104933")) -- 104933=超值
    else
        rootNode.m_sellNode:setVisible(false)
    end

    -- 已购买
    local m_btnRewardTxt = ""
    if stage < curstage + 1 then
    	rootNode.m_btnTxt1:setVisible(false)
    	rootNode.m_btnTxt2:setVisible(false)
    	rootNode.m_lineSpr:setVisible(false)

    	CCCommonUtilsForLua:setButtonTitle(rootNode.m_btnReward, getLang("180015"))   -- 180015=已领取
	elseif stage > curstage + 1 then
    	rootNode.m_btnTxt1:setVisible(true)
    	rootNode.m_btnTxt2:setVisible(true)
    	rootNode.m_lineSpr:setVisible(true)

		local dollar2 = LuaController:call("getDollarString", data.price, "")
		local dollar = LuaController:call("getDollarString", data.dollar, data.product_id)
        rootNode.m_btnTxt1:setString(dollar2)
        rootNode.m_btnTxt2:setString(dollar)
        rootNode.m_lineSpr:setContentSize(CCSize(rootNode.m_btnTxt1:getContentSize().width+10, 6))
    	CCCommonUtilsForLua:setButtonTitle(rootNode.m_btnReward, "")   -- 180015=已领取
    else
    	rootNode.m_btnTxt1:setVisible(true)
    	rootNode.m_btnTxt2:setVisible(true)
    	rootNode.m_lineSpr:setVisible(true)

		local dollar2 = LuaController:call("getDollarString", data.price, "")
		local dollar = LuaController:call("getDollarString", data.dollar, data.product_id)
        rootNode.m_btnTxt1:setString(dollar2)
        rootNode.m_btnTxt2:setString(dollar)
        rootNode.m_lineSpr:setContentSize(CCSize(rootNode.m_btnTxt1:getContentSize().width+10, 6))
        CCCommonUtilsForLua:setButtonTitle(rootNode.m_btnReward, "")

        if self.dataInfo.countdown > 0 then
        	rootNode.m_btnReward:setEnabled(false)
        	rootNode.m_timeNode:setVisible(true)

			local timeStr = getLang("9000026")..format_time(self.dataInfo.countdown) --下档开启：
			rootNode.m_timeTxt:setString(timeStr)
			rootNode.m_timego:setPositionX(rootNode.m_timeTxt:getPositionX() - rootNode.m_timeTxt:getContentSize().width/2 - 10)
        else
        	rootNode.m_btnReward:setEnabled(true)
        end
    end

    local gold_doller = tonumber(data.gold_doller)
    local j = 0
    rootNode["m_iconNode1"]:removeAllChildren()
    if gold_doller > 0 then
        rootNode["m_rwdNode1"]:setVisible(true)
        rootNode["m_resNumTxt1"]:setString(data.gold_doller)
        rootNode["m_resNode1"]:setVisible(true)
        rootNode["m_goodsNode1"]:setVisible(false)

        local colorBgSprite = CCLoadSprite:createSprite("tool_3.png")
        CCCommonUtilsForLua:setSpriteMaxSize(colorBgSprite, 90,true)
        colorBgSprite:setPosition(46, 50)
        rootNode["m_iconNode1"]:addChild(colorBgSprite)

        local goldSprite = CCLoadSprite:createSprite("ui_gold.png")
        goldSprite:setScale(1.8)
        goldSprite:setPosition(46, 50)
        rootNode["m_iconNode1"]:addChild(goldSprite)
        j=1
    end

    local itemTbl = {}
    local vector1 = string.split(data.item, "|")
    for i = 1, 4 do
    	local nodeIndex = i + j
    	if nodeIndex > 4 then

    	elseif i > #vector1 then
    		rootNode["m_rwdNode"..nodeIndex]:setVisible(false)
    	else
    		rootNode["m_rwdNode"..nodeIndex]:setVisible(true)
    		local vector2 = string.split(vector1[i], ";")
    		CCCommonUtilsForLua:createGoodsIcon(vector2[1], rootNode["m_iconNode"..nodeIndex], CCSize(92, 92))
    		rootNode["m_goodNumTxt"..nodeIndex]:setString(vector2[2])
    		rootNode["m_goodsNode"..nodeIndex]:setVisible(true)
    		rootNode["m_resNode"..nodeIndex]:setVisible(false)
    		itemTbl[nodeIndex] = vector2[1]
    	end
    end

    self.itemTbl[index] = itemTbl
end

function SevenDayPayCell:onTouchBegan(x, y)
	dump("SevenDayPayCell:onTouchBegan ~~~~~~~~~~~~~~~~~~ ")
	self.touchItem = false
	if not self:isVisible(true) then
		return false
	end
	for i = 1, 2 do
		local itemTbl = self.itemTbl[i]
		local rootNode = self["rootNode"..i]
		for key, itemId in pairs(itemTbl) do
			if touchInside(rootNode["m_iconNode"..key], x, y) then
				self.descNode:setVisible(true)
				local name = CCCommonUtilsForLua:getPropById(itemId, "name")
				local content = CCCommonUtilsForLua:getPropById(itemId, "description")
				self.descNode:call("setItemNameAndContent", getLang(name), getLang(content))
				local size = self.descNode:getContentSize()
				self.descNode:setPositionY(size.height*0.5)
				-- self.descNode:setAnchorPoint(cc.p(0.5, 0))
				self.touch_x = x
				self.touch_y = y
				self.touchItem = true
				return true
			end
		end
	end
end
function SevenDayPayCell:onTouchMoved(x, y)
	dump("SevenDayPayCell:onTouchMoved ~~~~~~~~~~~~~~~~~~ ")
	if self.touchItem then
		if cc.pGetDistance(cc.p(self.touch_x, self.touch_y), cc.p(x,y)) > 20 then
			self.descNode:setVisible(false)
			self.touchItem = false
		end
	end
	
end
function SevenDayPayCell:onTouchEnded(x, y)
	dump("SevenDayPayCell:onTouchEnded ~~~~~~~~~~~~~~~~~~ ")
	if self.touchItem then
		self.descNode:setVisible(false)
		self.touchItem = false
	end
end

function SevenDayPayCell:update()
	local curstage = tonumber(self.dataInfo.curstage)
	for i = 1, 2 do
		if self.itemData[i] then
			local stage = tonumber(self.itemData[i].stage)
			if stage == curstage + 1 then
				local rootNode = self["rootNode"..i]
				if self.dataInfo.countdown > 0 then
		        	rootNode.m_btnReward:setEnabled(false)
		        	rootNode.m_timeNode:setVisible(true)

					local timeStr = getLang("9000026")..format_time(self.dataInfo.countdown) --下档开启：
					rootNode.m_timeTxt:setString(timeStr)
					rootNode.m_timego:setPositionX(rootNode.m_timeTxt:getPositionX() - rootNode.m_timeTxt:getContentSize().width/2 - 10)
		        else
		        	rootNode.m_btnReward:setEnabled(true)
		            rootNode.m_timeNode:setVisible(false)
				end
			end
		end
	end
end
-------------------------------------------- SevenDayPayCell End --------------------------------------------

function SevenDayPayView:create()
	local view = SevenDayPayView.new()
	if view:initView() == false then
		return nil
	end
  	return view
end

function SevenDayPayView:initView()
	if self:init(true, 0) == false then
		dump("SevenDayPayView init error")
    	return false	
	end

	controller.init()

	self:setHDPanelFlag(true)
	callItSelfCallFunc(LuaController, "doResourceByCommonIndex", 7, true)
	callItSelfCallFunc(LuaController, "doResourceByCommonIndex", 11, true)
	callItSelfCallFunc(LuaController, "doResourceByCommonIndex", 305, true)
	callItSelfCallFunc(LuaController, "doResourceByCommonIndex", 310, true)
	callItSelfCallFunc(LuaController, "doResourceByCommonIndex", 500, true)
	callItSelfCallFunc(LuaController, "doResourceByCommonIndex", 509, true)
	callItSelfCallFunc(LuaController, "doResourceByCommonIndex", 513, true)
	self.m_bIsPad = CCCommonUtilsForLua:isIosAndroidPad()
	local  proxy = cc.CCBProxy:create()
	local ccbiURL = ""
	ccbiURL = "ccbi/Lua_SevenDayPayView.ccbi"
  	local ccbNode = CCBReaderLoad(ccbiURL,proxy, self)
	if ccbNode == nil then
		dump("SevenDayPayView loadccb error")
		return false
	end
	self.ccbNode = ccbNode
	local realSize = cc.Director:getInstance():getIFWinSize()
	self:setContentSize(realSize)
  	self:addChild(ccbNode)
	if self.m_bIsPad then
  		ccbNode:setScale(2.4)
  	else
  		local extH = self:call("getExtendHeight")
  		ccbNode:setPositionY(extH)

  		local size = self.m_listNode1:getContentSize()
  		self.m_listNode1:setContentSize(CCSize(size.width, size.height + extH))
  		-- addTestColor(self.m_listNode1)
  		self.m_listNode1:setVisible(true)

  		local size = self.m_rotateNode:getContentSize()
  		self.m_rotateNode:setContentSize(CCSize(size.width, size.height + extH))
  		self.m_rotateNode:setPositionY(self.m_rotateNode:getPositionY() + extH)

  		local viewBgSize = self.m_viewBg:getContentSize()
  		self.m_viewBg:setContentSize(CCSize(viewBgSize.width, viewBgSize.height + extH))
  	end
  	self:newPageViewFit()

	local function onNodeEvent(event)
		if event == "enter" then
			self:onEnter()
		elseif event == "exit" then
			self:onExit()
		end
	end
  	self.ccbNode:registerScriptHandler(onNodeEvent)
  	self:registerTouchFuncs()

    CCCommonUtilsForLua:setButtonTitle(self.m_tabBtn1, getLang("9000023"))   -- 9000023    特惠礼包
    CCCommonUtilsForLua:setButtonTitle(self.m_tabBtn2, getLang("9000024"))   -- 9000024    睿智礼包
    CCCommonUtilsForLua:setButtonTitle(self.m_tabBtn3, getLang("9000025"))   -- 9000025    尊享礼包
    self.m_tuikuanTxt:setString(getLang("180089"))  -- 180089    本活动所购买的礼包道具不支持退款
    self.m_midTxt:setString(getLang("180147")) -- 180147    连续购买阶段奖励可获得更多超值好礼[点击宝箱查看详情奖励）

    -- 弹出tips
    local descNode = CommonItemDescNode:call("create", "", "", false)
    self.m_descNode:addChild(descNode)
    descNode:setVisible(false)
    self.descNode = descNode

    self.m_oldPageNode:setVisible(false)
    self.m_rotateNode:setVisible(false)
    self.m_rwdStageIds = {}

    local str = CCCommonUtilsForLua:getPropById("99032", "k4")
    local tbl = string.split(str, ";")
    self.typeFlag = {}
    for _, key in pairs(tbl) do
    	local newKey = tonumber(key) + 1
    	self.typeFlag[newKey] = true
    end

    dump(self.typeFlag, " typeFlag is: ")
    self.newPageStep = 0
	self.newPageNeedUpdate = false
    self:getDataInfo(1)


    return true
end

-- 注册回调
function SevenDayPayView:registerDayInfoObserver(page)
    local function callBack(ref)
    	dump("getNotify~~~~~ page is: "..page)
    	self:hasGotDayInfo(page)
    end
    local t = tolua.cast(self, "cc.Node")
    local handler = t:registerHandler(callBack)
    local strKey = controller.pageNoticeKey..page
    dump(" registerDayInfoObserver ~~~~~~~~~~~~~ page is: "..page)
    CCSafeNotificationCenter:call("registerScriptObserver", self, handler, strKey)
end

function SevenDayPayView:onEnter()
	dump("SevenDayPayView enter ~~~~~~~~~~~")
	self.m_titleTxt:setString(getLang("9000029"))
	UIComponent:call("getInstance"):call("showPopupView", 1)
	self.m_entryId = self:getScheduler():scheduleScriptFunc(function(dt) self:update(dt) end, 0.05, false)

	self:registerDayInfoObserver(1)
	self:registerDayInfoObserver(2)
	self:registerDayInfoObserver(3)

	local function onBuyFinish(ref)
		-- PopupViewController:call("getInstance"):call("goBackPopupView")
		YesNoDialog:show(getLang("E100076"), nil)  --E100076=支付成功！
		self:getDataInfo(self.m_pageIndex, true)
    end
    local t = tolua.cast(self, "cc.Node")
    local handler = t:registerHandler(onBuyFinish)
    CCSafeNotificationCenter:call("registerScriptObserver", self, handler, "SevenDayPayFinish")

	local function onDrawReward(ref)
		self:newPageGetDrawReward(true)
    end
    local t = tolua.cast(self, "cc.Node")
    local handler = t:registerHandler(onDrawReward)
    CCSafeNotificationCenter:call("registerScriptObserver", self, handler, "SevenDayDrawReward")

	local function onDrawRewardFaild(ref)
		self:newPageGetDrawReward(false)
    end
    local t = tolua.cast(self, "cc.Node")
    local handler = t:registerHandler(onDrawRewardFaild)
    CCSafeNotificationCenter:call("registerScriptObserver", self, handler, "SevenDayDrawReward1")
end

function SevenDayPayView:onExit()
	dump("SevenDayPayView onExit ~~~~~~~~~~~")
	self:getScheduler():unscheduleScriptEntry(self.m_entryId)

	CCSafeNotificationCenter:call("unregisterScriptObserver", self, controller.pageNoticeKey.."1")
	CCSafeNotificationCenter:call("unregisterScriptObserver", self, controller.pageNoticeKey.."2")
	CCSafeNotificationCenter:call("unregisterScriptObserver", self, controller.pageNoticeKey.."3")

    CCSafeNotificationCenter:call("unregisterScriptObserver", self, "SevenDayPayFinish")
    CCSafeNotificationCenter:call("unregisterScriptObserver", self, "SevenDayDrawReward")
    CCSafeNotificationCenter:call("unregisterScriptObserver", self, "SevenDayDrawReward1")

	controller.onExit()
end

function SevenDayPayView:update(dt)
	-- self:oldPageViewUpdate(dt)
	if not self.curDataInfo then
		return
	end

	if self.curDataInfo.countdown > 0 then
		self.curDataInfo.countdown = self.curDataInfo.countdown - dt
		if self.curDataInfo.countdown < 0 then
			self.curDataInfo.countdown = 0
			self.newPageNeedUpdate = true
		end
	end
	-- 重置时间到了，重新获取数据
	if self.newPageNeedUpdate then
		self.newPageNeedUpdate = false
		controller.get7DayInfoByPage(self.m_pageIndex)
		self.curDataInfo.countdown = -1
	end

	if self.typeFlag[self.m_pageIndex] then
		self:newPageUpdate(dt)
	else

	end
end

function SevenDayPayView:onTouchBegan(x, y)
	if self.typeFlag[self.m_pageIndex] then
		return self:onNewPageTouchBegan(x, y)
	else

	end
end

function SevenDayPayView:onTouchMoved(x, y)
	if self.typeFlag[self.m_pageIndex] then
		return self:onNewPageTouchMoved(x, y)
	else

	end
end

function SevenDayPayView:onTouchEnded(x, y)
	if self.typeFlag[self.m_pageIndex] then
		return self:onNewPageTouchEnded(x, y)
	else

	end
end

function SevenDayPayView:onTabBtn1Click()
	dump(" SevenDayPayView:onTabBtn1Click() ~~~~~~~")
	self:getDataInfo(1)
end

function SevenDayPayView:onTabBtn2Click()
	dump(" SevenDayPayView:onTabBtn2Click() ~~~~~~~")
	self:getDataInfo(2)
end

function SevenDayPayView:onTabBtn3Click()
	dump(" SevenDayPayView:onTabBtn3Click() ~~~~~~~")
	self:getDataInfo(3)
end

function SevenDayPayView:onStageBtn1Click()
	dump(" SevenDayPayView:onStageBtn1Click() ~~~~~~~")
	self:onStageBtnClick(1)
end

function SevenDayPayView:onStageBtn2Click()
	dump(" SevenDayPayView:onStageBtn2Click() ~~~~~~~")
	self:onStageBtnClick(2)
end

function SevenDayPayView:onStageBtn3Click()
	dump(" SevenDayPayView:onStageBtn3Click() ~~~~~~~")
	self:onStageBtnClick(3)
end

function SevenDayPayView:onStageBtnClick(page)
	local stageTbl = self.m_rwdStageIds[self.m_pageIndex]
	if not stageTbl[page] then
		return
	end
	dump(" SevenDayPayView:onStageBtnClick() ~~~~~~ page: "..page.." id is: "..stageTbl[page])
	dump("self.m_stageBtnFlag[page]  is: "..tostring(self.m_stageBtnFlag[page]))
	if self.m_stageBtnFlag[page] then
		local baseNode = self["m_stageParNode"..page]
		baseNode:removeAllChildren()
		for i = 0, 4 do
			local particle = ParticleController:call("createParticle", "LimitChest_"..i, {0, 0})
			baseNode:addChild(particle)
		end
  		controller.RwdCommand(self.m_pageIndex, stageTbl[page])
	else
		controller.loodReward(stageTbl[page])
	end
end

function SevenDayPayView:getDataInfo(page, isInit)
	if self.newPageStep ~= 0 then
		return 
	end
	self.m_pageIndex = page

	for i = 1, 3 do
		self["m_tabBtn"..i]:setEnabled(page ~= i)
	end
	self.m_listNode1:setVisible(false)
	controller.get7DayInfoByPage(page, isInit)
end

-- 取到数据的回调
function SevenDayPayView:hasGotDayInfo(page)
	dump(page, "hasGotDayInfo ~~~~~~")
	-- if self.m_pageIndex ~= page then
	-- 	return
	-- end
	self.curDataInfo = controller.getGoldList(page)
	if not self.curDataInfo then
		return
	end

	if self.typeFlag[page] and self.curDataInfo.luckdrawcofig then
		self:initNewPageView(page)
	else
		self.typeFlag[page] = false
		self:initOldPageView(page)
	end
end

--------------------------------- 老的7日逻辑 Start---------------------------------
function SevenDayPayView:initOldPageView(page)
	dump(" SevenDayPayView:initOldPageView page is: "..tostring(page))
	self.m_oldPageNode:setVisible(true)
	self.m_rotateNode:setVisible(false)

	local dataInfo = self.curDataInfo
	local goldList = self.curDataInfo.datas
    local gold_doller = 0
    local percent = 0

    -- upNode逻辑
    for i = 1, 3 do
    	self["m_upNode"..i]:setVisible(i == page)
    end
    for key, goldItem in pairs(goldList) do
    	if goldItem.item == "" then
    		goldList[key] = nil
    	else
    		gold_doller = gold_doller + tonumber(goldItem.gold_doller)
    		percent = percent + tonumber(goldItem.percent)
    	end
    end

    self["m_goldLabel"..page]:setString(tostring(gold_doller))
    self["m_percentTxt"..page.."1"]:setString(getLang("9000027"))
    self["m_percentTxt"..page.."2"]:setString(percent.."%")

    -- 中间node逻辑
    local curstage = dataInfo.curstage
    local stageCount = #goldList

    local rwdStageVec = {}  -- 可领奖阶段号
    local rwdStageVecId = {} -- 可领奖阶段id
    local gotRwdVec = {} -- 以领奖阶段号

    for i = 1, stageCount do
    	local goldItem = goldList[i]
    	local stage_id = goldItem.id or ""
    	-- 可领奖阶段号
    	if dataInfo.can_receive_reward then
    		local tbl = string.split(dataInfo.can_receive_reward, ";")
    		for key, value in pairs(tbl) do
    			if value == stage_id then
    				rwdStageVec[#rwdStageVec+1] = tostring(goldItem.stage)
    				rwdStageVecId[#rwdStageVecId + 1] = stage_id
					break;
    			end
    		end
    	end

    	-- 以领奖阶段号
    	if dataInfo.receive_reward then
    		local tbl = string.split(dataInfo.receive_reward, ";")
    		for key, value in pairs(tbl) do
    			if value == stage_id then
    				gotRwdVec[#gotRwdVec+1] = tostring(goldItem.stage)
					break;
    			end
    		end
    	end
    end


    if stageCount>0 then
        self.m_midProgress:setScaleX(curstage/stageCount)
    end

    self.m_stageBtnFlag = {}
    for i = 1, 3 do
    	if rwdStageVec[i] then
    		self["m_stageNode"..i]:setPositionX((500/7)*rwdStageVec[i]-250)
    		self["m_stageTxt"..i]:setString(getLang("9000028", rwdStageVec[i]))   -- 阶段{0}
    		self["m_stageOpenNode"..i]:setVisible(false)
    		self["m_stageCloseNode"..i]:setVisible(true)
    		self.m_stageBtnFlag[i] = false
    		local parNode = self["m_stageParNode"..i]
    		parNode:removeAllChildren()
    		-- dump("curIndex "..i.." curstage is: "..curstage.." and stageVec num is: "..rwdStageVec[i])
    		if curstage >= rwdStageVec[i] then
    			for j = 0, 2 do
    				local particle = ParticleController:call("createParticle", "LimitChestUI_"..tostring(j), {0, 0})
    				parNode:addChild(particle)
    			end
    			self.m_stageBtnFlag[i] = true
    			for j = 1, 3 do
    				
    				if gotRwdVec[j] == rwdStageVec[i] then
    					parNode:removeAllChildren()
    					self["m_stageOpenNode"..i]:setVisible(true)
    					self["m_stageCloseNode"..i]:setVisible(false)
    					self.m_stageBtnFlag[i] = false
    				end
    			end
    		end
    	end
    end

    local tagNode = self.m_stageParNode3_bg:getChildByTag(999)
    if not tagNode then
	    self.m_stageParNode3_bg:removeAllChildren();
	    tagNode = cc.Node:create()
	    self.m_stageParNode3_bg:addChild(tagNode)
	    tagNode:setTag(999)
	    for i = 0, 1 do
	    	local particle = ParticleController:call("createParticle", "LimitChestbg_"..tostring(i),{0, 0})
	    	self.m_stageParNode3_bg:addChild(particle)
	    end
	end

	self.m_rwdStageIds[page] = rwdStageVecId

    -- m_rwdStageIds 暂时还没梳理逻辑，需要重新整理
    -- local rwdCount = #rwdStageVecId
    -- if rwdCount > 3 then
    -- 	rwdCount = 3
    -- end
    -- for i = 1, 3 do
    -- 	m_rwdStageIds
    -- end

    self:setOldTable(page)
end

function SevenDayPayView:setOldTable(page)
	-- local dataInfo = self.curDataInfo
	local goldList = self.curDataInfo.datas

	local k = 1
	local goldTableData = {}
	while goldList[k] do
		goldTableData[#goldTableData + 1] = {goldList[k], goldList[k+1]}
		k = k+2
	end
	-- dump(goldTableData, "goldTableData is: ")
	self.goldTableData = goldTableData
	self.m_listNode1:setVisible(true)

	if self._tableviewList then
		self._tableviewList:resetListByNumChange(#self.goldTableData)
	else
		local listViewSize = self.m_listNode1:getContentSize()

		local function createFunc(index)
	        local item = SevenDayPayCell.new()
	        return item:create({
	            viewSize = listViewSize, 
	            itemData = self.goldTableData[index+1],
	        	dataInfo = self.curDataInfo,
	        	descNode = self.descNode
	        })
	    end

	    local function refreshFunc(cell, index)
	        cell:refresh({
	        	itemData = self.goldTableData[index+1],
	        	dataInfo = self.curDataInfo
	        	})
	    end

	    local function cellSizeFunc(cell, index)
		    local itemSize = SevenDayPayCellSize
	    	return itemSize
	    end

		self._tableviewList = require("game.utility.TableViewExt").new({
	        size        = listViewSize,
	        direction   = kCCScrollViewDirectionVertical,
	        createFunc  = createFunc,
	        refreshFunc = refreshFunc,
	        -- cellSizeFunc = cellSizeFunc,
	        cellNum     = #self.goldTableData,
	        cellSize    = SevenDayPayCellSize,

	    })

	    self.m_listNode1:addChild(self._tableviewList)
	    self.listViewSize = listViewSize
	end
end
--------------------------------- 老的7日逻辑 Ended---------------------------------
--------------------------------- 新的7日逻辑 Start---------------------------------

-------------------------------------------- SevenDayPayNewCell Start --------------------------------------------
local SevenDayPayNewCellSize = CCSize(640, 230)
local SevenDayPayNewCell = class("SevenDayPayNewCell", function()
    return CCTableViewCell:new()
end)

function SevenDayPayNewCell:create(param)
	dump(" SevenDayPayNewCell is ~~~~~~~ create ~~~")
	--初始化界面
	self:setContentSize(SevenDayPayNewCellSize)

    local layer = cc.Layer:create()
    self:addChild(layer)
    layer:setContentSize(SevenDayPayNewCellSize)
	-- addTestColor(self)
	local itemData = param.itemData

	local  proxy = cc.CCBProxy:create()
	local ccbiURL = ""
	callItSelfCallFunc(LuaController, "doResourceByCommonIndex", 513, true)
	ccbiURL = "ccbi/Lua_SevenDayPayNewCell.ccbi"
  	local cell1 = CCBReaderLoad(ccbiURL,proxy, self)
	if cell1 == nil then
		Dprint("Lua_SevenDayPayNewCell loadccb error")
		return false
	end

	self:addChild(cell1)
	self:refresh(param)
	return self
end

function SevenDayPayNewCell:onEnter()
	-- dump("SevenDayPayNewCell:onEnter ~~~~~~~~~~~AAAAAAAAAAAAA")
 --    self.m_entryId = self:getScheduler():scheduleScriptFunc(function(dt) self:update(dt) end, 1, false)
end

function SevenDayPayNewCell:onExit()
	-- dump("SevenDayPayNewCell:onExit ~~~~~~~~~~~BBBBBBBBBBBBB")
	-- self:getScheduler():unscheduleScriptEntry(self.m_entryId)
end

function SevenDayPayNewCell:refresh(param)
	self.itemData = param.itemData
	self.dataInfo = param.dataInfo
	local data = self.itemData
	local gold_doller = tonumber(data.gold_doller)

	for i=1, 3 do
		self["m_itemInfoNode"..i]:setVisible(false)
	end
    j = 0
    if gold_doller > 0 then
    	local baseNode = self["m_itemInfoNode1"]
    	baseNode:setVisible(true)
    	baseNode:getChildByTag(1):removeAllChildren()
        local colorBgSprite = CCLoadSprite:createSprite("tool_3.png")
        CCCommonUtilsForLua:setSpriteMaxSize(colorBgSprite, 60,true)
    	baseNode:getChildByTag(1):addChild(colorBgSprite)
        local goldSprite = CCLoadSprite:createSprite("ui_gold.png")
        goldSprite:setScale(1.2)
        baseNode:getChildByTag(1):addChild(goldSprite)

        baseNode:getChildByTag(2):setString(getLang("101134"))
        baseNode:getChildByTag(3):setString(data.gold_doller)
        j=1
    end

    local itemTbl = {}
    local vector1 = string.split(data.item, "|")
    for i = 1, 3 do
    	local nodeIndex = i + j
    	if nodeIndex > 3 then

    	elseif i > #vector1 then
    		
    	else
	    	local baseNode = self["m_itemInfoNode"..nodeIndex]
	    	baseNode:setVisible(true)
    		baseNode:getChildByTag(1):removeAllChildren()

    		local vector2 = string.split(vector1[i], ";")
	    	CCCommonUtilsForLua:createGoodsIcon(vector2[1], baseNode:getChildByTag(1), CCSize(60, 60))

	    	local name = CCCommonUtilsForLua:getPropById(vector2[1], "name")
		    baseNode:getChildByTag(2):setString(getLang(name))
		    baseNode:getChildByTag(3):setString(vector2[2])
    	end
    end

end
-------------------------------------------- SevenDayPayNewCell Ended --------------------------------------------

function SevenDayPayView:newPageViewFit()
	-- 适配原则，根据屏幕大小
	local contentSize = self.m_rotateNode:getContentSize()
	local viewSize = self.m_panelBaseNode:getContentSize()
	local scale = contentSize.height / viewSize.height
	if scale > 1 then
		scale = 1
	end
	self.nodeScale = scale
	if CCCommonUtilsForLua:isIosAndroidPad() then
		self.nodeScale = scale*2.4
	end
	dump(" newPageViewFit contentSize.height: "..contentSize.height.." viewSize.height: "..viewSize.height.." scale is: "..scale)
	self.m_panelBaseNode:setScale(scale)
	local posy = self.m_panelMidLineNode:getPositionY()
	local panelBasePosy = self.m_panelBaseNode:getPositionY()
	local exth = self:call("getExtendHeight")
	local newPosy = panelBasePosy - (viewSize.height - posy)*scale
	self.m_midLineNode:setPositionY(newPosy)
	dump(" m_midLineNode posy: "..posy.." newPosy: "..newPosy.." scale is: "..scale)

	addTestColor(self.m_stageListNode)
	local offset = self.m_tagNode1:getParent():getPositionY() - newPosy
	dump(" self.m_tagNode1:getPositionY() is: "..self.m_tagNode1:getPositionY().." newPosy is: "..newPosy)
	addWrapSprite(self.m_tagNode1, "Lord_equipment_zhuzi3.png", offset-60)
	addWrapSprite(self.m_tagNode2, "Lord_equipment_zhuzi3.png", offset-60)
	dump(" exth is: "..tostring(exth))
	addWrapSprite(self.m_downWallNode, "activity1_wall.png", newPosy + exth)
	self.m_downWallNode:setScale(1.2)
	self.m_tipsLabel:setString(getLang("9400597"))

	CCCommonUtilsForLua:setButtonTitle(self.m_btnDrawReward, getLang("9400598"))
	self.m_leftTimeLbl:setString(getLang("9400599", 0))
	self.m_leftTimeNum:setVisible(false)

	local scrollView = cc.ScrollView:create()
	local viewSize = self.m_tipsRollNode:getContentSize()
    scrollView:setViewSize(viewSize)
    scrollView:setPosition(CCPoint(0,0))
    scrollView:ignoreAnchorPointForPosition(true)
    scrollView:setDirection(kCCScrollViewDirectionHorizontal)
    scrollView:setClippingToBounds(true)
    scrollView:setBounceable(true)
    self.m_tipsRollNode:addChild(scrollView)
    self.m_tipsRollNode:setVisible(false)
    scrollView:setTouchEnabled(false)
    local m_rollLabel = cc.Label:createWithSystemFont("", "Helvetica", 22, cc.size(0.0,0))
    m_rollLabel:setAnchorPoint(cc.p(0, 0.5))
    scrollView:addChild(m_rollLabel)
    self.m_rollScrollView = scrollView
    self.m_rollLabel = m_rollLabel

    self.rollinfo = {}
	for i = 1, 3 do    
	    self.rollinfo[i] = {}
	    self.rollinfo[i].m_rollTime = 0
	    self.rollinfo[i].m_rollStartSgin = 0
	    self.rollinfo[i].m_labelList = {}
	    self.rollinfo[i].m_rollIndex = 0
	end
end

function SevenDayPayView:initNewPageView(page)
	dump(" SevenDayPayView:initNewPageView ~page is: "..tostring(page))
	self.m_oldPageNode:setVisible(false)
	self.m_rotateNode:setVisible(true)

	local dataInfo = self.curDataInfo
	local goldList = self.curDataInfo.datas

	-- 上方滚动逻辑
	for key, draw in pairs(self.curDataInfo.drawhistory) do
		local tmp = self.rollinfo[page].m_labelList
		local has = false
		for _, LabelInfo in pairs(tmp) do
			if LabelInfo.id == draw.id 
				and LabelInfo.time == draw.time 
				and LabelInfo.name == draw.name
				then
				has = true
			end
		end

		if not has then
			tmp[#tmp + 1] = draw
		end
	end

	self.newPageStep = 0
	self:initNewPagePanelData()
	self:setNewTable()
end

function SevenDayPayView:initNewPagePanelData()
	self.m_nodeLight:setVisible(false)
	self.m_leftTimeLbl:setString(getLang("9400599", self.curDataInfo.drawcount))
	dump("self.curDataInfo.drawcount is: "..self.curDataInfo.drawcount)
	if self.curDataInfo.drawcount == 0 then
		self.m_btnDrawReward:setEnabled(false)
	else
		self.m_btnDrawReward:setEnabled(true)
	end
	local luckDrawData = CCCommonUtilsForLua:getGroupByKey("luck_draw")
	local rewardData = self.curDataInfo.luckdrawcofig
	self.luckDrawData = {}
	for key, value in pairs(luckDrawData) do
		self.luckDrawData[value.id] = value
	end
	-- <ItemSpec id="85050" type="0" buff="505238" rate="100" color="1" name="9400604" description="9400605" icon="wa_a_4" num1="10" num2="20"/>
	-- 奖励信息
	local curTime = getWorldTime()
	for i, reward in pairs(rewardData) do
		-- dump(reward, "reward ["..i.."] is: ")
		local m_picNode = self["m_picNode"..i]
		local baseNode = self["m_node"..i]
		m_picNode:removeAllChildren(true)
		local luckDraw = luckDrawData[reward.id]
		if luckDraw then
	        local colorBgSprite = CCLoadSprite:createSprite("tool_"..luckDraw.color..".png")
	        CCCommonUtilsForLua:setSpriteMaxSize(colorBgSprite, 108,true)
	        m_picNode:addChild(colorBgSprite)
	        local goldSprite = CCLoadSprite:createSprite(luckDraw.icon .. ".png")
	        CCCommonUtilsForLua:setSpriteMaxSize(goldSprite, 106,true)
	        m_picNode:addChild(goldSprite)
	        if rewardData.endTime and rewardData.endTime > curTime then
	        	baseNode:getChildByTag(2):setVisible(true)
		        baseNode:getChildByTag(3):setVisible(true)
		        local time = format_time(rewardData.endTime - curTime)
		        baseNode:getChildByTag(3):setString(time)
	        else
		        baseNode:getChildByTag(2):setVisible(false)
		        baseNode:getChildByTag(3):setVisible(false)
		    end
	    end
	end
	-- 
end

function SevenDayPayView:setNewTable()
	local dataInfo = self.curDataInfo
	local goldList = self.curDataInfo.datas

	if self.newTableviewList then
		self.newTableviewList:resetListByNumChange(#self.curDataInfo.datas)
	else
		local listViewSize = self.m_stageListNode:getContentSize()
		local function createFunc(index)
	        local item = SevenDayPayNewCell.new()
	        return item:create({
	            viewSize = listViewSize, 
	            itemData = self.curDataInfo.datas[index+1],
	        })
	    end

	    local function refreshFunc(cell, index)
	        cell:refresh({
	        	itemData = self.curDataInfo.datas[index+1],
	        	})
	    end

		self.newTableviewList = require("game.utility.TableViewExt").new({
	        size        = listViewSize,
	        direction   = kCCScrollViewDirectionHorizontal,
	        createFunc  = createFunc,
	        refreshFunc = refreshFunc,
	        -- cellSizeFunc = cellSizeFunc,
	        cellNum     = #self.curDataInfo.datas,
	        cellSize    = SevenDayPayNewCellSize,
	    })

	    self.m_stageListNode:addChild(self.newTableviewList)
	    self.newTableviewListViewSize = listViewSize
	    self.newTableviewList:setTouchEnabled(false)
	end

    self.newTableviewListMinOffset = self.newTableviewList:minContainerOffset()
    self.newTableviewListMaxOffset = self.newTableviewList:maxContainerOffset()

    local curstage = tonumber(self.curDataInfo.curstage) + 1
    self:setStageInfoData(curstage, true)
end

function SevenDayPayView:setStageInfoData(index, isScroll)
	dump(" setStageInfoData index is: "..index)
	-- 新版界面当前stage
	self.curNewStageIndex = index
	self.m_stageTimeLabel:setString(getLang(tostring(9000032 + index)))
	local yeqianNode = self.m_pointNode:getChildByTag(8)
	yeqianNode:setPositionX(self.m_pointNode:getChildByTag(index):getPositionX())
	
	if isScroll then
		local offX = 0 - (index-1)*SevenDayPayNewCellSize.width
		self.newTableviewList:setContentOffset(cc.p(offX, 0), isEnd)
	end

	local data = self.curDataInfo.datas[index]
	local curstage = tonumber(self.curDataInfo.curstage)

	self.m_normalKeyNode:setPositionY(0)
	self.m_countDownLbl:setVisible(false)
	local btnBuyTitle = ""
	if tonumber(data.stage) == curstage + 1 then
		local countdown = self.curDataInfo.countdown
		if self.curDataInfo.countdown > 0 then
			local timeStr = getLang("9000026")..format_time(self.curDataInfo.countdown) --下档开启：
			self.m_countDownLbl:setVisible(true)
			self.m_countDownLbl:setString(timeStr)
			self.m_normalKeyNode:setPositionY(8)
			self.m_btnBuy:setEnabled(false)
		else
			self.m_btnBuy:setEnabled(true)
		end
		self.m_normalKeyNode:setVisible(true)
	else
		self.m_btnBuy:setEnabled(false)
		if tonumber(data.stage) < curstage + 1 then
			self.m_normalKeyNode:setVisible(false)
			btnBuyTitle = getLang("180015")
		else
			self.m_normalKeyNode:setVisible(true)
		end
	end
	CCCommonUtilsForLua:setButtonTitle(self.m_btnBuy, btnBuyTitle)

	local dollar2 = LuaController:call("getDollarString", data.price, "")
	local dollar = LuaController:call("getDollarString", data.dollar, data.product_id)
	self.m_oldPriceLabel:setString(dollar2)
	self.m_newPriceLabel:setString(dollar)
	local size = self.m_oldPriceLabel:getContentSize()
	local signSize = self.m_oldPriceSign:getContentSize()
	self.m_oldPriceSign:setScaleX(size.width/signSize.width)
end


local countNum = 0
local count = 1
local offset = 1
local countTime = 0
local tmpTager = 0
function SevenDayPayView:newPageUpdate(dt)
	-- 倒计时更新
	local data = self.curDataInfo.datas[self.curNewStageIndex]
	if not data then
		return;
	end
	local curstage = tonumber(self.curDataInfo.curstage)
	if tonumber(data.stage) == (curstage + 1) then
		if self.curDataInfo.countdown > 0 then
			local timeStr = getLang("9000026")..format_time(self.curDataInfo.countdown) --下档开启：
			self.m_countDownLbl:setVisible(true)
			self.m_countDownLbl:setString(timeStr)
			self.m_normalKeyNode:setPositionY(8)
			self.m_btnBuy:setEnabled(false)
		else
			self.m_btnBuy:setEnabled(true)
			self.m_normalKeyNode:setPositionY(0)
			self.m_countDownLbl:setVisible(false)
		end
	end

	-- 上方滚动通知
	local rollinfo = self.rollinfo[self.m_pageIndex]
	if rollinfo.m_rollStartSgin == 0 then
		rollinfo.m_rollTime = rollinfo.m_rollTime + dt
		self.m_tipsRollNode:setVisible(false)
		if rollinfo.m_rollTime > 4 and rollinfo.m_rollIndex < #rollinfo.m_labelList then
			rollinfo.m_rollIndex = rollinfo.m_rollIndex + 1
			rollinfo.m_rollTime = 0
			rollinfo.m_rollStartSgin = 1
			self.m_tipsRollNode:setVisible(true)
			
			local labelInfo = rollinfo.m_labelList[rollinfo.m_rollIndex]
			local rewardData = self.luckDrawData[labelInfo.id]
			-- local text = "恭喜 <".. labelInfo.alliancename.."> 的 "..labelInfo.rolename.." 获得了"..getLang(rewardData.name)
			local text = getLang("9400596", "<".. labelInfo.alliancename..">"..labelInfo.rolename, getLang(rewardData.name, rewardData.num1))
			rollinfo.text = text
			self.m_rollLabel:setString(text)
			local size = self.m_rollLabel:getContentSize()
			local viewSize = self.m_rollScrollView:getViewSize()
			self.m_rollScrollView:setContentSize(size)
		    self.m_rollScrollView:setContentOffset(cc.p(viewSize.width, 0), false)
		    self.m_rollScrollView:setContentOffsetInDuration(cc.p(0 - size.width, 0), 10)
		end
	elseif rollinfo.m_rollStartSgin == 1 then
		rollinfo.m_rollTime = rollinfo.m_rollTime + dt
		if rollinfo.m_rollTime >= 10 then
			rollinfo.m_rollTime = 0
			rollinfo.m_rollStartSgin = 0
			self.m_tipsRollNode:setVisible(false)
		end
	end

	-- 时间显示逻辑更新
	local rewardData = self.curDataInfo.luckdrawcofig
	-- 奖励信息
	local curTime = getWorldTime()
	for i, reward in pairs(rewardData) do
		if reward.buff and reward.endTime then
			local baseNode = self["m_node"..i]
		 	if curTime < reward.endTime then
		 		-- dump(" ~~~~~~~ reward.endTime: "..reward.endTime.." curTime is: "..curTime)
		 		baseNode:getChildByTag(2):setVisible(true)
		        baseNode:getChildByTag(3):setVisible(true)
		        local time = format_time(reward.endTime - curTime)
		        baseNode:getChildByTag(3):setString(time)
		 	else
		        baseNode:getChildByTag(2):setVisible(false)
		        baseNode:getChildByTag(3):setVisible(false)
		    end
	    end
	end

	if self.newPageStep == 0 then
		return
	elseif self.newPageStep == 1 then
		-- 提速
		countNum = countNum + 1
		if countNum > count then
			dump("curPagePanelIndex speed ~~~~~~ 1 to 2 ")
			countNum = 0
			count = count - 1
			self.curPagePanelIndex = self.curPagePanelIndex + 1
			if self.curPagePanelIndex > 10 then
				self.curPagePanelIndex = 1
			end
			if count == 1 then
				self.newPageStep = 2
				countNum = 0
				dump("newPageUpdate step 1 to 2 ")
			end
		end
	elseif self.newPageStep == 2 then
		-- 较高速旋转
		self.curPagePanelIndex = self.curPagePanelIndex + math.random(1, 3)
		if self.curPagePanelIndex > 10 then
			self.curPagePanelIndex = 1
		end
		countNum = countNum + 1

		if countNum > 40 then
			self.newPageStep = 3
			tmpTager = (self.endRewardIndex + 10 - 6)%10
			if tmpTager == 0 then
				tmpTager = 10
			end
			dump("newPageUpdate step 2 to 3 tmpTager is: "..tmpTager.." self.endRewardIndex is: "..tostring(self.endRewardIndex))
		end
	elseif self.newPageStep == 3 then
		-- 运动至目前前6位
		self.curPagePanelIndex = self.curPagePanelIndex + 1
		if self.curPagePanelIndex > 10 then
			self.curPagePanelIndex = 1
		end
		if self.curPagePanelIndex == tmpTager then
			self.newPageStep = 4
			count = 1
			countNum = 0
			dump("newPageUpdate step 3 to 4 ")
		end
	elseif self.newPageStep == 4 then
		countNum = countNum + 1
		if countNum >= count then
			self.curPagePanelIndex = self.curPagePanelIndex + 1
			if self.curPagePanelIndex > 10 then
				self.curPagePanelIndex = 1
			end
			countNum = 0
			count = count + 1
			if count > 6 then
				self.newPageStep = 5
				countTime = 0
				dump("newPageUpdate step 4 to 5 ")
			end
		end
	elseif self.newPageStep == 5 then
		countTime = countTime + dt
		if countTime > 1 then
			self.newPageStep = 6
			countTime = 0
			self.m_nodeLight:setVisible(false)
			self:newPageShowDrawReward()
		end
	elseif self.newPageStep == 6 then
		countTime = countTime + dt
		if countTime > 2 then
			self.newPageStep = 0
			countTime = 0
			self.m_nodeLight:setVisible(false)
			self:initNewPageView(self.m_pageIndex)
		end
	end
	self.m_nodeLight:setPosition(self["m_node"..self.curPagePanelIndex]:getPosition())
end

function SevenDayPayView:onRewardClick()
	if self.newPageStep ~= 0 then
		return 
	end
	if self.curDataInfo.drawcount == 0 then
		return
	end

	controller.DrawCommand(self.m_pageIndex)

	self.m_btnDrawReward:setEnabled(false)
end

function SevenDayPayView:onBuyBtnClick()
	dump(" SevenDayPayView:onBuyBtnClick ~~~~~~~~~~~~~~~")
	if self.newPageStep ~= 0 then
		return 
	end
	-- body
	local data = self.curDataInfo.datas[self.curNewStageIndex]
	if data then
		self.m_btnBuy:setEnabled(false)
		-- LuaController:call("callPayment", data.id)
		local newData = clone(data)
		newData.id = newData.exchangeid
		local dict = luaTableToDict(newData)
		local goldExchangeItem = GoldExchangeItem:call("create1", dict)
		PayController:call("getInstance"):call("callPayment", goldExchangeItem)
	end
end

function SevenDayPayView:newTableViewTouch(x, isEnd)
	local distance = (x - self.touch_x)/self.nodeScale
	local offX
	dump(" distance is: "..tostring(distance).." isEnd is: "..tostring(isEnd))
	if isEnd then
		local offNum = 0;
		local baseNum = 0;
		offNum = (self.curOffset+distance)/self.newTableviewListViewSize.width
		baseNum = math.floor(offNum)
		if distance > 0 then
			if offNum > baseNum + 0.3 then
				baseNum = baseNum + 1
			end
		else
			if offNum > baseNum + 0.7 then
				baseNum = baseNum + 1
			end
		end
		offX = baseNum * self.newTableviewListViewSize.width
	else
		if math.abs(distance) < 10 then
			return
		end
		offX = self.curOffset + distance
	end
	if offX > self.newTableviewListMaxOffset.x then
		offX = self.newTableviewListMaxOffset.x
	end
	if offX < self.newTableviewListMinOffset.x then
		offX = self.newTableviewListMinOffset.x
	end

	self.newTableviewList:setContentOffset(cc.p(offX, 0), isEnd)
	if isEnd then
		local index = math.abs(offX)/self.newTableviewListViewSize.width + 1
		if index > #self.curDataInfo.datas then
			index = #self.curDataInfo.datas
		end
		self:setStageInfoData(index)
	end
end

function SevenDayPayView:onNewPageTouchBegan(x, y)
	dump(" SevenDayPayView:onNewPageTouchBegan ~AAAAAAAAAAAAAAAAA")
	if self.curDataInfo then
	 	if touchInside(self.m_stageListNode, x, y) == true then
			-- 触摸
			self.touch_x = x
			self.touchType = 1
			self.curOffset = self.newTableviewList:getContentOffset().x
			return true
		else
			for i = 1, 10 do
				if touchInside(self["m_node"..i]:getChildByTag(1), x, y) then
					self.touch_x = x
					self.touch_y = y
					self.touchType = 2

					local id = self.curDataInfo.luckdrawcofig[i].id
					local rewardData = self.luckDrawData[id]
					self.descNode:setVisible(true)
					self.descNode:call("setItemNameAndContent", getLang(rewardData.name, rewardData.num1), getLang(rewardData.description, rewardData.num1, rewardData.num2))
					local size = self.descNode:getContentSize()
					self.descNode:setPositionY(size.height*0.5)
					if i >= 6 and i <= 9 then
						self.descNode:setPositionY(size.height*0.5 + 200)
					end
					return true
				end
			end
		end

	end
end
function SevenDayPayView:onNewPageTouchMoved(x, y)
	dump(" SevenDayPayView:onNewPageTouchMoved ~BBBBBBBBBBBBBBBB")
	if self.touchType == 1 then
		if (touchInside(self.m_stageListNode, x, y)) then
			self:newTableViewTouch(x, false)
		else
			-- 触摸结束
			self:newTableViewTouch(x, true)
			self.touchType = 0
		end
	elseif self.touchType == 2 then
		if cc.pGetDistance(cc.p(self.touch_x, self.touch_y), cc.p(x,y)) > 20 then
			self.descNode:setVisible(false)
		end
	end
end
function SevenDayPayView:onNewPageTouchEnded(x, y)
	dump(" SevenDayPayView:onNewPageTouchEnded ~CCCCCCCCCCCCCCC")
	if self.touchType == 1 then
		-- 触摸结束
		self:newTableViewTouch(x, true)
		self.touchType = 0
	elseif self.touchType == 2 then
		self.descNode:setVisible(false)
	end
end

function SevenDayPayView:newPageGetDrawReward(result)
	if not result then
		self.m_btnDrawReward:setEnabled(true)
		return 
	end
	-- body
	local rewardInfo = controller.getDrawReward()
	local index = -1
	for key, data in pairs(self.curDataInfo.luckdrawcofig) do
		if rewardInfo.id == data.id then
			index = key
		end
	end
	-- dump("SevenDayPayView:newPageGetDrawReward index is: "..index)
	if index < 0 then
		dump("newPageGetDrawReward has wrong data")
		return
	end
	self.newPageStep = 1
	self.endRewardIndex = index

	self.m_leftTimeLbl:setString(getLang("9400599", self.curDataInfo.drawcount))

	count = 4
	countNum = 0
	self.m_nodeLight:setVisible(true)
	self.curPagePanelIndex = 1
	self.m_nodeLight:setPosition(self["m_node"..1]:getPosition())
end

function SevenDayPayView:newPageShowDrawReward()
	local rewardInfo = controller.getDrawReward()
	local luckDraw = self.luckDrawData[rewardInfo.id]
	for key, data in pairs(self.curDataInfo.luckdrawcofig) do
		if rewardInfo.id == data.id then
			if data.buff and rewardInfo.buff and rewardInfo.buff.endTime then
				data.endTime = GlobalDataCtr.changeTime(tonumber(rewardInfo.buff.endTime)/1000)
			end
		end
	end
	if rewardInfo.reward then

	    local rwdArr = luaToArray(rewardInfo.reward)    
	    PortActController:call("flyReward", rwdArr, true)
	    local rwdInfo = RewardController:call("retReward", arr)
	    CCSafeNotificationCenter:call("postNotification", MSG_REFREASH_TOOL_DATA)

	    for i, item in pairs(rewardInfo.reward) do
	    	if item.type == "5" then
	    		GlobalDataCtr.setPlayerGold(item.total, true)
	    		CCSafeNotificationCenter:call("postNotification", MSG_CITY_RESOURCES_UPDATE)
	    	end
	    end
		return

	end
	local rewardTable = {}
	local tmp = {}


	local icon = cc.Node:create()
	local bgSpr = CCLoadSprite:createSprite("Commond_VIP_12.png")
    icon:addChild(bgSpr)
    bgSpr:setScale(1.25)
	local colorBgSprite = CCLoadSprite:createSprite("tool_"..luckDraw.color..".png")
    CCCommonUtilsForLua:setSpriteMaxSize(colorBgSprite, 108,true)
    icon:addChild(colorBgSprite)
    local goldSprite = CCLoadSprite:createSprite(luckDraw.icon .. ".png")
    CCCommonUtilsForLua:setSpriteMaxSize(goldSprite, 106,true)
    icon:addChild(goldSprite)

	local title = getLang(luckDraw.name, luckDraw.num1)
	local dialog = getLang(luckDraw.description, luckDraw.num1, luckDraw.num2)
	require "game.CommonPopup.NewFunTipsView"
	local view =  NewFunTipsView.create(title, nil, dialog, icon)
	if nil ~= view then
		PopupViewController:call("addPopupView", view)
	end

	-- if luckDraw then
	-- 	tmp.count = 1
	-- 	tmp.desStr = getLang(luckDraw.name, luckDraw.num1)
	-- 	tmp.iconStr = luckDraw.icon..".png";
	-- 	rewardTable[1] = tmp
 --    else
 --    	return
 --    end

 --    local arr = luaToArray(rewardTable)
	-- local view = ShowItemListView:call("create", arr, "114133")
	-- PopupViewController:addPopupView(view, false, false)

	self.m_btnDrawReward:setEnabled(true)
	-- <ItemSpec id="85050" type="0" buff="505238" rate="100" color="1" name="9400604" description="9400605" icon="wa_a_4" num1="10" num2="20"/>
end
--------------------------------- 新的7日逻辑 Ended---------------------------------


return SevenDayPayView

