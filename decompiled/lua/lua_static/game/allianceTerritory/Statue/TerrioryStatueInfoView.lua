-- 联盟神像详情界面
local TerrioryStatueInfoView = class("TerrioryStatueInfoView",
	function()
		return PopupBaseView:create()
	end
)
TerrioryStatueInfoView.__index = TerrioryStatueInfoView

function TerrioryStatueInfoView:create()
	local view = TerrioryStatueInfoView.new()
	Drequire("game.allianceTerritory.Statue.TerrioryStatueInfoView_ui"):create(view, 0)
	if view:initView() then
		return view
	else
		return nil
	end
end

function TerrioryStatueInfoView:initView()
	self.atCtrl = require("game.allianceTerritory.AllianceTerritoryController").getInstance()
	self:setLvBuff()
	self.atCtrl:getStatueProfitAllData()
	self:sendCmdGetData()
	return true
end

function TerrioryStatueInfoView:sendCmdGetData()
	self.atCtrl:getShelterDetailInfo(WorldCityType.tile_statue)
end

function TerrioryStatueInfoView:onEnter()
	UIComponent:call("showPopupView", 1)
	registerScriptObserver(self, self.updateView, "MsgTerritoryShelterDetailCommand")
	registerScriptObserver(self, self.sendCmdGetData, "MsgTerritoryStatueCallBackCommand")
	registerScriptObserver(self, self.sendCmdGetData, "MsgTerritoryStatueVisitCommand")
	if self.entery ~= nil then
        self.entery = nil
    end      
    self.entery = tonumber(self:getScheduler():scheduleScriptFunc(function(dt) self:updateTime(dt) end, 1, false))   
end

function TerrioryStatueInfoView:onExit()
	unregisterScriptObserver(self, "MsgTerritoryShelterDetailCommand")
	unregisterScriptObserver(self, "MsgTerritoryStatueCallBackCommand")
	unregisterScriptObserver(self, "MsgTerritoryStatueVisitCommand")
	if self.entery then
		self:getScheduler():unscheduleScriptEntry(self.entery)
		self.entery = nil
    end 
end

function TerrioryStatueInfoView:updateView(params)
	local tbl = dictToLuaTable(params)
	-- dump(tbl, "TerrioryStatueInfoView:updateView", 10)

	local lastDead = tonumber(tbl.lastDead) or 0
	self.callBack = atoi(tbl.callBack) == 1
	self.visitState = atoi(tbl.visitState)
	self.ui.m_nodeCall:setVisible(not self.callBack and lastDead ~=0)
	self.ui.m_nodeVisit:setVisible(self.callBack or lastDead == 0)
	self.ui.m_nodePray2:setVisible(self.visitState == 1)
	self.ui.m_lblPrayDes8:setVisible(self.visitState == 0)
	self.ui.m_lblPrayDes9:setVisible(self.visitState == 1)
	self.ui.m_visitBtn:setEnabled(self.visitState == 0)
	self.ui.m_lblProcessLv:setString(tbl.statueLevel or 0)
	self.ui.m_lblProcessDes1:setString(string.format("%sLv.%s", getLang("624859"), tbl.statueLevel or 0))
	self.ui.m_lblLvProcess:setString(string.format("%s/%s", tbl.exp or "0", tbl.maxExp or "0"))
	self.ui.m_progressNow:setScaleX(math.min(1, math.max(0, atoi(tbl.exp)/atoi(tbl.maxExp or "1"))))
	self.ui.m_lblCallDes1:setString(getLang("624857", lastDead))
	self.ui.m_lblCallDes3:setString(getLang("624868", string.format("%s/%s", tbl.score or "0", tbl.callBackNeed or "0")))
	self.ui.m_lblVisitDes3:setString(getLang("624865", tbl.maxArmyLv or 0))
	self.ui.m_lblPrayDes3:setString(getLang("624861", tbl.nowVisitNum or 0))
	self.ui.m_lblPrayDes4:setString(getLang("624862", tbl.visitExpPerHour or 0))
	self.ui.m_lblPrayDes6:setString(getLang("624871", tbl.scorePerHour or 0))
	self.ui.m_lblPrayDes7:setString(getLang("624872", tbl.totalScore or 0))
	self.ui.m_lblPrayDes8:setString(getLang("624868", string.format("+%s", tbl.visitScore or "0")))

	local secParam = tbl.deadMax or "0"
	if tbl.deadExtraMax and atoi(tbl.deadExtraMax) then
		secParam = string.join("", secParam, " + ", tbl.deadExtraMax)
	end
	self.ui.m_lblVisitDes2:setString(getLang("624864", tbl.todayDead or "0", secParam))

	local deathPro = math.max(0, math.min(1, atoi(tbl.todayDead)/atoi(tbl.deadMax)))
	self.ui.m_spr9DeathPro:setScaleY(deathPro)
	self.ui.m_sprDeathPro:setPositionY(-250+260*deathPro)

	local txtNow, txtNext = self.atCtrl:getStatueProfitTxtByLv(tbl.statueLevel or 0)
	self.ui.m_lblProcessDes2:setString(txtNow)
	self.ui.m_lblProcessDes5:setString(txtNext)

	self.startTime = atoi(tbl.startTime)
	self.endTime = atoi(tbl.endTime)
	self.resetTime = atoi(tbl.dateToReset)

	self:addSpineAni()
	
