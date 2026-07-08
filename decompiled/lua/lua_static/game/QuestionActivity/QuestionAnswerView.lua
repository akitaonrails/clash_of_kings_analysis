
local QuestionAnswerView = class("QuestionAnswerView", function() return PopupBaseView:call("create") end)

QuestionAnswerView.__index = QuestionAnswerView

--------------------

function QuestionAnswerView:create (data)
	local view = QuestionAnswerView.new()
    Drequire("game.QuestionActivity.QuestionAnswerView_ui"):create(view,1)
	if view:initView(data) == false then
		return nil
	end
  	return view
end


function QuestionAnswerView:initView (data)
	dump(data, "QuestionAnswerView:initView")
	self.m_answerRefreshTime = -1000
	local data = data
	self.m_info = {}
	self.m_questions = {}
	self.m_endTime = 0
	self.m_aniStatus = 0
	-- local cmd = QuestionDetailCmd.create()
	-- cmd:send()
	self:getDetailCallBack(data)
	self.touchLayer = cc.Layer:create()
	self:addChild(self.touchLayer)
	local function touchHandle( eventType, x, y )
		if eventType == "began" then
			return self:onTouchBegan(x, y)
		elseif eventType == "moved" then  
			return self:onTouchMoved(x, y)  
		else  
			return self:onTouchEnded(x, y)  
		end
	end
	self.touchLayer:registerScriptTouchHandler(touchHandle)
	self.touchLayer:setTouchEnabled(true)
	self.touchLayer:setSwallowsTouches(false)
	self:refreshView()

    local isPad = CCCommonUtilsForLua:isIosAndroidPad()
    if isPad then
    	self.ui.m_belowNode:setScale(0.8)
    end

	local aniName = "daiji"
    local utils = cc.FileUtils:getInstance()
    local wpath = utils:getWritablePath()
    local dpath = wpath .. "dresource/"
    
    json = dpath .. "ui_dati.json"
    atlas = dpath .. "sk_dati_face.atlas"
    
    if cc.FileUtils:getInstance():isFileExist(json) == false or cc.FileUtils:getInstance():isFileExist(atlas) == false then 
        return
    end
    
    self.animationObj1 = IFSkeletonAnimation:call("create", json, atlas)
    if self.animationObj1 then 
        self.animationObj1:setPosition(0,-30) 
        self.ui.m_picNode:addChild(self.animationObj1)
        self:setAnimationByName(tostring(aniName), true)
    end

    
    return true
end

function QuestionAnswerView:refreshView()
	
end

function QuestionAnswerView:setAnimationByName(aniName, beCircle)
	if self.animationObj1 then 
		if self.lastAniName ~= aniName then
			self.animationObj1:setAnimation(0, tostring(aniName), beCircle)
		end
		self.lastAniName = aniName
	end
end


function QuestionAnswerView:setAnimation(  )
	local aniName = ""
	if self.m_aniStatus == 0 then 
		aniName = "daiji"
	-- elseif self.m_aniStatus == 1 then 
	-- 	aniName = "dadui"
	-- elseif self.m_aniStatus == 2 then 
	-- 	aniName = "dacuo"
	end

	local beCircle = (aniName == "daiji")
	self:setAnimationByName(tostring(aniName), beCircle)
end

function QuestionAnswerView:getCallBack( dictTable, dict )
	local tbl = {}
	tbl = dictToLuaTable(dictTable)
	dump(tbl, "QuestionAnswerView:getCallBack")
	local answer = tonumber(tbl.answer or 1)
	local isRight = false
	if self.m_answer == answer then
		isRight = true
		self.m_aniStatus = 1
		self:setAnimationByName("dadui", false)
	else
		self.m_aniStatus = 2
		self:setAnimationByName("dacuo", false)
	end
	local greenSprites = {self.ui.m_aGSprite, self.ui.m_bGSprite, self.ui.m_cGSprite, self.ui.m_dGSprite}
	local redSprites =   {self.ui.m_aRSprite, self.ui.m_bRSprite, self.ui.m_cRSprite, self.ui.m_dRSprite}
	local yesSprites =   {self.ui.m_aYSprite, self.ui.m_bYSprite, self.ui.m_cYSprite, self.ui.m_dYSprite}
	local noSprites =    {self.ui.m_aNSprite, self.ui.m_bNSprite, self.ui.m_cNSprite, self.ui.m_dNSprite}
	for i = 1, 4 do
		greenSprites[i]:setVisible(false)
		yesSprites[i]:setVisible(false)
		redSprites[i]:setVisible(false)
		noSprites[i]:setVisible(false)
	end
	if greenSprites[answer] then -- 正确答案一定标绿
		greenSprites[answer]:setVisible(true)
		yesSprites[answer]:setVisible(true)
	end
	if not isRight and redSprites[self.m_answer] then -- 如果答错，错误标红
		redSprites[self.m_answer]:setVisible(true)
		noSprites[self.m_answer]:setVisible(true)
	end
	self.m_continuedRight = tbl.continuedRight
	self.m_helpNumber = tbl.helpNumber
	self.ui.m_cardNumLabel:setString(tostring(self.m_helpNumber))
	self.ui.m_cardLabe:setString(getLang("4510059",tostring(self.m_helpNumber)))
	self.ui.m_ansLabel:setString(getLang("4510062", tbl.continuedRight))
	self.ui.m_scoLabel:setString(getLang("4510063",tbl.score))
