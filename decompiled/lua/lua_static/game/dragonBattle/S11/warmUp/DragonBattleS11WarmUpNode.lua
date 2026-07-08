-- 巨龙s11预热
local DragonBattleS11WarmUpNode = class("DragonBattleS11WarmUpNode",
	function() 
		return cc.Layer:create()
	end
)

function DragonBattleS11WarmUpNode:create(params)
	CCLoadSprite:call("loadDynamicResourceByName", "DragonBattleS11_face")
    CCLoadSprite:call("loadDynamicResourceByName", "DragonBattleS11_julongyure_face")
	CCLoadSprite:call("loadDynamicResourceByName", "DragonBattleS11_julongyurelong_face")
	CCLoadSprite:call("doResourceByCommonIndex", 208, true)
	local view = DragonBattleS11WarmUpNode.new()
	Drequire("game.dragonBattle.S11.warmUp.DragonBattleS11WarmUpNode_ui"):create(view, 0)
	if view:initView(params) then
		return view
	end
end
function DragonBattleS11WarmUpNode:initView(params)
	self.dbs10Ctrl = require("game.dragonBattle.S10.DragonBattleS10Controller").getInstance()
	self.dbs11Ctrl = require("game.dragonBattle.S11.DragonBattleS11Controller").getInstance()
	self.m_endTime = 0
	self.m_beginTime = 0
	self.params = params
	local act = ActivityController:call("getActObj", tostring(self.dbs10Ctrl:getWarmUpActId()))
	if act then
        self.m_endTime = act:getProperty("endTime")
		self.m_beginTime = act:getProperty("startTime")
	end
	self.redPotNum = ActivityController:call("getInstance"):getProperty("dragonBattle_sign_redpoint") or 0
	self:getActConfig()

	local notShow = false
	local now = getWorldTime()
	local showTime = cc.UserDefault:getInstance():getStringForKey("DragonBattleS11WarmUpNodeShowTime", "")
	cc.UserDefault:getInstance():setStringForKey("DragonBattleS11WarmUpNodeShowTime", tostring(now))
	cc.UserDefault:getInstance():flush()
	if string.isNilOrEmpty(showTime) then
		notShow = true
	end	
	
	local winSize = cc.Director:getInstance():getIFWinSize()
	if  winSize.height <= 1139 then
		local posY = self.ui.m_nodePreView:getPositionY()
		self.ui.m_nodePreView:setPositionY(posY+90)
	end
	if notShow then
		self.ui.m_nodePreView:setVisible(true)
		self:setPreAni()
	else
		self.ui.m_nodePreView:setVisible(false)
		self:setEnterAni()
	end
	return true
end

function DragonBattleS11WarmUpNode:getActConfig()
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
	self.introduceStr = CCCommonUtilsForLua:call("getPropByIdGroup","activity_panel", actId, "para5")
end

function DragonBattleS11WarmUpNode:onClickBtnReward(pSender, event)
	if self.redPotNum == 1 and self.dbs10Ctrl.isGetWarmUpReward == false then
		self.dbs10Ctrl:getWarmUpDailyReward()
	else
		CCCommonUtilsForLua:call("flyHint", "", "", getLang("4249602"))
	end
end

function DragonBattleS11WarmUpNode:onClickVideo(pSender, event)
	LogController:sendBiEvent("DragonBattleS10WarmUp", {tag = "clickAni",uid=PlayerInfoController:getUid(), time=getTimeStamp()})
	local view = Drequire("game.dragonBattle.S10.warmUp.DragonBattleS10WarmUpAni"):create()
	PopupViewController:addPopupView(view)
end

function DragonBattleS11WarmUpNode:onClickExplain(pSender, event)
	local title = self.strTbl[1] or ""
	local param = {ccbName="DragonBattleS12Introduce.ccbi",k1=self.introduceStr, k4=title, subTitleColor=cc.c3b(255, 255, 255), hideContentBg=true, contentColor=cc.c3b(204, 240, 236), picMaxWidth=150}
	local Introduce = Drequire("game.dragonBattle.S12.DragonBattleS12Introduce")
    local view = Introduce:create(nil,{"DragonBattleS11_julongyure_face"},param)
    PopupViewController:addPopupView(view)
end

function DragonBattleS11WarmUpNode:onClickSchedule(pSender, event)
	local param2 = {
		showType = 2,
		title = getLang(self.strTbl[2] or ""),
		des = "",
		scheduleStateIdx = self.params.scheduleStateIdx
	}
	local view = Drequire("game.dragonBattle.S11.warmUp.DragonBattleS11WarmUpInfoView"):create(param2)
	PopupViewController:addPopupView(view)
end

function DragonBattleS11WarmUpNode:onClickShowReward(pSender, event)
	local param3 = {
		showType = 3,
		title = getLang(self.strTbl[5] or ""),
		title2 = getLang(self.strTbl[3] or ""),
		rewardData = self.rwdData
	}
	local view = Drequire("game.dragonBattle.S11.warmUp.DragonBattleS11WarmUpInfoView"):create(param3)
	PopupViewController:addPopupView(view)
end

function DragonBattleS11WarmUpNode:setSprByTime(leftTime)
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

function DragonBattleS11WarmUpNode:setSprNum(num, ten, bits)
    local num1 = math.floor(num / 10)
	local num2 = num % 10
	ten:setSpriteFrame(CCLoadSprite:call("loadResource", string.format("DBS11_julong_icon_00%d.png", num1)))
	bits:setSpriteFrame(CCLoadSprite:call("loadResource", string.format("DBS11_julong_icon_00%d.png", num2)))