end

function TerrioryStatueInfoView:updateTime(t)
	local now = WorldController:call("getInstance"):call("getTime")/1000
	if self.startTime and self.endTime and self.endTime > now then
		local leftTime = self.endTime - now
		local totalTime = self.endTime - self.startTime
		self.ui.m_lblPrayDes2:setString(CC_SECTOA(leftTime))
		self.ui.m_progressPray:setScaleX(1-math.min(1, math.max(0, 1-leftTime/totalTime)))
	end
	if self.resetTime and self.resetTime and self.resetTime > now then
		local leftTime = self.resetTime - now
		self.ui.m_lblPrayDes9:setString(getLang("624921", CC_SECTOA(leftTime)))
	end
end

function TerrioryStatueInfoView:addSpineAni()
	self.ui.m_nodeAni:removeAllChildren()
	local json = "at_sword.json"
	local atlas = "sk_at_sword.atlas"
	local rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/"
	local jsonFile = rootPath .. json
	local atlasFile = rootPath .. atlas
	if cc.FileUtils:getInstance():isFileExist(jsonFile) and cc.FileUtils:getInstance():isFileExist(atlasFile) then
		self.animationObj1 = IFSkeletonAnimation:call("create", jsonFile, atlasFile)
		self.animationObj2 = IFSkeletonAnimation:call("create", jsonFile, atlasFile)
		self.animationObj3 = IFSkeletonAnimation:call("create", jsonFile, atlasFile)
		if self.animationObj1 and self.animationObj2 and self.animationObj3  then
			self.animationObj1:setToSetupPose()
			self.animationObj2:setToSetupPose()
			self.animationObj3:setToSetupPose()
			self.animationObj1:setAnimation(0, "jiantx2", false)
			
			local function animationCallBack( event )
				if event ~= nil and  event.animation == "jiantx2" then
					if event.type == "complete" then
						self:addParticleAni()
					elseif event.type == "event" then
						self.animationObj2:setAnimation(0, "jiantx1loop", true)		
						self.animationObj3:setAnimation(0, "jiantx3loop", true)
					end
			    end   
			end 
			self.animationObj1:registerSpineEventHandler(animationCallBack, spEventType.SP_ANIMATION_COMPLETE)
			self.animationObj1:registerSpineEventHandler(animationCallBack, spEventType.SP_ANIMATION_EVENT)
			-- self.animationObj1:setPosition(0, 0)
			self.ui.m_nodeAni:addChild(self.animationObj1)
			self.ui.m_nodeAni:addChild(self.animationObj2)
			self.ui.m_nodeAni:addChild(self.animationObj3)
		end
	end
end

function TerrioryStatueInfoView:addParticleAni()
	local par_tbl = {
		{name="at_guangquan.plist", pos=cc.p(0,300)},
		{name="at_huoxing.plist", pos=cc.p(0,230)},
		{name="at_shan.plist", pos=cc.p(0,200)},
		{name="at_tuowei.plist", pos=cc.p(0,190)}
	}
	local rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/"
	for i=1, 4 do 
		local par = ParticleController:call("createParticleForLua", rootPath .. "skinparticle/" .. par_tbl[i].name)
		par:setPosition(par_tbl[i].pos)
		self.ui.m_nodeAni:addChild(par)
	end

end

function TerrioryStatueInfoView:onClickBtnBack()
	PopupViewController:call("removePopupView", self)
end

function TerrioryStatueInfoView:onClickCallBtn()
	self.atCtrl:requestStatueCallBack()
end

function TerrioryStatueInfoView:onClickVisitBtn()
	self.atCtrl:requestStatueVisit()
	self:onClickBtnBack()
end

function TerrioryStatueInfoView:onTipBtnClick()
	local params = {}
	params.title = getLang("138082")
    params.info = getLang("624920") 
    local view = Drequire("game.DressIntroduction.CommonInfoViewNew"):create(params)
    PopupViewController:addPopupView(view)
end

-- 等级属性
function TerrioryStatueInfoView:setLvBuff()
	local x, y = self.ui.m_lblProcessDes4:getPosition()
    local anchor = self.ui.m_lblProcessDes4:getAnchorPoint()
    local parent = self.ui.m_lblProcessDes4:getParent()
    local hyperText = "<s 18><c 939393ff><h " .. getLang("624934") .. "@1>"
	local pLabel = IFHyperlinkText:call("create", hyperText, cc.size(200,0), false, true)
    pLabel:setAnchorPoint(anchor)
    pLabel:setPosition(x, y)
    parent:addChild(pLabel)
	
	local function onRegisterHyper() self:showLvBuff() end
    local handlerSetHyperlink = self:registerHandler(onRegisterHyper)
    pLabel:call("SetHyperlinkTextClickLuaCallback", handlerSetHyperlink)
end

function TerrioryStatueInfoView:showLvBuff()
	local params = {}
	params.title = getLang("624933")
	params.info = self.atCtrl.allStatueProfitTxt
	local view = Drequire("game.DressIntroduction.CommonInfoViewNew"):create(params)
	PopupViewController:addPopupView(view)
end

return TerrioryStatueInfoView
