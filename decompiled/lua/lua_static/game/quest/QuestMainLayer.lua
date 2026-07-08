--[[ 
	任务界面
 ]]
local worldPt = ccp(0, 0)
local m_guideKey = ""
local m_changeIndex = -1

local MSG_PLAY_DROP_RD = "msg.play.drop.rd"
local COMMON_PATH_101_HD = "Common/Common_101_hd.plist"
local COMMON_PATH_HD = "Common/Common_%d_hd.plist"

local QUEST_NUM_CHANGE = "questNumChange"
local QUEST_STATE_UPDATE = "questStateUpdate"
local User_LV_REWARD_DELAY = "levelUp.reward.delay"
local QUEST_STAGE_UPDATE = "quest.stage.update"
local GETRT_REWARD_INFO = "get.rt.reward.info"
local QUEST_GETRWD_ANIMATION = "quest_getrwd_animation"

local view
local isOpen = false

--文明相关任务，特殊处理0/1
function checkIsShowSpecial(num_show , curValue , maxValue , m_progressTxt , m_progress)
	if num_show and num_show == 1 then
		if curValue >= maxValue then
			m_progressTxt:setString("1/1")
			m_progress:setScaleX(1)
		else
			m_progressTxt:setString("0/1")
			m_progress:setScaleX(0)
		end
	end
end

QuestMainLuaView = QuestMainLuaView or {}
ccb["QuestMainLuaView"] = QuestMainLuaView

QuestMainLuaCell = QuestMainLuaCell or {}
ccb["QuestMainLuaCell"] = QuestMainLuaCell

local QuestMainLayer = class("QuestMainLayer", function() return cc.Layer:create() end)
QuestMainLayer.__index = QuestMainLayer

local QuestViewCell = class("QuestViewCell", function() return cc.Layer:create() end )
QuestViewCell.__index = QuestViewCell

function QuestMainLayer:create(viewSize, adapt)
    view = QuestMainLayer.new()
	Drequire("game.quest.QuestMainLayer_ui"):create(view, 0, viewSize)
	if adapt then
		view.ui.m_bg:setPositionY(view.ui.m_bg:getPositionY() - 80)
	end
    if view:initView() then
        return view
    end
end

function QuestMainLayer.getView()
	if isOpen then return view end
end

function QuestMainLayer:initView()
	self.m_data = CCArray:create()
	self.m_data:retain()
	self.m_waitInterface = nil
	self.m_waitInterfaceStage = nil
	self.m_tabView = nil
	self.m_particleStageNode = nil
	self.m_refreshAni = false
	self.m_handNode = nil
	self.m_flyArrow = nil
	self.m_arrowPar = nil
	self.m_recommendInfo = nil
	self.m_guideAutoSt = 0
	self.r_type = 0

	local ipadLike = CCCommonUtilsForLua:call("isIosAndroidPad")
	if ipadLike then
		local _path = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/" .. COMMON_PATH_101_HD
		if CCFileUtils:sharedFileUtils():isFileExist(_path) then
			_path = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/" .. COMMON_PATH_HD
			callItSelfCallFunc(LuaController, "doResourceByCommonIndex", 101, true)		 		
		end
	end

	callItSelfCallFunc(LuaController, "doResourceByCommonIndex", 101, true)
	callItSelfCallFunc(LuaController, "doResourceByCommonIndex", 504, true)
	callItSelfCallFunc(LuaController, "doResourceByCommonIndex", 505, true)
	callItSelfCallFunc(LuaController, "doResourceByCommonIndex", 513, true)
	callItSelfCallFunc(LuaController, "doResourceByCommonIndex", 310, true)
	callItSelfCallFunc(LuaController, "doResourceByCommonIndex", 8, true)
	callItSelfCallFunc(LuaController, "doResourceByCommonIndex", 7, true)

	CCLoadSprite:call("loadDynamicResourceByName", "quest")

	self.m_tabView = cc.TableView:create(self.ui.m_listContainer:getContentSize())
	self.ui.m_listContainer:addChild(self.m_tabView)

	local scrollViewDidScroll = function(view)
		return self:scrollViewDidScroll(view)
	end
	local cellSizeForTable = function(tab, idx)
		return self:cellSizeForTable(tab, idx)
	end
	local tableCellAtIndex = function(tab, idx)
		return self:tableCellAtIndex(tab, idx)
	end
	local numberOfCellsInTableView = function(tab)
		return self:numberOfCellsInTableView(tab)
	end

	self.m_tabView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
	self.m_tabView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
	self.m_tabView:setDelegate()
	self.m_tabView:registerScriptHandler(scrollViewDidScroll, cc.SCROLLVIEW_SCRIPT_SCROLL)
	self.m_tabView:registerScriptHandler(cellSizeForTable,cc.TABLECELL_SIZE_FOR_INDEX)
	self.m_tabView:registerScriptHandler(numberOfCellsInTableView,cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
	self.m_tabView:registerScriptHandler(tableCellAtIndex,cc.TABLECELL_SIZE_AT_INDEX)

	CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnReward, getLang("107516"))

	tolua.cast(self.ui.m_rewardNum, "cc.LabelBMFont"):setFntFile("pve_fnt_boss.fnt")

	self.m_particleStageNode = cc.Node:create()
	self:addChild(self.m_particleStageNode)

	self.m_handNode = cc.Node:create()
	self.m_handNode:setPosition(self.ui.m_boxIconNode:getPosition())
	self.ui.m_stageNode:addChild(self.m_handNode)

	self.m_flyArrow = CCLoadSprite:createSprite("UI_hand.png")
	self.m_flyArrow:setAnchorPoint(ccp(0, 0))
	self.m_flyArrow:setRotation(90)
	self.m_flyArrow:setVisible(false)
	self.m_handNode:addChild(self.m_flyArrow)

	self.m_arrowPar = cc.Node:create()
	self.m_handNode:addChild(self.m_arrowPar)

	self.ui.m_stageBtn:setEnabled(true)

	require "game.particle.ParticleFireAni"

	self.touchLayer = cc.Layer:create()
	self:addChild(self.touchLayer)

	local function touchHandle( eventType, x, y )
		Dprint("touchHandle", eventType, x, y)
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
	return true
end

