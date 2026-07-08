VipTreasureBoxLuaView = VipTreasureBoxLuaView or {}
ccb["VipTreasureBoxLuaView"] = VipTreasureBoxLuaView

require "game.generalTreasureBox.VipTreasureBoxController"
-------------------------------------------- rewardRecordCell Start --------------------------------------------

local RewardRecordCell = class("RewardRecordCell", function()
    return CCTableViewCell:new()
end)

function RewardRecordCell:create(param)
	--初始化界面
	local width = param.viewSize.width
	self._viewSize = param.viewSize
	local lbl = cc.Label:createWithSystemFont("", "Helvetica", 22, cc.size(width,0))
	lbl:setColor(cc.c3b(161, 133, 87))
	self:addChild(lbl)
	lbl:setAnchorPoint(cc.p(0, 0))
	self.lbl = lbl
	self:refresh(param)
    return self
end

function RewardRecordCell:refresh(param)
	self._data = param.itemData
	local itemName = CCCommonUtilsForLua:getPropById(self._data.itemid, "name")
	local text = getLang("164539", self._data.name or "~", string.format("%s x%s", getLang(itemName), self._data.itemnum or ""))
	-- local text = self._data.name.. " 获得了 XXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXX"
	self.lbl:setString(text)
	local size = self.lbl:getContentSize()
	self._data.itemSize = CCSize(self._viewSize.width, size.height + 6)
	self:setContentSize(size)
end

function RewardRecordCell:getContentSize()
	if not self._data.itemSize then
		self._data = param.itemData
		local itemName = CCCommonUtilsForLua:getPropById(self._data.itemid, "name")
		local text = getLang("164539", self._data.name, getLang(itemName).." X"..self._data.itemnum)
		self.lbl:setString(text)
		local size = self.lbl:getContentSize()
		self._data.itemSize = size
		self:setContentSize(size)
	end

	return self:getContentSize()
end
-------------------------------------------- rewardRecordCell End --------------------------------------------
-------------------------------------------- boxViewClass --------------------------------------------
local VipTreasureBoxView = class("VipTreasureBoxView",
    function()
        return PopupBaseView:create()
    end
)
VipTreasureBoxView.__index = VipTreasureBoxView

function VipTreasureBoxView:create(param)

	local view = VipTreasureBoxView.new()
	if view:initView(param) == false then
		return nil
	end

	-- PopupViewController:addPopupInView(view, false)
  	return view
end

