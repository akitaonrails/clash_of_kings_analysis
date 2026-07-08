-- 巨龙S10预热活动主界面 view
local DragonBattleS10WarmUpView = class("DragonBattleS10WarmUpView",
	function()
		return PopupBaseView:create()
	end
)
DragonBattleS10WarmUpView.__index = DragonBattleS10WarmUpView

function DragonBattleS10WarmUpView:create()
	CCLoadSprite:call("loadDynamicResourceByName", "DragonBattleS10_face")
    CCLoadSprite:call("loadDynamicResourceByName", "julongyure_face")
	CCLoadSprite:call("loadDynamicResourceByName", "Clash_civi_face")
	CCLoadSprite:call("loadDynamicResourceByName", "julongyurelong_face")
	CCLoadSprite:call("doResourceByCommonIndex", 208, true)
	local view = DragonBattleS10WarmUpView.new()
	Drequire("game.dragonBattle.S10.warmUp.DragonBattleS10WarmUpView_ui"):create(view, 0)
	if view:initView() then
		return view
	else
		return nil
	end
end

function DragonBattleS10WarmUpView:initView()
	self.dbs10Ctrl = require("game.dragonBattle.S10.DragonBattleS10Controller").getInstance()
	self.m_endTime = 0
	self.m_beginTime = 0
	local act = ActivityController:call("getActObj", tostring(self.dbs10Ctrl:getWarmUpActId()))
	if act then
        self.m_endTime = act:getProperty("endTime")
		self.m_beginTime = act:getProperty("startTime")
	end
	self.redPotNum = ActivityController:call("getInstance"):getProperty("dragonBattle_sign_redpoint") or 0
	self:getActConfig()
	-- self:setEnterAni()

	local todayNotShow = false
	local now = getWorldTime()
	local showTime = cc.UserDefault:getInstance():getStringForKey("DragonBattleS10WarmUpViewShowTime", "")
	cc.UserDefault:getInstance():setStringForKey("DragonBattleS10WarmUpViewShowTime", tostring(now))
	cc.UserDefault:getInstance():flush()
	if string.isNilOrEmpty(showTime) then
		todayNotShow = true
	else
		local startDayTime = atoi(showTime) - atoi(showTime) % 86400
		if (now - startDayTime) / 86400 >= 1 then
			todayNotShow = true
		end
	end	
	
	if todayNotShow then
		self.ui.m_nodePreView:setVisible(true)
		self:setPreAni()
	else
		self.ui.m_nodePreView:setVisible(false)
		self:setEnterAni()
	end
	return true
end

function DragonBattleS10WarmUpView:getActConfig()
	local actId = tostring(self.dbs10Ctrl:getWarmUpActId())
	local para1 = CCCommonUtilsForLua:call("getPropByIdGroup","activity_panel", actId, "para1")  
	self.para2 = CCCommonUtilsForLua:call("getPropByIdGroup","activity_panel", actId, "para2")
	local para3 = CCCommonUtilsForLua:call("getPropByIdGroup","activity_panel", actId, "para3")
	self.strTbl = string.split(para1, ";") or {}
	if not table.isNilOrEmpty(self.strTbl) then
		self.ui.m_lblExplain:setString(getLang(self.strTbl[1] or ""))
		self.ui.m_lblSchedule:setString(getLang(self.strTbl[2] or ""))
		self.ui.m_lblShowReward:setString(getLang(self.strTbl[3] or ""))
		self.ui.m_lblVideo:setString(getLang(self.strTbl[4] or ""))
	end
	local rwdData = string.splitNSep(para3, "|;")
	self.rwdData = {}
	for k,v in ipairs(rwdData) do
        local data = {
            type = v[3] or "7",
            value = {
                id = v[1],
                num = "0"
            }
        }
        table.insert(self.rwdData,data)
    end
	
end

function DragonBattleS10WarmUpView:onClickBtnReward(pSender, event)
	if self.redPotNum == 1 then
		self.dbs10Ctrl:getWarmUpDailyReward()
	else
		CCCommonUtilsForLua:call("flyHint", "", "", getLang("4249602"))
	end