end

function QuestionAnswerView:getHelpCallBack( dictTable )
	local tbl = dictToLuaTable(dictTable)
	-- dump(tbl, "QuestionAnswerView:getHelpCallBack")
	local answer = tbl.answer
	if answer == "1" then
		self.ui.m_aGSprite:setVisible(true)
		self.ui.m_aYSprite:setVisible(true)
	elseif answer == "2" then
		self.ui.m_bGSprite:setVisible(true)
		self.ui.m_bYSprite:setVisible(true)
	elseif answer == "3" then
		self.ui.m_cGSprite:setVisible(true)
		self.ui.m_cYSprite:setVisible(true)
	elseif answer == "4" then
		self.ui.m_dGSprite:setVisible(true)
		self.ui.m_dYSprite:setVisible(true)
	end
	self.m_continuedRight = tbl.continuedRight
	self.m_helpNumber = tbl.helpNumber
	self.ui.m_cardNumLabel:setString(tostring(self.m_helpNumber))
	self.ui.m_cardLabe:setString(getLang("4510059",tostring(self.m_helpNumber)))
	self.ui.m_ansLabel:setString(getLang("4510062", tbl.continuedRight))
	self.ui.m_scoLabel:setString(getLang("4510063",tbl.score))
end

function QuestionAnswerView:getInitCallBack (dictTable, dict)
	local tbl = {}
	tbl = dictToLuaTable(dictTable)
	dump(tbl, "QuestionAnswerView:getInitCallBack")
	if 2 == tonumber(tbl.activityType) then
		self:getResultCallBack(tbl)
		return
	end

	if tbl.questions then
		self.m_info.questions = tbl.questions
	end
	if tbl.index then
		self.m_info.index = tonumber(tbl.index+1)
	end

	if self.m_info.questions then
		self.m_questions = string.split(self.m_info.questions, "|")
		self.m_Allcount = #self.m_questions
		self.m_count = tonumber(self.m_info.index)
		self.m_continuedRight = 0
		self.m_helpNumber = 0
		self.ui.m_titleLabel:setString(getLang("4510071", self.m_count))
		local des = CCCommonUtilsForLua:getPropById(self.m_questions[self.m_count], "des")
		-- MyPrint("rdsfsfsf", des)
		self.ui.m_desLabel:setString(getLang(des))
		local buttonDesStr = CCCommonUtilsForLua:getPropById(self.m_questions[self.m_count], "des_choice")
		self.m_questionId = self.m_questions[self.m_count]
		local buttonDesVecTmp = string.split(buttonDesStr, "|")
		local buttonDesVec = {}
		if #buttonDesVecTmp == 2 then
			self.ui.m_aButtonNode:setVisible(true)
			self.ui.m_bButtonNode:setVisible(true)
			self.ui.m_cButtonNode:setVisible(false)
			self.ui.m_dButtonNode:setVisible(false)
		elseif #buttonDesVecTmp == 3 then 
			self.ui.m_aButtonNode:setVisible(true)
			self.ui.m_bButtonNode:setVisible(true)
			self.ui.m_cButtonNode:setVisible(true)
			self.ui.m_dButtonNode:setVisible(false)
		elseif #buttonDesVecTmp == 4 then
			self.ui.m_aButtonNode:setVisible(true)
			self.ui.m_bButtonNode:setVisible(true)
			self.ui.m_cButtonNode:setVisible(true)
			self.ui.m_dButtonNode:setVisible(true)
		end
		for i=1, #buttonDesVecTmp do 
			local tmp = string.split(buttonDesVecTmp[i], ";")
			if #tmp == 2 then 
				buttonDesVec[tonumber(tmp[1])] = tmp[2]
				if i == 1 then 
					self.ui.m_aDesLabel:setString(getLang(tmp[2]))
				elseif i == 2 then
					self.ui.m_bDesLabel:setString(getLang(tmp[2])) 
				elseif i == 3 then 
					self.ui.m_cDesLabel:setString(getLang(tmp[2]))
				elseif i == 4 then 
					self.ui.m_dDesLabel:setString(getLang(tmp[2]))
				end
			end
		end
	end
	self.m_helpNumber = tbl.helpNumber
	self.ui.m_cardNumLabel:setString(tostring(self.m_helpNumber))
	self.ui.m_cardLabe:setString(getLang("4510059",tostring(self.m_helpNumber)))
	self:initButton()

	self.ui.m_ansLabel:setString(getLang("4510062", tbl.continuedRight))
	self.ui.m_scoLabel:setString(getLang("4510063",tbl.score))

	if tbl.endTime then
		self.m_endTime = tonumber(tbl.endTime) / 1000
		local now = getTimeStamp()
		if now > self.m_endTime then
			self:onClickClose()
		end
	end