function QuestMainLayer:handleMoveDailyTask( inGuide )
	if not inGuide and MoveDailyActiveCtrlInst:getMoveFlag() then
		if self.ui.m_viewBaseNode_bk then
			self.ui.m_viewBaseNode_bk:setPositionY(self.ui.m_viewBaseNode_bk:getPositionY() - 100)
		end
		if self.ui.m_switchNode then
			self.ui.m_switchNode:setVisible(true)

			local switchOrder = MoveDailyActiveCtrlInst:getSwitchOrder()
			self.m_switchOrder = switchOrder
			self:toggleSwitch(1)
		end
	else
		if self.ui.m_switchNode then
			self.ui.m_switchNode:setVisible(false)
		end
	end
end

function QuestMainLayer:toggleSwitch( tIdx )
	if self.m_curToggleIdx == tIdx then
		return
	end
	SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
	tIdx = tIdx or 1
	self.m_curToggleIdx = tIdx
	MoveDailyActiveCtrlInst:accessCurPageIdx(tIdx)

	local btns = self.m_switchUis
	if not btns then
		btns = {{},{}}

		local ui_names = {"m_tab_grey_","m_tab_light_","m_tab_title"}

		for _,v in ipairs(ui_names) do
			for i=1,2 do
				local tui = self.ui[v .. i]
				table.insert(btns[i],tui)
			end	
		end
		self.m_switchUis = btns
	end

	for i,v in ipairs(btns) do
		assert(v[2])
		v[2]:setVisible(i == tIdx)
	end

	local now_ui = self.m_switchOrder[tIdx]

	local task_to_ui = self.m_task_to_ui
	if not task_to_ui then
		task_to_ui = {
			chapter_task = {"m_viewBaseNode_bk",getLang("182262")},	--182262=主线任务
			daily_task = {"m_contentNode",getLang("9700359")},
		}
		 self.m_task_to_ui = task_to_ui
	end

	for i,v in ipairs(self.m_switchOrder) do
		btns[i][3]:setString(task_to_ui[v][2])
	end

	for k,v in pairs(task_to_ui) do
		self.ui[v[1]]:setVisible( k == now_ui )
	end

	if self.curLayer then
        self.curLayer:removeFromParent()
        self.curLayer = nil
    end

	if now_ui == "daily_task" then
	    local viewSize = self.ui.m_contentNode:getContentSize()
    	local view = Drequire("game.NewDailyActive.NewDailyActiveView"):create(viewSize)
		self.curLayer = view
	    if self.curLayer then
	    	self.curLayer:setPositionY(self.curLayer:getPositionY() + 90)
	        self.ui.m_contentNode:addChild(self.curLayer)
	        CCSafeNotificationCenter:call("postNotification", "guide_index_change", CCString:create("LUA_UI_integrateNewPlayerSignin"))
	    end
	end
end

function QuestMainLayer:onEnter()
	isOpen = true
	self.m_tabView:setTouchEnabled(true)
	self:registerScriptObserver()
	self:refreshView()
	self:onUpdateStageInfo()

	local inGuide = false
	--移每日任务处理
	self:handleMoveDailyTask(inGuide)
end

function QuestMainLayer:onExit()
	self.m_tabView:setTouchEnabled(false)
	
	CCSafeNotificationCenter:unregisterScriptObserver(self, QUEST_STATE_UPDATE)
	CCSafeNotificationCenter:unregisterScriptObserver(self, MSG_PLAY_DROP_RD)
	CCSafeNotificationCenter:unregisterScriptObserver(self, QUEST_STAGE_UPDATE)
	CCSafeNotificationCenter:unregisterScriptObserver(self, GETRT_REWARD_INFO)

	isOpen = false
end

function QuestMainLayer:registerScriptObserver()
	local function refresh(ref)
		self:refreshView(ref)
	end

	local function playDrop(ref)
		self:onPlayDropRD(ref)
	end

	local function update(ref)
		self:onUpdateStageInfo(ref)
	end

	local function retRdInfo(ref)
		self:onRetRewardInfo(ref)
	end

	local t = tolua.cast(self, "cc.Node")
	local handler1 = t:registerHandler(refresh)
	local handler2 = t:registerHandler(playDrop)
	local handler3 = t:registerHandler(update)
	local handler4 = t:registerHandler(retRdInfo)

	CCSafeNotificationCenter:registerScriptObserver(self, handler1, QUEST_STATE_UPDATE)
	CCSafeNotificationCenter:registerScriptObserver(self, handler2, MSG_PLAY_DROP_RD)
	CCSafeNotificationCenter:registerScriptObserver(self, handler3, QUEST_STAGE_UPDATE)
	CCSafeNotificationCenter:registerScriptObserver(self, handler4, GETRT_REWARD_INFO)
end

function QuestMainLayer:onRewardBtnClick(pSender, pCCControllEvent) 
	if self.m_recommendInfo == nil or QuestController:call("getInstance"):getProperty("isGettingReward") then
		return
	end
	SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
	local state = self.m_recommendInfo:getProperty("state")
	local curValue = self.m_recommendInfo:getProperty("curValue")
	local maxValue = self.m_recommendInfo:getProperty("maxValue")
	if state ~= QuestState.COMPLETE or curValue < maxValue then
		PopupViewController:comFunc("removeAllPopupView",0)
		QuestController:call("goToQuestTarget", self.m_recommendInfo)
		return
	end

	self.ui.m_btnReward:setEnabled(false)

	require "game.animation.DropRdAni"
	local dropCCB = DropRdAni:create(self.r_type)
	if CCCommonUtilsForLua:call("isIosAndroidPad") then
		dropCCB:setScale(2)
	end

	self:addChild(dropCCB)
	self.m_waitInterface = GameController:call("getInstance"):call("showWaitInterface1", self.ui.m_btnReward, - 1)
	local x, y = self.ui.m_btnReward:getPosition()
	worldPt = self.ui.m_btnReward:getParent():convertToWorldSpace(ccp(x, y))
	QuestController:call("getInstance"):call("getReward", self.m_recommendInfo:getProperty("itemId"), true)
	
	CCSafeNotificationCenter:call("postNotification", "guide_index_change", CCString:create("AC_reward"))	
	MoveDailyActiveCtrlInst:passOneGuid("AC_reward")
end

