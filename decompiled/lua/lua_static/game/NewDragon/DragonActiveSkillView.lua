local DragonActiveSkillView = class("DragonActiveSkillView", function (  )
	return cc.Node:create()
end)
local DragonActiveSkillCell = class("DragonActiveSkillCell", function (  )
	return cc.TableViewCell:create()
end)

function DragonActiveSkillView:ctor( uuid, father )
	-- body
	self.uuid = uuid
	-- self.dragonId = dragonId
	self.curSkillId = "0"
	self.data = {}
	self.father = father
end

function DragonActiveSkillView.create( uuid, father )
	-- body
	MyPrint("DragonActiveSkillView.create")
	local ret = DragonActiveSkillView.new(uuid, father)
	ret:initSelf()
	return ret
end

function DragonActiveSkillView:initSelf(  )
	-- body
	-- self:init(true, 0)
 --    self:setHDPanelFlag(true)
 	MyPrint("DragonActiveSkillView:initSelf")

    local dragonInfo = DragonController:call("getDragonInfoByUuid", self.uuid)
    if nil == dragonInfo then
    	return false
    end


	self.dragonId = dragonInfo:call("getBaseId")
	local winsize = cc.Director:getInstance():getIFWinSize()
    local proxy = cc.CCBProxy:create()

    local ccbiUrl
    if CCCommonUtilsForLua:isFunOpenByKey("dragon_new_ui_switch") then
    	 ccbiUrl = "DragonTalentUnlockView2"
    else
    	ccbiUrl = "DragonTalentUnlockView"
    end
    local node = CCBReaderLoad(ccbiUrl, proxy, self)
    if nil == node then
        MyPrint("nil == node")
        return false
    end

    local tlayer = cc.Layer:create()
	local function touchHandle( eventType, x, y)
		if eventType == "began" then
			return self:onTouchBegan(x, y)
		elseif eventType == "moved" then
		else
			self:onTouchEnded(x, y)
		end
	end
	self:addChild(tlayer)
	tlayer:setTouchEnabled(true)
	tlayer:setSwallowsTouches(true)
	tlayer:registerScriptTouchHandler(touchHandle)

    self:addChild(node)
    -- self:setContentSize(node:getContentSize())

    local function onNodeEvent(event)
		if event == "enter" then
			self:onEnter()
		elseif event == "exit" then
			self:onExit()
		end
	end
  	self:registerScriptHandler(onNodeEvent)

  	self:generateData()
  	if #self.data == 0 then
  		return false
  	end

    self.m_tableView2 = cc.TableView:create(self.m_iconListNode:getContentSize())
	self.m_tableView2:setDirection(cc.SCROLLVIEW_DIRECTION_HORIZONTAL)
	self.m_tableView2:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
	self.m_tableView2:setDelegate()
	self.m_tableView2:setAnchorPoint(cc.p(0, 0))
	self.m_tableView2:setSwallowsTouches(true)
	self.m_iconListNode:addChild(self.m_tableView2)
	if CCCommonUtilsForLua:isFunOpenByKey("dragon_new_ui_switch") then
		self.m_talentLabel:setString(getLang("4200007"))
	end

	local function cellSizeForTableBottom( view, idx )
		return self:cellSizeForTableBottom(view, idx)
	end

	local function tableCellAtIndexBottom( view, idx )
		return self:tableCellAtIndexBottom(view, idx)
	end

	local function numberOfCellsInTableViewBottom( view )
		return self:numberOfCellsInTableViewBottom(view)
	end

	self.m_tableView2:registerScriptHandler(cellSizeForTableBottom,cc.TABLECELL_SIZE_FOR_INDEX)
	self.m_tableView2:registerScriptHandler(tableCellAtIndexBottom,cc.TABLECELL_SIZE_AT_INDEX)
	self.m_tableView2:registerScriptHandler(numberOfCellsInTableViewBottom,cc.NUMBER_OF_CELLS_IN_TABLEVIEW)

	self:reloadTableView()
	self:refreshView()
	
	return true
end

function DragonActiveSkillView:onTouchBegan( x, y )
	-- body
	MyPrint("DragonActiveSkillView:onTouchBegan")
	return true
end

function DragonActiveSkillView:onTouchEnded( x, y )
	-- body
end

