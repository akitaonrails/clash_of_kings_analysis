UIComponent = UIComponent or {}

local Drequire = Drequire
local Dprint = Dprint

--[[ 是否与 C++ isScriptGuideInProgress 一致：仅表示脚本引导是否在跑；是否按开关拦截主界面点击由调用方配合 block_features_during_tutorial ]]
function UIComponent:isScriptGuideInProgress()
	return Drequire("game.VisualStorySystem.LuaScriptGuideController").getInstance():isGuideInProgress()
end

function UIComponent:initInLua(  )
	local size = cc.Director:getInstance():getIFWinSize()

	local pro = nil
	local serverType = GlobalData:call("shared"):getProperty("serverType")
	if serverType == ServerType.SERVER_NEUTRAL_LAND or serverType == ServerType.SERVER_NEUTRAL_LAND_TEST then
		require("game.NeutralLand.MiraclePro")
		pro = MiraclePro.new()
	elseif serverType == ServerType.SERVER_ARENA or serverType == ServerType.SERVER_ARENA_TEST then
		ArenaPro = require("game.Arena.ArenaPro")
		pro = ArenaPro:create()
	else
		require("game.UIComponent.MonsterPro")
		pro = MonsterPro.new()
	end

	local luaNode = self:getProperty("m_luaNode")
	if nil ~= luaNode and pro ~= nil then
		self:setProperty("m_monsterProNode", pro)
		luaNode:addChild(pro)
	end
	self:queryBankInfo()

	-- 联盟邀请提示
	if CCCommonUtilsForLua:isFunOpenByKey("alliance_invite_tips") then
		local allianceInviteNode = self:getProperty("m_allianceInviteNode")
		if allianceInviteNode then
			local view = allianceInviteNode:getChildByTag(UIComponent_Alliance_Invite_Tag) 
			if view then
				view:refreshView()
			else
				view = Drequire("game.UIComponent.AllianceInviteTipsView").create()
				view:setTag(UIComponent_Alliance_Invite_Tag)
				allianceInviteNode:addChild(view)
			end
		end
	end
end

function UIComponent:queryBankInfo()
	--发一次银行查询消息。
	if not isFunOpenByKey('new_bank_open') then
		return
	end
	local function laFunc(dictT)
		local status = tonumber(dictT["stat"])
		local effect = tonumber(dictT["effect"])
		local pi = GlobalData:call("getPlayerInfo")
		pi:setProperty("bankStatus", status) --0-无事情,1=无存款,2=有收益.
	end

	Drequire("game.command.BalanceCommand")
	local cmd = BalanceInitCmd:create(laFunc, 1)
    cmd:send()
end