end

function DragonBattleS10WarmUpView:onClickClose(pSender, event)
	self:call("closeSelf")
end

function DragonBattleS10WarmUpView:onClickVideo(pSender, event)
	LogController:sendBiEvent("DragonBattleS10WarmUp", {tag = "clickAni",uid=PlayerInfoController:getUid(), time=getTimeStamp()})
	local view = Drequire("game.dragonBattle.S10.warmUp.DragonBattleS10WarmUpAni"):create()
	PopupViewController:addPopupView(view)
end

function DragonBattleS10WarmUpView:onClickExplain(pSender, event)
	local param = {
		title = self.strTbl[1] or "",
		config = "cdc_explain"
	}
	local view = Drequire("game.dragonBattle.S10.warmUp.DragonBattleS10RuleView").new(param)
	PopupViewController:addPopupView(view)
end

function DragonBattleS10WarmUpView:onClickSchedule(pSender, event)
	local param2 = {
		showType = 2,
		title = getLang(self.strTbl[2] or ""),
		des = ""
	}
	local view = Drequire("game.dragonBattle.S10.warmUp.DragonBattleS10WarmUpInfoView"):create(param2)
	PopupViewController:addPopupView(view)
end

function DragonBattleS10WarmUpView:onClickShowReward(pSender, event)
	local param3 = {
		showType = 3,
		title = getLang(self.strTbl[3] or ""),
		title2 = getLang(self.strTbl[5] or ""),
		rewardData = self.rwdData
	}
	local view = Drequire("game.dragonBattle.S10.warmUp.DragonBattleS10WarmUpInfoView"):create(param3)
	PopupViewController:addPopupView(view)
end

function DragonBattleS10WarmUpView:setSprByTime(leftTime)
	local sec = leftTime % 60
	local min = math.floor(leftTime/60) % 60
	local hour = math.floor(leftTime/(60*60)) % 24
	local day = math.floor(leftTime/(60*60*24))

	self.ui.m_sprTimeD:setVisible(day > 0)
	self.ui.m_sprTime8:setVisible(day > 0)
	self.ui.m_sprTime7:setVisible(day > 0)
	self:setSprNum(sec, self.ui.m_sprTime2, self.ui.m_sprTime1)
	self:setSprNum(min, self.ui.m_sprTime4, self.ui.m_sprTime3)
	self:setSprNum(hour, self.ui.m_sprTime6, self.ui.m_sprTime5)
	self:setSprNum(day, self.ui.m_sprTime8, self.ui.m_sprTime7)
end

function DragonBattleS10WarmUpView:setSprNum(num, ten, bits)
    local num1 = math.floor(num / 10)
	local num2 = num % 10
	ten:setSpriteFrame(CCLoadSprite:call("loadResource", string.format("julongyure_%d.png", num1)))
	bits:setSpriteFrame(CCLoadSprite:call("loadResource", string.format("julongyure_%d.png", num2)))
end

function DragonBattleS10WarmUpView:updateTime()
	local now = LuaController:call("getWorldTime")
	if now < self.m_beginTime then
		local leftTime = self.m_beginTime - now 
		self:setSprByTime(leftTime)
	elseif now < self.m_endTime then
		local leftTime = self.m_endTime - now 
		self:setSprByTime(leftTime)
	else
		self:setSprByTime(0)
	end
end

function DragonBattleS10WarmUpView:onEnter()
	self.entry = scheduleLuaScriptFunc(self, self.updateTime)
	gNotifierCenter:listen("MsgDragonBattleS10GetWarmUpReward", self.updateRedPot, self)
end

function DragonBattleS10WarmUpView:onExit()
	if self.entry then
        unscheduleLuaScriptFunc(self.entry)
        self.entry = nil
    end
	gNotifierCenter:ignoreScope(self)
end