function VipTreasureBoxView:initView(param)
	if self:init(true, 0) == false then
    	return false	
	end

	self.curVipLevel = param.vipLevel
	self.curVipIndex = param.vipIndex

	self:setHDPanelFlag(true)
	if param.vipDes then
		self:setTitleName(getLang(param.vipDes))
	else
    	self:setTitleName(getLang("164535"))
    end
	callItSelfCallFunc(LuaController, "doResourceByCommonIndex", 7, true)
	callItSelfCallFunc(LuaController, "doResourceByCommonIndex", 11, true)
	callItSelfCallFunc(LuaController, "doResourceByCommonIndex", 100, true)
	callItSelfCallFunc(LuaController, "doResourceByCommonIndex", 310, true)

	m_bIsPad = CCCommonUtilsForLua:isIosAndroidPad()
	-- self:onResolveCCBCCControlSelector()
	local  proxy = cc.CCBProxy:create()
	local ccbiURL = ""
	ccbiURL = "ccbi/VipTreasureBoxView.ccbi"
  	
  	-- local nodeccb = CCBReaderLoad(ccbiURL,proxy,VipTreasureBoxLuaView)
  	self._rootNode = {}
  	local nodeccb = CCBReaderLoad(ccbiURL,proxy, self)
	if nodeccb == nil then
		return false
	end
	-- self:onAssignCCBMemberVariable()

	local realSize = cc.Director:getInstance():getIFWinSize()
	if m_bIsPad then
		screenSize = CCSize(realSize.width/2.4, realSize.height/2.4)
		nodeccb:setScale(2.4)
  		nodeccb:setPosition((realSize.width-640)*0.5, (realSize.height-852)*0.5+40)
  		nodeccb:setAnchorPoint(0.5, 0.5)
	else
		screenSize = CCSize(realSize.width, realSize.height)
  		nodeccb:setPosition(0, (realSize.height-852))
  		nodeccb:setAnchorPoint(0.5, 0.5)
	end
	self:setContentSize(realSize)

	local curSize = nodeccb:getContentSize()

	-- self.m_bg:setContentSize(cc.size(screenSize.width,screenSize.height-dh))
  	-- self:changeBGHeight(self.m_bg)
  	self:addChild(nodeccb)
  	-- 屏幕适配
  	local offsetY = screenSize.height - curSize.height
	self.m_buttomNode:setPositionY(0 - offsetY)
	local turnNodeSize = self.m_nodeReward:getContentSize()
	local wallNodePosY = self.m_nodeReward:getPositionY() - turnNodeSize.height
	local wallNodeOffset = 30

	-- 添加奖励node
	local rewardNodeLua = require("lua_static.game.generalTreasureBox.VipTreasureBoxNode")
	local rewardNode = rewardNodeLua:create({type = 1, })
	-- local rewardNode = require("lua_static.game.generalTreasureBox.VipTreasureBoxNode"):create()
	self.m_nodeReward:addChild(rewardNode)
	rewardNode:setVisible(true)
	rewardNode:setPosition(cc.p(turnNodeSize.width*0.5, turnNodeSize.height))
	self.m_nodeReward:setVisible(true)
	self.m_rewardNode = rewardNode

	if m_bIsPad then
		self.m_nodeReward:setScale(0.65)
		turnNodeSize = CCSize(turnNodeSize.width, turnNodeSize.height*0.8)
		-- self.m_nodeReward:setContentSize(turnNodeSize)
		wallNodePosY = self.m_nodeReward:getPositionY() - turnNodeSize.height * 0.8
		wallNodeOffset = 0
	end
	self.m_wallNode:setPositionY(wallNodePosY - wallNodeOffset)
	self.m_middleNode:setPositionY(wallNodePosY - wallNodeOffset)

	local listOffset = self.m_middleNode:getPositionY() - 100 - self.m_buttomNode:getPositionY() - 90
	self.m_infoList:setContentSize(CCSize(600, listOffset))
	self.m_infoListBg:setContentSize(CCSize(600, listOffset))
	self.m_infoListBg:setPosition(cc.p(0, 0))

	self.ccbNode = nodeccb
	local function onNodeEvent(event)
		if event == "enter" then
			self:onEnter()
		elseif event == "exit" then
			self:onExit()
		end
	end
  	self.ccbNode:registerScriptHandler(onNodeEvent)

  	function onTouch(eventType, x, y)  
        if eventType == "began" then  
            return self:onTouchBegan(x, y)  
        elseif eventType == "moved" then  
            return self:onTouchMoved(x, y)  
        else  
            return self:onTouchEnded(x, y)  
        end
    end
    local touchif = tolua.cast(self,"cc.CCIFTouchNode")
    if touchif ~= nil then
        -- touchif:setTouchEnabled(true)
        local dic1 = CCDictionary:create()
        dic1:setObject(CCBool:create(true),"1")
        touchif:comFunc("setTouchEnabled", dic1)
        touchif:registerScriptTouchHandler(onTouch)
    end

    self.actionNode = CCNode:create()
    self:addChild(self.actionNode)
    self.m_rewardRecordTxt:setString(getLang("164538"))
    self.rewardRecordData = {}
    self.box_vip_list = {}
    self:initRewardRecordList()
    return true
end

function VipTreasureBoxView:initRewardRecordList()
	local contentSize = self.m_infoList:getContentSize()
	local listViewSize = CCSize(contentSize.width*0.96, contentSize.height*0.96)
	local function createFunc(index)
        local item = RewardRecordCell.new()
        return item:create({
            viewSize = listViewSize, 
            itemData = self.rewardRecordData[index + 1],
        })
    end

    local function refreshFunc(cell, index)
        cell:refresh({
        	itemData = self.rewardRecordData[index + 1]
        	})
    end

    local function cellSizeFunc(cell, index)
    	local itemData = self.rewardRecordData[index+1]
    	if not itemData.itemSize then
    		local item = RewardRecordCell.new()
	    		item:create({
	            viewSize = listViewSize, 
	            itemData = itemData,
	        })
    	end
    	return itemData.itemSize
    end

	self._rewardRecordList = require("game.utility.TableViewExt").new({
        size        = listViewSize,
        direction   = kCCScrollViewDirectionVertical,
        createFunc  = createFunc,
        refreshFunc = refreshFunc,
        cellNum     = #self.rewardRecordData,
        cellSizeFunc = cellSizeFunc,
        cellSize    = CCSize(listViewSize.width, 40),
        _scrollFunc = function() self.recordListTime = 3 end
    })

    self.m_infoList:addChild(self._rewardRecordList)
    self._rewardRecordList:setPosition(contentSize.width*0.02, contentSize.height*0.02)
    -- self._rewardRecordList:setTouchEnabled(false)
    self.listViewSize = listViewSize
    self.recordListTime = 0
end