function QuestMainLayer:refreshView( obj )
	if self.m_waitInterface ~= nil then
		self.m_waitInterface:call("remove")
		self.m_waitInterface = nil
	end
	self.m_data:removeAllObjects()
	self.ui.m_noRecommendTxt:setVisible(false)
	self:setRecommendTaskInfo()

	if (CCCommonUtilsForLua:call("isTestPlatformAndServer", "Quest_sort")) then
		self:newSortQuestInfo()
	else
		self:sortQuestInfo()
	end

	if self.m_data:count() <= 0 then
		self.ui.m_noQuestText:setString(getLang("107530"))
		self.ui.m_noQuestText:setVisible(true)
	else
		self.ui.m_noQuestText:setVisible(false)
	end

	local hasChild = false
	local pos

	if self.m_tabView:getContainer():getChildrenCount() == 0 then
		hasChild = true
	else
		pos = self.m_tabView:getContentOffset()
	end

	self.m_tabView:reloadData()

	if hasChild == false then
		local minPt = self.m_tabView:minContainerOffset()
		local maxPt = self.m_tabView:maxContainerOffset()

		if pos.y > 0 then
			return
		end

		if pos.y > maxPt.y then
			pos.y = maxPt.y
		elseif pos.y < minPt.y then
			pos.y = minPt.y
		end

		self.m_tabView:setContentOffset(pos)
	end

end

function QuestMainLayer:getContentOffsety()
	local index  = 0
	local num = self.m_data:count() - 1
	for j = 0, num - 1 , 1 do
		local quest = self.m_data:objectAtIndex(j)

		if quest:getProperty("state") == QuestState.COMPLETE then
			break
		end

		index = index + 1
		j = j + 1
	end

	return index
end

-- 设置推荐任务
function QuestMainLayer:setRecommendTaskInfo()
	local curRecommendinfo = QuestController:call("getRecommendQuest", true)
	if curRecommendinfo == nil then
		self.ui.m_btnReward:setVisible(false)
		self.ui.m_proNode:setVisible(false)
		self.ui.m_descTxt:setVisible(false)
		self.ui.m_rewardNum:setVisible(false)
		self.ui.m_rewardIcon:setVisible(false)
		self.ui.m_noRecommendTxt:setString(getLang("106220"))
		self.ui.m_noRecommendTxt:setVisible(true)
		self.ui.m_sprMagnifier:setVisible(false)
		return
	end
	self.ui.m_sprMagnifier:setVisible(true)

	if curRecommendinfo ~= self.m_recommendInfo then
		local stTmp = true
		if self.m_recommendInfo ~= nil then
			stTmp = false

			local function onPlayEnd()
				self:updateRecommendTask()
			end
			--可能出错
			local animationManager = ccb["QuestMainLuaView"]["mAnimationManager"]
			animationManager:setAnimationCompletedCallback(onPlayEnd)
			animationManager:runAnimationsForSequenceNamed("Refresh")
			self.m_refreshAni = true
		end

		self.m_recommendInfo = curRecommendinfo

		if stTmp then 
			self:updateRecommendTask()
		end
	end
end

function QuestMainLayer:updateRecommendTask()
	self.m_refreshAni = false
	self.ui.m_nameTxt:setString(getLang("107528"))	--107528=推荐任务

	if self.m_recommendInfo then
		local quest = self.m_recommendInfo
		self.ui.m_btnReward:setEnabled(false)
		if self.m_recommendInfo:getProperty("state") == QuestState.COMPLETE then
			self.ui.m_btnReward:setEnabled(true)
			CCCommonUtilsForLua:call("setButtonTitle", self.ui.m_btnReward, getLang("107516"))		--107516=领奖
			CCCommonUtilsForLua:call("setButtonSprite", self.ui.m_btnReward, "BTN_lvanniu.png")
		else
			self.ui.m_btnReward:setEnabled(true)
			CCCommonUtilsForLua:call("setButtonTitle", self.ui.m_btnReward, getLang("2000214"))	--2000214=前往
			CCCommonUtilsForLua:call("setButtonSprite", self.ui.m_btnReward, "BTN_huanganniu.png")
		end

		if quest:getProperty("curValue") >= quest:getProperty("maxValue") then
			self.ui.m_btnReward:setEnabled(true)
			CCCommonUtilsForLua:call("setButtonTitle", self.ui.m_btnReward, getLang("107516"))		--107516=领奖
			CCCommonUtilsForLua:call("setButtonSprite", self.ui.m_btnReward, "BTN_lvanniu.png")
		end

		self.ui.m_descTxt:setString(quest:getProperty("name"))

		local curValue = quest:getProperty("curValue")
		local maxValue = quest:getProperty("maxValue")
		local str = string.format("%d/%d", math.min(curValue, maxValue), maxValue)
		self.ui.m_progressTxt:setString(str)

		local max = maxValue > curValue and maxValue or curValue
		local scale = math.min(curValue * 1.0 / max, 1)
		self.ui.m_progress:setScaleX(scale)
		self.ui.m_headNode:removeAllChildren()
		checkIsShowSpecial(quest:getProperty("num_show") , curValue , maxValue , self.ui.m_progressTxt , self.ui.m_progress)

		if self.m_recommendInfo:getProperty("icon1") ~= "" then
			local _picname = self.m_recommendInfo:getProperty("icon1")
			if CCCommonUtilsForLua:call("isIosAndroidPad") then
				local _strvet = string.split(_picname, ".")
				_picname = _strvet[1] .. "_hd." .. _strvet[2]

				if (not CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(_picname)) then
					_picname = self.m_recommendInfo:getProperty("icon1")
				else
					self.ui.m_headNode:setScale(0.5)
				end
			end
			local pic1 = CCLoadSprite:call("createSprite", _picname, CCLoadSpriteType.CCLoadSpriteType_QUEST)
			pic1:setScaleX(153/pic1:getContentSize().width)
			pic1:setScaleY(118.0/pic1:getContentSize().height)
			self.ui.m_headNode:addChild(pic1)
			pic1:setAnchorPoint(ccp(0.5, 0.5))
		end

		local rewardIcon = ""
		self.r_type = -1
		local r_num = 0
		local rewardshow = self.m_recommendInfo:getProperty("rewardshow")
		if (rewardshow == "wood") then
			rewardIcon = "item400.png"
			self.r_type = RewardTypeConfig.R_WOOD
		elseif (rewardshow == "food") then
			rewardIcon = "item403.png"
			self.r_type = RewardTypeConfig.R_FOOD
		elseif (rewardshow == "iron") then
			rewardIcon = "item402.png"
			self.r_type = RewardTypeConfig.R_IRON
		elseif (rewardshow == "stone") then
			rewardIcon = "item401.png"
			self.r_type = RewardTypeConfig.R_STONE
		elseif (rewardshow == "gold") then
			rewardIcon = "item406.png"
			self.r_type = RewardTypeConfig.R_GOLD
		end

		self.ui.m_rewardIcon:removeAllChildren()
		self.ui.m_rewardNum:setVisible(false)

		local isGold = false
		if (self.m_recommendInfo:getProperty("reward")) then
			local count = self.m_recommendInfo:getProperty("reward"):count()
			for i = 0, count - 1, 1 do
				local dic = tolua.cast(self.m_recommendInfo:getProperty("reward"):objectAtIndex(i), "CCDictionary")
				local _type = dic:valueForKey("type"):intValue()
				if (_type == self.r_type) then
					isGold = true
					r_num = dic:valueForKey("value"):intValue()
					break
				end	
			end
		end

		if (isGold) then
			local rbg = CCLoadSprite:createSprite("BG_zhuangbeikuang_bai.png")
			rbg:setAnchorPoint(ccp(0.5, 0.5))
 			self.ui.m_rewardIcon:addChild(rbg)

			local rIcon = CCLoadSprite:createSprite(rewardIcon)
			rIcon:setAnchorPoint(ccp(0.5, 0.5))
 			self.ui.m_rewardIcon:addChild(rIcon)

 			self.ui.m_rewardIcon:setScale(0.5)

 			self.ui.m_rewardNum:setString(string.format("+%s", CC_ITOA_K(r_num)))
 			self.ui.m_rewardNum:setVisible(true)
 		end
 	end

 	if (CCCommonUtilsForLua:call("isFlip")) then
 		self.ui.m_headNode:setScaleX(self.ui.m_headNode:getScaleX() * -1)
 	end
 end