function DragonActiveSkillView:generateData(  )
	local _data = DragonActiveSkillManager.getInstance():getAllActiveIdsByDragonId(self.dragonId)
	self.data = {}
	-- 【awen】过滤不能显示的天赋
	for i,v in ipairs(_data) do
		local _isupgrade = CCCommonUtilsForLua:call("getPropByIdGroup", "dragon_skill", v, "isupgrade")
		if _isupgrade~='1' then
			table.insert(self.data,v)
		end
	end

	table.sort( self.data, function ( id1, id2 )
		local data1 = DragonActiveSkillManager.getInstance():getDataById(id1)
		local data2 = DragonActiveSkillManager.getInstance():getDataById(id2)
		return data1:getUnLockDragonLevel() < data2:getUnLockDragonLevel()
	end )

	self.curSkillId = "0"
	if #self.data > 0 then
		self.curSkillId = self.data[1]
	end
end

function DragonActiveSkillView:reloadTableView(  )
	-- body
	self.m_tableView2:reloadData()
end

-- 这里面不处理tableview
function DragonActiveSkillView:refreshView(  )
	-- body
	-- 战斗力
	MyPrint("DragonActiveSkillView:refreshView")
	self.m_fightLabel:setString("")
	self.m_unlockNode:setVisible(false)
	self.m_upgradeNode:setVisible(false)

	MyPrint("self.curSkillId ", self.curSkillId)
	local skillInfo = DragonActiveSkillManager.getInstance():getDataById(self.curSkillId)
	dump(skillInfo, "skillInfo")
	if nil == skillInfo then
		return 
	end

	local dragonInfo = DragonController:call("getDragonInfoByUuid", self.uuid)
    if dragonInfo == nil then
        return
    end
    self.m_fightLabel:setString(getLang("164430", CC_CMDITOA(dragonInfo:call("getPower"))))
	if skillInfo:getIsUnLocked() then
		-- 如果已经解锁
		self.m_upgradeNode:setVisible(true)

		self.m_upItemNode1:setVisible(false)
		self.m_upItemNode2:setVisible(false)
		self.m_nextLevelNode:setVisible(false)

		self.m_title2Label:setString(skillInfo:getName())
		self.m_detail2Label:setString(skillInfo:getDescriptionByLevel(skillInfo:getLevel()))

		local nowExp = skillInfo:getCurExp()
		local maxExp = skillInfo:getNextLevelNeedExp()
		local pro = 1
		if maxExp > 0 then
			pro = nowExp / maxExp
			pro = math.max(0, pro)
			pro = math.min(1, pro)
		end
		if skillInfo:getLevel() < skillInfo:getMaxLv() then
			self.m_expTxt:setString(CC_CMDITOA(nowExp) .. "/" .. CC_CMDITOA(maxExp))
			self.m_expProgress:setScaleX(pro)
		else
			-- 121987=已达最高级
			self.m_expTxt:setString(getLang("121987"))
			self.m_expProgress:setScaleX(1)
		end
		self.m_levelLabel:setString("Lv." .. tostring(skillInfo:getLevel()))
		-- 139095=需要：{0}
		-- 139096=剩余：{0}

		if skillInfo:getLevel() < skillInfo:getMaxLv() then
			-- 没有达到满级
			local itemIds = skillInfo:getUpLevelCostItemIds()
			if #itemIds > 0 then
				local itemId = itemIds[1]
				local tinfo = ToolController:call("getToolInfoForLua", itemId)
				if tinfo then
					self.m_upItemNode1:setVisible(true)
					-- 暂时显示名字吧
					self.m_need1Label:setString(getLang(CCCommonUtilsForLua:call("getPropById", tostring(itemId), "name")))
					self.m_have1Label:setString(getLang("139096", CC_CMDITOA(tinfo:call("getCNT"))))
					self.m_pic3Node:removeAllChildren()
					local spr = CCLoadSprite:call("createSprite", CCCommonUtilsForLua:call("getPropById", tostring(itemId), "icon") .. ".png", CCLoadSpriteType.CCLoadSpriteType_GOODS)
					CCCommonUtilsForLua:call("setSpriteMaxSize", spr, 50, true)
					self.m_pic3Node:addChild(spr)
					self.m_have1Label:setColor(cc.c3b(202, 150, 93))
					self.m_addExp1Btn:setEnabled(true)
					-- local oneExp = math.tonumber(CCCommonUtilsForLua:call("getPropById", tostring(itemId), "dragon"))
					local oneExp = DragonActiveSkillManager.getInstance():getItemExp(itemId)
					local str = "+" .. CC_ITOA_K(oneExp) .. " EXP"
					CCCommonUtilsForLua:call("setButtonTitle", self.m_addExp1Btn, str)
				end
			end
			if #itemIds > 1 then
				self.m_upItemNode2:setVisible(true)
				local itemId = itemIds[2]
				local tinfo = ToolController:call("getToolInfoForLua", itemId)
				if tinfo then
					self.m_upItemNode2:setVisible(true)
					-- 暂时显示名字吧
					self.m_need2Label:setString(getLang(CCCommonUtilsForLua:call("getPropById", tostring(itemId), "name")))
					self.m_have2Label:setString(getLang("139096", CC_CMDITOA(tinfo:call("getCNT"))))
					self.m_pic4Node:removeAllChildren()
					local spr = CCLoadSprite:call("createSprite", CCCommonUtilsForLua:call("getPropById", tostring(itemId), "icon") .. ".png", CCLoadSpriteType.CCLoadSpriteType_GOODS)
					CCCommonUtilsForLua:call("setSpriteMaxSize", spr, 50, true)
					self.m_pic4Node:addChild(spr)
					self.m_have2Label:setColor(cc.c3b(202, 150, 93))
					self.m_addExp2Btn:setEnabled(true)
					-- local oneExp = math.tonumber(CCCommonUtilsForLua:call("getPropById", tostring(itemId), "dragon"))
					local oneExp = DragonActiveSkillManager.getInstance():getItemExp(itemId)
					local str = "+" .. CC_ITOA_K(oneExp) .. " EXP"
					CCCommonUtilsForLua:call("setButtonTitle", self.m_addExp2Btn, str)
				end
			end
			self.m_nextLevelNode:setVisible(true)
			-- 102176=下一等级
			self.m_nextTitleLabel:setString(getLang("102176"))
			self.m_nextDetail2Label:setString(skillInfo:getDescriptionByLevel(skillInfo:getLevel() + 1))
		else

		end



	else
		-- 5000013=解锁
		CCCommonUtilsForLua:call("setButtonTitle", self.m_lockButton, getLang("5000013"))
		self.m_lockButton:setEnabled(true)


		-- 如果没有解锁
		self.m_unlockNode:setVisible(true)
		-- 102113  Unlock  解锁
		self.m_conditionLabel:setString(getLang("102113"))
		

		self.m_title1Label:setString(skillInfo:getName())
		-- 169743=未解锁
		self.m_unlockLabel:setString("(" .. getLang("169743") .. ")")
		-- self.m_unlockLabel:setPositionX(self.m_title1Label:getPositionX() + self.m_title1Label:getContentSize().width * 0.5)
		local tw = self.m_title1Label:getContentSize().width + self.m_unlockLabel:getContentSize().width
		self.m_title1Label:setPositionX(-tw * 0.5)
		self.m_unlockLabel:setPositionX(self.m_title1Label:getPositionX() + self.m_title1Label:getContentSize().width)



		self.m_detail1Label:setString(skillInfo:getDescriptionByLevel(skillInfo:getInitLevel()))


		-- NODE1
		self.m_pic1Node:removeAllChildren()
		local picStr = CCCommonUtilsForLua:call("getPropById", self.dragonId, "head_icon") .. ".png"
		local spr = CCLoadSprite:call("createSprite", picStr)
		CCCommonUtilsForLua:call("setSpriteMaxSize", spr, 50, true)
		self.m_pic1Node:addChild(spr)
		-- 139109  {0}等级
		self.m_name1Label:setString(getLang("139109", getLang(CCCommonUtilsForLua:call("getPropById", self.dragonId, "name"))))
		local needLevel = skillInfo:getUnLockDragonLevel()
		local nowLevel = dragonInfo:call("getLevel")
		MyPrint("nowLevel ", nowLevel)
		if nowLevel >= needLevel then
			self.m_num1Label:setColor(cc.c3b(255, 230, 175))
			self.m_get1Btn:setVisible(false)
			self.m_yes1Sprite:setVisible(true)
			self.m_no1Sprite:setVisible(false)
		else
			self.m_num1Label:setColor(cc.c3b(255, 0, 0))
			self.m_get1Btn:setVisible(true)
			self.m_yes1Sprite:setVisible(false)
			self.m_no1Sprite:setVisible(true)
		end
		self.m_num1Label:setString(tostring(nowLevel) .. "/" .. tostring(needLevel))
		-- 164431=升级
		CCCommonUtilsForLua:call("setButtonTitle", self.m_get1Btn, getLang("164431"))
		-- 102153=获得更多
		CCCommonUtilsForLua:call("setButtonTitle", self.m_get2Btn, getLang("102153"))
		local itemId, cnt = skillInfo:getUnLockItemIdAndCnt()
		MyPrint("skillInfo:getUnLockItemIdAndCnt ", itemId, cnt)
		local tinfo = ToolController:call("getToolInfoForLua", itemId)
		if tinfo then
			self.m_toolUnlockNode:setVisible(true)
			if tinfo:call("getCNT") >= cnt then
				self.m_num2Label:setColor(cc.c3b(255, 230, 175))
				self.m_get2Btn:setVisible(false)
				self.m_yes2Sprite:setVisible(true)
				self.m_no2Sprite:setVisible(false)
			else
				self.m_num2Label:setColor(cc.c3b(255, 0, 0))
				self.m_get2Btn:setVisible(true)
				self.m_yes2Sprite:setVisible(false)
				self.m_no2Sprite:setVisible(true)
			end
			self.m_num2Label:setString(CC_CMDITOA(tinfo:call("getCNT")) .. "/" .. CC_CMDITOA(cnt))
			self.m_name2Label:setString(getLang(CCCommonUtilsForLua:call("getPropById", tostring(itemId), "name")))
			self.m_pic2Node:removeAllChildren()
			local spr = CCLoadSprite:call("createSprite", CCCommonUtilsForLua:call("getPropById", tostring(itemId), "icon") .. ".png", CCLoadSpriteType.CCLoadSpriteType_GOODS)
			CCCommonUtilsForLua:call("setSpriteMaxSize", spr, 50, true)
			self.m_pic2Node:addChild(spr)
		else
			self.m_toolUnlockNode:setVisible(false)
		end
	end

