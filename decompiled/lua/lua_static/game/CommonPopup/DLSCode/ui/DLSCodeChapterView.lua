local knightIds = {}
local classOpenVec = {}
local KnightListGuideKey = ""
local KNIGHT_LIST_VIEW_UP = "knight.list.view.up"

local DLSCodeChapterView = class("DLSCodeChapterView",
	function()
		return PopupBaseView:create() 
	end
)
DLSCodeChapterView.__index = DLSCodeChapterView
local control = NCPetController:getInstance()

local DLSCodeChapterCell = class("DLSCodeChapterCell",
	function()
		return cc.Layer:create() 
	end
)
DLSCodeChapterCell.__index = DLSCodeChapterCell

local DLSCodeChapterItem = class("DLSCodeChapterItem",
	function()
		return cc.Layer:create() 
	end
)
DLSCodeChapterItem.__index = DLSCodeChapterItem

local knightView
local knightViewOpen = false
local showDescFunc

function DLSCodeChapterView:create(data)
	knightView = DLSCodeChapterView.new()
	if knightView:initView(data) then return knightView end
end

function DLSCodeChapterView.getView()
	if knightViewOpen then return knightView end
end

function DLSCodeChapterView:initView(data)
	if (self:init(true, 0)) then
		self:setIsHDPanel(true)
		self.m_data = data

		local ccbUri = "DLSCodeChapter.ccbi"
		local proxy = cc.CCBProxy:create()
		local node = CCBReaderLoad(ccbUri, proxy, self)

		local function onNodeEvent(event)
			Dprint("@@ DLSCodeChapterView", event)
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

		self.m_canRefresh = true
		self.m_waitInterface = nil
		self.m_aniFinished = true
		self.m_wordsId = ""
		self.m_isSkip = cc.UserDefault:getInstance():getBoolForKey("dls_skip_ani", false)
		self.m_skipLab:setString(getLang("176871"))
		self.m_skipSelect:setVisible(self.m_isSkip)
		self.m_unLockWordTouch = true --解锁语句点击操作
         
		self.m_pSpriteButtonRed:setVisible(false)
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
		
		self.curPageIdx = 1
		self.prePageIdx = self.curPageIdx
		self.m_pageArr = {}
		--0未解锁 1已解锁 2可解锁
		if self.m_data.state == 2 then
			local config = DLSCodeController:getInstance():getConfigModel():initDragonSpellPage()
			for key, v in pairs(config) do
				local data = {
					configId = v.id,
                    index = tonumber(v.index),
					unLock = tonumber(v.index)  == 1  and 2 or 0
				}
				table.insert(self.m_pageArr,data)
			end
            
			table.sort(self.m_pageArr,function(a,b)
				return tonumber(a.index)  < tonumber(b.index)
			end)
			
			self:refreshScrollView()
		else
			
			DLSCodeController:getInstance():getCmdManager():reqBookInfo(self.m_data.data.uuid)
		end
		CCCommonUtilsForLua:setButtonTitle(self.m_unLockBtn, getLang("52660805"))

		self.m_titleTxt:setString(getLang("52660801"))
		self:showSpine()
		self.m_powerNode:setVisible(false)
		return true
	end
	
	return false
end

function DLSCodeChapterView:onCreateBook(ref)
	local tbl = dictToLuaTable(ref)
	
	self.m_pageArr = ref.pageArr
	--self:showSpine()
	self:refreshScrollView()
end
-- 跳过动画
function DLSCodeChapterView:onSkipClick()
	self.m_skipSelect:setVisible(not self.m_skipSelect:isVisible())
	local select =  self.m_skipSelect:isVisible()
	cc.UserDefault:getInstance():setBoolForKey("dls_skip_ani", select)
end

function DLSCodeChapterView:onGetPageData(ref)
	local tbl = dictToLuaTable(ref)
	
	self.m_pageArr = ref.pageArr
	
	self:refreshScrollView()
end

function DLSCodeChapterView:onAddExpBack(ref)
	local tbl = dictToLuaTable(ref)
	
	self.m_pageArr = ref.pageArr
	self.m_canRefresh = false
	self:refreshScrollView()
	self.m_canRefresh = true
	--self.m_tableView:setTouchEnabled(false)
	self:setCanTouch(false)
	self.m_unLockBtn:setEnabled(false)
	self.ballNode:setScrollViewTouch(false)
end

function DLSCodeChapterView:onActionCallBack(ref)
	if not self:checkFinished() then
		self.m_unLockBtn:setEnabled(true)
	end
    self:setCanTouch(true)
	self.ballNode:setScrollViewTouch(true)
	--self.m_tableView:setTouchEnabled(true)
end

function DLSCodeChapterView:onUnlockPage(ref)
	local tbl = dictToLuaTable(ref)
	self:unLockAni()
	self.m_pageArr = ref.pageArr
	
	self.m_data = DLSCodeController:getInstance():getModel():getBookByUuid(ref.uuid)
	self.m_data.state = tonumber(self.m_pageArr[self.curPageIdx].unLock)
	self:refreshScrollView()
end
-- 解锁动画
function DLSCodeChapterView:unLockAni()
	--if tonumber(self.m_data.state) == 2 then
		if self.m_unLockSpine then
			self.m_unLockSpine:setAnimation(0, "animation", false)
			self.m_unLockSpineNode:setVisible(true)
			self:setCanTouch(false)
		end
	--end
end

-- 翻页
function DLSCodeChapterView:changePage( be_plus )
	if not self:canTouch() then
		return
	end
	if be_plus == true then
		if self.curPageIdx >= #self.m_pageArr then 
			return
		end
		self.prePageIdx = self.curPageIdx
		self.curPageIdx = self.curPageIdx + 1
	else
		if self.curPageIdx <= 1 then
		 	return 
		end
		self.prePageIdx = self.curPageIdx
		self.curPageIdx = self.curPageIdx - 1
	end

	self:refreshView()
end