function DragonBattleS10WarmUpView:setEnterAni()
    local rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/"
	local json = rootPath .. "julongyure_1.json"
	local atlas = rootPath .. "sk_julongyure_1.atlas"
	if cc.FileUtils:getInstance():isFileExist(json) and cc.FileUtils:getInstance():isFileExist(atlas) then
		local animationObj = IFSkeletonAnimation:call("create", json, atlas)
		if animationObj then
			animationObj:setToSetupPose()
			animationObj:setAnimation(0, "animation", false)
			self.ui.m_nodeAni:addChild(animationObj)
			animationObj:setScaleY(1)
			animationObj:setPosition(ccp(0,0))
			animationObj:registerSpineEventHandler(function(event) self:spineEventHandler(event) end, spEventType.SP_ANIMATION_COMPLETE)

		end
	end
	-- self:stopAllActions()
	local dt1 = cc.DelayTime:create(0.8)
	local dt2 = cc.DelayTime:create(0.1)
	local dt3 = cc.DelayTime:create(0.1)
	local cb1= function ()
		self.ui.m_nodeTime1:setVisible(true)
	end
	local cb2= function ()
		self.ui.m_nodeTime2:setVisible(true)
	end
	local cb3= function ()
		self.ui.m_nodeTime3:setVisible(true)
	end
	self:runAction(cc.Sequence:create(dt1, cc.CallFunc:create(cb1), dt2, cc.CallFunc:create(cb2), dt3, cc.CallFunc:create(cb3)))
end

function DragonBattleS10WarmUpView:spineEventHandler(event,num)
	if event ~= nil and event.type == "complete" then
		local ani_name = event.animation
		if ani_name == "animation" then
			self.ui.m_btnReward:setVisible(true)
			self.ui.m_btnClose:setVisible(true)
			self.ui.m_btnVideo:setVisible(true)
			self.ui.m_sprClose:setVisible(false)
			self.ui.m_btnExplain:setVisible(true)
			self.ui.m_btnSchedule:setVisible(true)
			self.ui.m_btnShowReward:setVisible(true)
			self.ui.m_lblShowReward:setVisible(true)
			self.ui.m_lblSchedule:setVisible(true)
			self.ui.m_lblExplain:setVisible(true)
			self:updateRedPot()
		end
	end
end

function DragonBattleS10WarmUpView:setPreAni()
	self:stopAllActions()
    local rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/"
	local json = rootPath .. "julongyure_2.json"
	local atlas = rootPath .. "sk_julongyure_2.atlas"
	if cc.FileUtils:getInstance():isFileExist(json) and cc.FileUtils:getInstance():isFileExist(atlas) then
		local animationObj = IFSkeletonAnimation:call("create", json, atlas)
		if animationObj then
			animationObj:setToSetupPose()
			animationObj:setAnimation(0, "animation", false)
			self.ui.m_nodePreAni:addChild(animationObj)
			animationObj:setScaleY(1)
			animationObj:setPosition(ccp(0,0))
			animationObj:registerSpineEventHandler(function(event) self:preSpineEventHandler(event) end, spEventType.SP_ANIMATION_COMPLETE)
		end
	else
		self:setEnterAni()
	end
	SoundController:call("playEffects", "dragonWarmUp")
end

function DragonBattleS10WarmUpView:preSpineEventHandler(event)
    if event ~= nil and event.type == "complete" then
		local ani_name = event.animation
		if ani_name == "animation" then
			-- self:stopAllActions()
			local ft = cc.FadeOut:create(0.5)
			local cb1= function ()
				self.ui.m_nodePreView:setVisible(false)
				self:setEnterAni()
			end
			self.ui.m_nodePreView:runAction(cc.Sequence:create(ft, cc.CallFunc:create(cb1)))
		end
	end
end

function DragonBattleS10WarmUpView:updateRedPot()
	local redpointNum = atoi(ActivityController:call("getInstance"):getProperty("dragonBattle_sign_redpoint"))
	self.ui.m_sprRedPot:setVisible(redpointNum > 0 and self.dbs10Ctrl.isGetWarmUpReward == false)
end

return DragonBattleS10WarmUpView