end

function DragonActiveSkillView:cellSizeForTableBottom( view, idx )
	-- body
	return 110, 110
end

function DragonActiveSkillView:tableCellAtIndexBottom( view, idx )
	-- body
	idx = idx+1
    if idx > #self.data then
		return nil
    end
    local cell = view:dequeueCell()
    if cell ~= nil then 
		cell:setData(self.data[idx])
    else
        cell = DragonActiveSkillCell.new(self.data[idx], self)
    end
    return cell
end

function DragonActiveSkillView:numberOfCellsInTableViewBottom( view )
	-- body
	return #self.data
end

function DragonActiveSkillView:onEnter(  )
	-- body
	local function onUnlock( ref )
		self:refreshView()
	end
	local handler6 = self:registerHandler(onUnlock)
	CCSafeNotificationCenter:registerScriptObserver(self, handler6, "msg_dragonactiveskill_unlock_back")

	local function onFeed( ref )
		self:refreshView()
	end
	local handler6 = self:registerHandler(onFeed)
	CCSafeNotificationCenter:registerScriptObserver(self, handler6, "msg_dragonactiveskill_feed_back")
end

function DragonActiveSkillView:onExit(  )
	CCSafeNotificationCenter:unregisterScriptObserver(self, "msg_dragonactiveskill_unlock_back")
	CCSafeNotificationCenter:unregisterScriptObserver(self, "msg_dragonactiveskill_feed_back")
	-- body