end

function QuestionAnswerView:initButton(  )
	self.ui.m_aGSprite:setVisible(false)
	self.ui.m_aYSprite:setVisible(false)
	self.ui.m_aRSprite:setVisible(false)
	self.ui.m_aNSprite:setVisible(false)
	self.ui.m_bGSprite:setVisible(false)
	self.ui.m_bYSprite:setVisible(false)
	self.ui.m_bRSprite:setVisible(false)
	self.ui.m_bNSprite:setVisible(false)
	self.ui.m_cGSprite:setVisible(false)
	self.ui.m_cYSprite:setVisible(false)
	self.ui.m_cRSprite:setVisible(false)
	self.ui.m_cNSprite:setVisible(false)
	self.ui.m_dGSprite:setVisible(false)
	self.ui.m_dYSprite:setVisible(false)
	self.ui.m_dRSprite:setVisible(false)
	self.ui.m_dNSprite:setVisible(false)
	self.ui.m_ingNode:setVisible(true)
	self.ui.m_overNode:setVisible(false)
	self.ui.m_aLabel:setString("A")
	self.ui.m_bLabel:setString("B")
	self.ui.m_cLabel:setString("C")
	self.ui.m_dLabel:setString("D")
	self.ui.m_aButton:setEnabled(true)
	self.ui.m_bButton:setEnabled(true)
	self.ui.m_cButton:setEnabled(true)
	self.ui.m_dButton:setEnabled(true)
	MyPrint("QuestionAnswerView:initButton", self.m_helpNumber)
	if tonumber(self.m_helpNumber) > 0 then
		self.ui.m_cardButton:setEnabled(true)
	else
		self.ui.m_cardButton:setEnabled(false)
	end
end

function QuestionAnswerView:lockBtns ()
	self.ui.m_aButton:setEnabled(false)
	self.ui.m_bButton:setEnabled(false)
	self.ui.m_cButton:setEnabled(false)
	self.ui.m_dButton:setEnabled(false)
	self.ui.m_cardButton:setEnabled(false)
end

function QuestionAnswerView:getDetailCallBack (dictTable)
	local tbl = dictTable
	-- dump(tbl, "QuestionAnswerView:getDetailCallBack")
	if tbl and tbl.activityType then 
		if tonumber(tbl.activityType) == 0 or tonumber(tbl.activityType) == 1 then 
			self.ui.m_ingNode:setVisible(true)
			self.ui.m_overNode:setVisible(false)
			local cmd = Drequire('game.QuestionActivity.QuestionActivityCmd')('info')
			cmd:send()
		elseif tonumber(tbl.activityType) == 2 then
			self:getResultCallBack(tbl)
		end
	end
	
end