function QuestMainLayer:onPlayDropRD( obj )
	local iobj = tolua.cast(obj, "CCInteger")
	if (iobj) then
		local tr_type = iobj:getValue()
		if (tr_type > -1) then
			require "game.animation.DropRdAni"
			local dropCCB = DropRdAni:create(tr_type)
			if (CCCommonUtilsForLua:call("isIosAndroidPad")) then
				dropCCB:setScale(2.4)
			end
			self:addChild(dropCCB)
		end
	end
end

function QuestMainLayer:onTouchBegan( x, y )
	self.m_touchPoint = ccp(x, y)
	if (isTouchInside(self.ui.m_recommandBG, x, y)) then
		return true
	end

	if (m_guideKey == "AC_normal" and self.ui.m_listContainer and isTouchInside(self.ui.m_listContainer, x, y)) then
		return true
	end

	if (m_guideKey == "AC_stage" and self.ui.m_stageGuideNode and isTouchInside(self.ui.m_stageGuideNode, x, y)) then
		return true
	end

	if MoveDailyActiveCtrlInst:getMoveFlag() then
		if self.ui.m_tab_grey_1 and isTouchInside(self.ui.m_tab_grey_1,x,y) then
			return true
		end

		if self.ui.m_tab_grey_2 and isTouchInside(self.ui.m_tab_grey_2,x,y) then
			return true
		end
	end

	return false	
end

function QuestMainLayer:onTouchEnded( x, y )
	if (math.abs(self.m_touchPoint.y - y) > 30) then
		return
	end

	if (self.m_recommendInfo == nil) then
		return
	end

	if isTouchInside(self.ui.m_btnReward, x, y) then
		return
	end

	if (isTouchInside(self.ui.m_recommandBG, x, y) and self.m_refreshAni == false and MoveDailyActiveCtrlInst:isTaskPageVisible()) then
		SoundController:call("sharedSound"):call("playEffects", "ui_confirm")
		local QuestDetailView = Drequire("game.quest.QuestDetailView")
		local view = QuestDetailView:create(self.m_recommendInfo)
		PopupViewController:call("addPopupView", view, false, false)
	end

	if (m_guideKey == "AC_normal" and self.ui.m_listContainer and isTouchInside(self.ui.m_listContainer, x, y)) then
		m_guideKey = ""
		CCSafeNotificationCenter:call("postNotification", "guide_index_change", CCString:create("AC_normal"))
		MoveDailyActiveCtrlInst:passOneGuid("AC_normal")
	end

	if (m_guideKey == "AC_stage" and self.ui.m_stageGuideNode and isTouchInside(self.ui.m_stageGuideNode, x, y)) then
		m_guideKey = ""
		CCSafeNotificationCenter:call("postNotification", "guide_index_change", CCString:create("AC_stage"))
		MoveDailyActiveCtrlInst:passOneGuid("AC_stage")
	end

	if MoveDailyActiveCtrlInst:getMoveFlag() then

		if self.ui.m_tab_grey_1 and isTouchInside(self.ui.m_tab_grey_1,x,y) then
			self:toggleSwitch(1)
		end

		if self.ui.m_tab_grey_2 and isTouchInside(self.ui.m_tab_grey_2,x,y) then
			self:toggleSwitch(2)
		end
	end
end

