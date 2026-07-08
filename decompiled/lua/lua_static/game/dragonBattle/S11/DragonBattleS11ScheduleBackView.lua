-- s11巨龙回看决赛界面
local DragonBattleS11ScheduleBackView = class("DragonBattleS11ScheduleBackView",
	function()
		return PopupBaseView:create()
	end
)
DragonBattleS11ScheduleBackView.__index = DragonBattleS11ScheduleBackView

function DragonBattleS11ScheduleBackView:create(params)
	local view = DragonBattleS11ScheduleBackView.new()
	Drequire("game.dragonBattle.S11.DragonBattleS11ScheduleBackView_ui"):create(view, 0)
	if view:initView(params) then
		return view
	else
		return nil
	end
end

function DragonBattleS11ScheduleBackView:initView(params)
	self.params = params

	self:setIsHDPanel(true)
	CCLoadSprite:call("loadDynamicResourceByName", "DragonBattleSeasonEight_face")
	CCLoadSprite:call("loadDynamicResourceByType", CCLoadSpriteType_GOODS)

	self.dbs8Ctrl = require("game.dragonBattle.S8.DragonBattleS8Controller").getInstance()
	self.dbs11Ctrl = require("game.dragonBattle.S11.DragonBattleS11Controller").getInstance()
	self.battleListOpen = CCCommonUtilsForLua:isFunOpenByKey("dragon_battle_warinfo")
	self.ui.m_btnTips:setVisible(self.battleListOpen)

	local winSize = cc.Director:getInstance():getIFWinSize()
	local vsScale =  winSize.height <= 1139 and 0.85 or 1
	self.vsScale = vsScale
	if vsScale < 1 then
		self.ui.m_pNodeBtns:setPositionY(180)
		self.ui.m_fightNode:setPositionY(-700)
		self.ui.m_fightNode:setScale(0.75)
	end

	local finalFightResult = params.finalFightResult
	local ownTeamIdx = self.dbs11Ctrl:getOwnTeamIdx(finalFightResult)
	if ownTeamIdx == -1 then 
		ownTeamIdx = 1
	end
	local eIdx = ownTeamIdx == 1 and 2 or 1
	local ownTeam = finalFightResult.team[ownTeamIdx]
	local enemyTeam = finalFightResult.team[eIdx]
	local vsParams = {ownTeam=ownTeam, enemyTeam=enemyTeam, winTeamId=finalFightResult.winTeamId, isChampionFinal=true, isFinalFinish=true,fightType=finalFightResult.fightType}
	self:setVsNode(vsParams)
	self:playDotAni()
	return true
end

--vsType 1普通/2冠军场
function DragonBattleS11ScheduleBackView:setVsNode(params)
	if table.isNilOrEmpty(params.ownTeam) then return end
	self.ui.m_pVSNode:setVisible(true)

	local ownTeam = params.ownTeam or {}
	local enemyTeam = params.enemyTeam or {}
	local fightType = params.fightType 
	local winTeamId = params.winTeamId 
	local winCampId = params.winCampId 
	local group = params.group
	local vsDesc = params.vsDesc
	local vsRichDesc = params.vsRichDesc
	self.vsOwnTeam = ownTeam
	self.vsEnemyTeam = enemyTeam
	local isChampionFinal = params.isChampionFinal or false
	local isFinalFinish = params.isFinalFinish or false
	local vsType = 2
	
	local aniName = "ani1"--默认左蓝右红vs旗帜
	for index = 1, 2 do
        local teamData = index == 1 and ownTeam or enemyTeam
		if table.isNilOrEmpty(teamData) then break end
		
		local serverId = vsType == 1 and teamData.kingId or teamData.serverId 
		local power = vsType == 1 and teamData.fightPower or teamData.power 
        local abbr = teamData.abbr or ""
        self.ui["m_kingdom"..index]:setString(string.format("#%d %s", atoi(serverId), abbr)) 
		self.ui["m_power"..index]:setString(CC_ITOA_K(atoi(power))) 
		self.ui["m_rankScore"..index]:setString(atoi(teamData.rankScore)) --积分
		self.ui["m_win"..index]:setString(atoi(teamData.score)) --10200599
		local callback = function(pSender, event)
			self:onClickInfo(pSender, event)
		end
        self.dbs8Ctrl:setAllianceFlag(teamData.icon, self.ui["m_flagNode"..index], 120, {index=index, cbfun=callback})
        if string.isNilOrEmpty(winTeamId) == false then
			if winTeamId == teamData.allianceId then
				if isFinalFinish then
					self:playAniByName(self.ui["m_winAni"..index], "dbS11_vs_champion", "sk_dbS11_face_vs_champion", "win", false, 0.65)
				else
					self:playAniByName(self.ui["m_winAni"..index], "dbS11_face_win", "sk_dbS11_face_win", "win", false, 0.8)
				end
			end
        end
		local showTeamProperty = vsType ~= 1
		self.ui["m_teamPropertyNode"..index]:setVisible(showTeamProperty)
		if showTeamProperty then
			self.ui["m_teamProperty"..index]:setString(teamData.teamProperty) 
		end
		self.ui["m_vsPower"..index]:setPositionY(showTeamProperty and 10 or 60) 
		self.ui["m_vsPower"..index]:setVisible(false) -- 不展示
		self.ui["m_vsWin"..index]:setVisible(isChampionFinal) 
		if index == 1 then
			if string.isNilOrEmpty(teamData.campId) == false then
				aniName = "ani"..teamData.campId
			end
			if string.isNilOrEmpty(vsDesc) then
				self.ui.m_vsDescLb:setString(getLang("52525528", string.format("#%s %s", serverId, teamData.abbr)))
			end
		end
    end
	self.ui["m_fightNode"]:setVisible(false)
	if fightType ~= "-1" then
		local jsonName = fightType == "1" and "dbS11_face_uimache" or "dbS11_face_uishuijingjidi"
        self:playAniByName(self.ui.m_fightAni, jsonName, "sk_"..jsonName, "animation", true)
		local fightTypeStr = fightType == "1" and getLang("52525572") or getLang("52525571")
		self.ui.m_fightDesc:setString(fightTypeStr)
		self.ui["m_fightNode"]:setVisible(true)
	end
	self:playAniByName(self.ui.m_vsqiziAni, "dbS11_face_vsqi", "sk_dbS11_face_vsqi", aniName, false)