end

function DragonActiveSkillView:onLockButtonClick(  )
	-- body

	MyPrint("self.curSkillId ", self.curSkillId)
	local skillInfo = DragonActiveSkillManager.getInstance():getDataById(self.curSkillId)
	dump(skillInfo, "skillInfo")
	if nil == skillInfo then
		return 
	end

	local dragonInfo = DragonController:call("getDragonInfoByUuid", self.uuid)
    if dragonInfo == nil then
        return
    end

    local needLevel = skillInfo:getUnLockDragonLevel()
	local nowLevel = dragonInfo:call("getLevel")
	if nowLevel < needLevel then
		-- E100171=不满足条件
		CCCommonUtilsForLua:call("flyText", getLang("E100171"))
		return
	end

	local itemId, cnt = skillInfo:getUnLockItemIdAndCnt()
	MyPrint("skillInfo:getUnLockItemIdAndCnt ", itemId, cnt)
	local tinfo = ToolController:call("getToolInfoForLua", itemId)
	if tinfo then
		if tinfo:call("getCNT") < cnt then
			-- 5000171=道具不足，无法解锁
			CCCommonUtilsForLua:call("flyText", getLang("5000171"))
			return
		end
	end


	DragonActiveSkillManager.getInstance():startUnlockSkill(self.curSkillId)
	self.m_lockButton:setEnabled(false)