function VipTreasureBoxView:onEnter()
	self.m_entryId = self.actionNode:getScheduler():scheduleScriptFunc(function(dt) self:update(dt) end, 0.1, false)

	VipTreasureBoxController.initReward(self.curVipIndex)
	-- GenTreasureBoxController.initReward("210507")
	local function onGetCmdBack( ref )
		self:initPanelData()
    end

    local t = tolua.cast(self, "cc.Node")
    local handler = t:registerHandler(onGetCmdBack)
	CCSafeNotificationCenter:registerScriptObserver(self, handler, "getVipTreasureBoxInfo")

	local function onGetUseToolsBack(ref)
		self:refreshRewardData(ref)
	end
	local handler = t:registerHandler(onGetUseToolsBack)
	CCSafeNotificationCenter:registerScriptObserver(self, handler, "getVipTreasureBoxReward")
end

function VipTreasureBoxView:onExit()
	self.actionNode:getScheduler():unscheduleScriptEntry(self.m_entryId)

	CCSafeNotificationCenter:unregisterScriptObserver(self, "getVipTreasureBoxInfo")
	CCSafeNotificationCenter:unregisterScriptObserver(self, "getVipTreasureBoxReward")
end

function VipTreasureBoxView:onCostClick()
	-- 判断是否有钱等。。。然后开始
    local curTime = tonumber(LuaController:comFunc("getWorldTime", 0):getValue())
    if curTime > self._vipEndTime then
		LuaController:flyHint("", "", getLang("103053"), nil, nil, 6)
		return
	elseif self.curVipLevel < self.box_vip_list.vip then
		LuaController:flyHint("", "", getLang("164579"), nil, nil, 6)
		return
	elseif self.box_vip_list.free == false then
		local stepIndex = #self.box_vip_list.gotList + 1
		local needNum = self.box_vip_list.rewardDataList[stepIndex].deplete_num
		if self.curDepleteNum < needNum then
			-- LuaController:flyHint("", "", getLang("164608"), nil, nil, 6)
			local ItemGetMethodView = Drequire("game.CommonPopup.ItemGetMethodView")
			PopupViewController:addPopupView(ItemGetMethodView:create(tostring(self.box_vip_list.deplete)))
			return
		end
    end

	local function showResult(result)
		if result == 1 then
			local function flyBoxReward()
				VipTreasureBoxController.showRewardTip()
			end

			flyBoxReward()
			local delay1 = cc.DelayTime:create(3)
			local function turnEnded()
		  		self:initBtnData()
			  	self.m_btnCost:setEnabled(true)
			end
			local fun = cc.CallFunc:create(turnEnded)
			local action = cc.Sequence:create(delay1, fun)
		    self.actionNode:runAction(action)
		else
			LuaController:flyHint("", "", getLang("E100168"), nil, nil, 6)
		  	self.m_btnCost:setEnabled(true)
		end
		self:initPanelData()
	end

	self.m_rewardNode:startTurnPanel(showResult)
	self.m_btnCost:setEnabled(false)
	local cmd = VipTreasureUseItemCmd.create()
    cmd:send()
end

function VipTreasureBoxView:update(dt)
	-- 0停止状态，1提速状态，2等待消息状态，3收尾状态
	if self.box_vip_list.addingTime then
		local curTime = tonumber(LuaController:comFunc("getWorldTime", 0):getValue())
		local temp_date = os.date("*t", curTime)
		-- dump(temp_date, "VipTreasureBoxView:update ~~~~~~~~~~" )
		local timeStr = format_time(self._dayEndTime - curTime)
		self.m_remainTime:setString(getLang("164056", timeStr))
		self.m_remainTime:setVisible(true)
	else
		self.m_remainTime:setVisible(false)
	end

	if #self.rewardRecordData > 0 and self.listMaxOffset.y <= 0 and self.listMinOffset.y < 0 then
		if self.recordListTime > 0 then
			self.recordListTime = self.recordListTime - dt
		else
			local curOffset = self._rewardRecordList:getContentOffset()
			if curOffset.y < self.listMaxOffset.y then
				curOffset.y = curOffset.y + 10*dt
			else
				curOffset.y = self.listMaxOffset.y
			end
			self._rewardRecordList:setContentOffset(curOffset)
		end
	end
end

function VipTreasureBoxView:onTouchBegan(x, y)
	self.touch_x = x
	self.touch_y = y
	if self.m_clickBtn_Quick:isVisible() and touchInside(self.m_clickBtn_Quick, x, y) then
		self.touchType = 1
		return true
	end
end
function VipTreasureBoxView:onTouchMoved(x, y)

end
function VipTreasureBoxView:onTouchEnded(x, y)
	if self.touchType == 1 then
		if cc.pGetDistance(cc.p(self.touch_x, self.touch_y), cc.p(x,y)) <= 20 then
			self:onSkipClick()
		end
	end