end

function DragonBattleS11WarmUpNode:updateTime()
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

function DragonBattleS11WarmUpNode:onEnter()
	self.entry = scheduleLuaScriptFunc(self, self.updateTime)
	gNotifierCenter:listen("MsgDragonBattleS10GetWarmUpReward", self.updateRedPot, self)
end

function DragonBattleS11WarmUpNode:onExit()
	if self.entry then
        unscheduleLuaScriptFunc(self.entry)
        self.entry = nil
    end
	gNotifierCenter:ignoreScope(self)
end

function DragonBattleS11WarmUpNode:setEnterAni()
	self.ui.m_btnVideo:setVisible(false)
	self.ui.m_nodeFun:setVisible(false)
	self.ui.m_nodeTime:setVisible(false)
	self.ui.m_btnReward:setVisible(false)

	self.ui.m_s11Ani:removeAllChildren()
	local isLookBack = self.params.scheduleStateIdx ~= 1
	local ziJson =  isLookBack and "dbS11_face_zi_dragonyure.json" or "dbS11_face_zi_dragoncampaign.json"
	local ziAtlas = isLookBack and "sk_dbS11_face_zi_dragonyure.atlas" or "sk_dbS11_face_zi_dragoncampaign.atlas"
	local animationObj = utils.createSpineAnimation(ziAtlas, ziJson)
	if animationObj then
		self.ui.m_s11Ani:addChild(animationObj)
		animationObj:setAnimation(0, "animation", false)
		if not isLookBack then
			animationObj:setPositionY(30)
		end
	end

	self:stopAllActions()
	local ziTime = isLookBack and 1.1 or 1.5
	local dt1 = cc.DelayTime:create(ziTime)
	local dt2 = cc.DelayTime:create(1.3)
	local cb1= function ()
		self.ui.m_nodeTime:setVisible(not isLookBack)
		self:playAniBtns()
	end
	local cb2= function ()
		self:playAniBtnVideo()
	end
	local cb3= function ()
		self.ui.m_btnReward:setVisible(not isLookBack)
		self:updateRedPot()
	end
	self:runAction(cc.Sequence:create(dt1, cc.CallFunc:create(cb1), dt2, cc.CallFunc:create(cb2),cc.CallFunc:create(cb3)))
end

function DragonBattleS11WarmUpNode:playAniBtns(event,num)
	local btnNames = {"m_btnExplain", "m_btnSchedule", "m_btnShowReward"}
	local playAniBtn = function (btnName)
		local animationObj = utils.createSpineAnimation("sk_dbS11_face_yurebtn2.atlas", "dbS11_face_yurebtn2.json")
		if animationObj then
			local aniParent = self.ui[btnName]
			aniParent:addChild(animationObj)
			animationObj:setAnimation(0, "animation", false)
		end
	end
	self.ui.m_nodeFun:setVisible(true)
	for index = 1, #btnNames do
		local btnNode = self.ui[btnNames[index]]
		if btnNode then
			btnNode:setVisible(false)
			local dTime =(index > 1) and (index-1)*0.5 or 0
			local cb1= function ()
				self.ui[btnNames[index].."Spr"]:setVisible(false)
				self.ui[btnNames[index].."Node"]:setVisible(false)
				btnNode:setVisible(true)
				playAniBtn(btnNames[index].."Ani")
			end
			local cb2= function ()
				self.ui[btnNames[index].."Node"]:setVisible(true)
			end
			btnNode:runAction(cc.Sequence:create(cc.DelayTime:create(dTime), cc.CallFunc:create(cb1), cc.DelayTime:create(0.3), cc.CallFunc:create(cb2)))
		end
	end
end

function DragonBattleS11WarmUpNode:playAniBtnVideo(event,num)
	self.ui.m_btnVideo:setVisible(true)
	self.ui.m_videoBtnAni:removeAllChildren()
    local animationObj = utils.createSpineAnimation("sk_dbS11_face_yurebtnvideo.atlas", "dbS11_face_yurebtnvideo.json")
    if animationObj then
		self.ui.m_videoBtnAni:addChild(animationObj)
        animationObj:setAnimation(0, "animation", false)
	end
end

function DragonBattleS11WarmUpNode:setPreAni()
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

function DragonBattleS11WarmUpNode:preSpineEventHandler(event)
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

function DragonBattleS11WarmUpNode:updateRedPot()
	local redpointNum = atoi(ActivityController:call("getInstance"):getProperty("dragonBattle_sign_redpoint"))
	local showRedPoint = redpointNum > 0 and self.dbs10Ctrl.isGetWarmUpReward == false
	self.ui.m_sprRedPot:setVisible(showRedPoint)
	CCCommonUtilsForLua:call("setSpriteGray", self.ui.m_btnRewardBg, not showRedPoint)
	CCCommonUtilsForLua:call("setSpriteGray", self.ui.m_btnRewardIcon, not showRedPoint)
	self.ui.m_btnReward:setEnabled(showRedPoint)
end

function DragonBattleS11WarmUpNode:refreshUI(params)
	if not params then return end
	for _, value in pairs(params) do
		self.ui[value]:setVisible(false)
	end
end

return DragonBattleS11WarmUpNode