function DLSCodeChapterView:refreshPageView(  )
	if self.prePageIdx ~= self.curPageIdx then
		local dis = -640
		if self.curPageIdx < self.prePageIdx then
			dis = 640
		end
		local posy = self.m_listNode:getPositionY()
		local move1 = cc.MoveTo:create(0.1, cc.p(dis, posy))

		local fun1 = function (  )
			self.m_listNode:setPositionX(-dis)
			self:refreshScrollView()
		end
		local callFun1 = cc.CallFunc:create(fun1)
		local move2 = cc.MoveTo:create(0.1, cc.p(0, posy))

		local fun2 = function (  )
			self.m_listNode:setPositionX(0)
			self.prePageIdx = self.curPageIdx
		end
		local callFun2 = cc.CallFunc:create(fun2)

		self.m_listNode:stopAllActions()
		self.m_listNode:runAction(cc.Sequence:create(move1, callFun1, move2, callFun2))
	else
		self.m_listNode:stopAllActions()
		self.m_listNode:setPositionX(0)
		self:refreshScrollView()
	end
end

function DLSCodeChapterView:setCanTouch(touch)
	self.m_aniFinished = touch
end
-- 是否可点击
function DLSCodeChapterView:canTouch()
	return self.m_aniFinished
end

function DLSCodeChapterView:onRightBtnClick()
	if not self:canTouch() then
		return
	end
	if self.curPageIdx < #self.m_pageArr then 
		self.prePageIdx = self.curPageIdx
        self.curPageIdx = self.curPageIdx + 1
		
        self:refreshView()
		SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)

    end
end

function DLSCodeChapterView:onLeftBtnClick()
	if not self:canTouch() then
		return
	end
    if self.curPageIdx > 1 then 
		self.prePageIdx = self.curPageIdx
        self.curPageIdx = self.curPageIdx - 1
		
        self:refreshView()
		SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    end
end


function DLSCodeChapterView:refreshView()
	self.m_rightBtn:setVisible(true)
	self.m_leftBtn:setVisible(true)
	self.m_rightBg:setVisible(true)
	self.m_leftBg:setVisible(true)
	--self.m_selectItemId = ""
	--self.m_selectItemNum = 0
	self:refreshPageView()
	if self.curPageIdx >= #self.m_pageArr then
		self.m_rightBtn:setVisible(false)
		self.m_rightBg:setVisible(false)
	elseif self.curPageIdx <= 1 then
		self.m_leftBtn:setVisible(false)
		self.m_leftBg:setVisible(false)
	end
end

