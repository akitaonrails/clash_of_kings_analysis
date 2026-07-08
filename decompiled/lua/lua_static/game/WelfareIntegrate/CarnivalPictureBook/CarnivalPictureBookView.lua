local CarnivalPictureBookView = class("CarnivalPictureBookView", 
    function() 
        return cc.Layer:create()
    end
)

CarnivalPictureBookView.__index =  CarnivalPictureBookView

function CarnivalPictureBookView:create(viewSize)
 local view = CarnivalPictureBookView.new()
    Drequire("game.WelfareIntegrate.CarnivalPictureBook.CarnivalPictureBookView_ui"):create(view, 0, viewSize)
    if view:initView() then
        return view
    end
    return false
end

function CarnivalPictureBookView:initView()
    CCLoadSprite:call("loadDynamicResourceByName", "goods")
    CCLoadSprite:call("loadDynamicResourceByName", "57637_face")
    self.cpbCtl = require("game.WelfareIntegrate.CarnivalPictureBook.CarnivalPictureBookController"):getInstance()
    self.m_curIndex = 1
	self.pointArr = {}
	self.curDesData = self.cpbCtl.pictureDes[self.m_curIndex] or {}
    return true
end

function CarnivalPictureBookView:updateTime()
	local now = WorldController:call("getInstance"):call("getTime")/1000
	local timeLeft = math.max(0, self.cpbCtl.actEndTime - now)
	self.ui.m_lblTime:setString(getLang("41576279", CC_SECTOA(timeLeft)))
end

function CarnivalPictureBookView:onEnter()
    registerScriptObserver(self, self.updateView, "CarnivalPictureBook:update")
    self.cpbCtl:reqData()
	if self.entry then
		unCommonScheduleScriptFunc(self.entry)
  		self.entry = nil
  	end
	self.entry = commonScheduleScriptFunc(self, self.updateTime, 1)
end

function CarnivalPictureBookView:onExit()
    unregisterScriptObserver(self, "CarnivalPictureBook:update")
	if self.entry then
		unCommonScheduleScriptFunc(self.entry)
  		self.entry = nil
  	end
end

function CarnivalPictureBookView:updateView(dict)
	local tbl = dictToLuaTable(dict)
	if tbl.type == "0" then -- 初始化
		self:createBookTableView()
		self:setMainView()
		self:setRewardView()
	elseif tbl.type == "1" then -- 切片和整图奖
		self:setRewardView()
	elseif tbl.type == "2" then -- 任务领奖
		self:setGoodsNum()
		self:updateRedPot()
	elseif tbl.type == "3" then -- 解锁
		self:setGoodsNum()
		self:setRewardView()
		CCSafeNotificationCenter:call("postNotification", "CarnivalPictureBook:showAni")
	end
end

function CarnivalPictureBookView:onClickBtnUnlock(pSender)
	local delayTime = 0
	if self.m_curIndex ~= self:getCurIndex() then
		self.m_curIndex = self:getCurIndex()
		self:moveCellToIndex(self.m_curIndex, true)
		delayTime = 0.5
	end
	self.ui.m_btnUnlock:setEnabled(false)
	self:runAction(utils.getDelayAction(delayTime,function (  )
		if self.cpbCtl.unlockItemNum > self:getUnlockItemIdCount() then
			LuaController:flyHint("", "", getLang("102198"))
			self.ui.m_btnUnlock:setEnabled(true)
		else
			if self.cpbCtl:canLockPic() then
				self.cpbCtl:reqUnlockPicture()
			else
				self.ui.m_btnUnlock:setEnabled(true)
				LuaController:flyHint("", "", getLang("52246928"))
			end
		end
    end))
end

function CarnivalPictureBookView:onClickBtnTask()
	local delayTime = 0
	if self.m_curIndex ~= self:getCurIndex() then
		self.m_curIndex = self:getCurIndex()
		self:moveCellToIndex(self.m_curIndex, true)
		delayTime = 0.5
	end
	self:runAction(utils.getDelayAction(delayTime,function (  )
		LogController:postEventLog("CarnivalPictureBook", {tag = "openTaskView",uid=PlayerInfoController:getUid(), time=getTimeStamp()})
        local view = Drequire("game.WelfareIntegrate.CarnivalPictureBook.CarnivalPictureBookTaskView"):create()
		PopupViewController:addPopupView(view)
    end))
end

function CarnivalPictureBookView:onClickBtnTip()
    local params = {}
    params.title = getLang("102271")
    params.info = getLang("52246922") 
    local view = Drequire("game.DressIntroduction.CommonInfoViewNew"):create(params)
    PopupViewController:addPopupView(view)
