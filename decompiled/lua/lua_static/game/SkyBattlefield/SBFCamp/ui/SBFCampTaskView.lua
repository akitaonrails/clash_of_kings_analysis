local classOpenVec = {}
local TASK_LIST_VIEW_UP = "task.list.view.up"

local SBFCampTaskView = class("SBFCampTaskView",
	function()
		return PopupBaseView:create() 
	end
)
SBFCampTaskView.__index = SBFCampTaskView

Drequire("game.CommonPopup.Knight.KnightController")

local SBFCampTaskCell = class("SBFCampTaskCell", cc.TableViewCell)

------------------------- SBFCampTaskDetail ----------------------
local SBFCampTaskDetail = class("SBFCampTaskDetail", function()
    return cc.Layer:create()
end)

local taskView
function SBFCampTaskView:create()
	CCLoadSprite:call("loadDynamicResourceByName", "skyBattlefield_face")
    CCLoadSprite:call("loadDynamicResourceByName", "skyBattlefield_face2")
	taskView = SBFCampTaskView.new()
	if taskView:initView() then return taskView end
end

function SBFCampTaskView:initView()
	if (self:init(true, 0)) then
		self:setIsHDPanel(true)

		classOpenVec = {}

		self.m_knightId = 0

		local ccbUri = "SBFCampTaskView.ccbi"
		local proxy = cc.CCBProxy:create()
		local node = CCBReaderLoad(ccbUri, proxy, self)

		local function onNodeEvent(event)
			Dprint("@@ SBFCampTaskView", event)
			if event == "enter" then
				self:onEnter()
			elseif event == "exit" then
				self:onExit()
			elseif event == "cleanup" then
				self:onCleanup()
 			end
		end
		node:registerScriptHandler(onNodeEvent)
		self:addChild(node)

		local nodeSize = node:getContentSize()
		self:setContentSize(nodeSize)

		self.oldSize = self.m_infoList:getContentSize()
		self.m_tableView = cc.TableView:create(self.m_infoList:getContentSize())
		self.m_tableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
		self.m_tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
		self.m_tableView:setDelegate()
		self.m_tableView:registerScriptHandler(function(tab, idx) return self:cellSizeForTable(tab, idx) end, cc.TABLECELL_SIZE_FOR_INDEX)
		self.m_tableView:registerScriptHandler(function(tab, idx) return self:tableCellAtIndex(tab, idx) end, cc.TABLECELL_SIZE_AT_INDEX)
		self.m_tableView:registerScriptHandler(function(tab) return self:numberOfCellsInTableView(tab) end, cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
		self.m_infoList:addChild(self.m_tableView)

		self.m_waitInterface = nil
		
        self.m_data = {}
  
		self.m_openNum = 0
		local touchLayer = cc.Layer:create()
		self:addChild(touchLayer)
		local function touchHandle( eventType, x, y )
			print("touchHandle", eventType, x, y)
			if eventType == "began" then
				return self:onTouchBegan(x, y)
			elseif eventType == "moved" then
			
			else
				self:onTouchEnded(x, y)
			end
		end
		touchLayer:registerScriptTouchHandler(touchHandle)
		touchLayer:setTouchEnabled(true)
		touchLayer:setSwallowsTouches(false)
        
		self:refreshView()
		return true
	end
	
	return false
end

function SBFCampTaskView:refreshView()
	local closeFlag=0
	self.m_data = SBFCampCtrl.getInstance().m_campTaskArray
	if not table.isNilOrEmpty(self.m_data) then
		for i = 1, #self.m_data do
			classOpenVec[#classOpenVec + 1] = closeFlag
		end
		self.m_tableView:reloadData()
	end
end

function SBFCampTaskView:upData()
	self.m_data = SBFCampCtrl.getInstance().m_campTaskArray
	if self.m_tableView then
		local offset = self.m_tableView:getContentOffset()
		self.m_tableView:reloadData()
		self.m_tableView:setContentOffset(offset)
	end
end

function SBFCampTaskView:onEnter()
	Dprint("@@ SBFCampTaskView:onEnter")
	UIComponent:call("showPopupView", 1)
	local function callback1(pObj) self:updateInfoOnTouch(pObj) end
	local handler1 = self:registerHandler(callback1)
	CCSafeNotificationCenter:registerScriptObserver(self, handler1, TASK_LIST_VIEW_UP)
	registerScriptObserver(self, self.upData, "TASK_REFRESH")
	self:setTitleName(getLang("52661159"))
	self.m_titleTxt:setString(getLang("52661159"))
	self.m_tableView:setTouchEnabled(false)
	self.m_tableView:setTouchEnabled(true)
end

function SBFCampTaskView:onExit()
	Dprint("@@ SBFCampTaskView:onExit")
	if (self.m_waitInterface) then
		self.m_waitInterface:call("remove")
		self.m_waitInterface = nil
	end
	unregisterScriptObserver(self, "TASK_REFRESH")
	CCSafeNotificationCenter:unregisterScriptObserver(self, TASK_LIST_VIEW_UP)
	UIComponent:call("showEquipOrBagBtn", 0)
	self:unscheduleUpdate()
end

function SBFCampTaskView:onCleanup()
	--self = nil
end

function SBFCampTaskView:onHelpClick(pSender, event)
	--FaqHelper:call("showSingleFAQ", "45337")
    local view = Drequire("game.SkyBattlefield.SBFCamp.ui.SBFBattleStageIllustrate"):create(getLang("52661409"),{textColor=cc.c3b(184,172,132),ccb="SBFSkyBattleStageIllustrateNew.ccb"})
    PopupViewController:addPopupView(view)
end

function SBFCampTaskView:updateInfoOnTouch(pObj)
	local miny = self.m_tableView:minContainerOffset().y
	local pos = self.m_tableView:getContentOffset()
	self.m_tableView:reloadData()

	local mincurry = self.m_tableView:minContainerOffset().y
	pos.y = pos.y - miny + mincurry
	self.m_tableView:setContentOffset(pos)
end

function SBFCampTaskView:onTouchBegan(x, y)
	-- local visible = self.m_curKTouchNode:isVisible()
	-- local touch = isTouchInside(self.m_curKTouchNode, x, y)
	-- if (visible and touch) then
	-- 	return true
	-- end

	return false
end

function SBFCampTaskView:onTouchEnded(x, y)

end

function SBFCampTaskView:cellSizeForTable(table, idx)
	if (idx >= #self.m_data) then return 0, 0 end
	if (classOpenVec[idx + 1] ~= 0) then
		local t = self.m_data[idx + 1]
		local num = #t
		return 640, 720 + 135	
	else
		return 640, 138
	end
end

function SBFCampTaskView:tableCellAtIndex(table, idx)
	if (idx >= #self.m_data) then return end

	local cell = table:dequeueCell()
	if cell == nil then
		cell = cc.TableViewCell:create()
		local node = SBFCampTaskCell:create(self.m_data[idx + 1], classOpenVec[idx + 1], idx + 1, self.m_infoList)
		node:setTag(666)
		cell:addChild(node)
	end
    if cell then
		local node = cell:getChildByTag(666)
		if node then node:setData(self.m_data[idx + 1], classOpenVec[idx + 1], idx + 1) end
	end
	

	return cell
end

function SBFCampTaskView:numberOfCellsInTableView(table)
	return #self.m_data or 0
end


------------------------SBFCampTaskCell-----------------------------
function SBFCampTaskCell:create(itemId, _type, idx, touchNode)
	local node = SBFCampTaskCell.new(itemId, _type, idx, touchNode)
	Drequire("game.SkyBattlefield.SBFCamp.ui.SBFCampTaskCell_ui"):create(node, 0)
	return node
end

function SBFCampTaskCell:ctor(itemId, _type, idx, touchNode)
	self.m_endTime = 0
	self.m_touchNode = touchNode
	local touchLayer = cc.Layer:create()
	self:addChild(touchLayer)
	local function touchHandle( eventType, x, y )
		if eventType == "began" then
			return self:onTouchBegan(x, y)
		elseif eventType == "moved" then	
		else
			self:onTouchEnded(x, y)
		end
	end
	touchLayer:registerScriptTouchHandler(touchHandle)
	touchLayer:setTouchEnabled(true)
	touchLayer:setSwallowsTouches(false)

	--return true
end

function SBFCampTaskCell:setData(data, _type, idx)
	local info = SBFCampCtrl.getInstance():getSkyFightTask(data.taskId)
	if info == nil then
		return
	end
	self.m_data = data
	if data.type == "1" then
		XEvtTimer:getRewardById(info.para2, function(rwdData) 	
		end)
	end
	--if self.m_endTime == 0 then
		self.m_endTime =  tonumber(data.endTime)/1000
		self:update()
	--end
	self.m_type = _type
	self.m_idx = idx
	self.ui.m_detailNode:removeAllChildren()
	local curY = 30
    local height = 0
	if (self.m_type == 0) then 
		self.ui.m_jiantouSpr:setRotation(0)
		self.ui.m_name:setColor(cc.c3b(119,181,243))
		self.ui.m_timeLbl:setColor(cc.c3b(212,212,212))
		self.ui.m_bg:setSpriteFrame(CCLoadSprite:call("loadResource", "tiankongzhanchang60.png"))
	else
		self.ui.m_jiantouSpr:setRotation(90)
		if (CCCommonUtilsForLua:call("isFlip")) then
			self.ui.m_jiantouSpr:setRotation(-90)
		end
		local cell = SBFCampTaskDetail:create(data)
		if cell then
			cell:refreshData(data)
			cell:setPositionY(-720)
			self.ui.m_detailNode:addChild(cell)		
		end
		height = 720

		self.ui.m_name:setColor(cc.c3b(255,228,0))
		self.ui.m_timeLbl:setColor(cc.c3b(255,228,0))
	
		self.ui.m_bg:setSpriteFrame(CCLoadSprite:call("loadResource", "tiankongzhanchang61.png"))
	end

	self.ui.m_name:setString(getLang(info.title))
	self.ui.m_mainNode:setPositionY(height)
	self:showRed()
	self.ui.m_finishLab:setString("")
	if data.state == "2" then
		self.ui.m_finishLab:setString("("..getLang("101312")..")")
		self.ui.m_finishLab:setPositionX(self.ui.m_name:getPositionX() + self.ui.m_name:getContentSize().width/2 + 5)
	end
	--local bg = self.m_type == 0 and "tiankongzhanchang60.png" or "tiankongzhanchang61.png"
	--self.ui.m_bg:setSpriteFrame(CCLoadSprite:call("loadResource", "tiankongzhanchang60.png"))
end

function SBFCampTaskCell:showRed()
	local data = SBFCampCtrl.getInstance().m_campTaskArray[self.m_idx]
	if data == nil then
		return
	end
	local info = SBFCampCtrl.getInstance():getSkyFightTask(data.taskId)
	if info == nil then
		return
	end
	local red = false
	if info.task_type == "1" then
		red = data.state == "1" and true or false
	else
		
		local para1 = string.split(info.para1,"|")
		local states = string.split(data.rewardKey,";")
		for i = 1, #para1, 1 do
			local score = string.split(para1[i],";")
			local gained = false
			for j = 1,#states,1 do
				if i == tonumber(states[j]) then
					gained = true
					break
				end
			end
			if tonumber(data.num) >= tonumber(score[2]) and gained == false then
				red = true
				break
			end
		end
	end
	self.ui.m_red:setVisible(red)
end

function SBFCampTaskCell:onTouchBegan(x, y)
	self.m_touchPoint = ccp(x, y)

	if (not isTouchInside(self.m_touchNode, x, y)) then
		return false
	end

	if (isTouchInside(self.ui.m_myTouchNode, x, y)) then
		return true
	else
		local cellVec = self.ui.m_detailNode:getChildren()
		if (#cellVec > 0) then
			for i = 1, #cellVec do
				local cell = cellVec[i]
				if (cell and cell:isTouchInNode(x, y, self.m_touchPoint)) then
					cell:onTouchBegan(x, y)
					return true
				end
			end
		end
	end

	return false
end

function SBFCampTaskCell:onTouchMoved(x, y)
	local cellVec = self.ui.m_detailNode:getChildren()
	if (#cellVec > 0) then
		for i = 1, #cellVec do
			local cell = cellVec[i]
			if cell then
				--cell:onTouchMoved(x, y)
			end
		end
	end
end

function SBFCampTaskCell:onTouchEnded(x, y)
	--showDescFunc(false)
	local mv = y - self.m_touchPoint.y
	if (math.abs(mv) > 20) then return end

	local cellVec = self.ui.m_detailNode:getChildren()
	if (#cellVec) then
		for i = 1, #cellVec do
			local cell = cellVec[i]
			if (cell and cell:isTouchInNode(x, y)) then
				cell:onTouchEnded(x, y)
				return
			end
		end
	end
	
	if (self.m_type == 0) then
		self.m_type = 1
		classOpenVec[self.m_idx] = self.m_type
		self:onClickOpen(90)
		
		self.ui.m_name:setColor(cc.c3b(255,228,0))
		self.ui.m_timeLbl:setColor(cc.c3b(255,228,0))
		self.ui.m_bg:setSpriteFrame(CCLoadSprite:call("loadResource", "tiankongzhanchang61.png"))
		CCSafeNotificationCenter:postNotification(TASK_LIST_VIEW_UP)
	else
		self.m_type = 0
		classOpenVec[self.m_idx] = self.m_type
		self:onClickOpen(0)
		
		self.ui.m_name:setColor(cc.c3b(119,181,243))
		self.ui.m_timeLbl:setColor(cc.c3b(212,212,212))
		self.ui.m_bg:setSpriteFrame(CCLoadSprite:call("loadResource", "tiankongzhanchang60.png"))
		CCSafeNotificationCenter:postNotification(TASK_LIST_VIEW_UP)
	end
end

function SBFCampTaskCell:onClickOpen(ration)
	if (CCCommonUtilsForLua:call("isFlip")) then
		ration = ration * (-1)
	end
	local rotateto = cc.RotateTo:create(0.2, ration)
	self.ui.m_jiantouSpr:runAction(rotateto)
end

function SBFCampTaskCell:update()
    local curTime = getTimeStamp()  
	local endTime = self.m_endTime 
    if endTime - curTime <= 0 then
		if self.m_entryId then
			self:getScheduler():unscheduleScriptEntry(self.m_entryId)
		end
        return
    elseif 0 < endTime - curTime then
        -- 剩余时间
        self.ui.m_timeLbl:setString(getLang("52661027",format_time(endTime - curTime)))
    end
end

function SBFCampTaskCell:onEnter()
	registerScriptObserver(self, self.showRed, "skyFightHandler.taskReward")
    --self.m_entryId = self:getScheduler():scheduleScriptFunc(function(dt) self:update(dt) end, 1, false)
	self.m_entryId = self:getScheduler():scheduleScriptFunc(function(dt) 
        if not tolua.isnull(self) then
            self:update(dt) 
        end
    end, 1, false)
end

function SBFCampTaskCell:onExit()
	unregisterScriptObserver(self, "skyFightHandler.taskReward")
	if self.m_entryId then
		self:getScheduler():unscheduleScriptEntry(self.m_entryId)
	end
end

function SBFCampTaskDetail:ctor(idx)
    utils.getExtendClass( "Template_ui" ):create(self,"SBFCampTaskDetail.ccbi",0,nil,true,{
        'onGetClick'
    })
    self.m_ctrl = SBFCampCtrl.getInstance()
   
end

function SBFCampTaskDetail:onEnter()
	registerScriptObserver(self, self.onSuccessGet, "skyFightHandler.taskReward")
end

function SBFCampTaskDetail:onExit()
	unregisterScriptObserver(self, "skyFightHandler.taskReward")
end

function SBFCampTaskDetail:onSuccessGet()
	self.ui.m_getBtn:setEnabled(false)
	CCCommonUtilsForLua:setButtonTitle(self.ui.m_getBtn, getLang("101312"))
end

function SBFCampTaskDetail:refreshData(data)
	local info = SBFCampCtrl.getInstance():getSkyFightTask(data.taskId)
	if info == nil then
		return
	end
    self.m_data = data
    self.m_info = info
	self.ui.m_getBtn:setVisible(info.task_type == "1" )

	self.ui.m_name:setString(getLang("52661145"))
    self.ui.m_title:setString(getLang("52661146"))
	self.ui.m_titleCamp:setString(getLang("52661146"))
    self.ui.m_details:setString(getLang(info.details))
	self.ui.m_des:setString(getLang(info.des).."：")
    self.ui.m_npcIcon:setSpriteFrame(CCLoadSprite:call("loadResource", info.pic..".png"))
	self.ui.m_campNode:setVisible(info.task_type ~= "1")
	self.ui.m_personNode:setVisible(data.type == "1")
	self.ui.m_getBtn:setEnabled(data.state == "1") --  0未完成 1已完成 2已领取
	local btnName = data.state == "2" and getLang("101312") or getLang("101313")
	CCCommonUtilsForLua:setButtonTitle(self.ui.m_getBtn,btnName)
    if data.type == "1" and info.task_type == "1" then
		XEvtTimer:getRewardById(info.para2, function(rwdData) 
			local data = {}
			for _, item in ipairs(rwdData) do
				table.insert(data, 1, {
					type = item.type,
					value = {
						itemId = item.value.id,
						num = item.value.num,
					}
				})
			end		
			-- 阵营币
			if info.para3 and tonumber(info.para3) > 0 then
				table.insert(data, 1, {
					type = RewardTypeConfig.R_SKY_CAMP_GOLD,
					value = {
						itemId = "36013314",
						num = info.para3,
						pic = "currency.png"
					}
				})
			end
			self.ui.m_listNode:removeAllChildren()
			local n1 = utils.getMultiRewardNode(data, { 450, "icon_kuang.png", 80, 100, 1, {cc.c3b(255, 255, 255), 11}, 6})
			self.ui.m_listNode:addChild(n1)
		end)
		local color = tonumber(data.num) >= tonumber(info.para1) and cc.c3b(255,255,255) or cc.c3b(255,0,0)
		self.ui.m_haveCount:setColor(color)
		self.ui.m_haveCount:setString(data.num)
		self.ui.m_totalCount:setString("/"..info.para1)
		self.ui.m_totalCount:setPositionX(self.ui.m_haveCount:getPositionX() + self.ui.m_haveCount:getContentSize().width)
	else
		self:refreshBox()
	end
	local offset = 5
	local width = self.ui.m_des:getContentSize().width + self.ui.m_haveCount:getContentSize().width + self.ui.m_totalCount:getContentSize().width + offset
	self.ui.m_labelNode:setContentSize(cc.size(width,30))
	self.ui.m_des:setPositionX(0)
	self.ui.m_haveCount:setPositionX(self.ui.m_des:getContentSize().width + offset)
	self.ui.m_totalCount:setPositionX(self.ui.m_haveCount:getPositionX() + self.ui.m_haveCount:getContentSize().width)
end
function SBFCampTaskDetail:isTouchInNode(x, y, touchPoint)
	if touchPoint then self.m_touchPoint = touchPoint end
	-- if (isTouchInside(self.m_bgNode, x, y)) then
	-- 	return true
	-- end

	return false
end
--宝箱进度条信息
function SBFCampTaskDetail:refreshBox()
    --创建进度条
    local progressBarSize =self.ui.m_progressNode:getContentSize()
    local viewWidth = progressBarSize.width - 60
	
	local rewards = {}
	local para2 = string.split(self.m_info.para2,"|")
	local para1 = string.split(self.m_info.para1,"|")
	local states = string.split(self.m_data.rewardKey,";")
	for i = 1, #para2, 1 do
		local rewardId = string.split(para2[i],";")
		local score = string.split(para1[i],";")
		local gained = false
		for j = 1,#states,1 do
			if i == tonumber(states[j]) then
				gained = true
				break
			end
		end
		local data = {
			target = score[2],
			reward = rewardId[2],
			gained = gained,
			index = i
		}
		table.insert(rewards,data)
	end


    local view  = 
        createACommonProgressView(
		rewards,
        tonumber(self.m_data.num),
        function(one)
            SBFCampCtrl.getInstance():reqTaskRewardCmd(self.m_data.type,self.m_data.taskId,one.index)
        end,
        viewWidth
        )
  
    if view then
        if self.progressView then
            self.ui.m_progressNode:removeChild(self.progressView)
        end
        view:setPosition(ccp(progressBarSize.width * 0.5, progressBarSize.height * 0.35))
        self.ui.m_progressNode:addChild(view)
        self.progressView = view
    end
	self.ui.m_desCamp:setString(getLang(self.m_info.des))
end
-- 领取奖励
function SBFCampTaskDetail:onGetClick()
	SBFCampCtrl.getInstance():reqTaskRewardCmd(self.m_data.type,self.m_data.taskId,0)
end
return SBFCampTaskView