end

function DragonActiveSkillView:onGet1Click(  )
	-- body
	local father = self.father
	father:onPopupReturnClick()
	father:onClickInformation()
end

function DragonActiveSkillView:onGet2Click(  )
	-- body
	local skillInfo = DragonActiveSkillManager.getInstance():getDataById(self.curSkillId)
	if nil == skillInfo then
		return
	end
	local itemId, cnt = skillInfo:getUnLockItemIdAndCnt()
	local ItemGetMethodView = Drequire("game.CommonPopup.ItemGetMethodView")
  	PopupViewController:call("addPopupView", ItemGetMethodView:create(itemId))
end

function DragonActiveSkillView:onAddExp1BtnClick(  )
	-- body
	self:addExpClick(1)
end

function DragonActiveSkillView:onAddExp2BtnClick(  )
	-- body
	self:addExpClick(2)
end

function DragonActiveSkillView:addExpClick( index )
	-- body
	MyPrint("DragonActiveSkillView:addExpClick ", index)
	local skillInfo = DragonActiveSkillManager.getInstance():getDataById(self.curSkillId)
	if nil == skillInfo then
		return
	end
	local itemIds = skillInfo:getUpLevelCostItemIds()
	dump(itemIds, "itemIds >> ")
	if #itemIds < index then
		return
	end
	local itemId = itemIds[index]
	local tinfo = ToolController:call("getToolInfoForLua", itemId)
	if nil == tinfo then
		return
	end
	local cnt = tinfo:call("getCNT")
	if cnt == 0 then
		local ItemGetMethodView = Drequire("game.CommonPopup.ItemGetMethodView")
	  	PopupViewController:call("addPopupView", ItemGetMethodView:create(itemId))
		return
	end
	-- local oneExp = math.tonumber(CCCommonUtilsForLua:call("getPropById", tostring(itemId), "dragon"))
	local oneExp = DragonActiveSkillManager.getInstance():getItemExp(itemId)
	if oneExp == 0 then
		return
	end
	local maxExp = skillInfo:getNextLevelNeedExp()
	local now = skillInfo:getCurExp()
	local left = maxExp - now
	left = math.max(0, left)
	local needCnt = math.ceil(left / oneExp)
	if needCnt == 0 then
		return
	end
	local showCnt = math.min(needCnt, cnt)
	-- 104958=领主大人，请选择物品数目
	local str = getLang("104958")
	local callBack = function ( num )
		MyPrint("num >> ", num)
		DragonActiveSkillManager.getInstance():startFeedItem(self.curSkillId, itemId, num)
		if index == 1 then
			self.m_addExp1Btn:setEnabled(false)
		else
			self.m_addExp2Btn:setEnabled(false)
		end
	end

	myRequire("game.CommonPopup.SelectLuaView")
	local view = SelectLuaView.create(showCnt, callBack, str)
	PopupViewController:call("addPopupView", view)
end

function DragonActiveSkillView:onCellTouched( skillId )
	self.curSkillId = skillId
	self:refreshView()
end


function DragonActiveSkillCell:ctor( skillId, father )
	-- body
	self.skillId = skillId
	self.father = father


	local proxy = cc.CCBProxy:create()
    local ccbiUrl = "DragonTalentUnlockCell"
    local node = CCBReaderLoad(ccbiUrl, proxy, self)
    if nil == node then
        MyPrint("nil == node")
        return false
    end
    self:addChild(node)


    local function onNodeEvent(event)
		if event == "enter" then
			self:onEnter()
		elseif event == "exit" then
			self:onExit()
		end
	end
  	self:registerScriptHandler(onNodeEvent)

  	self.touchLayer = cc.Layer:create()
	self:addChild(self.touchLayer)
	self.startTouchPt = cc.p(0, 0)
	local function touchHandle( eventType, x, y)
		if eventType == "began" then
			return self:onTouchBegan(x, y)
		elseif eventType == "moved" then
		else
			self:onTouchEnded(x, y)
		end
	end
	self.touchLayer:registerScriptTouchHandler(touchHandle)
	self.touchLayer:setTouchEnabled(true)
	self.touchLayer:setSwallowsTouches(false)

  	self:setData(self.skillId)