function QuestMainLayer:flyStageParticle()
	if (worldPt.x == 0 and worldPt.y == 0) then
		return
	end

	if (self.ui.m_stageNode:isVisible() == false) then
		return 
	end

	self.m_particleStageNode:removeAllChildren()
	self.m_particleStageNode:stopAllActions()

	local pt = self:convertToNodeSpace(worldPt)
	self.m_particleStageNode:setPosition(pt)
	worldPt = cc.p(0, 0)

	local x, y = self.ui.m_particleNode:getPosition()
	local endPt = self.ui.m_particleNode:getParent():convertToWorldSpace(cc.p(x, y))
	endPt = self:convertToNodeSpace(endPt)

	local tmpStart = "Collection_expF_"
	local count = 3

	for i = 1, count, 1 do
		local particle = ParticleController:call("createParticle", tmpStart .. i)
		if (i == 1) then
			particle:setStartColor(ccc4f(1.0, 0.77, 0, 1.0))
			particle:setEndColor(ccc4(0, 0, 0, 0))
		elseif (i == 2) then
			particle:setStartColor(ccc4f(1.0, 0.55, 0, 1.0))
			particle:setEndColor(ccc4(1, 0.96, 0.5, 0))
		elseif (i == 3) then
			particle:setStartColor(ccc4f(1.0, 0.9, 0, 1.0))
			particle:setEndColor(ccc4(0, 0, 0, 0))
		end

		if (i == 2) then
			particle:setPositionType(0)
		else 
			particle:setPositionType(1)
		end
		self.m_particleStageNode:addChild(particle)
	end

	local function callback()
		self:flyStageEnd()
	end
	local func = cc.CallFunc:create(callback)
	local moveTo = cc.MoveTo:create(0.7, endPt)
	local easeExp = cc.EaseExponentialOut:create(moveTo)
	local delT = cc.DelayTime:create(0.2)
	local fadeOut = cc.FadeOut:create(0.1)

	local seqFadeout = cc.Sequence:create(delT, fadeOut)
	local spawn = cc.Spawn:create(easeExp, seqFadeout)
	self.m_particleStageNode:runAction(cc.Sequence:create(spawn, func))
end

function QuestMainLayer:flyStageEnd()
	self.m_particleStageNode:removeAllChildren()
	self:onUpdateStageInfo()
end

function QuestMainLayer:cellSizeForTable(table, idx)
	return 640, 110.0
end

function QuestMainLayer:tableCellAtIndex(table, idx)
	if (idx >= self.m_data:count()) then
		return
	end

	local cell = table:dequeueCell()
	local info = self.m_data:objectAtIndex(idx)
	if (info == nil) then
		return
	end

	if (idx < self.m_data:count()) then
		if (cell) then
			local node = cell:getChildByTag(666)
			if node ~= nil then
				node:setData(info, idx, self.ui.m_listContainer)
			end
		else
			local node = QuestViewCell:create(info, idx, self.ui.m_listContainer)
			node:setTag(666)
			cell = cc.TableViewCell:new()
        	cell:addChild(node)
		end
	end
	return cell
end

function QuestMainLayer:numberOfCellsInTableView(table)
	return self.m_data:count()
end

function QuestMainLayer:scrollViewDidScroll(view)
	local mindy = self.m_tabView:minContainerOffset().y
	local dy = self.m_tabView:getContentOffset().y
	if (dy < mindy) then
		self.m_tabView:setContentOffset(cc.p(0, mindy))
	end
end

function QuestMainLayer:getGuideNode(_key)
	local function callback()
		self:guideFunc()
	end
	local cb = CCCallFunc:create(callback)

	if (_key == "AC_back") then
		m_guideKey = _key
		local m_popupReturnBtn = UIComponent:call("getInstance"):getProperty("m_popupReturnBtn")
		return m_popupReturnBtn
	elseif (_key == "AC_reward") then
		if (self.m_recommendInfo and self.m_recommendInfo:getProperty("state") == QuestState.COMPLETE) then
			self.m_guideAutoSt = 0
			m_guideKey = _key
			return self.ui.m_btnReward
		else
			if (self.m_guideAutoSt == 0) then
				self.m_guideAutoSt = 1
				self:autoGuideNext()
			end
			return 
		end
	elseif (_key == "AC_normal") then
		m_guideKey = _key
		return self.ui.m_listContainer
	elseif (_key == "AC_stage") then
		m_guideKey = _key
		return self.ui.m_stageGuideNode
	end
end

function QuestMainLayer:guideFunc()
	if (m_guideKey == "AC_back") then
		CCSafeNotificationCenter:call("postNotification", "guide_index_change", CCString:create("AC_back"))
		MoveDailyActiveCtrlInst:passOneGuid("AC_back")
		self:closeSelf()
	elseif (m_guideKey == "AC_reward") then
		self:onRewardBtnClick()
	end	
end

function QuestMainLayer:autoGuideNext( dt )
	if (self.m_guideAutoSt == 1) then
		CCSafeNotificationCenter:call("postNotification", "guide_index_change", CCString:create("AC_reward"))
		MoveDailyActiveCtrlInst:passOneGuid("AC_reward")
	end
end

function QuestMainLayer:onClickStageBtn(pSender, pCCControllEvent)
	SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
	local curId = QuestController:call("getInstance"):getProperty("m_stageRdId")
	local rewardId = tonumber(CCCommonUtilsForLua:getPropByIdGroup("quest_phase",tostring(curId), "reward"))
	
	if (not QuestController:call("getInstance"):call("isStageRDExist", reward)) then
		self.m_waitInterfaceStage = GameController:call("showWaitInterface1", self.ui.m_stageBtn, -1)
		QuestController:call("getInstance"):call("startGetRewardById", rewardId)
		
		cc.UserDefault:getInstance():setBoolForKey("ArchievementGuideFinish", true)
		cc.UserDefault:getInstance():flush()
	else
		self:onRetRewardInfo()
	end
end

