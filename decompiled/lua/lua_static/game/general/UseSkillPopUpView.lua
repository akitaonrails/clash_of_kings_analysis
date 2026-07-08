local UseSkillPopUpView = class("UseSkillPopUpView", function (  )
	return PopupBaseView:call("create")
end)
local UseSkillPopUpCell = class("UseSkillPopUpCell", function (  )
	return cc.TableViewCell:create()
end)
local UseSkillTagCell = class("UseSkillTagCell", function (  )
	return cc.TableViewCell:create()
end)
local UseSkillViewItemView = class("UseSkillViewItemView", function (  )
	return PopupBaseView:call("create")
end)
local UseSkillCommand = class("UseSkillCommand", LuaCommandBase)
local CancelSkillCommand = class("CancelSkillCommand", LuaCommandBase)

local POST_CMD_LOCK = false


function UseSkillCommand:ctor( skillId)
	MyPrint("UseSkillCommand:ctor ", skillId)
	self.super.ctor(self, "skill.use")

	self:putParam("skillId", CCString:create(tostring(skillId)))

	self.cacheSkillId = skillId
	local ginfo = GlobalData:call("getSelfGeneralInfo")
	if ginfo then
		self:putParam("gUid", CCString:create(tostring(ginfo:getProperty("uuid"))))
	end

	-- if nil ~= itemId and 0 ~= itemId and "" ~= itemId then
	-- 	local tinfo = TToolController:call("getToolInfoForLua", math.tonumber(itemId))
	-- 	if tinfo and tinfo:call("getCNT") > 0 then
	-- 		self:putParam("useItem", CCString:create(tinfo:getProperty("uuid")))
	-- 	end
	-- end
end

function UseSkillCommand:handleReceive( dict )
	local cmdname = dict:valueForKey("cmd"):getCString()
	if cmdname ~= "skill.use" then
		return false
	end
	MyPrint("UseSkillCommand:handleReceive")
	local params = dict:objectForKey("params")
	if nil == params then
		return true
	end
	params:setObject(CCString:create(self.cacheSkillId), "cacheSkillId")
	if params:objectForKey("errorCode") ~= nil then
		local errorCode = params:valueForKey("errorCode"):getCString()
		MyPrint("UseSkillCommand:handleReceive ... errorCode .. " .. errorCode)
		CCCommonUtilsForLua:call("flyText", getLang(errorCode))
		CCSafeNotificationCenter:call("postNotification", "msg_useskillcmd_fail", params)
		return true
	end

	local skillId = params:valueForKey("skillId"):getCString()
	if skillId == "" then
		return true
	end

	GeneralManager:call("updateOneSkillCDInfo", params)

	local effectState = params:objectForKey("effectState")
	if effectState and effectState:objectForKey("501051") then
		local protectTime = effectState:valueForKey("501051"):doubleValue()
		local playerInfo = GlobalData:call("getPlayerInfo")
		playerInfo:setProperty("resourceProtectTimeStamp", protectTime)
	end
	if params:objectForKey("use_item") then
		ToolController:call("pushAddTool", params:objectForKey("use_item"))
	end

	CCSafeNotificationCenter:call("postNotification", "msg_useskillcmd_success", params)
	return true
end





function CancelSkillCommand:ctor( skillId, itemId )
	self.super.ctor(self, "skill.del")

	self:putParam("skillId", CCString:create(tostring(skillId)))

	local ginfo = GlobalData:call("getSelfGeneralInfo")
	if ginfo then
		self:putParam("gUid", CCString:create(tostring(ginfo:getProperty("uuid"))))
	end
end

function CancelSkillCommand:handleReceive( dict )
	local cmdname = dict:valueForKey("cmd"):getCString()
	if cmdname ~= "skill.del" then
		return false
	end
	MyPrint("CancelSkillCommand:handleReceive")
	local params = dict:objectForKey("params")
	if nil == params then
		return true
	end
	if params:objectForKey("errorCode") ~= nil then
		local errorCode = params:valueForKey("errorCode"):getCString()
		MyPrint("UseSkillCommand:handleReceive ... errorCode .. " .. errorCode)
		CCCommonUtilsForLua:call("flyText", getLang(errorCode))
		return true
	end

	local skillId = params:valueForKey("skillId"):getCString()
	if skillId == "" then
		return true
	end

	GeneralManager:call("updateOneSkillCDInfo", params)

	CCSafeNotificationCenter:call("postNotification", "skill.del")
	CCSafeNotificationCenter:call("postNotification", "msg_cancelskillcmd_back", CCString:create(skillId))
	return true
end





-- 128001    发展
-- 128002    辅助
-- 108633          英雄
-- 139104            龙
-- 分类 0=发展 1=辅助 2=英雄 3=龙
local tagName = 
{
	[0] = "128001",
	[1] = "128002",
	[2] = "108633",
	[3] = "139104", -- 这个是龙的技能
}

function UseSkillPopUpView.create(  )
	local view = UseSkillPopUpView.new()
	if view:initSelf() ~= true then
		view = nil
	end
	return view
end

function UseSkillPopUpView:ctor(  )
	self.data = {}
	self.tags = {}
	self.curTag = 0
end