end

function DragonBattleS11ScheduleBackView:onTipBtnClick()
	FaqHelper:call("showSingleFAQ", "45216")
end

-- 对战信息/联盟信息
function DragonBattleS11ScheduleBackView:onClickInfo(pSender, event)
	local view = nil
	local tag = pSender:getTag()
	if tag and tag > 0 then
		local teamData = tag == 1 and self.vsOwnTeam or self.vsEnemyTeam
		local params = {infoType=2,champion=1,allianceInfo=teamData}
		view = Drequire("game.dragonBattle.S11.DragonBattleS11AgainstInfoView"):create(params)
	else
		view = Drequire("game.dragonBattle.S8.AgainstInfoLuaView"):create()-- 对战信息
	end
	if view then 
		PopupViewController:addPopupView(view)
	end
end

function DragonBattleS11ScheduleBackView:playAniByName(pNode, jsonName, atlasName, aniName, loopState, scaleNum)
	pNode:removeAllChildren()
	local atlasfile    = atlasName..".atlas"
    local jsonfile     = jsonName..".json"
    local animationObj = utils.createSpineAnimation(atlasfile, jsonfile)
    if animationObj then
		pNode:addChild(animationObj)
        animationObj:setAnimation(0, aniName, loopState)
		if scaleNum then
			animationObj:setScale(scaleNum)
		end
		if jsonName == "dbS11_face_vsqi" then
			if aniName~="ani0_loop" or aniName~="ani1_loop" then
				local function CallBack(event)
					animationObj:setAnimation(0, aniName.."_loop", true)
				end
				animationObj:registerSpineEventHandler(CallBack, spEventType.SP_ANIMATION_COMPLETE)
				local function showVsInfo ()
					self.ui.m_pVsInfo:setVisible(true)
				end
				runTimeDelayFunc(self, showVsInfo, 0.3)
			else
				self.ui.m_pVsInfo:setVisible(true)
			end 
		end
	end
end

function DragonBattleS11ScheduleBackView:playDotAni()
	self.ui.m_lblDesc:setVisible(true)
	local dots = {"",".","..","..."}
	self.idx = 1
	local fun = cc.CallFunc:create(function ( ... )
		local idx = self.idx % 5
		local str = dots[idx]
		str = getLang("52525631") .. str
		self.idx = self.idx + 1 
		if self.idx == 5 then
			self.idx = 1
		end
		self.ui.m_lblDesc:setString(str)
	end)
    local seq = cc.Sequence:create( fun, cc.DelayTime:create(0.5))
    self.ui.m_lblDesc:runAction(cc.RepeatForever:create(seq))
end

function DragonBattleS11ScheduleBackView:onClickClose()
    self:call("closeSelf")
end

return DragonBattleS11ScheduleBackView