function QuestMainLayer:onUpdateStageInfo(obj)
	if (self.m_waitInterfaceStage ~= nil) then
		self.m_waitInterfaceStage:call("remove")
		self.m_waitInterfaceStage = nil
	end

	local curId = tostring(QuestController:call("getInstance"):getProperty("m_stageRdId"))
	local iconPath = CCCommonUtilsForLua:getPropByIdGroup("quest_phase",curId, "icon")
	if (iconPath == "" or (not CCCommonUtilsForLua:call("isTestPlatformAndServer", "quest_stage"))) then
		self.ui.m_stageNode:setVisible(false)
		return
	end

	local curNum = QuestController:call("getInstance"):getProperty("m_stageNum")
	local startNum = atoi(CCCommonUtilsForLua:getPropByIdGroup("quest_phase",curId, "para0"))
	local endNum = atoi(CCCommonUtilsForLua:getPropByIdGroup("quest_phase",curId, "para1"))

	self.ui.m_stageStartLabel:setString(tostring(math.max(0, curNum - startNum)))
	self.ui.m_stageEndLabel:setString(string.format(" / %d", endNum - startNum))

	local pro = (curNum - startNum) / (endNum - startNum)
	pro = math.min(pro, 1.0)
	pro = math.max(pro, 0)
	local clipSize = self.ui.m_stagePro:getContentSize()
	self.ui.m_stagePro:setScaleX(pro)

	self.ui.m_stageMoveNode:setPositionX(clipSize.width * pro)
	self.ui.m_boxIconNode:removeAllChildren()

	local icon = CCLoadSprite:createSprite("ICON_baoxiang01.png")
	self.ui.m_boxIconNode:addChild(icon)
	self.ui.m_boxIconNode:stopAllActions()
	self.ui.m_boxIconNode:setRotation(0)
	
	local hdScale = 1.0
	self.ui.m_boxIconNode:setScale(1.0 * hdScale)

	if (curNum >= endNum) then
		local dely = cc.DelayTime:create(1.0)
		local scaleTo1 = cc.ScaleTo:create(0.2, 1.0 * hdScale + 0.1)
		local scaleTo2 = cc.ScaleTo:create(0.2, 1.0 * hdScale)
		local ro1 = cc.RotateTo:create(0.1, -7.5)
		local ro2 = cc.RotateTo:create(0.1, 7.5)
		local ro3 = cc.RotateTo:create(0.1, 0)

		local seq = cc.Sequence:create(scaleTo1, ro1, ro2, ro3, scaleTo2, dely)
		self.ui.m_boxIconNode:runAction(CCRepeatForever:create(seq))

		local ArchievementGuideFinish = cc.UserDefault:getInstance():getBoolForKey("ArchievementGuideFinish", false);
		cc.UserDefault:getInstance():flush()

		if (not ArchievementGuideFinish) then
			self:onShowHand(0)
		end
	else
		CCCommonUtilsForLua:call("setSpriteGray", icon, true)
	end
end

function QuestMainLayer:onStageRdUpdate( obj )
	if (self.m_waitInterfaceStage ~= nil) then
		self.m_waitInterfaceStage:call("remove")
		self.m_waitInterfaceStage = nil
	end
	self:flyStageParticle()
end


function QuestMainLayer:onRetRewardInfo( obj )
	if (self.m_waitInterfaceStage ~= nil) then
		self.m_waitInterfaceStage:call("remove")
		self.m_waitInterfaceStage = nil
	end

	local curId = tostring(QuestController:call("getInstance"):getProperty("m_stageRdId"))
	local rewardId = atoi(CCCommonUtilsForLua:getPropByIdGroup("quest_phase",curId, "reward"))
	local curNum = QuestController:call("getInstance"):getProperty("m_stageNum")
	local endNum = atoi(CCCommonUtilsForLua:getPropByIdGroup("quest_phase",curId, "para1"))

	local rd = QuestController:call("getInstance"):call("getStageRDById", rewardId)
	local view = Drequire("game.quest.QuestRewardInfoView"):create(rd)
	if curNum < endNum then
		view:setCallback(nil, getLang("confirm"), getLang("2000291", tostring(endNum - curNum)))
	else
		local function callback()
			self:getStageRd()
		end
		view:setCallback(callback, getLang("107516"), getLang("133251"))
		view:showTitle()
	end

	PopupViewController:call("addPopupView", view)
end

function QuestMainLayer:getStageRd()
	self.m_waitInterfaceStage = GameController:call("showWaitInterface1", self.ui.m_stageBtn, -1)
	QuestController:call("getInstance"):call("startGetStageRd")
	GameController:call("getInstance"):call("callXCApi", "action=questStageRd_click")
	FBUtiliesInLua:call("addEvent_questStageRd_click")	
end

function QuestMainLayer:onShowHand( posx )
	if (self.m_flyArrow:isVisible()) then
		return
	end
	self.m_flyArrow:stopAllActions()
	self.m_flyArrow:setPosition(cc.p(posx, 0))
	self.m_flyArrow:setVisible(true)

	local moveBy = cc.MoveBy:create(0.5, cc.p(20, -30))
	local moveRBy = cc.MoveBy:create(0.5, cc.p(-20, 30))
	local fadeAction = cc.Sequence:create(moveBy, moveRBy)
	local fadeForever = cc.RepeatForever:create(fadeAction)
	self.m_flyArrow:runAction(fadeForever)

	local particle1 = ParticleController:call("createParticle", "FingerHit")
	particle1:setPosition(ccp(posx, 0))
	self.m_arrowPar:addChild(particle1)

	local function callback()
		self:hideFlyArrow()
	end
	performWithDelay(self.ui.m_stageEndLabel, callback, 5.0)
end

function QuestMainLayer:hideFlyArrow()
	self.m_flyArrow:setVisible(false)
	self.m_flyArrow:stopAllActions()
	self.m_arrowPar:removeAllChildren()
end

function QuestMainLayer:sortQuestInfo()
	local arr = CCArray:create()
	local currentAchList = QuestController:call("getInstance"):getProperty("currentAchList")
	for k, v in ipairs4ScatteredT(currentAchList) do
		local continue = false

		if (self.m_recommendInfo ~= nil) then
			local itemId = self.m_recommendInfo:getProperty("itemId")
			if itemId == v:getProperty("itemId") then
				continue = true
			end
		end

		if continue == false then
			if v:getProperty("order2") <= 0 then
				continue = true
			end

			if continue == false then
				arr:addObject(v)
			end
		end
	end

	local num = arr:count() - 1
	for j = 0, num - 1, 1 do
		for i = 0, num - j - 1, 1 do
			local quest1 = arr:objectAtIndex(i)
			local quest2 = arr:objectAtIndex(i + 1)
			local order1 = quest1:getProperty("order2")
			local order2 = quest2:getProperty("order2")
			local state1 = quest1:getProperty("state")
			local state2 = quest2:getProperty("state")
			if (order1 > order2 or (state1 == QuestState.ACCEPT and state2 ~= QuestState.ACCEPT)) then
				arr:swap(i, i + 1)
			end
		end
	end

	local len = arr:count()
	len = len > 4 and 4 or len
	for i = 0, len - 1, 1 do
		self.m_data:addObject(arr:objectAtIndex(i))
	end
end