function UseSkillPopUpView:initSelf(  )
	-- body
	MyPrint("UseSkillPopUpView:initSelf")
	self:init(true, 0)
	self:setHDPanelFlag(true)
	
	local generalInfo = GlobalData:call("getSelfGeneralInfo")
	if nil == generalInfo then
		return false
	end
   CCLoadSprite:call("doResourceByCommonIndex", 209, true)
   CCLoadSprite:call("loadDynamicResourceByName", "dragonCave")
   CCLoadSprite:call("loadDynamicResourceByName", "dragonCave1")
   CCLoadSprite:call("doResourceByCommonIndex", 105, true)
   CCLoadSprite:call("doResourceByCommonIndex", 500, true)

	local winsize = cc.Director:getInstance():getIFWinSize()

	self:setContentSize(winsize)

	local proxy = cc.CCBProxy:create()
    local ccbiUrl = "UseCKFSkillView_New.ccbi"
	local node = CCBReaderLoad(ccbiUrl, proxy, self)
	self:addChild(node)

	if CCCommonUtilsForLua:call("isIosAndroidPad") then
		self.m_mainNode:setScale(2)
	end

	self.m_tableView1 = cc.TableView:create(self.m_tagNode:getContentSize())
	self.m_tableView1:setDirection(cc.SCROLLVIEW_DIRECTION_HORIZONTAL)
	self.m_tableView1:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
	self.m_tableView1:setDelegate()
	self.m_tableView1:setAnchorPoint(cc.p(0, 0))
	self.m_tableView1:setSwallowsTouches(true)
	self.m_tagNode:addChild(self.m_tableView1)

	local function cellSizeForTable( view, idx )
		return self:cellSizeForTable(view, idx)
	end

	local function tableCellAtIndex( view, idx )
		return self:tableCellAtIndex(view, idx)
	end

	local function numberOfCellsInTableView( view )
		return self:numberOfCellsInTableView(view)
	end

	self.m_tableView1:registerScriptHandler(cellSizeForTable,cc.TABLECELL_SIZE_FOR_INDEX)
	self.m_tableView1:registerScriptHandler(tableCellAtIndex,cc.TABLECELL_SIZE_AT_INDEX)
	self.m_tableView1:registerScriptHandler(numberOfCellsInTableView,cc.NUMBER_OF_CELLS_IN_TABLEVIEW)

	self.m_tableView2 = cc.TableView:create(self.m_listNode:getContentSize())
	self.m_tableView2:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
	self.m_tableView2:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
	self.m_tableView2:setDelegate()
	self.m_tableView2:setAnchorPoint(cc.p(0, 0))
	self.m_tableView2:setSwallowsTouches(true)
	self.m_listNode:addChild(self.m_tableView2)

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


	self.touchLayer = cc.Layer:create()
	self:addChild(self.touchLayer)
	self.startTouchPt = cc.p(0, 0)
	local function touchHandle( eventType, x, y )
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

	local function onNodeEvent( event )
		if event == "enter" then
			self:onEnter()
	    elseif event == "exit" then
	    	self:onExit()
	    end
	end
	self:registerScriptHandler(onNodeEvent)

	self.m_TitleLabel:setString(getLang("169604"))
	MyPrint("UseSkillPopUpView:initSelf return true")
	return true
end

function UseSkillPopUpView:onClickCloseBtn(  )
	self:call("closeSelf")
end

function UseSkillPopUpView:cellSizeForTable( view, idx )
	return 157, 58
end

function UseSkillPopUpView:tableCellAtIndex( view, idx )
	idx = idx+1
    if idx > #self.tags then
		return nil
    end
    local cell = view:dequeueCell()
    if cell ~= nil then 
		cell:setData(self.tags[idx])
    else
        cell = UseSkillTagCell.create(self.tags[idx], self)
    end
    return cell
end

function UseSkillPopUpView:numberOfCellsInTableView( view )
	return #self.tags
end

function UseSkillPopUpView:cellSizeForTableBottom( view, idx )
	return 510, 130
end

function UseSkillPopUpView:tableCellAtIndexBottom( view, idx )
	-- body
	local data = self.data[self.curTag]
	if nil == data then
		return nil
	end

	idx = idx+1
    if idx > #data then
		return nil
    end
    local cell = view:dequeueCell()
    if cell ~= nil then 
		cell:setData(data[idx])
    else
        cell = UseSkillPopUpCell.new(data[idx], self)
    end
    return cell
end

function UseSkillPopUpView:numberOfCellsInTableViewBottom( view )
	-- body
	local data = self.data[self.curTag]
	if nil == data then
		return 0
	end
	return #data
end

function UseSkillPopUpView:onEnter(  )
	MyPrint("UseSkillPopUpView:onEnter")
	self:generateData()
	self:refreshView()

	POST_CMD_LOCK = false

	local function onGetDragonSkillDataBack( ref )
		self:generateData()
		self:refreshView()		
	end
	local handler1 = self:registerHandler(onGetDragonSkillDataBack)
	CCSafeNotificationCenter:call("registerScriptObserver",self, handler1, "msg_dragonactiveskill_data_back")

end

function UseSkillPopUpView:onExit(  )
	MyPrint("UseSkillPopUpView:onExit")
	
	-- body
	CCSafeNotificationCenter:call("unregisterScriptObserver", self, "msg_dragonactiveskill_data_back")

end

function UseSkillPopUpView:onTouchBegan( x, y )
	-- body
	self.startTouchPt = cc.p(x, y)
	if isTouchInside(self.m_touchNode, x, y) then
		return false
	end
	return true
end

function UseSkillPopUpView:onTouchEnded( x, y )
	if isTouchInside(self.m_touchNode, x, y) then
		return
	end
	self:call("closeSelf")
end

function UseSkillPopUpView:onTagTouched( tag )
	if self.curTag == tag then
		return
	end

	self.curTag = tag
	self:refreshListView()
end

function UseSkillPopUpView:refreshTagView(  )
	self.m_tableView1:reloadData()
end

function UseSkillPopUpView:refreshListView(  )
	self.m_tableView2:reloadData()
	self.m_tableView2:setContentOffset(cc.p(0, self.m_listNode:getContentSize().height - self.m_tableView2:getContentSize().height))
end