end

function CarnivalPictureBookView:onClickBtnReward(pSender)
	self.ui.m_btnReward:setEnabled(false)
    self.cpbCtl:reqReward(0)
end

function CarnivalPictureBookView:onClickPicInfo()
	
	-- if not table.isNilOrEmpty(self.curDesData) then 
	-- -- and self:isCurIndexUnlock() then then 
	-- 	local params = {}
	-- 	params.title = getLang(self.curDesData.title)
	-- 	params.info = getLang(self.curDesData.des) 
	-- 	local view = Drequire("game.WelfareIntegrate.CarnivalPictureBook.CarnivalPictureBookInfoView"):create(params)
	-- 	PopupViewController:addPopupView(view)
	-- end
end

function CarnivalPictureBookView:createBookTableView()
	self.m_cellCount = #self.cpbCtl.pictureArray
	self.m_tableViewSize = self.ui.m_layerImage:getContentSize()

	if self.m_tableView then
		self.m_tableView:removeFromParent()
		self.m_tableView = nil
	end

	local function createFunc(index)
		return Drequire("game.WelfareIntegrate.CarnivalPictureBook.CarnivalPictureBookNode"):create(self.cpbCtl.pictureArray[index + 1])
	end

	local function refreshFunc(cell, index)
		cell:refresh(self.cpbCtl.pictureArray[index + 1])
	end

	local function cellMoveEvent(cell, index)
		self.m_curIndex = index + 1
		self:refresh()
	end

	self.m_tableView = Drequire("game.utility.TableViewPage").new({
		size          = self.m_tableViewSize,
		direction     = kCCScrollViewDirectionHorizontal,
		createFunc    = createFunc,
		refreshFunc   = refreshFunc,
		cellMoveEvent = cellMoveEvent,
		cellNum       = self.m_cellCount,
		cellSize      = self.m_tableViewSize
	})

	self.ui.m_layerImage:addChild(self.m_tableView)
	self.m_tableView:setPosition(ccp(0,0))
	
	self.m_curIndex = self:getCurIndex()
	self:moveCellToIndex(self.m_curIndex)
end

function CarnivalPictureBookView:getCurIndex()
	local curIndex = 1
	if self.cpbCtl.sectionProcess1 == #self.cpbCtl.pictureArray 
	and self.cpbCtl.sectionProcess2 == 0 then
		curIndex = self.cpbCtl.sectionProcess1
	else
		curIndex = self.cpbCtl.sectionProcess1 + 1
	end
	return curIndex
end

function CarnivalPictureBookView:isCurIndexUnlock()
	local unlock = false
	if self.m_curIndex <= self.cpbCtl.sectionProcess1 
	or (self.cpbCtl.sectionProcess1 == #self.cpbCtl.pictureArray 
	and self.cpbCtl.sectionProcess2 == 0) then
		unlock = true
	end
	return unlock
end

function CarnivalPictureBookView:setMainView()
	self.ui.m_btnUnlock:setEnabled(true)
	self.ui.m_btnTask:setEnabled(true)
	
	local itemIcon = CCCommonUtilsForLua:call("getIcon", tostring(self.cpbCtl.unlockItemId))
	self.ui.m_sprGood1:setSpriteFrame(utils.getSafeSpriteFrame(itemIcon,"a_null.png"))
	self.ui.m_sprGood2:setSpriteFrame(utils.getSafeSpriteFrame(itemIcon,"a_null.png"))
	self.ui.m_sprGood3:setSpriteFrame(utils.getSafeSpriteFrame(itemIcon,"a_null.png"))

	self.ui.m_lblNum1:setString(self.cpbCtl.unlockItemNum)
	-- self.ui.m_lblTime:setString(self.cpbCtl.activityTimeStr)
	self:setGoodsNum()
	self:setTabPoint()
end

function CarnivalPictureBookView:updateRedPot()
	self.ui.m_sprTaskPot:setVisible(self.cpbCtl.finishTaskNum > 0)
	self.ui.m_sprRwPot:setVisible(self.cpbCtl.sectionRewardReceiveNum > 0)
	self.ui.m_particleNode1:setVisible(self.cpbCtl.sectionRewardReceiveNum > 0)
end

function CarnivalPictureBookView:setGoodsNum()
	self.ui.m_lblNum4:setString(self:getUnlockItemIdCount())
end

function CarnivalPictureBookView:getUnlockItemIdCount()
	local info = ToolController:call("getToolInfoByIdForLua",atoi(self.cpbCtl.unlockItemId))
	local count = info ==nil and 0 or info:call("getCNT")
	return count
end