function QuestMainLayer:newSortQuestInfo()
	local len = 4
	local i = 0
	local j = 0
	local m_stageRdId = QuestController:call("getInstance"):getProperty("m_stageRdId")
	local speAchArray = QuestController:call("getInstance"):getProperty("speAchArray")
	local castleAchArray = QuestController:call("getInstance"):getProperty("castleAchArray")
	local worldAchArray = QuestController:call("getInstance"):getProperty("worldAchArray")
	local monsterAchArray = QuestController:call("getInstance"):getProperty("monsterAchArray")
	local otherAchArray = QuestController:call("getInstance"):getProperty("otherAchArray")

	local count1 = speAchArray:count()
	local count2 = castleAchArray:count()
	local count3 = worldAchArray:count()
	local count4 = monsterAchArray:count()
	local count5 = otherAchArray:count()

	local count = math.max(count1, count2, count3, count4, count5)

	while( i < len and j < count)
	do
		if (count1 > j and i < len) then
			self.m_data:addObject(tolua.cast(speAchArray:objectAtIndex(j),"cc.Ref"))
			i = i + 1
		end
		
		if (count2 > j and i < len) then
			self.m_data:addObject(tolua.cast(castleAchArray:objectAtIndex(j),"cc.Ref"))
			i = i + 1
		end

		if (count3 > j and i < len) then
			self.m_data:addObject(tolua.cast(worldAchArray:objectAtIndex(j),"cc.Ref"))
			i = i + 1
		end

		if (count4 > j and i < len) then
			self.m_data:addObject(tolua.cast(monsterAchArray:objectAtIndex(j),"cc.Ref"))
			i = i + 1
		end

		if (count5 > j and i < len) then
			self.m_data:addObject(tolua.cast(otherAchArray:objectAtIndex(j),"cc.Ref"))
			i = i + 1
		end

		j = j + 1
	end

	local num = self.m_data:count() - 1
	for j = 0, num - 1, 1 do
		for i = 0, num - j - 1, 1 do
			local quest1 = self.m_data:objectAtIndex(i)
			local quest2 = self.m_data:objectAtIndex(i + 1)
			if (quest1:getProperty("state") ~= QuestState.COMPLETE and quest2:getProperty("state") == QuestState.COMPLETE) then
				self.m_data:swap(i, i + 1)
			end
		end
	end
end

-------------------------------------------------------------------------------------------------------


function QuestViewCell:create(info, index, clickArea)
	local view = QuestViewCell.new()
  	if view:initView(info, index, clickArea) == true then
    	return view
  	end
  	return nil
end

function  QuestViewCell:initView(info, index, clickArea)
	local proxy = cc.CCBProxy:create()
  	local ccbiURL = "QuestCellTask_v2.ccbi"
  	local bg = CCBReaderLoad(ccbiURL, proxy, self)
  	local size = bg:getContentSize()
  	self:setContentSize(size)
  	self:addChild(bg)
  	CCCommonUtilsForLua:call("setButtonTitle", self.m_btnReward, getLang("107516"))	--107516=领奖
  	self.m_waitInterface = nil
  	self.m_rewardClick = false
  	self.m_playAnimation = false
  	self.m_clickArea = clickArea
  	self.animationManager = ccb["QuestMainLuaCell"]["mAnimationManager"]
  	self:setData(info, index)

  	self.touchLayer = cc.Layer:create()
	self:addChild(self.touchLayer)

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

	return true
end

function QuestViewCell:getGuideNode()
	if( self.ui.m_btnReward and self.ui.m_btnReward:isVisible() and self.ui.m_btnReward:isEnabled()) then
		return self.ui.m_btnReward
	end
end

function QuestViewCell:setData(info, index)
  	self.m_info = info
  	self.m_index = index

  	if (self.m_index == m_changeIndex) then
  		local function callback()
  			self:animationCallBack()
  		end
  		--可能出错
  		self.animationManager:setAnimationCompletedCallback(callback)
  		self.animationManager:runAnimationsForSequenceNamed("2")
  	else
  		self:refresh()
  	end
end

function QuestViewCell:animationCallBack()
	m_changeIndex = -1
	self:refresh()
end