function DLSCodeChapterView:updateArrow()
	self.m_chapterLab:setString(self.curPageIdx.."/"..(#self.m_pageArr))
     
	local num  = DLSCodeController:getInstance():getRedChapter()
	if num ~= 0 and self.curPageIdx >= num then 
		DLSCodeController:getInstance():setRedccud()
	end 
	
	self.m_pSpriteButtonRed:setVisible(DLSCodeController:getInstance():isViewRed())
end

function DLSCodeChapterView:refreshScrollView(  )
	self:refreshPage(self.curPageIdx)
end

function DLSCodeChapterView:refreshPage(page)
	local data = self.m_pageArr[page]
	self.m_pageData = data
	if not self.ballNode then
		local skillBall = DLSCodeChapterCell:create()
		self.m_listNode:addChild(skillBall)
		skillBall:setPosition(self.m_listNode:getContentSize().width/2,-130)
		self.ballNode = skillBall
	end

	if self.m_pageData.uuid then 
		local itemStr = cc.UserDefault:getInstance():getStringForKey(self.m_pageData.uuid.."_dlscode_itemId", "")
		local itemArr = string.split(itemStr,"|")
		self.m_selectItemId = itemArr[1]
		self.m_selectItemNum = #itemArr > 1 and tonumber(itemArr[2]) or 0
	else 
		self.m_selectItemId = ""
		self.m_selectItemNum = 0
	end 

	-- 升级经验 需要播放特效 不能直接刷
	if self.m_canRefresh then
		self.ballNode:setData(data)
	end
	self:refreshTool(data)
	self:changeConsume()
	self:updateArrow()
	local show = tonumber(data.unLock) ~= 0
	self.m_unLockBtn:setVisible(show)
	self.m_progressBg:setVisible(tonumber(data.unLock) == 1)
	self.m_progressLab:setVisible(tonumber(data.unLock)== 1)
	self.m_attributeBtn:setVisible(tonumber(data.unLock)== 1)
	self.m_progressDesLab:setVisible(tonumber(data.unLock)== 1)
	self.m_skipNode:setVisible(tonumber(data.unLock)== 1)
	self.m_pSpriteMax:setVisible(false)
	if not string.isNilOrEmpty(data.perStr) then
		self.m_progressDesLab:setString(getLang("52660809"))
		local num = tonumber(data.perStr) or 0
		local per = string.format(":%.2f%%", tonumber(data.perStr))
		self.m_progressLab:setString(per)
		LogController:sendBiEvent("BI_DLSCODE_PER", {per = data.perStr, page = page,uid = PlayerInfoController:getUid()})

	     if num >= 100 then
	    	self.m_pSpriteMax:setVisible(true)
			self.m_progressLab:setVisible(false)
	     end
	end
	
	
	
	local btnName = tonumber(data.unLock) == 1 and getLang("52660816") or getLang("52660805")
	CCCommonUtilsForLua:setButtonTitle(self.m_unLockBtn, btnName)
	self.m_attributeBtn:setPositionX(self.m_progressLab:getPositionX() + self.m_progressLab:getContentSize().width + 20)
	--self.m_unLockSpineNode:setVisible(tonumber(data.unLock) == 2)
	self.m_unLockBtn:setEnabled(true)
	if tonumber(data.unLock) == 1 and  self:checkFinished() then
		self.m_unLockBtn:setEnabled(false)
	end
    
	
	


	local showConsume = false
	if tonumber(data.unLock) == 1 and self.m_selectItemId ~= "" then
		showConsume = true
	end
	self.m_consumeNode:setVisible(showConsume)

	--战斗力
	local power = DLSCodeController:getInstance():getOneDSLPower(self.m_pageArr)
	self.m_powerLabel:setString(CC_CMDITOA(power))
    self.m_powerNode:setVisible(power > 0)
    self.m_nodePower:setPositionX(0 - (53+self.m_powerLabel:getContentSize().width)/2)
end

function DLSCodeChapterView:checkFinished()
	local isFinished = true
	for key, v in pairs(self.m_pageData.wordsArr) do
		if v.isMaxInt == nil or tonumber(v.isMaxInt) == 0 then
			LogController:sendBiEvent("BI_DLSCODE_ISMAX", {isMax = v.isMaxInt, page = self.curPageIdx,uid = PlayerInfoController:getUid()})
			isFinished = false
			break
		end
	end
	return isFinished
end

function DLSCodeChapterView:refreshTool(data)
	self.m_optionNode:setVisible(true)
	self.m_fixedConsumption:setPositionX(184)
	local state = tonumber(data.unLock)
	if state == 0 then
		self.m_toolNode:setVisible(false)
	elseif state == 1 then
		self.m_toolNode:setVisible(true)
	elseif state == 2 then
		self.m_toolNode:setVisible(true)
		self.m_optionNode:setVisible(false)
		self.m_fixedConsumption:setPositionX(320)
	end
	local config = DLSCodeController:getInstance():getConfigModel():getDragonSpellPageById(data.configId)
	local items = state == 2 and config.unlock_items or config.necessary_items
	local config_arr = string.split(items,";")
	if #config_arr > 1 then
		local info = ToolController:call("getToolInfoByIdForLua",atoi(config_arr[1]))
		local count = info:call("getCNT")
		local picStr = CCCommonUtilsForLua:call("getIcon", tostring(config_arr[1]))
		--self.m_toolIcon:setSpriteFrame(CCLoadSprite:call("loadResource", picStr))
		--self.m_toolIcon:setScale(0.5)
		self.m_countLab:setString(CC_ITOA_2K(count).."/"..CC_CMDITOA(config_arr[2]))
		local color = tonumber(count) >= tonumber(config_arr[2]) and cc.c3b(255,255,255) or cc.c3b(213,43,43)
		self.m_countLab:setColor(color)
		self.m_toolId = config_arr[1]

		local itemData = {}
		itemData.type = 0
		itemData.itemId = config_arr[1]
		itemData.num = count
		LibaoCommonFunc.createItemInfoShow(itemData,self.m_toolIcon, 50, nil, nil, nil, true)
		self.m_toolIcon:getChildByTag(GOODS_BG_TAG):setVisible(false)

	end

	self:refreshOptionTool()
end

function DLSCodeChapterView:refreshOptionTool()
	local picStr = "longyu_neiye_dapju.png" 
	local count = getLang("52660813")
	local scale = 1
	if self.m_selectItemId ~= "" then
		local have_count = 0
		local tinfo = ToolController:call("getToolInfoForLua", atoi(self.m_selectItemId))
		if tinfo then	
			have_count = tinfo:call("getCNT")
		end

		--picStr = CCCommonUtilsForLua:call("getIcon", self.m_selectItemId)
		count = self.m_selectItemNum
		scale = 0.5
		local config = DLSCodeController:getInstance():getConfigModel():getSpellItemById(self.m_selectItemId)
		local color = tonumber(count) <= have_count and cc.c3b(255,255,255) or cc.c3b(213,43,43)
		self.m_optionLab:setColor(color)
		
		count = CC_ITOA_2K(have_count).."/"..CC_CMDITOA(count)
	end
	self.m_optSpr:setSpriteFrame(CCLoadSprite:call("loadResource", picStr))
	self.m_optSpr:setScale(scale)
	self.m_optionLab:setString(count)
	self.m_optionLab:setVisible(self.m_selectItemId ~= "")
	self.m_selectToolDes:setVisible(self.m_selectItemId == "")
	self.m_selectToolDes:setString(getLang("52660813"))

	if self.m_selectItemId == "" then
		self.m_optNode:removeAllChildren()
		self.m_optSpr:setVisible(true)
	else
		local itemData = {}
		itemData.type = 0
		itemData.itemId = self.m_selectItemId
		itemData.num = count
		LibaoCommonFunc.createItemInfoShow(itemData,self.m_optNode, 50, nil, nil, nil, true)
		self.m_optNode:getChildByTag(GOODS_BG_TAG):setVisible(false)
		self.m_optSpr:setVisible(false)
	end
	
end

function DLSCodeChapterView:onChooseToolClick()
	local callback = function(itemId, itemCount)
		self.m_wordsId = ""
		local itemStr = itemId.."|"..itemCount
		
		if self.m_pageData.uuid  then 
			cc.UserDefault:getInstance():setStringForKey(self.m_pageData.uuid.."_dlscode_itemId", itemStr)
		end 
		
		self.m_selectItemId = itemId
		self.m_selectItemNum = itemCount
		self:refreshOptionTool()
		--self:showChooseView()
		self:changeConsume()
	end
	local view = Drequire("game.CommonPopup.DLSCode.ui.DLSCodeToolPopup"):create(callback,self.m_pageData.configId)
    PopupViewController:addPopupView(view) 
end

function DLSCodeChapterView:showChooseView()
	local config = DLSCodeController:getInstance():getConfigModel():getSpellItemById(self.m_selectItemId)
	if config.type == "1" then
		local callback = function(wordsId)
			self.m_wordsId = wordsId
			--self:refreshOptionTool()
			self:unLockWord()
			
		end
		local view = Drequire("game.CommonPopup.DLSCode.ui.DLSCodeChoiceView"):create(callback,self.m_pageData,self.m_wordsId)
		PopupViewController:addPopupView(view) 
	end
end

function DLSCodeChapterView:onAttributeClick()
	local DLSCodeOverViewAttribute = require("game.CommonPopup.DLSCode.ui.DLSCodeOverViewAttribute")
    local view = DLSCodeOverViewAttribute:create(self.m_pageData)
    PopupViewController:call("addPopupView", view)
end

function DLSCodeChapterView:onUnLockClick()
	if not self:canTouch() then
		return
	end
	if tonumber(self.m_data.state) == 2 then
		
		DLSCodeController:getInstance():getCmdManager():reqPageUnLock("",self.m_pageData.configId)
	elseif tonumber(self.m_pageData.unLock) == 2 then
		DLSCodeController:getInstance():getCmdManager():reqPageUnLock(self.m_pageData.bookUuid,self.m_pageData.configId)
	elseif tonumber(self.m_pageData.unLock) == 1 then
		local config = DLSCodeController:getInstance():getConfigModel():getSpellItemById(self.m_selectItemId)
		if config and config.type == "1" then
			self:showChooseView()
			
		else
			self:unLockWord()
		end
		
	end
end

function DLSCodeChapterView:unLockWord()
	local config = DLSCodeController:getInstance():getConfigModel():getDragonSpellPageById(self.m_pageData.configId)
	local config_arr = string.split(config.necessary_items,";")
	local info = ToolController:call("getToolInfoByIdForLua",atoi(config_arr[1]))
	local count = info:call("getCNT")
	if count < tonumber(config_arr[2]) then
		LuaController:flyHint("", "", getLang("102198"))
		return
	end
	
	local info = ToolController:call("getToolInfoByIdForLua",atoi(self.m_selectItemId))
	if self.m_selectItemNum == 0 then
		LuaController:flyHint("", "", getLang("52660813"))
		return 
	end
	-- if self.m_selectItemNum < tonumber(config_arr[2]) then
	-- 	LuaController:flyHint("", "", getLang("102198"))
	-- 	return
	-- end

	--延时1s后再次解锁 解决快速点击会触发连续解锁多个（有动画的情况需要等动画播放完才能解锁下一个）
	local function refresh ()
		self.m_unLockWordTouch = true
	end
	runTimeDelayFunc(self, refresh, 1)
	if self.m_unLockWordTouch then
		self.m_unLockWordTouch = false
		local itemStr = config.necessary_items.."|"..self.m_selectItemId..";"..self.m_selectItemNum
		DLSCodeController:getInstance():getCmdManager():upLevel(self.m_pageData.bookUuid,self.m_pageData.configId,self.m_wordsId,itemStr)
	end
end

function DLSCodeChapterView:changeConsume()
	if self.m_selectItemId == ""  then
		self.m_consumeNode:setVisible(false)
		return
	end
    local config = DLSCodeController:getInstance():getConfigModel():getSpellItemById(self.m_selectItemId)
	local consume = tonumber(config.unlock_num)*self.m_selectItemNum
	local des = config.type == "1" and "52660836" or "52660835"
	self.m_consumeLab:setString(getLang(des,consume))
	self.m_consumeNode:setVisible(true)
end

function DLSCodeChapterView:showSpine( )
    -- 动画
	local utils = cc.FileUtils:getInstance()
	local dpath = cc.FileUtils:getInstance():getWritablePath() .. "dresource/"
	local json = dpath .. "skinparticle/longyu_nei_jiesuo.json"
	local atlas = dpath .. "sk_dlscode_unlock.atlas"
	if utils:isFileExist(json) and utils:isFileExist(atlas) then
		self.m_unLockSpine = IFSkeletonAnimation:call("create", json, atlas)
		self.m_unLockSpineNode:addChild(self.m_unLockSpine,65535)
		self.m_unLockSpineNode:setVisible(false)
		--self.animationObj:setPosition(ccp(0,-510))
		self.m_unLockSpine:registerSpineEventHandler(function(event) self:spineEventHandler(event) end, spEventType.SP_ANIMATION_COMPLETE)
		--self.animationObj:registerSpineEventHandler(function(event) self:spineEventHandler(event) end, spEventType.SP_ANIMATION_EVENT)
	end
	
end

-- spine动画回调
function DLSCodeChapterView:spineEventHandler(event)
	if event ~= nil and event.type == "complete" then
		local ani_name = event.animation
		MyPrint("spineEventHandler called，=" ,ani_name)
		if ani_name == "animation" then 
			self:setCanTouch(true)
			self.m_unLockSpineNode:setVisible(false)
			self:onAttributeClick()
        end
	elseif  event ~= nil and event.type == "event" then
		if event.eventData.name == "hit" then
			self:shakeAndClearScreen()
		end
	end
end

function DLSCodeChapterView:onPaySuccess()
	self:refreshTool(self.m_pageData)
end

function DLSCodeChapterView:onEnter()

	Dprint("@@ DLSCodeChapterView:onEnter")
	self:setTitleName(getLang("52660801"))
	--UIComponent:call("showEquipOrBagBtn", 3)
	UIComponent:call("showPopupView", 1)
	gNotifierCenter:listen("ACTION_CALL_BACK", self.onActionCallBack, self)
	gNotifierCenter:listen("MSG_UNLOCK_PAGE", self.onUnlockPage, self)
	gNotifierCenter:listen("MSG_CREATE_BOOK", self.onCreateBook, self)
	gNotifierCenter:listen("MSG_GET_PAGE_DATA", self.onGetPageData, self)
	gNotifierCenter:listen("MSG_ADD_EXP_BACK", self.onAddExpBack, self)
	registerScriptObserver(self, self.onPaySuccess, PAYMENT_COMMAND_RETURN)
	--registerScriptObserver(self, self.onCreateBook, "MSG_CREATE_BOOK")
	--registerScriptObserver(self, self.onGetPageData, "MSG_GET_PAGE_DATA")
end

function DLSCodeChapterView:onExit()

	Dprint("@@ DLSCodeChapterView:onExit")
	--unregisterScriptObserver(self, "MSG_CREATE_BOOK")
	--unregisterScriptObserver(self, "MSG_GET_PAGE_DATA")
	gNotifierCenter:ignore("ACTION_CALL_BACK", self.onActionCallBack, self)
	gNotifierCenter:ignore("MSG_UNLOCK_PAGE", self.onUnlockPage, self)
	gNotifierCenter:ignore("MSG_CREATE_BOOK", self.onCreateBook, self)
	gNotifierCenter:ignore("MSG_GET_PAGE_DATA", self.onGetPageData, self)
	gNotifierCenter:ignore("MSG_ADD_EXP_BACK", self.onAddExpBack, self)
	unregisterScriptObserver(self, PAYMENT_COMMAND_RETURN)
end

function DLSCodeChapterView:onCleanup()
	--self = nil
end

function DLSCodeChapterView:onTouchBegan( x, y )
	self.startTouchPt = cc.p(x, y)
	self.startTime = os.time()
	if isTouchInside(self.m_listNode, x, y) == false then
		return false
	end
	return true
end

function DLSCodeChapterView:onTouchEnded( x, y )
	if isTouchInside(self.m_listNode, x, y) == false then
		return 
	end
	local angle = math.atan2(y - self.startTouchPt.y, x - self.startTouchPt.x) / math.pi * 180
	if angle > -150 and angle < -30 then
		return
	end
	if angle > 30 and angle < 150 then
		return
	end
	if os.time() - self.startTime > 1 then
		return
	end
	local winsize = getWinSize()
	if math.abs(x - self.startTouchPt.x) < winsize.width * 0.2 then
		return
	end
	if x - self.startTouchPt.x > 0 then
		self:changePage(false)
	else
		self:changePage(true)
	end
end

function DLSCodeChapterView:onClickConfirm()
    local ItemGetMethodView = require("game.CommonPopup.ItemGetMethodView")
    local view = ItemGetMethodView:create(self.m_toolId)
    PopupViewController:call("addPopupView", view)
	
end


function DLSCodeChapterView:onHelpBtnClick()
	if (not isIOS()) then
		GlobalData:call("shared"):setProperty("isBind", true)
	end
	FaqHelper:call("showSingleFAQ", "45224")
end

function DLSCodeChapterView:cellSizeForTable(table, idx)
	if (idx >= #self.m_curList) then return 0, 0 end
	if (classOpenVec[idx + 1] ~= 0) then
		-- local instance = KnightTitleController:call("getInstance")
		-- local map = instance:getProperty("m_knightShowTypeMap")
		local t = knightIds[self.m_curList[idx + 1]]
		local num = #t
		if (CCCommonUtilsForLua:isIosAndroidPad()) then
			return 1530, 150 + num * (340 + 78)
		else
			return 640, 70 + num * 210
		end
	else
		if (CCCommonUtilsForLua:isIosAndroidPad()) then
			return 1530, 150
		else
			return 640, 70
		end
	end
end

function DLSCodeChapterView:tableCellAtIndex(table, idx)
	if (idx >= #self.m_curList) then return end

	local cell = table:dequeueCell()
	if (cell) then
		local node = cell:getChildByTag(666)
		if node then node:setData(self.m_curList[idx + 1], classOpenVec[idx + 1], idx + 1) end
	else
		cell = cc.TableViewCell:create()
		local node = DLSCodeChapterCell:create(self.m_curList[idx + 1], classOpenVec[idx + 1], idx + 1, self.m_infoList)
		node:setTag(666)
		cell:addChild(node)
	end

	return cell
end

function DLSCodeChapterView:numberOfCellsInTableView(table)
	return #self.m_curList or 0
end

function DLSCodeChapterView:onHelpClick()
	FaqHelper:call("showSingleFAQ", "45340")
end

------------------------DLSCodeChapterCell-----------------------------

function DLSCodeChapterCell:create()
	local node = DLSCodeChapterCell.new()
	if (node:initNode()) then
		return node
	end
end

function DLSCodeChapterCell:initNode()
	local ccbUri = "DLSCodeChapterCell.ccbi"
	local proxy = cc.CCBProxy:create()
	local node = CCBReaderLoad(ccbUri, proxy, self)
	local function onNodeEvent(event)
		Dprint("@@ DLSCodeChapterView", event)
		if event == "enter" then
			self:onEnter()
		elseif event == "exit" then
			self:onExit()
		elseif event == "cleanup" then
			--self:onCleanup()
		 end
	end
	node:registerScriptHandler(onNodeEvent)
	self:addChild(node)
	
	local touchLayer = cc.Layer:create()
	self:addChild(touchLayer)

	local function touchHandle( eventType, x, y )
		print("touchHandle", eventType, x, y)
		if eventType == "began" then
			return self:onTouchBegan(x, y)
		elseif eventType == "moved" then
			self:onTouchMoved(x, y)
		else
			self:onTouchEnded(x, y)
		end
	end
	touchLayer:registerScriptTouchHandler(touchHandle)
	touchLayer:setTouchEnabled(true)
	touchLayer:setSwallowsTouches(false)
	self:createTableView()

	self.m_conditionLab:setString(getLang("52660806"))
	self.m_jiesuoLab:setString(getLang("52660859"))

	-- 动画
	local utils = cc.FileUtils:getInstance()
	local dpath = cc.FileUtils:getInstance():getWritablePath() .. "dresource/"
	local json = dpath .. "skinparticle/longyu_zhu_bgguang.json"
	local atlas = dpath .. "sk_dlscode_light.atlas"
	if utils:isFileExist(json) and utils:isFileExist(atlas) then
		self.m_bgLighSpine = IFSkeletonAnimation:call("create", json, atlas)
		self.m_spineNode:addChild(self.m_bgLighSpine,65535)
		self.m_bgLighSpine:setAnimation(0, "animation", true)
		self.m_bgLighSpine:setPosition(ccp(0,0))
		--self.animationObj:registerSpineEventHandler(function(event) self:spineEventHandler(event) end, spEventType.SP_ANIMATION_COMPLETE)
		--self.animationObj:registerSpineEventHandler(function(event) self:spineEventHandler(event) end, spEventType.SP_ANIMATION_EVENT)
	end
	return true
end

-- spine动画回调
function DLSCodeChapterCell:spineEventHandler(event)
	if event ~= nil and event.type == "complete" then
		local ani_name = event.animation
		MyPrint("spineEventHandler called，=" ,ani_name)
		if ani_name == "animation" then 
			
        end
	elseif  event ~= nil and event.type == "event" then
		if event.eventData.name == "hit" then
			self:shakeAndClearScreen()
		end
	end
end

function DLSCodeChapterCell:createTableView( parent, direction )
	-- self.m_tableView = cc.TableView:create(self.m_listNode:getContentSize())
	-- self.m_tableView:setDirection(direction or cc.SCROLLVIEW_DIRECTION_VERTICAL)
	-- self.m_tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
	-- self.m_tableView:setDelegate()
	-- self.m_tableView:registerScriptHandler(function(tab, idx) return self:cellSizeForTable(tab, idx) end, cc.TABLECELL_SIZE_FOR_INDEX)
	-- self.m_tableView:registerScriptHandler(function(tab, idx) return self:tableCellAtIndex(tab, idx) end, cc.TABLECELL_SIZE_AT_INDEX)
	-- self.m_tableView:registerScriptHandler(function(tab) return self:numberOfCellsInTableView(tab) end, cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
	-- self.m_listNode:addChild(self.m_tableView)

	local scale = cc.Director:getInstance():getIFWinSize().height / 1136
	self.m_listNode:setContentSize(cc.size(self.m_listNode:getContentSize().width,self.m_listNode:getContentSize().height*scale))
	local scrollView = cc.ScrollView:create()
    scrollView:setViewSize(self.m_listNode:getContentSize())
    scrollView:ignoreAnchorPointForPosition(true)
    scrollView:setDirection(1)
    scrollView:setClippingToBounds(true)
    scrollView:setBounceable(true)
    scrollView:setTouchEnabled(true)
    self.m_listNode:addChild(scrollView)
    self.m_scrollView = scrollView
end

function DLSCodeChapterCell:onEnter()
	--gNotifierCenter:listen("ACTION_CALL_BACK", self.onActionCallBack, self)
	gNotifierCenter:listen("MSG_ADD_EXP_BACK", self.onAddExpBack, self)
end

function DLSCodeChapterCell:onExit()
	--gNotifierCenter:listen("MSG_ADD_EXP_BACK", self.onActionCallBack, self)
	gNotifierCenter:ignore("MSG_ADD_EXP_BACK", self.onAddExpBack, self)
end

function DLSCodeChapterCell:onAddExpBack(ref)
	local tbl = dictToLuaTable(ref)
	local index = 0
	for key, v in pairs(self.m_data.wordsArr) do
		if v.configId == ref.updateWordsConfigIds then
			index = key-1
			break
		end
	end
	-- local offset = 242
	-- local curY = #self.m_data.wordsArr * offset 
	-- local hight = curY + offset - (offset*index)
	-- local curOffset = self.m_scrollView:getContentOffset().y
	-- local setOffset = self.m_listNode:getContentSize().height - hight
	-- if setOffset > -300 and curOffset < -350 then
	-- 	self.m_scrollView:setContentOffset(ccp(0,-300))
	-- elseif setOffset < -300 and curOffset > -350 then
	-- 	local y = self.m_listNode:getContentSize().height - curY - offset
	-- 	self.m_scrollView:setContentOffset(ccp(0,y))
	-- elseif setOffset < -300 and curOffset > -700 then
	-- 	local y = self.m_listNode:getContentSize().height - curY - offset
	-- 	self.m_scrollView:setContentOffset(ccp(0,y))
	-- end
	local totalCount = #self.m_data.wordsArr
	local offset = 242
	local height = totalCount * offset 
	local curOffset = self.m_scrollView:getContentOffset().y
	local size = self.m_listNode:getContentSize()
	local curIndex = totalCount - ((size.height - curOffset)/offset )
	local curIndex_ceil =  math.ceil((height - curOffset)/offset)
	local max_index = curIndex + self.m_listNode:getContentSize().height/offset
	if index < curIndex then
		local setOffset = self.m_listNode:getContentSize().height - ((totalCount  - index) * offset)
		--self.m_scrollView:setContentOffset(ccp(0,setOffset))
		self.m_scrollView:setContentOffsetInDuration(ccp(0, setOffset), 0.8)
	elseif index + 1 > max_index then
		local cur = (totalCount - index + 1)
		local setOffset = self.m_listNode:getContentSize().height - (cur * offset)
		--self.m_scrollView:setContentOffset(ccp(0,setOffset))
		self.m_scrollView:setContentOffsetInDuration(ccp(0, setOffset), 0.8)
	end
end

function DLSCodeChapterCell:setScrollViewTouch(touch)
	self.m_scrollView:setTouchEnabled(touch)
end
function DLSCodeChapterCell:setData(data)
	for i = 0, 2, 1 do
		self["m_stateNode"..i]:setVisible(i == tonumber(data.unLock))
	end
	self.m_data = data
	local state = tonumber(data.unLock)
	local config = DLSCodeController:getInstance():getConfigModel():getDragonSpellPageById(data.configId)
	if config.unlock_conditions == "" and state == 0 then
		state = 2
		for i = 0, 2, 1 do
			self["m_stateNode"..i]:setVisible(i == state)
		end
	end
	if self.m_data.wordsArr then
		table.sort(self.m_data.wordsArr,function(a,b)
			return tonumber(a.configId) < tonumber(b.configId)
		end)
	end
	
	
	--0未解锁 1已解锁 2可解锁
	if state == 0  or state == 2 then
		self:showUnLock(state)
	elseif state == 1 then
		self:showIsLock()
	end
	
	self.m_chapterName:setString(getLang(config.name))
	
end

function DLSCodeChapterCell:showUnLock(state)
	local config = DLSCodeController:getInstance():getConfigModel():getDragonSpellPageById(self.m_data.configId)
	if state == 2 then
		self.m_jiesuoListNode:removeAllChildren()
		local height = self.m_jiesuoListNode:getContentSize().height - 5
		local effect_id = string.split(config.effect_id,"|")
		local effect_value = string.split(config.effect_value,"|")
		for key, v in pairs(effect_id) do
			local desc = getLang(DataController.LuaEffectController:getEffectDescStrNew(v))
			local value = DataController.LuaEffectController:getEffectFormatStr(v,effect_value[key])
			self:createLabel(desc,value,height,self.m_jiesuoListNode)
			height = height - 30
		end
		self.m_jiesuoNode:setVisible(#effect_id > 0)
	else
		self.m_conditionNode:removeAllChildren()
		local height = self.m_conditionNode:getContentSize().height - 14
		local condition = string.split(config.unlock_conditions,"|")
		for key, v in pairs(condition) do
			local arr = string.split(v,";")
			local pre_config = DLSCodeController:getInstance():getConfigModel():getDragonSpellPageById(arr[1])
			if pre_config then
				self:createLabel(getLang(pre_config.name),arr[2],height,self.m_conditionNode)
				height = height - 30
			end
		end
	end
	
end

function DLSCodeChapterCell:createLabel(name,value,h,parent)
	local label = cc.Label:createWithSystemFont(name, "Helvetica", 18, cc.size(0.0,0))   
    label:setColor(cc.c3b(137,137,137))  
	label:setAnchorPoint(cc.p(0,1))
    label:setPosition(0,h)    
	label:setString(name)       
    parent:addChild(label)

	local valueLab = cc.Label:createWithSystemFont(value, "Helvetica", 18, cc.size(0.0,0))   
    valueLab:setColor(cc.c3b(188,188,188))  
	valueLab:setAnchorPoint(cc.p(1,1))
	valueLab:setString(value)
    valueLab:setPosition(parent:getContentSize().width-20,h)           
    parent:addChild(valueLab)
end

function DLSCodeChapterCell:showIsLock()
	
	self.m_scrollView:getContainer():removeAllChildren()
	local viewSize = self.m_listNode:getContentSize()
	local offset = 242
	local curY = #self.m_data.wordsArr * offset 
	local hight = curY 
	local filePath = "game.CommonPopup.RankActComponent."
	
	for key, v in pairs(self.m_data.wordsArr) do		
		local cell = DLSCodeChapterItem:create(v,key) 
		cell:setPositionY(curY)
		curY = curY - offset
		self.m_scrollView:addChild(cell)
	end
	self.m_scrollView:setContentSize(cc.size(viewSize.width,hight))
	self.m_scrollView:setContentOffset(ccp(0,self.m_listNode:getContentSize().height - hight ))
	

end

function DLSCodeChapterCell:cellSizeForTable(table, idx)
	idx = idx + 1
	if (idx > #self.m_data.wordsArr) then
		return 0, 0
	end
    return 510, 242
end

function DLSCodeChapterCell:tableCellAtIndex(table, idx)
	idx = idx + 1
	if (idx > #self.m_data.wordsArr) then
		return nil
	end

	local cell = table:dequeueCell()
	local tid = self.m_data.wordsArr[idx]
	if cell then
		cell:refreshCell(tid, idx)
	else
		cell = DLSCodeChapterItem:create(tid,idx)
	end
	return cell
end

function DLSCodeChapterCell:numberOfCellsInTableView(table)
	return #self.m_data.wordsArr
end

function DLSCodeChapterCell:onTouchBegan(x, y)
	self.m_touchPoint = ccp(x, y)

	-- if (isTouchInside(self.m_myTouchNode, x, y)) then
	-- 	return true
	-- end

	return false
end

function DLSCodeChapterCell:onTouchMoved(x, y)
	
end

function DLSCodeChapterCell:onTouchEnded(x, y)
	

	local mv = y - self.m_touchPoint.y
	if (math.abs(mv) > 20) then return end

end

function DLSCodeChapterCell:onClickOpen(ration)
	
	
end


--------------------------DLSCodeChapterItem-------------------------------

function DLSCodeChapterItem:create(data,idx)
	local node = DLSCodeChapterItem.new()
	if (node:initNode(data,idx)) then return node end
end

-- local haha = true

function DLSCodeChapterItem:initNode(data,idx)

	local proxy = cc.CCBProxy:create()
	local ccbUri = "DLSCodeChapterItem.ccbi"
	local node = CCBReaderLoad(ccbUri, proxy, self)

	local function onNodeEvent(event)
		if event == "enter" then
			self:onEnter()
		elseif event == "exit" then
			self:onExit()
		end
	end
	node:registerScriptHandler(onNodeEvent)

	self:addChild(node)

	self:setPositionX(25)
	local nodeSize = node:getContentSize()
	self:setContentSize(nodeSize)

	-- 动画
	local utils = cc.FileUtils:getInstance()
	local dpath = cc.FileUtils:getInstance():getWritablePath() .. "dresource/"
	local json = dpath .. "skinparticle/longyu_neiye_wenzi.json"
	local atlas = dpath .. "sk_dlscode_word.atlas"
	if utils:isFileExist(json) and utils:isFileExist(atlas) then
		self.m_wordSpine = IFSkeletonAnimation:call("create", json, atlas)
		self.m_spineNode:addChild(self.m_wordSpine,65535)
		self.m_spineNode:setVisible(false)
		self.m_wordSpine:setPosition(ccp(0,0))
		self.m_wordSpine:registerSpineEventHandler(function(event) self:spineEventHandler(event) end, spEventType.SP_ANIMATION_COMPLETE)
		--self.animationObj:registerSpineEventHandler(function(event) self:spineEventHandler(event) end, spEventType.SP_ANIMATION_EVENT)
	end

	json = dpath .. "skinparticle/longyu_neiye_wenzi_jiesuo.json"
	atlas = dpath .. "sk_dlscode_wenzijiesuo.atlas"
	if utils:isFileExist(json) and utils:isFileExist(atlas) then
		self.m_wordSpine1 = IFSkeletonAnimation:call("create", json, atlas)
		self.m_spineNode:addChild(self.m_wordSpine1,65536)
		self.m_spineNode:setVisible(false)
		--self.animationObj:setPosition(ccp(0,-510))
		self.m_wordSpine1:registerSpineEventHandler(function(event) self:spineEventHandler(event) end, spEventType.SP_ANIMATION_COMPLETE)
		--self.animationObj:registerSpineEventHandler(function(event) self:spineEventHandler(event) end, spEventType.SP_ANIMATION_EVENT)
	end

	-- 等级特效
	json = dpath .. "skinparticle/longyu_nei_shengji.json"
	atlas = dpath .. "sk_dlscode_shengji.atlas"
	if utils:isFileExist(json) and utils:isFileExist(atlas) then
		self.m_levelSpine = IFSkeletonAnimation:call("create", json, atlas)
		self.m_levelSpineNode:addChild(self.m_levelSpine,65536)
		--self.m_levelSpine:setAnimation(0, "animation2", false)
		--self.m_levelLab:setVisible(false)
		self.m_levelSpine:setPosition(ccp(20,2))
	end
	
	-- 经验特效
	json = dpath .. "skinparticle/longyu_nei_shengji.json"
	atlas = dpath .. "sk_dlscode_shengji.atlas"
	if utils:isFileExist(json) and utils:isFileExist(atlas) then
		self.m_expSpine = IFSkeletonAnimation:call("create", json, atlas)
		self.m_expSpineNode:addChild(self.m_expSpine,65536)
		--self.m_expSpine:setAnimation(0, "animation1", false)
		--self.m_attributeLab:setVisible(false)
		self.m_expSpine:setPosition(ccp(-25,2))
		
	end

	self.m_wordDesLab:setString(getLang("52660810"))
	self.m_levelDesLab:setString(getLang("52660811"))
	self.m_attributeDesLab:setString(getLang("52660812"))
	self:refreshCell(data,idx)
	return true
end

-- spine动画回调
function DLSCodeChapterItem:spineEventHandler(event)
	if event ~= nil and event.type == "complete" then
		local ani_name = event.animation
		MyPrint("spineEventHandler called，=" ,ani_name)
		if ani_name == "jiesuoword" then 
			gNotifierCenter:trigger("ACTION_CALL_BACK",nil)
			self.m_spineNode:setVisible(false)
        end
	elseif  event ~= nil and event.type == "event" then
		if event.eventData.name == "hit" then
			self:shakeAndClearScreen()
		end
	end
end

function DLSCodeChapterItem:refreshCell(data,idx)
	self.m_data = data
	local config = DLSCodeController:getInstance():getConfigModel():getWordsConfigById(data.configId)
	if config then
		self.m_config = config
		self.m_titleLab:setString(getLang(config.name))
		local state = data.isMaxInt and "1" or "0"
		local pic = config.pic.."_"..data.isMaxInt..".png" -- config.pic
		if not CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(pic) then
			pic = "longyu_neiye_wenzi1".."_"..data.isMaxInt..".png"
		end
		local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(pic)
		if frame then
			self.m_stateBg:setSpriteFrame(frame)
		end

		if tonumber(data.isMaxInt) == 1 then
			self.m_wordLab:setString("MAX")
		else
			local upConfig = DLSCodeController:getInstance():getConfigModel():getUpConfigByLevel(data.configId,tonumber(data.level))
			if upConfig then
				self.m_wordLab:setString(data.exp.."/"..upConfig.exp)
			end
		end
		
		self.m_levelLab:setString(data.level.."/"..config.max_level)
		self:setAttribute(data,false)
	end
	
	
end

function DLSCodeChapterItem:setAttribute(data,isMove)
	self.m_attributeLab:removeAllChildren()
	local upConfig = DLSCodeController:getInstance():getConfigModel():getUpConfigByLevel(data.configId,tonumber(data.level))
	if upConfig then
		local desc = getLang(DataController.LuaEffectController:getEffectDescStrNew(upConfig.effect_id))
		local effect_value = string.split(upConfig.effect_value,";")
		local effect_id = string.split(upConfig.effect_id,";")
		local value = DataController.LuaEffectController:getEffectFormatStr(effect_id[1],effect_value[1])
		self.m_attributeLab:setString(desc..value)
		--self.m_attributeDesLab:setString("属性获得:"..desc)
		
		if isMove then
			
		end
	end
end

function DLSCodeChapterItem:onEnter()
	gNotifierCenter:listen("MSG_ADD_EXP_BACK", self.onAddExpBack, self)
end

function DLSCodeChapterItem:onExit()
	self.m_spineNode:setVisible(false)
	gNotifierCenter:ignore("MSG_ADD_EXP_BACK", self.onAddExpBack, self)
end

function DLSCodeChapterItem:onCleanup()
	
end

function DLSCodeChapterItem:isTouchInNode(x, y, touchPoint)
	if touchPoint then self.m_touchPoint = touchPoint end
	if (isTouchInside(self.m_bgNode, x, y)) then
		return true
	end

	return false
end

function DLSCodeChapterItem:onTouchBegan(x, y)

	if isTouchInside(self.m_descIcon, x, y) then
		
	end
end

function DLSCodeChapterItem:onTouchMoved(x, y)
	
end

function DLSCodeChapterItem:onTouchEnded(x, y)

	local mv = y - self.m_touchPoint.y
	if (math.abs(mv) > 20) then return end

end


function DLSCodeChapterItem:onHelpClick()
	local view = Drequire("game.CommonPopup.DLSCode.ui.DLSCodeAttributePopup"):create(self.m_data)
	PopupViewController:addPopupView(view)

end

function DLSCodeChapterItem:playAction(wordData)
	local isSkip = cc.UserDefault:getInstance():getBoolForKey("dls_skip_ani", false)
	if self.m_wordSpine then
		self.m_spineNode:setVisible(true)
		if isSkip then
			self.m_wordSpine1:setAnimation(0, "jiesuoword", false)
		else
			self.m_wordSpine:setAnimation(0, "jiesuoword", false)
		end
		
	end
	local oldLevel = tonumber(self.m_data.level)
	if self.m_expSpine and self.m_levelSpine  and oldLevel < tonumber(wordData.level) then
		self.m_levelSpine:setAnimation(0, "animation2", false)
		self.m_expSpine:setAnimation(0, "animation1", false)
	end
	self.m_data.level = wordData.level
	local state = wordData.isMaxInt and "1" or "0"

	local config = DLSCodeController:getInstance():getConfigModel():getWordsConfigById(wordData.configId)
	if config then
		local pic = config.pic.."_"..wordData.isMaxInt..".png" -- config.pic
		if not CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(pic) then
			pic = "longyu_neiye_wenzi1".."_"..wordData.isMaxInt..".png"
		end
		local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(pic)
		if frame then
			self.m_stateBg:setSpriteFrame(frame)
		end
	end
	
	self.m_levelLab:setString(wordData.level.."/"..self.m_config.max_level)
	self.m_count = tonumber(wordData.exp) - tonumber(self.m_data.exp)
	self.m_base = math.floor(self.m_count/30)
	self:setAttribute(wordData,true)
	if not isSkip then
		self:wordAction()
	else
		if tonumber(wordData.isMaxInt ) == 1 then
			self.m_wordLab:setString("MAX")
		else
			local upConfig = DLSCodeController:getInstance():getConfigModel():getUpConfigByLevel(self.m_data.configId,tonumber(self.m_data.level))
			if upConfig then
				self.m_wordLab:setString(wordData.exp.."/"..upConfig.exp)
			end
		end
	end
	
end

function DLSCodeChapterItem:wordAction()
	self.m_maxRandom = math.min(self.m_base,self.m_count)
	local curRate = self.m_maxRandom --math.random(1, self.m_maxRandom)
	local delayS2 = function()
        if self.m_count > 0 then
			self:wordAction()
		end
    end
	local exp = tonumber(self.m_data.exp + curRate )
	self.m_data.exp = exp
	self.m_count = self.m_count - curRate
	local upConfig = DLSCodeController:getInstance():getConfigModel():getUpConfigByLevel(self.m_data.configId,tonumber(self.m_data.level))
	if upConfig then
		self.m_wordLab:setString(exp.."/"..upConfig.exp)
	end
    performWithDelay(self,delayS2,0.1)--进度的延时效果显示
end

function DLSCodeChapterItem:onAddExpBack(ref)
	local tbl = dictToLuaTable(ref)
	
	local configId = ""
	local words = string.split(ref.updateWordsConfigIds,";")
	for key, v in pairs(words) do
		if v == self.m_data.configId then
			configId = v
			break
		end
	end
	if configId == "" then
		return
	end
	local wordData = nil
	
	for k, v in pairs(ref.pageArr) do
		if self.m_data.pageUuid == v.uuid then
			for key, value in pairs(v.wordsArr) do
				if value.configId == self.m_data.configId then
					wordData = value
					break
				end
			end
		end
		if wordData ~= nil then
			break
		end
	end
	
	if wordData then
		self:playAction(wordData)
	end
end

return DLSCodeChapterView