function QuestionAnswerView:goNextQuestion( timeEnd )
	self.m_answerRefreshTime = -1000
	self.m_aniStatus = 0
	if self.m_count < self.m_Allcount then 
		self.m_count = self.m_count + 1
		self.ui.m_titleLabel:setString(getLang("4510071", self.m_count))
		local des = CCCommonUtilsForLua:getPropById(self.m_questions[self.m_count], "des")
		self.ui.m_desLabel:setString(getLang(des))
		local buttonDesStr = CCCommonUtilsForLua:getPropById(self.m_questions[self.m_count], "des_choice")
		self.m_questionId = self.m_questions[self.m_count]
		local buttonDesVecTmp = string.split(buttonDesStr, "|")
		local buttonDesVec = {}
		MyPrint("sdfsdfsfd", #buttonDesVecTmp)
		if #buttonDesVecTmp == 2 then
			self.ui.m_aButtonNode:setVisible(true)
			self.ui.m_bButtonNode:setVisible(true)
			self.ui.m_cButtonNode:setVisible(false)
			self.ui.m_dButtonNode:setVisible(false)
		elseif #buttonDesVecTmp == 3 then 
			self.ui.m_aButtonNode:setVisible(true)
			self.ui.m_bButtonNode:setVisible(true)
			self.ui.m_cButtonNode:setVisible(true)
			self.ui.m_dButtonNode:setVisible(false)
		elseif #buttonDesVecTmp == 4 then
			self.ui.m_aButtonNode:setVisible(true)
			self.ui.m_bButtonNode:setVisible(true)
			self.ui.m_cButtonNode:setVisible(true)
			self.ui.m_dButtonNode:setVisible(true)
		end
		for i=1, #buttonDesVecTmp do 
			local tmp = string.split(buttonDesVecTmp[i], ";")
			if #tmp == 2 then 
				buttonDesVec[tonumber(tmp[1])] = tmp[2]
				if i == 1 then 
					self.ui.m_aDesLabel:setString(getLang(tmp[2]))
				elseif i == 2 then
					self.ui.m_bDesLabel:setString(getLang(tmp[2])) 
				elseif i == 3 then 
					self.ui.m_cDesLabel:setString(getLang(tmp[2]))
				elseif i == 4 then 
					self.ui.m_dDesLabel:setString(getLang(tmp[2]))
				end
			end
		end
		self:initButton()
		self:setAnimation()
	else
		if timeEnd and not self.m_req_info_end then
			self.m_req_info_end = true
			local cmd = Drequire('game.QuestionActivity.QuestionActivityCmd')('info')
			cmd:send()
		end
	end
end

function QuestionAnswerView:getDesignation (score)
	local xmlData = CCCommonUtilsForLua:getGroupByKey("k_question_reward")
	local ret = ""
	for k, v in pairs(xmlData) do
		local tmp = string.split(v.score, ";")
		if #tmp == 2 then 
			if tonumber(tmp[1]) <= score and tonumber(tmp[2]) >= score then
				ret = v.title
			end
		end
	end
	return ret
end

function QuestionAnswerView:getResultCallBack (tbl)
	-- dump(tbl, "QuestionAnswerView:getResultCallBack")
	self.ui.m_ingNode:setVisible(false)
	self.ui.m_overNode:setVisible(true)
	self.ui.m_eTitleLabel:setString(getLang("4510064"))
	self.ui.m_overLabel1:setString(getLang("4510065", tbl.correctNum))
	self.ui.m_overLabel2:setString(getLang("4510063", tbl.score))
	self.ui.m_overLabel3:setString(getLang("4510066", tbl.continueMax))
	local designation = self:getDesignation(tonumber(tbl.score))
	self.ui.m_overLabel4:setString(getLang("4510067", getLang(designation)))
	self.ui.m_rewardSp:setSpriteFrame(CCLoadSprite:call("loadResource",
		 '0' == tbl.isRewarded and "ICON_dati_reward0.png" or "ICON_dati_reward.png"))
end

function QuestionAnswerView:getRewardCallBack( dictTable )
	local tbl = dictToLuaTable(dictTable)
	-- dump(tbl, "QuestionAnswerView:getRewardCallBack")
	self.ui.m_rewardSp:setSpriteFrame(CCLoadSprite:call("loadResource", "ICON_dati_reward.png"))
end

function QuestionAnswerView:getRankCallBack(dictTable)
	local tbl = dictToLuaTable(dictTable)
	-- dump(tbl, "QuestionAnswerView:getRankCallBack")
end


function QuestionAnswerView:updateTime( dt )
	-- self:setAnimation()
	local now = getTimeStamp()
	MyPrint("QuestionAnswerView:updateTime", now, self.m_endTime)
	if self.m_answerRefreshTime > 0 then 
		MyPrint("QuestionAnswerView:updateTime22", self.m_answerRefreshTime) 
	end
	if now < self.m_endTime then 
		self.ui.m_timeLabel:setString(CC_SECTOA(self.m_endTime - now))
	end
	if self.m_answerRefreshTime < 3 then
		self.m_answerRefreshTime = self.m_answerRefreshTime+1
	else
		self:goNextQuestion(true)
	end

	if now >= self.m_endTime then
		if self.m_req_info_end then
			return
		end
		self.m_req_info_end = true
		local cmd = Drequire('game.QuestionActivity.QuestionActivityCmd')('info')
		cmd:send()
	end
end

function QuestionAnswerView:onEnter(  )
	self.m_entryId = self:getScheduler():scheduleScriptFunc(function(dt) self:updateTime(dt) end, 1, false)
	-- self.m_entryId2 = self:getScheduler():scheduleScriptFunc(function(dt) self:setAnimation(dt) end, 2, false)
	registerScriptObserver(self, self.getHelpCallBack, "question_help_refresh")
	registerScriptObserver(self, self.getCallBack, "question_answer_refresh")
	registerScriptObserver(self, self.getInitCallBack, "question_answer_init")
	registerScriptObserver(self, self.getRewardCallBack, "question_reward_refresh")
	registerScriptObserver(self, self.getRankCallBack, "question_rank_refresh")
end

function QuestionAnswerView:onExit(  )
	self:getScheduler():unscheduleScriptEntry(self.m_entryId)
	-- self:getScheduler():unscheduleScriptEntry(self.m_entryId2)
	unregisterScriptObserver(self, "question_answer_refresh")
	unregisterScriptObserver(self, "question_help_refresh")
	unregisterScriptObserver(self, "question_answer_init")
	unregisterScriptObserver(self, "question_reward_refresh")
	unregisterScriptObserver(self, "question_rank_refresh")
end

function QuestionAnswerView:onClickClose(  )
	PopupViewController:call("removeAllPopupView")
	-- self:call("closeSelf")
end

function QuestionAnswerView:onTouchBegan( x, y )
	
end

function QuestionAnswerView:onTouchMoved( x, y )
	
end

function QuestionAnswerView:onTouchEnded( x, y )

end
function QuestionAnswerView:onAButtonClick(  )
	self.m_answerRefreshTime = 0
	self.m_answer = 1
	self:lockBtns()
	local cmd = Drequire('game.QuestionActivity.QuestionActivityCmd')('answer', self.m_questionId, "1", self.m_count-1)
	cmd:send()
end
function QuestionAnswerView:onBButtonClick(  )
	self.m_answerRefreshTime = 0
	self.m_answer = 2
	self:lockBtns()
	local cmd = Drequire('game.QuestionActivity.QuestionActivityCmd')('answer', self.m_questionId, "2", self.m_count-1)
	cmd:send()
end
function QuestionAnswerView:onCButtonClick(  )
	self.m_answerRefreshTime = 0
	self.m_answer = 3
	self:lockBtns()
	local cmd = Drequire('game.QuestionActivity.QuestionActivityCmd')('answer', self.m_questionId, "3", self.m_count-1)
	cmd:send()
end
function QuestionAnswerView:onDButtonClick(  )
	self.m_answerRefreshTime = 0
	self.m_answer = 4
	self:lockBtns()
	local cmd = Drequire('game.QuestionActivity.QuestionActivityCmd')('answer', self.m_questionId, "4", self.m_count-1)
	cmd:send()
end

function QuestionAnswerView:onCardButtonClick(  )
	self.m_answerRefreshTime = 0
	self:lockBtns()
	local cmd = Drequire('game.QuestionActivity.QuestionActivityCmd')('help', self.m_questionId, self.m_count-1)
	cmd:send()
end

function QuestionAnswerView:onRewardButtonClick(  )
	local cmd = Drequire('game.QuestionActivity.QuestionActivityCmd')('reward')
	cmd:send()
end
function QuestionAnswerView:onRankButtonClick()
	-- local cmd = QuestionRankCmd.create()
	-- cmd:send()
	PopupViewController:call("removeAllPopupView")
	local questionRankView = Drequire("game.rank.PlayerRankListView"):create(10)
	PopupViewController:addPopupInView(questionRankView)


end

return QuestionAnswerView