function UseSkillPopUpView:generateData(  )
	self.data = {}
	self.tags = {}
	self.curTag = 0
	local data = CCCommonUtilsForLua:getGroupByKey("sk")
	for k,v in pairs(data) do
		if math.tonumber(v.type) >= 10 then
			local activeskill_type = math.tonumber(v.activeskill_type)
			if activeskill_type ~= 3 then
				self.data[activeskill_type] = self.data[activeskill_type] or {}
				local t = self.data[activeskill_type]
				t[#t + 1] = v
			end
		end
	end

	-- 对每个data ｛｝排序
	for k,v in pairs(self.data) do
		table.sort(v, function ( data1, data2 )
			return math.tonumber(data1.activeskill_index) < math.tonumber(data2.activeskill_index)
		end)
	end

	-- 加入龙主动技能
	local dragonSkillIds = DragonActiveSkillManager.getInstance():getOwnDragonActiveSkillIds()
	if #dragonSkillIds > 0 then
		self.data[3] = dragonSkillIds
	end

	local tmp = {}
	for k,v in pairs(self.data) do
		self.tags[#self.tags + 1] = k
	end

	-- 排序
	table.sort( self.tags, function ( type1, type2 )
		return type1 < type2
	end )

	if #self.tags > 0 then
		self.curTag = self.tags[1]
	end
end

function UseSkillPopUpView:refreshView(  )
	self:refreshTagView()
	self:refreshListView()
end


function UseSkillPopUpCell:ctor( data, father )
	self.data = data
	self.father = father
	self.m_skillItemId = ""

	local proxy = cc.CCBProxy:create()
    local ccbiUrl = "UseCKFSkillView_NewCell.ccbi"
	local node = CCBReaderLoad(ccbiUrl, proxy, self)
	self:addChild(node)

	local function onNodeEvent( event )
		if event == "enter" then
			self:onEnter()
	    elseif event == "exit" then
	    	self:onExit()
	    end
	end
	self:registerScriptHandler(onNodeEvent)


	CCCommonUtilsForLua:call("setButtonTitle", self.m_useBtn, getLang("105460"))
	CCCommonUtilsForLua:call("setButtonTitle", self.m_specialUseBtn, getLang("105460"))
	CCCommonUtilsForLua:call("setButtonTitle", self.m_goStudyBtn, getLang("118006"))
	CCCommonUtilsForLua:call("setButtonTitle", self.m_cancelBtn, getLang("108532"))

	self:setData(data)
end

function UseSkillPopUpCell:setData( data )
	self.data = data
	self.m_haloSprite:setVisible(false)
	self.m_lockSprite:setVisible(false)
	CCCommonUtilsForLua:call("setSpriteGray", self.m_iconSprite, false)
	self.m_nameLabel:setString("")
	self.m_desLabel:setString("")

	CCCommonUtilsForLua:call("setButtonTitle", self.m_useBtn, getLang("105460"))
	self.m_goStudyBtn:setVisible(false)
	self.m_goStudyBtn:setEnabled(true)
	self.m_useBtn:setVisible(false)
	self.m_useBtn:setEnabled(true)
	self.m_specialUseBtn:setVisible(false)
	self.m_specialUseBtn:setEnabled(true)
	self.m_cancelBtn:setVisible(false)
	self.m_cancelBtn:setEnabled(true)

	self.m_CDNode:setVisible(false)

	if self.father.curTag == 3 then
		-- 特殊处理
		MyPrint("tag 3 !!!")
		local skillInfo = DragonActiveSkillManager.getInstance():getDataById(self.data)
		if nil == skillInfo then
			return
		end

		local pic = CCCommonUtilsForLua:call("getPropById", self.data, "icon") .. ".png"
		MyPrint("pic .. ", pic)
	    local sf = CCLoadSprite:call("getSF", pic)
	    if sf == nil then
	        pic = "dragon_skill_1.png"
	    end

	    local frame = CCLoadSprite:call("loadResource", pic)
	    self.m_iconSprite:setDisplayFrame(frame)
	    if skillInfo:getIsUnLocked() == false then
	    	CCCommonUtilsForLua:call("setSpriteGray", self.m_iconSprite, true)
	    	self.m_goStudyBtn:setVisible(true)
	    else
	    	CCCommonUtilsForLua:call("setSpriteGray", self.m_iconSprite, false)
	    	self.m_useBtn:setVisible(true)
	    	if skillInfo:isInCD() then
	    		MyPrint("i am in cd !!!!!")
	    		self.m_CDNode:setVisible(true)
	    		self.m_useBtn:setEnabled(false)
	    		CCCommonUtilsForLua:call("setButtonTitle", self.m_useBtn, "")
	    	else

	    	end
	    end
	    self.m_nameLabel:setString(skillInfo:getName())
	    self.m_desLabel:setString(skillInfo:getDescriptionByLevel(skillInfo:getLevel()))
	    CCCommonUtilsForLua:call("setSpriteMaxSize", self.m_iconSprite, 120, true)
		return
	end


	MyPrint("self.data.id = ", self.data.id)
	MyPrint(type(self.data.id))

	

	local cdinfo = GeneralManager:call("getSkillCDInfoById", self.data.id)
	local generalInfo = GlobalData:call("getSelfGeneralInfo")


	self.m_nameLabel:setString(getLang(data.name))
	MyPrint("getLang(data.name) ", getLang(data.name))
	dump(data, "data")
	local dialog = data.description or ""
	local base = data.base or ""
	MyPrint("dialog base ", dialog, base)
	local t = math.tonumber(data.type)
	if t == 12 or t == 13 or t == 15 then
		self.m_desLabel:setString(getLang(dialog, base))
	elseif t == 14 then
		local ta = string.split(base, "|")
		if #ta == 2 then
			self.m_desLabel:setString(getLang(dialog, ta[1], ta[2]))
		end
	else
		self.m_desLabel:setString(getLang(dialog))
	end

	local iconstr = tostring(data.icon or "") .. ".png"
	local frame = CCLoadSprite:call("loadResource", iconstr)
	self.m_iconSprite:setDisplayFrame(frame)

	local gapTime = 0
	local haveStudy = false
	if generalInfo:call("checkHaveStudy", data.id, generalInfo:getProperty("curMapIdx")) then
		self.m_useBtn:setVisible(true)
		if cdinfo and cdinfo:getProperty("endTime") ~= 0 then
			gapTime = cdinfo:getProperty("endTime") - GlobalData:call("getWorldTime")
			self.m_useBtn:setEnabled(gapTime < 0)
		else
			if self.data.id == "602700" or self.data.id == "603100" then
				if cdinfo and cdinfo:getProperty("stat") == 1 then
					self.m_useBtn:setEnabled(false)
				else
					self.m_useBtn:setEnabled(true)
				end
			else
				self.m_useBtn:setEnabled(true)
			end
		end
		haveStudy = true
	else
		self.m_goStudyBtn:setVisible(true)
		CCCommonUtilsForLua:call("setSpriteGray", self.m_iconSprite, true)
		self.m_lockSprite:setVisible(true)
	end

	MyPrint("haveStudy ", haveStudy)
	local specialSkill = false
	if haveStudy then
		if self.data.id == "603100" then
			specialSkill = true
			if cdinfo and cdinfo:getProperty("stat") == 1 then
				specialSkill = false
				self.m_useBtn:setVisible(false)
				self.m_cancelBtn:setVisible(true)
			end
		elseif self.data.id == "612400" then
			MyPrint("haha it's 612400")
			specialSkill = true
		elseif self.data.id == "622700" then
			specialSkill = true
		end
	end

	if specialSkill then
		self.m_specialUseBtn:setVisible(true)
		self.m_useBtn:setVisible(false)
		MyPrint("usebtn not visible, spebtn visible")
	end

	self:onEnterFrame()
end

function UseSkillPopUpCell:onEnter(  )
	self:onEnterFrame()
	self.entry = tonumber(self:getScheduler():scheduleScriptFunc(function (  )
        self:onEnterFrame()
        -- self:setData(self.data)
    end, 1.0, false))

	local function onGetMsgUseSkillCmdSuccess( ref )
		self:successCallBack(ref)
	end
	local handler1 = self:registerHandler(onGetMsgUseSkillCmdSuccess)
	CCSafeNotificationCenter:call("registerScriptObserver", self, handler1, "msg_useskillcmd_success")

	local function onGetMsgUseSkillCmdFail( ref )
		self:failCallBack(ref)
	end
	local handler1 = self:registerHandler(onGetMsgUseSkillCmdFail)
	CCSafeNotificationCenter:call("registerScriptObserver",self, handler1, "msg_useskillcmd_fail")


	local function onGetCancelCmdBack( ref )
		self:onRetCancelSkill(ref)
	end
	local handler1 = self:registerHandler(onGetMsgUseSkillCmdFail)
	CCSafeNotificationCenter:call("registerScriptObserver",self, handler1, "msg_cancelskillcmd_back")

	local function onGetDragonSkillUseCmdBack( ref )
		self:onGetDragonSkillUseCmdBack(ref)
	end
	local handler1 = self:registerHandler(onGetDragonSkillUseCmdBack)
	CCSafeNotificationCenter:call("registerScriptObserver",self, handler1, "msg_dragonactiveskill_use_back")

	
end

function UseSkillPopUpCell:onExit(  )
	self:getScheduler():unscheduleScriptEntry(self.entry)
	CCSafeNotificationCenter:call("unregisterScriptObserver", self, "msg_useskillcmd_success")
	CCSafeNotificationCenter:call("unregisterScriptObserver", self, "msg_useskillcmd_fail")
	CCSafeNotificationCenter:call("unregisterScriptObserver", self, "msg_cancelskillcmd_back")
	CCSafeNotificationCenter:call("unregisterScriptObserver", self, "msg_dragonactiveskill_use_back")
end

function UseSkillPopUpCell:onEnterFrame(  )
	MyPrint("UseSkillPopUpCell:onEnterFrame ")
	local generalInfo = GlobalData:call("getSelfGeneralInfo")
	local cdinfo = GeneralManager:call("getSkillCDInfoById", self.data.id)
	self.m_CDNode:setVisible(false)
	self.m_tipsTxt:setString("")

	if self.father.curTag == 3 then
		
		local data = DragonActiveSkillManager.getInstance():getDataById(self.data)
		if nil == data then
			return
		end
		local now = GlobalData:call("getTimeStamp")
		if data:getIsUnLocked() == false then
			self.m_useBtn:setVisible(false)
			self.m_goStudyBtn:setVisible(true)
			self.m_CDNode:setVisible(false)
			return
		end
		if data:isActive() then
			local left = data:getActEndTime() - now
			self.m_tipsTxt:setString(CC_SECTOA(left))
			self.m_tipsTxt:setPositionX(self.m_nameLabel:getPositionX() + self.m_nameLabel:getContentSize().width + 10)
		else
			self.m_tipsTxt:setString("")
		end
		if data:isInCD() then
			self.m_useBtn:setEnabled(false)
			CCCommonUtilsForLua:call("setButtonTitle", self.m_useBtn, "")
			self.m_CDNode:setVisible(true)
			local left = data:getCDEndTime() - now 
			left = math.max(0, left)
			self.m_CDLabel:setString(CC_SECTOA(left))
			return
		end
		self.m_useBtn:setVisible(true)
		self.m_useBtn:setEnabled(true)
		CCCommonUtilsForLua:call("setButtonTitle", self.m_useBtn, getLang("105460"))
		return
	end

	if nil == generalInfo then
		return
	end

	local gapTime = 0
	local effectTime = 0
	local wTime = GlobalData:call("getWorldTime")
	if generalInfo:call("checkHaveStudy", self.data.id, generalInfo:getProperty("curMapIdx")) then
		if cdinfo and cdinfo:getProperty("endTime") ~= 0 then
			gapTime = cdinfo:getProperty("endTime") - wTime
			if cdinfo:getProperty("effectEndTime") ~= 0 then
				effectTime = cdinfo:getProperty("effectEndTime") - wTime
			end
			if self.data.id == "602700" and gapTime < 0 then
				cdinfo:setProperty("stat", 0)
				self.m_useBtn:setVisible(true)
			end
		end
		if effectTime > 0 then
			-- 130089=持续时间： {0}
			self.m_tipsTxt:setString(getLang("130089", format_time(effectTime)))
		end
		if gapTime > 0 then
			self.m_CDNode:setVisible(true)
			self.m_CDLabel:setString(format_time(gapTime))
			CCCommonUtilsForLua:call("setButtonTitle", self.m_useBtn, "")
		else
			self.m_useBtn:setEnabled(true)
			CCCommonUtilsForLua:call("setButtonTitle", self.m_useBtn, getLang("105460"))
		end
		-- 完全按照c＋＋代码搬过来的 但是看不懂啊
		if effectTime <= 0 and gapTime <= 0 then
			if (self.data.id == "602700" or self.data.id == "603100")
				and gapTime == 0
				and cdinfo
				and cdinfo:getProperty("stat") == 1
				then
				-- 130088=已激活
				self.m_tipsTxt:setString("130088")
			else
				local cdTime = math.tonumber(self.data.cd_time)
				-- #define SKILL_CD 415 //技能冷却时间
				local effect = math.min(CCCommonUtilsForLua:call("getEffectValueByNum", 415), 80)
				gapTime = cdTime * 60 * (1 - effect / 100)
				-- 105459=冷却时间：{0}
				-- self.m_tipsTxt:setString(getLang("105459", format_time(gapTime)))
			end
		end
	else
		-- 118005=你没有学会这个技能
		-- self.m_tipsTxt:setString("118005")
	end
	self.m_tipsTxt:setPositionX(self.m_nameLabel:getPositionX() + self.m_nameLabel:getContentSize().width + 10)
end

function UseSkillPopUpCell:checkSkillActivating( skillId )
	local generalInfo = GlobalData:call("getSelfGeneralInfo")
	if nil == generalInfo then
		return false
	end
	local skillActivating = false
	if generalInfo:call("checkHaveStudy", skillId, generalInfo:getProperty("curMapIdx")) then
		local cdinfo = GeneralManager:call("getSkillCDInfoById", skillId)
		if cdinfo and cdinfo:getProperty("endTime") < 1 and cdinfo:getProperty("effectEndTime") < 1 and cdinfo:getProperty("stat") == 1 then
			skillActivating = true
		end
	end
	return skillActivating
end

function UseSkillPopUpCell:skillCanUse(  )
	if self.data.skillId ~= "603100" and self.data.skillId ~= "612400" and self.data.skillId ~= "622700" then
		return true
	end

	local tipsMessage = self:checkSkillOpen()
	if tipsMessage ~= "" then
		YesNoDialog:call("show", tipsMessage)
		return false
	end

-- 	    //判断是否处于跨服状态
-- //    SERVER_BATTLE_FIELD,//远古战场服务器
-- //    SERVER_DRAGON_BATTLE //巨龙战役服务器
	if GlobalData:call("getPlayerInfo"):getProperty("crossFightSrcServerId") > 0
		and GlobalData:call("getPlayerInfo"):getProperty("crossFightSrcServerId") ~= GlobalData:call("getPlayerInfo"):getProperty("selfServerId")
		then
		if self.data.id == "603100" 
			and GlobalData:call("shared"):getProperty("serverType") ~= ServerType.SERVER_BATTLE_FIELD
			and GlobalData:call("shared"):getProperty("serverType") ~= ServerType.SERVER_DRAGON_BATTLE
			then
			-- //如果是决斗技能，非远古和巨龙服务器，可以使用决斗
			return true
		end
		YesNoDialog:call("show", getLang("150811"))
		return false
	end

	return true
end

function UseSkillPopUpCell:checkSkillOpen(  )
	local tipsMessage = ""
	local skillSwitchKey = ""
	if self.data.id == "603100" then
		skillSwitchKey = "45skill_combat"
	elseif self.data.id == "612400" then
		skillSwitchKey = "45skill_development"
	elseif self.data.id == "622700" then
		skillSwitchKey = "45skill_support"
	end
	if skillSwitchKey ~= "" then
		if CCCommonUtilsForLua:call("isFunOpenByKey", skillSwitchKey) == false then
			tipsMessage = getLang("150794")
		end
	end
	return tipsMessage
end

function UseSkillPopUpCell:onClickGoStudyBtn(  )
	if self.father.curTag == 3 then
		local skillInfo = DragonActiveSkillManager.getInstance():getDataById(self.data)
		if nil == skillInfo then
			return
		end
		local dragonInfo = skillInfo:getDragonInfo()
		if nil == dragonInfo then
			return
		end
		PopupViewController:call("removeAllPopupView")
		if CCCommonUtilsForLua:isFunOpenByKey("dragon_new_ui_switch") then
			local view = Drequire("game.NewDragon.NewDragon_V2.DragonListNewView"):create()			
			PopupViewController:call("addPopupInView", view)
			if nil ~= view then					
				local dragonView = view:openDragonViewByUuid(dragonInfo:call("getUuid"),dragonInfo:call("getBaseId"))
				if nil ~= dragonView then
					dragonView:OnClicktalent()
				end
			end
		else
			local view = myRequire("game.NewDragon.DragonCave_New"):create({uuid = dragonInfo:call("getUuid")})
			if nil ~= view then
				PopupViewController:call("addPopupInView", view)
				view:OnClicktalent()
			end
		end		
		return
	end



	local generalInfo = GlobalData:call("getSelfGeneralInfo")
	if nil == generalInfo then
		return
	end
	local data = self.data
	local from = data.source or ""
	PopupViewController:call("removeAllPopupView")
	if from == "1" or from == "" then
		local isLua = CCCommonUtilsForLua:call("isTestPlatformAndServer", "general_skill_list_view")
		if isLua then
			local t = {}
			t.abilityId = generalInfo:call("getAbilityBySkillId", data.id, generalInfo:getProperty("curMapIdx"))
			t.skillId = data.id
			onFireEvent("open_GeneralSkillListPopUpView", t)
		else
			-- openPopViewInLua
			local dic = CCDictionary:create()
			dic:setObject(CCString:create("GeneralSkillListPopUpView"), "name")
			dic:setObject(CCString:create(generalInfo:call("getAbilityBySkillId", data.id, generalInfo:getProperty("curMapIdx"))), "abilityId")
			dic:setObject(CCString:create(data.id), "skillId")
			LuaController:call("openPopViewInLua", dic)
		end
	elseif from == "2" then
		-- local bId = FunBuildController:call("getMaxLvBuildByType", 403000)
		-- PopupViewController:call("addPopupInView", )
		local dict = CCDictionary:create() 
  	    dict:setObject(CCString:create("ScienceListView"), "name")
   	    LuaController:call("openPopViewInLua", dict)
	end
end

function UseSkillPopUpCell:onClickUseBtn(  )
	MyPrint("UseSkillPopUpCell:onClickUseBtn")

	if self.father.curTag == 3 then
		DragonActiveSkillManager.getInstance():startUseSkill(self.data)
		self.m_useBtn:setEnabled(false)
		return
	end


	local generalInfo = GlobalData:call("getSelfGeneralInfo")
	if nil == generalInfo then
		return
	end

	local maxStan = GlobalData:call("shared"):getProperty("MaxStamina")

	if self.data.id == "622300" 
		and (WorldController:call("getInstance"):getProperty("currentStamine") + 30) > maxStan
		then
		CCCommonUtilsForLua:call("flyHint", "", "", getLang("168034"))
		return
	end

	if self:skillCanUse() == false then
		return
	end

	if self.data.id == "603100" then
		if self:checkSkillActivating("603100") then
			YesNoDialog:call("show", getLang("168036"), cc.CallFunc:create(function (  )
				self:sendCancelSkill()
			end))
			return
		end
		if self:checkSkillActivating("602700") then
			YesNoDialog:call("show", getLang("150760"))
			return
		end
	elseif self.data.id == "602700" then
		if self:checkSkillActivating("603100") then
			YesNoDialog:call("show", getLang("150760"))
			return
		end
	elseif self.data.id == "622700" then
		if WorldController:call("getInstance"):getProperty("currentStamine") < 5 then
			YesNoDialog:call("show", getLang("152412"))
			return
		end
	elseif self.data.id == "622900" then -- 激活龙友好度回满技能
		if CCCommonUtilsForLua:call("isFunOpenByKey", "dragon_science_skill") == false then
			YesNoDialog:call("show", getLang("164662"))
			return
		else
			local info = DragonController:call("getActiveDragonInfo")
			if nil == info then
				YesNoDialog:call("show", getLang("164641"))
				return
			end
			if info:call("getInMarch") then
				YesNoDialog:call("show", getLang("164642"))
				return
			end
			if info:call("getIntimacy") > info:call("getIntimacyTopLimit") then
				YesNoDialog:call("show", getLang("164643"))
				return
			end
			local des = getLang("164640", getLang(info:call("getName")), info:call("getNickName"), tostring(info:call("getIntimacy")))
			
			YesNoDialog:call("showYesNoFun", des, cc.CallFunc:create(function (  )
				self:sendUseSkillCommand()
			end), getLang("confirm"), nil, getLang("cancel_btn_label"))
			return
		end
	end
	-- 判断城市增益中有没有同组增益正在使用
	local actNumber = math.tonumber(self.data.para1)
	local group = math.tonumber(CCCommonUtilsForLua:call("getPropById", self.data.para1, "group"))
	local findSid = GlobalData:call("getActiveStatusByGroup", actNumber)
	local curStatusGid = 0
	if findSid > 0 then
		local findGroup = CCCommonUtilsForLua:call("getPropById", tostring(findSid), "group")
		curStatusGid = math.tonumber(findGroup)
	end
	if curStatusGid > 0 then
		if group >= curStatusGid then
			-- 可以覆盖//领主大人，此状态不可叠加，若使用该技能，之前的状态将被覆盖！
			YesNoDialog:call("show", getLang("101454"), cc.CallFunc:create(function (  )
				self:sendUseSkillCommand()
			end))
		else
			YesNoDialog:call("showYesDialog", getLang("101433"))
		end
	else
		self:sendUseSkillCommand()
	end

end

function UseSkillPopUpCell:onClickSpecialUseBtn(  )
	-- body
	MyPrint("UseSkillPopUpCell:onClickSpecialUseBtn")
	local view = UseSkillViewItemView.create( self.data, self )
	PopupViewController:call("addPopupView", view)
end

function UseSkillPopUpCell:onClickCancelBtn(  )
	self:sendCancelSkill()
	self.m_cancelBtn:setEnabled(false)
end

function UseSkillPopUpCell:sendCancelSkill(  )
	local generalInfo = GlobalData:call("getSelfGeneralInfo")
	if nil == generalInfo then
		return
	end
	if self.data.id ~= "603100" then
		return
	end
	POST_CMD_LOCK = true
	local cmd = CancelSkillCommand.new(self.data.id)
	cmd:send()
	self.m_cancelBtn:setEnabled(false)
end

function UseSkillPopUpCell:onRetCancelSkill( ref )
	if nil == ref then
		return
	end
	local skillId = ref:getCString()
	if skillId ~= self.data.id then
		return
	end
	POST_CMD_LOCK = false
	self:setData(self.data)
end

function UseSkillPopUpCell:onGetDragonSkillUseCmdBack( ref )
	-- body
	if self.father.curTag ~= 3 then
		return
	end
	MyPrint("UseSkillPopUpCell:onGetDragonSkillUseCmdBack")
	if nil == ref then
		return
	end
	local skillId = ref:getCString()
	MyPrint("skillId self.data", skillId, self.data)
	if skillId ~= self.data then
		return
	end
	self:setData(self.data)
end

function UseSkillPopUpCell:sendUseSkillCommand(  )
	local generalInfo = GlobalData:call("getSelfGeneralInfo")
	if nil == generalInfo then
		return
	end

	local t = math.tonumber(self.data.type)
	local cdinfo = GeneralManager:call("getSkillCDInfoById", skillId)
	if t == 11 and cdinfo and cdinfo:getProperty("stat") ~= 0 then
		YesNoDialog:call("showYesDialog", getLang("105465"))
		return
	end

	POST_CMD_LOCK = true

	local cmd = UseSkillCommand.new(self.data.id)
	if self.m_skillItemId and self.m_skillItemId ~= 0 and self.m_skillItemId ~= "" then
		local tinfo = ToolController:call("getToolInfoForLua", tonumber(self.m_skillItemId))
		if tinfo and tinfo:call("getCNT") > 0 then
			cmd:putParam("useItem", CCString:create(tinfo:getProperty("uuid")))
		end
	end
	cmd:send()
	self.m_useBtn:setEnabled(false)
end

function UseSkillPopUpCell:failCallBack( ref )
	if nil == ref then
		return
	end
	local id = ref:valueForKey("cacheSkillId"):getCString()
	if id ~= self.data.id then
		return
	end
	POST_CMD_LOCK = false
	self:setData(self.data)
end

function UseSkillPopUpCell:successCallBack( ref )
	MyPrint("UseSkillPopUpCell:successCallBack ", ref)
	if nil == ref then
		return
	end

	local id = ref:valueForKey("cacheSkillId"):getCString()
	MyPrint("id ", id)
	if id ~= self.data.id then
		return
	end
	MyPrint("self.data.id ", self.data.id)
	POST_CMD_LOCK = false
	local skillType = math.tonumber(self.data.type)
	local tip = ""
	MyPrint("skillType ", skillType)
	if skillType == 10 then
		SceneController:call("gotoScene", 11)
		return
	elseif skillType == 11 then
		-- 118002=获得了救援效果，当你的部队下一次在城堡外发生战斗时优先产生伤兵。
		CCCommonUtilsForLua:call("flyText", getLang("118002"))
	elseif skillType == 21 then
		-- 150812=技能已激活，下次攻击敌方城堡的队伍将会与对方决斗。被攻击方援助无效，双方损失的兵将直接死亡。
		CCCommonUtilsForLua:call("flyText", getLang("150812"))
	elseif skillType == 12 then
		local para1 = self.data.para1 or ""
		local param1 = math.tonumber(para1)
		local outPutSec = param1 * 60 * 60
		local harvestInfo = ""
		harvestInfo = tostring(outPutSec)
		harvestInfo = harvestInfo .. "|"
		harvestInfo = harvestInfo .. "2350"
		harvestInfo = harvestInfo .. "|"
		harvestInfo = harvestInfo .. "70"
		GlobalData:call("shared"):setProperty("m_harvestInfo", harvestInfo)

		local currentSceneId = SceneController:call("getCurrentSceneId")
		if currentSceneId ~= SCENE_ID_MAIN then
			local world = WorldMapView:call("instance")
			if world then
				world:call("leaveWorld")
			else 
				SceneController:call("gotoScene", SCENE_ID_MAIN)
			end
		else
			CCSafeNotificationCenter:call("postNotification", "msg_change_scence_and_show_harvest")
		end

		tip = getLang("118001")
	elseif skillType == 13 then
	elseif skillType == 14 then
		CCCommonUtilsForLua:call("flyText", getLang("118003"))
	elseif skillType == 15 then
		local fortInfo = ""
		if ref:objectForKey("trap") then
			local trap = ref:objectForKey("trap")
			if trap and trap:objectForKey("id") and trap:objectForKey("free") then
				local str = trap:valueForKey("free"):getCString()
				if str ~= "" then
					fortInfo = trap:valueForKey("id"):getCString() .. "|" .. trap:valueForKey("free"):getCString()
				end
			end
		end
		GlobalData:call("shared"):setProperty("m_skillFortInfo", fortInfo)
		local currentSceneId = SceneController:call("getCurrentSceneId")
		if currentSceneId ~= SCENE_ID_MAIN then
			local world = WorldMapView:call("instance")
			if world then
				world:call("leaveWorld")
			else
				SceneController:call("gotoScene", SCENE_ID_MAIN)
			end
		else
			CCSafeNotificationCenter:call("postNotification", "msg_show_fort_skill_effect")
		end

		if ref:objectForKey("trap") then
			local trap = ref:objectForKey("trap")
			if trap and trap:objectForKey("id") and trap:objectForKey("free") then
				local str = trap:valueForKey("free"):getCString()
				if str ~= "" then
					local getCount = trap:valueForKey("free"):intValue()
					local addPower = 0
					local fortInfo = GlobalData:call("getArmyInfoById", trap:valueForKey("id"):getCString())
					if fortInfo then
						addPower = getCount * fortInfo:getProperty("power")
						addPower = math.max(addPower, 0)
						GlobalData:call("getPlayerInfo"):setProperty("fortPower", GlobalData:call("getPlayerInfo"):getProperty("fortPower") + addPower)
					end
					GlobalData:call("getPlayerInfo"):setProperty("addPower", addPower)
					CCSafeNotificationCenter:call("postNotification", "msg_collect_soldier_add_power")
				end
			end
		end
	elseif skillType == 18 or skillType == 19 then
		ToolController:call("retUseTool", ref)
	elseif skillType == 20 then
		if ref:objectForKey("itemEffectObj") then
			local effectObj = ref:objectForKey("itemEffectObj")
			if effectObj and effectObj:objectForKey("stamina") then
				CCSafeNotificationCenter:call("postNotification", "msg_stamine_add_eff")
				WorldController:call("getInstance"):setProperty("currentStamine", effectObj:valueForKey("stamina"):intValue())
				WorldController:call("getInstance"):setProperty("lastStamineTime", effectObj:valueForKey("lastStaminaTime"):doubleValue())
				CCSafeNotificationCenter:call("postNotification", "msg_currentStamine")
			end
		end
	elseif skillType == 23 then
		if ref and ref:objectForKey("reward") then
			local arr = ref:objectForKey("reward")
			if nil ~= arr then
				PortActController:call("flyReward", arr, true)
				local rwdInfo = RewardController:call("retReward", arr)
				CCCommonUtilsForLua:call("flyHint", "", "", rwdInfo)
			end
		end
		if ref:objectForKey("stamina") then
			CCSafeNotificationCenter:call("postNotification", "msg_stamine_add_eff")
			local dicTemp = ref:objectForKey("stamina")
			WorldController:call("getInstance"):setProperty("currentStamine", dicTemp:valueForKey("stamina"):intValue())
			WorldController:call("getInstance"):setProperty("lastStamineTime", dicTemp:valueForKey("lastStaminaTime"):doubleValue())
			CCSafeNotificationCenter:call("postNotification", "msg_currentStamine")
		end
	elseif skillType == 27 then --更新其他技能CD时间
		--领主技能CD更新 
		if ref:objectForKey("userSkArr") then
			local list = ref:objectForKey("userSkArr")
			GeneralManager:call("updateSkillData",list)
		end

		--英雄技能CD更新	
		if ref:objectForKey("newGenSkArr") then
			local list = ref:objectForKey("newGenSkArr")
			local data = arrayToLuaTable(list)
			local refreshTbl = {}
			for _,v in pairs(data or {}) do
				local heroId = v.ownerId
				if nil == refreshTbl[heroId] then
					refreshTbl[heroId] = {}
				end				
				local skillInfo = {skillId = v.skillId, endTime = v.endTime, state = v.state, actTime = v.actTime}
				table.insert( refreshTbl[heroId], skillInfo )				
			end
			for k,v in pairs(refreshTbl) do
				HeroManager.refreshSkillInfo(k, {skillInfo=v})
			end
		end
	elseif skillType == 28 then --年兽次数增加
		if ref:objectForKey("remainAttackTime") then
			local time = ref:valueForKey("remainAttackTime"):intValue()
			local lordInfo = GlobalData:call("shared"):getProperty("lordInfo")
			if lordInfo then
				lordInfo:setProperty("remainAttackTime",time)
			end
		end	
	else
	end

	if tip ~= "" then
		CCCommonUtilsForLua:call("flyHint", "", "", getLang("118001"))
	end
	if skillType ~= 11 and skillType ~= 14 and skillType ~= 21 and skillType ~= 27 then
		PopupViewController:call("removeAllPopupView")
	else
		self:setData(self.data)
	end

end

function UseSkillPopUpCell:addResourceFunction( useItem )
	MyPrint("UseSkillPopUpCell:addResourceFunction", useItem)
	if self:skillCanUse() == false then
		return
	end

	local resourceType = 4
	if not useItem then
		local randomNum = math.random(0, 9999)
		resourceType = randomNum % 4
	end
	PopupViewController:call("forceClearAll", true)
	WorldController:call("getInstance"):setProperty("openAddResourceType", resourceType)
	local index = WorldController:call("getIndexByPoint", WorldController:call("getInstance"):getProperty("selfPoint"))
	-- if SceneController:call("getInstance"):getProperty("currentSceneId") == SCENE_ID_WORLD then
	if SceneController:call("getCurrentSceneId") == SCENE_ID_WORLD then
		WorldMapView:call("instance"):call("gotoTilePoint", WorldController:call("getInstance"):getProperty("selfPoint"))
	else
		SceneController:call("gotoScene", SCENE_ID_WORLD, false, true, index)
	end
end


function UseSkillViewItemView:ctor( data, father )
	self.data = data
	self.father = father
end

function UseSkillViewItemView.create( data, father )
	local ret = UseSkillViewItemView.new(data, father)
	if ret:initSelf() ~= true then
		ret = nil 
	end
	return ret
end

function UseSkillViewItemView:initSelf(  )
	self:init(true, 0)
	self:setHDPanelFlag(true)

	local winsize = cc.Director:getInstance():getIFWinSize()
	self:setContentSize(winsize)
	local proxy = cc.CCBProxy:create()
    local ccbiUrl = "UseSkillViewCCB_ttt.ccbi"
	local node = CCBReaderLoad(ccbiUrl, proxy, self)
	self:addChild(node)

	self.touchLayer = cc.Layer:create()
	self:addChild(self.touchLayer)
	self.startTouchPt = cc.p(0, 0)
	local function touchHandle( eventType, x, y )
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

	local function onNodeEvent( event )
		if event == "enter" then
			self:onEnter()
	    elseif event == "exit" then
	    	self:onExit()
	    end
	end
	self:registerScriptHandler(onNodeEvent)

	local cdinfo = GeneralManager:call("getSkillCDInfoById", self.data.id)
	local generalInfo = GlobalData:call("getSelfGeneralInfo")

	local data = self.data
	self.m_skillName:setString(getLang(data.name))
	local dialog = data.description or ""
	local base = data.base or ""
	local t = math.tonumber(data.type)
	if t == 12 or t == 13 or t == 15 then
		self.m_descTxt:setString(getLang(dialog, base))
	elseif t == 14 then
		local ta = string.split(base, "|")
		if #ta == 2 then
			self.m_descTxt:setString(getLang(dialog, ta[1], ta[2]))
		end
	else
		self.m_descTxt:setString(getLang(dialog))
	end

	local iconstr = tostring(data.icon or "") .. ".png"
	local head = CCLoadSprite:call("createSprite", iconstr)
	self.m_head:addChild(head)

	CCCommonUtilsForLua:call("setButtonTitle", self.m_useBtn1, getLang("150765"))
	CCCommonUtilsForLua:call("setButtonTitle", self.m_useBtn2, getLang("150766"))
	self.m_skillEffectNode1:setVisible(false)
	self.m_skillEffectNode2:setVisible(false)

	if self.data.id == "612400" then
		CCCommonUtilsForLua:call("setButtonTitle", self.m_useBtn1, "")
		CCCommonUtilsForLua:call("setButtonTitle", self.m_useBtn2, "")

		self.m_skillEffectNode1:setVisible(true)
		self.m_skillEffectNode2:setVisible(true)

		self.m_skillUse1:setString(getLang("150765"))
		self.m_skillUse2:setString(getLang("150766"))
	end

	return true
end

function UseSkillViewItemView:onTouchBegan( x, y )
	self.startTouchPt = cc.p(x, y)
	if isTouchInside(self.m_clickArea, x, y) == false then
		return true
	end
	return false
end

function UseSkillViewItemView:onTouchEnded( x, y )
	if isTouchInside(self.m_clickArea, x, y) then
		return
	end

	self:call("closeSelf")
end

function UseSkillViewItemView:onEnter(  )
	-- body
end

function UseSkillViewItemView:onExit(  )
	-- body
end

function UseSkillViewItemView:onUseClick1(  )
	if self.data.id == "612400" then
		self.father:addResourceFunction(false)
	else
		self.father.m_skillItemId = ""
		self.father:onClickUseBtn()
	end
end

function UseSkillViewItemView:onUseClick2(  )
	if self.data.id == "612400" then
		self.father:addResourceFunction(true)
	else
		self.father.m_skillItemId = self.data.item or ""
		self.father:onClickUseBtn()
	end
end


function UseSkillTagCell:ctor( tag, father )
	self.tag = tag
	self.father = father
end

function UseSkillTagCell.create( tag, father )
	local ret = UseSkillTagCell.new(tag, father)
	if ret:initSelf() ~= true then
		ret = nil
	end
	return ret
end

function UseSkillTagCell:initSelf(  )
	
	local proxy = cc.CCBProxy:create()
    local ccbiUrl = "UseCKFSkillView_NewToggleCell.ccbi"
	local node = CCBReaderLoad(ccbiUrl, proxy, self)
	self:addChild(node)

	self.touchLayer = cc.Layer:create()
	self:addChild(self.touchLayer)
	self.startTouchPt = cc.p(0, 0)
	local function touchHandle( eventType, x, y )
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

	local function onNodeEvent( event )
		if event == "enter" then
			self:onEnter()
	    elseif event == "exit" then
	    	self:onExit()
	    end
	end
	self:registerScriptHandler(onNodeEvent)

	self:setData(self.tag)

	return true
end


function UseSkillTagCell:setData( tag )
	self.tag = tag
	self.m_activeNode:setVisible(false)
	self.m_unActiveNode:setVisible(false)
	if nil == tagName[tag] then
		return
	end
	self.m_label1:setString(getLang(tagName[tag]))
	self.m_label2:setString(getLang(tagName[tag]))

	if self.father.curTag == tag then
		self.m_activeNode:setVisible(true)
	else
		self.m_unActiveNode:setVisible(true)
	end
end


function UseSkillTagCell:onEnter(  )
	-- body
	local function onGetTagCellTouched( ref )
		self:onGetTagCellTouched(ref)
	end
	local handler1 = self:registerHandler(onGetTagCellTouched)
	CCSafeNotificationCenter:call("registerScriptObserver",self, handler1, "msg_skill_tag_touched")

end

function UseSkillTagCell:onExit(  )
	-- bod
	CCSafeNotificationCenter:call("unregisterScriptObserver", self, "msg_skill_tag_touched")
end

function UseSkillTagCell:onTouchBegan( x,  y )
	if POST_CMD_LOCK then
		return false
	end
	self.startTouchPt = cc.p(x, y)
	if isTouchInside(self.m_mainNode, x, y) then
		return true
	end
	return false
end

function UseSkillTagCell:onTouchEnded( x, y )
	if POST_CMD_LOCK then
		return false
	end
	local dis = 10
	if CCCommonUtilsForLua:call("isIosAndroidPad") then
		dis = 20
	end
	if cc.pGetDistance(self.startTouchPt, cc.p(x, y)) > dis then
		return
	end
	if self.tag == self.father.curTag then
		return
	end
	self.father:onTagTouched(self.tag)
	CCSafeNotificationCenter:call("postNotification", "msg_skill_tag_touched")
end

function UseSkillTagCell:onGetTagCellTouched( ref )
	self:setData(self.tag)
end









return UseSkillPopUpView









