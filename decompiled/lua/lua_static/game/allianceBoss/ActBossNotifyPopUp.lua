-- @Author: tangwen
-- @Date:   2019-05-15 16:23:28
-- @Last Modified by:   tangwen
-- @Last Modified time: 2019-05-29 13:29:10

--[[
    push.alliance.boss.attact | 26909000019, | 
    {"uid":"582436601001860","bossId":"902113","teamId":"14a67b4a746242d9be3d587f55a43624","name":"vi111","pic":"g026","picVer":1}

	
	发起号: 
	接收号: 

]]

local ActBossNotifyPopUp = class("ActBossNotifyPopUp", cc.Layer)

function ActBossNotifyPopUp:create(data)
	MyPrint("ActBossNotifyPopUp:create")
    local view = ActBossNotifyPopUp.new()
    Drequire("game.allianceBoss.ActBossNotifyPopUp_ui"):create(view, 0)
	if view:initView(data) == false then
		return nil
	end
  	return view
end

function ActBossNotifyPopUp:initView( data )
	self.m_curData = data

	-- head
	local headNode 		= self.ui.m_headNode
	local info_pic      = data.pic
	local info_picVer   = tonumber(data.picVer)
	local info_uid      = data.uid
	local info_picfraId = ""--data.picfraId
	
	local headIcon = CCCommonUtilsForLua:call("makeUserHeadIcon", info_uid, info_pic, info_picfraId, info_picVer, 95)				
	local headBG = CCLoadSprite:createSprite("BG_zhuangbeikuang_bai.png")
	local headBG2 = CCLoadSprite:createSprite("BG_zhuangbeiwaikuang.png")
	headNode:addChild(headBG)
	headNode:addChild(headBG2)
	headNode:addChild(headIcon)

	-- name
	local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
	local allianceInfo = playerInfo:getProperty("allianceInfo")
	local allianceName = allianceInfo:getProperty("shortName")
	local name = string.format("(%s)%s",allianceName,self.m_curData.name)
	self.ui.m_nameLabel:setString(name)

	local delay = 3
	-- content
	if self.m_curData.bossId then
		local nameStr = CCCommonUtilsForLua:getPropByIdGroup("field_monster", self.m_curData.bossId, "name")
		local contentStr = getLang('132118',getLang(nameStr))
		self.ui.m_contentLabel:setString(contentStr)
	elseif self.m_curData.tAbbr and self.m_curData.tName then
		local nameStr = string.join("", "(", self.m_curData.tAbbr, ")", self.m_curData.tName)
		local contentStr = getLang('132118', nameStr)
		self.ui.m_contentLabel:setString(contentStr)
		delay = 5
	end

	-- bottonTitle 加入集结
	CCCommonUtilsForLua:call('setButtonTitle', self.ui.m_btnOk, _lang('4250187'))

	self:runAction(cc.Sequence:create(cc.DelayTime:create(delay),cc.CallFunc:create(function (  )
		self:closePossiblePopNext()
	end)))
	
	return true
end


function ActBossNotifyPopUp:keyPressedBtnOk(  )
	if self.m_hadClicked then
		return
	end
	self.m_hadClicked = true
	
	local teamId = self.m_curData.teamId
	-- cell:getTeamId()
    if teamId and teamId ~= "" then
        local dict = CCDictionary:create()
        dict:setObject(CCString:create("AllianceWarDetailView"), "name")
        dict:setObject(CCString:create("0"), "specialMass")
        dict:setObject(CCString:create(tostring(teamId)), "teamUuid")
        LuaController:call("openPopViewInLua", dict) 

        self:closeNoPopNext()
    else
    	self:closePossiblePopNext()
    end

end

function ActBossNotifyPopUp:closePossiblePopNext(  )
	if ActBossControllerInst:hasNextPushedData() then
		self:runAction(cc.Sequence:create(cc.Hide:create(),cc.DelayTime:create(1),cc.CallFunc:create(function (  )
			-- PopupViewController:call("removePopupView", self)
			ActBossControllerInst:tryHideNotifyUi()
			ActBossControllerInst:setPopShowFlag(false)
			ActBossControllerInst:tryShowNotifyUi()
		end)))
	else
		self:closeNoPopNext()
	end
end

function ActBossNotifyPopUp:closeNoPopNext(  )
	ActBossControllerInst:reset()
	ActBossControllerInst:tryHideNotifyUi()
	-- PopupViewController:call("removePopupView", self)
end

function ActBossNotifyPopUp:onCloseClick(  )
	if self.m_hadClicked then
		return
	end
	self.m_hadClicked = true
	self:closePossiblePopNext()
end

function ActBossNotifyPopUp:onEnter()
	-- registerScriptObserver(self, self.setRewardData, MSG_GET_REWARD_DETAIL_BACK)
	-- registerScriptObserver(self, self.setFightCount, "refresh.allianceBoss.fightCount")
end

function ActBossNotifyPopUp:onExit(  )
	-- unregisterScriptObserver(self, MSG_GET_REWARD_DETAIL_BACK)
	-- unregisterScriptObserver(self, "refresh.allianceBoss.fightCount")
end


return ActBossNotifyPopUp