end

function DragonActiveSkillCell:setData( skillId )
	-- body
	self.skillId = skillId

	local skillInfo = DragonActiveSkillManager.getInstance():getDataById(skillId)
	if nil == skillInfo then
		return
	end

    local pic = CCCommonUtilsForLua:call("getPropById", skillId, "icon") .. ".png"
    local sf = CCLoadSprite:call("getSF", pic)
    if sf == nil then
        pic = "dragon_skill_1.png"
    end

    local spr = CCLoadSprite:call("createSprite", pic)
    CCCommonUtilsForLua:call("setSpriteMaxSize", spr, 99, true)
    local quality = CCCommonUtilsForLua:call("getPropById", skillId, "quality")
    local colorBg = CCCommonUtilsForLua:call("getToolCircleBgByColor", tonumber(quality))
    local sprBg = CCLoadSprite:call("createSprite", colorBg)
    CCCommonUtilsForLua:call("setSpriteMaxSize", sprBg, 99, true)
    self.m_picNode:removeAllChildren()
    self.m_picNode:addChild(sprBg)
    self.m_picNode:addChild(spr)

    if self.father.curSkillId == skillId then
    	self.m_mainNode:setScale(0.9)
    	CCCommonUtilsForLua:call("setSpriteGray", self.m_bgSprite, false)
    	self.m_coverSprite:setVisible(false)
    else
    	self.m_mainNode:setScale(0.8)
    	CCCommonUtilsForLua:call("setSpriteGray", self.m_bgSprite, true)
    	self.m_coverSprite:setVisible(true)
    end

    if skillInfo:getIsUnLocked() then
    	self.m_lvNode:setVisible(true)
    	self.m_unlock:setVisible(false)
    	self.m_lvLabel:setString(tostring(skillInfo:getLevel()))
    else
    	self.m_lvNode:setVisible(false)
    	self.m_unlock:setVisible(true)
    end
end

function DragonActiveSkillCell:onEnter(  )
	-- body
	local function onGetCellTouched( ref )
		-- body
		self:setData(self.skillId)
	end
	local handler1 = luaRegisterHandler(onGetCellTouched)
	CCSafeNotificationCenter:registerScriptObserver(self, handler1, "MSG_DRAGONACTIVECELL_TOUCHED")

	local function onUnlock( ref )
		-- body
		-- self:setData(self.skillId)
		self:setData(self.skillId)
	end
	local handler1 = luaRegisterHandler(onUnlock)
	CCSafeNotificationCenter:registerScriptObserver(self, handler1, "msg_dragonactiveskill_unlock_back")

	local function onFeed( ref )
		if nil == ref then
			return
		end
		local id = ref:getCString()
		if id ~= self.skillId then
			return
		end
		self:setData(self.skillId)
	end
	local handler6 = luaRegisterHandler(onFeed)
	CCSafeNotificationCenter:registerScriptObserver(self, handler6, "msg_dragonactiveskill_feed_back")
end

function DragonActiveSkillCell:onExit(  )
	CCSafeNotificationCenter:unregisterScriptObserver(self, "MSG_DRAGONACTIVECELL_TOUCHED")
	CCSafeNotificationCenter:unregisterScriptObserver(self, "msg_dragonactiveskill_unlock_back")
	CCSafeNotificationCenter:unregisterScriptObserver(self, "msg_dragonactiveskill_feed_back")
	-- body
end

function DragonActiveSkillCell:onTouchBegan( x, y )
	-- body
	self.startTouchPt = cc.p(x, y)
	if isTouchInside(self.m_bgSprite, x, y) then
		return true
	end
	return false
end

function DragonActiveSkillCell:onTouchEnded( x, y )
	-- body
	local dis = 10
	if CCCommonUtilsForLua:call("isIosAndroidPad") then
		dis = 20
	end
	if cc.pGetDistance(self.startTouchPt, cc.p(x, y)) > dis then
		return
	end

	if self.father.curSkillId == self.skillId then
		return
	end

	self.father:onCellTouched(self.skillId)
	CCSafeNotificationCenter:call("postNotification", "MSG_DRAGONACTIVECELL_TOUCHED", CCString:create(self.skillId))

end


return DragonActiveSkillView