function QuestViewCell:refresh()
	self.m_rewardClick = false
	self.m_picHead:removeAllChildren()
	self.m_picHead:setScale(1.0)
	if (self.m_waitInterface ~= nil) then
		self.m_waitInterface:call("remove")
		self.m_waitInterface = nil
	end

	local _state = self.m_info:getProperty("state")
	self.v_isGoto = false
	if (_state == QuestState.COMPLETE) then
		self.m_btnGoTo:setVisible(false)
		self.m_btnReward:setVisible(true)

		local itemId = self.m_info:getProperty("itemId")
		if (itemId == "2900101" or itemId == "2900102" or itemId == "2900103") then
			if (itemId == "2900102") then
				CCCommonUtilsForLua:call("setButtonTitle", self.m_btnReward, getLang("133109"))	--133109=完成
			else
				CCCommonUtilsForLua:call("setButtonTitle", self.m_btnReward, getLang("107516"))	--107516=领奖
			end
		end
	else
		self.m_btnGoTo:setVisible(true)
		self.m_btnReward:setVisible(false)
		if CCCommonUtilsForLua:isFunOpenByKey("normaltasks_jump") then
			local _go = self.m_info:getProperty("go")
			local _goType = self.m_info:getProperty("gotype")
			if _go > 0 and _goType > 0 then
				self.v_isGoto = true
				CCCommonUtilsForLua:call("setButtonTitle", self.m_btnGoTo, getLang("2000214"))	--2000214=前往
			else
				CCCommonUtilsForLua:call("setButtonTitle", self.m_btnGoTo, getLang("164396"))	--164396=查看
			end
		else
			CCCommonUtilsForLua:call("setButtonTitle", self.m_btnGoTo, getLang("164396"))		--164396=查看
		end
	end

	local curValue = self.m_info:getProperty("curValue")
	local maxValue = self.m_info:getProperty("maxValue")

	if (curValue >= maxValue) then
		self.m_btnReward:setVisible(true)
		self.m_btnGoTo:setVisible(false)
	end

	self.m_nameTxt:setString(self.m_info:getProperty("name"))
	fitMarqueeStyle(self.m_nameTxt)

	local str = string.format("%d/%d", math.min(curValue, maxValue), maxValue)
	local pic1 = nil
	local icon1 = self.m_info:getProperty("icon1")
	if (icon1 ~= "") then
		local _picname = icon1
		if (CCCommonUtilsForLua:call("isIosAndroidPad")) then
			local _strvet = string.split(icon1, ".")
			_picname = _strvet[1] .. "_hd." .. _strvet[2]
			local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(_picname)
			if (not frame) then
				_picname = icon1
			else
				self.m_picHead:setScale(0.5)
			end
		end
		pic1 = CCLoadSprite:call("createSprite", _picname, CCLoadSpriteType.CCLoadSpriteType_QUEST)
		pic1:setAnchorPoint(ccp(0.5, 0.5))
		pic1:setScaleX(130/pic1:getContentSize().width)
		pic1:setScaleY(100/pic1:getContentSize().height)
		self.m_picHead:addChild(pic1)
	end

	local pro  = curValue / maxValue
	pro = math.min(pro, 1)
	
	self.m_progress:setScaleX(pro)
	self.m_progressTxt:setString(str)
	checkIsShowSpecial(self.m_info:getProperty("num_show") , curValue , maxValue , self.m_progressTxt , self.m_progress)

	CCCommonUtilsForLua:call("setButtonSprite", self.m_btnReward, "BTN_lvanniu.png")
	
	local itemId = self.m_info:getProperty("itemId")
	local state = self.m_info:getProperty("state")
	if ((itemId == "2900101" or itemId == "2900102" or itemId == "2900103") and state == QuestState.ACCEPT) then
		CCCommonUtilsForLua:call("setButtonTitle", self.m_btnReward, getLang("200214"))
		self.m_btnGoTo:setEnabled(false)		
 		self.m_btnGoTo:setVisible(false)
 		self.m_btnReward:setVisible(true)
 		CCCommonUtilsForLua:call("setButtonSprite", self.m_btnReward, "BTN_huanganniu.png")
 		CCCommonUtilsForLua:call("setButtonTitle", self.m_btnReward, getLang("103658"))	--103658=跳转
 	end

 	if (CCCommonUtilsForLua:call("isFlip")) then
 		self.m_picHead:setScaleX(self.m_picHead:getScaleX() * -1)
 	end
end

function QuestViewCell:onGoToBtnClick()
	SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
	--【Awen】如果未完成可前往就跳转 
	if CCCommonUtilsForLua:isFunOpenByKey("normaltasks_jump") and self.v_isGoto then
		PopupViewController:call("removeAllPopupView")
		QuestController:call("goToQuestTarget", self.m_info)
	else
		local QuestDetailView = Drequire("game.quest.QuestDetailView")
		local view = QuestDetailView:create(self.m_info)
		PopupViewController:call("addPopupView", view, false, false)
	end
end

function QuestViewCell:onTouchBegan(x, y)
	self.m_touchPoint = ccp(x, y)

	if (m_guideKey == "AC_normal") then
		return false
	end

	if (isTouchInside(self.m_cellBG, x, y) and isTouchInside(self.m_clickArea, x, y)) then
		return true
	end

	return false	
end

function QuestViewCell:onTouchEnded(x, y)
	if (math.abs(self.m_touchPoint.y - y) > 30) then
		return
	end

	if isTouchInside(self.m_btnReward, x, y) then
		return
	end

	if (isTouchInside(self.m_cellBG, x, y) and isTouchInside(self.m_clickArea, x, y)) and MoveDailyActiveCtrlInst:isTaskPageVisible() then
		SoundController:call("sharedSound"):call("playEffects", "ui_confirm")
		local QuestDetailView = Drequire("game.quest.QuestDetailView")
		local view = QuestDetailView:create(self.m_info)
		PopupViewController:call("getInstance"):call("addPopupView", view, false, false)
	end	
end

function QuestViewCell:onRewardBtnClick()
	SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
	local itemId = self.m_info:getProperty("itemId")
	local state = self.m_info:getProperty("state")
	if ( (itemId == "2900102" or itemId == "2900101") and state == QuestState.ACCEPT ) then
		local para = 1
		if (itemId == "2900102") then
			para = 2
			GameController:call("getInstance"):call("gotoFaceBookLike")
		else
			para1 = 1
			GameController:call("getInstance"):call("updateVersion")
		end

		require("game.command.FSTaskCmd")
		local cmd = FSTaskCmd.create(para)
		cmd:send()

		CCCommonUtilsForLua:call("setButtonTitle", self.m_btnReward, getLang("107516"))
		return
	end

	if (itemId == "2900103" and state == QuestState.ACCEPT) then
		local dict = CCDictionary:create()
    	dict:setObject(CCString:create("GoldExchangeView_NEW"), "name")
    	LuaController:call("openPopViewInLua", dict)
		return
	end

	if (self.m_rewardClick or QuestController:call("getInstance"):getProperty("isGettingReward")) then
		return
	end

	local r_type = -1
	local rewardshow = self.m_info:getProperty("rewardshow")
	if (rewardshow == "wood") then
		r_type = RewardTypeConfig.R_WOOD
	elseif (rewardshow == "food") then
		r_type = RewardTypeConfig.R_FOOD
	elseif (rewardshow == "iron") then
		r_type = RewardTypeConfig.R_IRON
	elseif (rewardshow == "stone") then
		r_type = RewardTypeConfig.R_STONE
	elseif (rewardshow == "gold") then
		r_type = RewardTypeConfig.R_GOLD
	end

	if (r_type > -1) then
		CCSafeNotificationCenter:call("postNotification", MSG_PLAY_DROP_RD, CCInteger:create(r_type))
	end

	m_changeIndex = self.m_index
	self.m_rewardClick = true
	self.m_waitInterface = GameController:call("showWaitInterface1", self.m_btnReward, -1)
	local x, y = self.m_btnReward:getPosition()
	worldPt = self.m_btnReward:getParent():convertToWorldSpace(ccp(x, y))
	QuestController:call("getInstance"):call("getReward", itemId)
	CCSafeNotificationCenter:call("postNotification", "guide_index_change", CCString:create("AC_reward"))	
	MoveDailyActiveCtrlInst:passOneGuid("AC_reward")
end

return QuestMainLayer