function CarnivalPictureBookView:setRewardView()
	self.ui.m_pic1:removeAllChildren()
	self.ui.m_labelPoint1:setString("")

	if self.cpbCtl.sectionRewardReceiveNum > 0 then
		self.ui.m_btnReward:setEnabled(true)
	else
		self.ui.m_btnReward:setEnabled(false)
	end
	XEvtTimer:getRewardById(self.cpbCtl.sectionReward, function(rwdData)
		if #rwdData > 0 then
			local ratio = 1
			if self.cpbCtl.sectionRewardReceiveNum > 0 then
				ratio = self.cpbCtl.sectionRewardReceiveNum
			end
			local data = rwdData[1]
			local itemData = {}
			itemData.type = 0
			itemData.itemId = data.value.id
			itemData.desScale = 1
			itemData.num = ratio * atoi(data.value.num)
			LibaoCommonFunc.createItemInfoShow(itemData, self.ui.m_pic1, 75, nil, self.ui.m_labelPoint1, nil, self.cpbCtl.sectionRewardReceiveNum <= 0)
		end
	end)
	self.ui.m_lblUnlockDes:setString(getLang("52246927", self.cpbCtl.sectionProcess1))
	self.ui:setTableViewDataSource("m_rewardTableView", self.cpbCtl.pictureRewardArray)
	if not self.cpbCtl:isFinishAll() then
		self:runAction(utils.getDelayAction(1.0,function (  )
			self.ui.m_btnUnlock:setEnabled(true)
		end))
	else
		self.ui.m_btnUnlock:setEnabled(false)
	end
	
	self:updateRedPot()
end

function CarnivalPictureBookView:setTabPoint()
	self.ui.m_nodeTabPoint:removeAllChildren()
	self.pointArr = {}
	local basePosX = 35
	local firstPosX = - (self.m_cellCount - 1)/2 * basePosX
	for i=1, self.m_cellCount do 
		local pointSpr1 = CCLoadSprite:createSprite("ICON_yeqian01.png")
		local pointSpr2 = CCLoadSprite:createSprite("ICON_yeqian02.png")
		pointSpr1:setPosition(cc.p(firstPosX + (i-1)*basePosX, 0))
		pointSpr2:setPosition(cc.p(firstPosX + (i-1)*basePosX, 0))
		self.ui.m_nodeTabPoint:addChild(pointSpr1)
		self.ui.m_nodeTabPoint:addChild(pointSpr2)
		pointSpr1:setScale(0.8)
		pointSpr2:setScale(0.8)
		local data = {p1 = pointSpr1, p2 = pointSpr2}
		table.insert(self.pointArr, #self.pointArr+1, data)
	end
	self:updateTabPoint()
end

function CarnivalPictureBookView:updateTabPoint()
	for i=1, #self.pointArr do
		if self.m_curIndex == i then
			self.pointArr[i].p1:setVisible(true)
			self.pointArr[i].p2:setVisible(false)
		else
			self.pointArr[i].p1:setVisible(false)
			self.pointArr[i].p2:setVisible(true)
		end
	end
	self.curDesData = self.cpbCtl.pictureDes[self.m_curIndex] or {}
end

function CarnivalPictureBookView:refresh()
	if self.m_curIndex == 1 then
		self.ui.m_btnLeft:setVisible(false)
		self.ui.m_btnRight:setVisible(true)
	elseif self.m_curIndex == self.m_cellCount then
		self.ui.m_btnLeft:setVisible(true)
		self.ui.m_btnRight:setVisible(false)
	else
		self.ui.m_btnLeft:setVisible(true)
		self.ui.m_btnRight:setVisible(true)
	end
	self:updateTabPoint()
end

function CarnivalPictureBookView:moveCellToIndex(index, showAciton)
	self:refresh()
	if self.m_tableView then
		if showAciton and showAciton == true then
			self.m_tableView:moveNextCell(index - 1, false)
		else
			self.m_tableView:moveNextCell(index - 1, true)
		end
	end
end

function CarnivalPictureBookView:onClickLeft(pSender)
	if self.m_curIndex <= 1 then
		return
	end
	if utils.delayClickBtn( pSender, 0.5, true ) then
        return
    end
	self.m_curIndex = self.m_curIndex - 1
	self:moveCellToIndex(self.m_curIndex, true)
end

function CarnivalPictureBookView:onClickRight(pSender)
	if self.m_curIndex >= self.m_cellCount then
		return
	end
	if utils.delayClickBtn( pSender, 0.5, true ) then
        return
    end
	self.m_curIndex = self.m_curIndex + 1
	self:moveCellToIndex(self.m_curIndex, true)
end

return CarnivalPictureBookView