end

------------------------------ 逻辑部分 Start -----------------------------
function VipTreasureBoxView:initBtnData()
	self.box_vip_list = VipTreasureBoxController.getReawrdData()

	self.m_rewardNode:setShareVisible(true)
	if self.box_vip_list.vip ~= self.box_vip_list.vip_now_level then
		self.m_btnCost:setVisible(false)
		self.m_costGoldSign:setVisible(false)
		if self.box_vip_list.vip < self.box_vip_list.vip_now_level then
			self.m_costGoldTxt:setString(getLang("164595"))
		else
			self.m_costGoldTxt:setString(getLang("164594"))
		end
		self.m_costGoldTxt:setColor(cc.c3b(236, 39, 0))
		self.m_costGoldTxt:setPositionX(0 - self.m_costGoldTxt:getContentSize().width*0.5)
		self.m_rewardNode:setShareVisible(false)
	elseif #self.box_vip_list.gotList >= 12 then
		self.m_btnCost:setVisible(false)
		self.m_costGoldSign:setVisible(false)
		self.m_costGoldTxt:setString(getLang("164540"))
		self.m_costGoldTxt:setColor(cc.c3b(236, 39, 0))
		self.m_costGoldTxt:setPositionX(0 - self.m_costGoldTxt:getContentSize().width*0.5)
	elseif self.box_vip_list.free then
		self.m_btnCost:setVisible(true)
		self.m_costGoldTxt:setColor(cc.c3b(255, 255, 255))
		self.m_costGoldTxt:setString(getLang("164536"))
		self.m_costGoldTxt:setPositionX(0 - self.m_costGoldTxt:getContentSize().width*0.5)
		self.m_costGoldSign:setVisible(false)
		self.m_rewardNode:setShareVisible(false)
	else
		local stepIndex = #self.box_vip_list.gotList + 1
		local needNum = self.box_vip_list.rewardDataList[stepIndex].deplete_num or 0
		local itemInfo = callItSelfCallFunc(ToolController, "getToolInfoByIdForLua", tonumber(self.box_vip_list.deplete))
		self.curDepleteNum = itemInfo:comFunc("getCNT", 0):getValue()
		-- self.m_costGoldTxt:setString("X"..needNum)
		self.m_costGoldTxt:setString(self.curDepleteNum.."/"..needNum)
		self.m_costGoldTxt:setSystemFontSize(24)
		if self.curDepleteNum >= needNum then
			self.m_costGoldTxt:setColor(cc.c3b(255, 255, 255))
		else
			self.m_costGoldTxt:setColor(cc.c3b(236, 39, 0))
		end
		self.m_btnCost:setVisible(true)
		self.m_costGoldTxt:setPositionX(10)
		self.m_costGoldSign:setVisible(true)
		self.m_costGoldSign:removeAllChildren(true)
		CCCommonUtilsForLua:createGoodsIcon(tonumber(self.box_vip_list.deplete), self.m_costGoldSign, CCSize(60, 60))
		self.m_costGoldSign:getChildByTag(GOODS_BG_TAG):setVisible(false)

	end

	self.rewardRecordData = VipTreasureBoxController:getRewardRecordList()

	-- 下方领奖提醒
	local listSize = self._rewardRecordList:getContentSize()
	local offset
	if listSize.height > self.listViewSize.height then
		offset = self._rewardRecordList:getContentOffset()
	end
	self._rewardRecordList:resetListByNumChange(#self.rewardRecordData)

	if offset then
		self._rewardRecordList:setContentOffset(offset)
	end

	self.listMinOffset = self._rewardRecordList:minContainerOffset()
	self.listMaxOffset = self._rewardRecordList:maxContainerOffset()
end
function VipTreasureBoxView:initPanelData()
	self.box_vip_list = VipTreasureBoxController.getReawrdData()
	self._vipEndTime =tonumber(GlobalData:comFunc("getPlayerInfo", 0):getProperty("vipEndTime"))
	self._dayEndTime = GlobalData:comFunc("shared",0):getProperty("tomorrow_time")
	local curTime = tonumber(LuaController:comFunc("getWorldTime", 0):getValue())
	if self._dayEndTime < curTime then
		self._dayEndTime = self._dayEndTime + 86400
	end
	
 	self.m_rewardNode:initPanelData(self.box_vip_list.rewardDataList, self.box_vip_list.stepStartNum)
 	self:initBtnData()
end

-- 刷新函数
function VipTreasureBoxView:refreshRewardData(ref)
	-- 选中索引
	local curIndex = VipTreasureBoxController.getCurTurnItemIndex()
	self.m_rewardNode:setTurnResult(curIndex)
end

return VipTreasureBoxView








