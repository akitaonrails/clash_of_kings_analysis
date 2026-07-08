local GodzillaQuestNode = class("GodzillaQuestNode", Drequire("game.FestivalActivities.FestivalActivitiesQuestionNode"))

local ccb_ui = "game.activity.GodzillaAct.GodzillaQuestNode_ui"

function GodzillaQuestNode:create(actId)
	local node = GodzillaQuestNode.new(actId, ccb_ui)
	if node:initNode() then return node end
end

function GodzillaQuestNode:initNode()
	return true
end

--[[
	<ItemSpec id="57391" type="6" opentype="3" name="650071" 
	desc="4249734" Advertise_pic="57391_ad1" show="0" hide_in_tower="1" 
	kingdom_event="0" picture="BG_Godzilla_ad_dati" para1="57254"/>

]]

function GodzillaQuestNode:getActConfigVar( cfgKey )
	return CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.actId, cfgKey) 
end

function GodzillaQuestNode:showIntroLabel()
	-- cclog("GodzillaQuestNode:showIntroLabel %s,%s",getLang("9441873"),debug.traceback())
	-- 9441873 奖励预览
	self.ui.m_descLabel:setString(getLang("9441873"))
	self.ui.m_descLabel:setVisible(false)
	self.ui.m_pLayerColor13:setVisible(false)
	local info = ActivityController.getInstance():getProperty("aActivityInfo")
	if info then
		-- local langId = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.actId, "name") 
		local langId = self:getActConfigVar("name")
		local actName = getLang(langId)

		local descId = self:getActConfigVar("desc")
		self.ui.m_contentLabel:setString(getLang(descId))
		self.ui.m_contentLabel:setVisible(true)
	end
end

function GodzillaQuestNode:onEnterFrame(dt)
	self.m_leftTime = self.m_leftTime or 0
	self.m_leftTime = self.m_leftTime - dt
	if self.m_leftTime < 0 then
		self.m_leftTime = 0
		self:showIntroLabel()
	end
end

function GodzillaQuestNode:initBase()

	self.gotoId = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.actId, "para1")
	-- 兼容旧版本
	if not self.gotoId or self.gotoId == "" then
		self.gotoId = "57254"
	end
	local obj = ActivityController:call("getActObj", self.gotoId)
	if obj == nil then 
		self.ui.m_answerBtn:setEnabled(false)
		CCCommonUtilsForLua:setButtonTitle(self.ui.m_answerBtn, getLang("146337"))
		
	else
		local rewardIds = obj:getProperty("rewardIds")
		local listData = {}
		for i=1, #rewardIds do
			local listObj = {}
			listObj.quiz = true
			listObj.itemId = tostring(rewardIds[i])
			listData[#listData+1] = listObj
		end
		self.ui:setTableViewDataSource("m_listTableView", listData)
		CCCommonUtilsForLua:setButtonTitle(self.ui.m_answerBtn, getLang("108525"))
	end

	self.bgPic = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.actId, "picture")
	self.desc = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.actId, "desc")
	self:changeBg()
	self:showIntroLabel()
end

function GodzillaQuestNode:onExit()
	if self.entry then
		self:getScheduler():unscheduleScriptEntry(self.entry)
		self.entry = nil
	end
end

function GodzillaQuestNode:onClickAnswer()


	myRequire("game.CommonPopup.ActivityViewPlus")
	local view = ActivityViewPlus.create("57254")
	PopupViewController:call("addPopupView", view)
end

function GodzillaQuestNode:changeBg()
	self.ui.m_bgNode:removeAllChildren()

	local bg,useDefault = getSafeSprite(self.bgPic .. ".png","activity_ad_beiyong.png")
	if bg then
		self.ui.m_bgNode:addChild(bg)
		if useDefault then
			local c1 = bg:getContentSize()
			local c2 = cc.size(550,299)
			local scale1 = utils.sizeAdaptTo(c1,c2)
			bg:setScale(scale1)
		end
	end
end

return GodzillaQuestNode