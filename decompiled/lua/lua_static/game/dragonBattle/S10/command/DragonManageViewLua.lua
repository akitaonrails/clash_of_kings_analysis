-- 巨龙S10 出战管理界面
local DragonManageViewLua = class("DragonManageViewLua",
	function()
		return PopupBaseView:create()
	end
)
DragonManageViewLua.__index = DragonManageViewLua

function DragonManageViewLua:create(params)
	local view = DragonManageViewLua.new()
	CCLoadSprite:call("loadDynamicResourceByName", "DragonBattleS10_face");
	Drequire("game.dragonBattle.S10.command.DragonManageViewLua_ui"):create(view, 0)
	if view:initView(params) then
		return view
	else
		return nil
	end
end

function DragonManageViewLua:initView(params)
    self.dbs10Ctrl = require("game.dragonBattle.S10.DragonBattleS10Controller").getInstance()
	local canOpDaysChampion = atoi(CCCommonUtilsForLua:call("getPropByIdGroup", "data_config", "dragon_S13", "k10"))
	local canOpDays = params.champion == 1 and canOpDaysChampion or atoi(ActivityController:call("getInstance"):getProperty("wa_info_k9"))
	if params.champion and params.champion ~= 0 then
		self.ui.m_btnPlayerRankNode:setVisible(true)
	end
	self.isPlayoff = atoi(params.isPlayoff) == 1
	self.ui.m_dragonBg:setSpriteFrame(utils.getSafeSpriteFrame("DBS11_manage_bg_01.png", "activity_ad_beiyong.png"))
	self.ui.m_txt1:setString(getLang("5200023"))
	self.ui.m_txt2:setString(getLang("140046",canOpDays))
	if self.ui.m_btnPlayerRankNode:isVisible() then
		self.ui.m_txt2:setDimensions(420, 0)
	end
	local param1 = {
		parent = self.ui.m_infoList
	}
	local param2 = {
		parent = self.ui.m_nodeEmploy
	}
	Drequire("game.dragonBattle.S10.command.DragonBattleMemberNode"):create(param1)
	if CCCommonUtilsForLua:isFunOpenByKey("dragon10_employee") then
		Drequire("game.dragonBattle.S10.employ.DragonBattleEmployNode"):create(param2)
		self.ui.m_nodeEmploy:setVisible(true)
	end

	self.dbs10Ctrl:reqTeamMember(self.isPlayoff)
	self:setTxtPosition()
	return true
end

function DragonManageViewLua:onEnter()
	UIComponent:call("showPopupView", 1)
	gNotifierCenter:listen("MsgDragonBattleS10GetTeamMember", self.getMemberData, self)
	gNotifierCenter:listen("MsgDragonBattleS10UpdataEmployee", self.updateFightNum, self)
	gNotifierCenter:listen("MsgDragonBattleS10EmployeeData", self.updateFightNum, self)
end

function DragonManageViewLua:onExit()
	gNotifierCenter:ignoreScope(self)
end

function DragonManageViewLua:getMemberData(tbl)
	self.fightNum = atoi(tbl.fightNum)
	self.maxFightNum = atoi(tbl.maxFightNum)
	
	self.ui.m_txt3:setString(string.format("%s/%s", tbl.fightNum, tbl.maxFightNum))
	self.dbs10Ctrl.isFightNumToMax = atoi(tbl.fightNum) >= atoi(tbl.maxFightNum)
	self:setTxtPosition()
end

function DragonManageViewLua:updateFightNum(tbl)
	if tbl.fightNum then
		local fightNum = atoi(tbl.fightNum)
		self.ui.m_txt3:setString(string.format("%s/%s", fightNum, self.maxFightNum))
		self.dbs10Ctrl.isFightNumToMax = fightNum >= atoi(self.maxFightNum)
		self:setTxtPosition()
	end
end

function DragonManageViewLua:setTxtPosition()
	local width1 = self.ui.m_txt1:getContentSize().width
	local width2 = self.ui.m_txt3:getContentSize().width + 30
	local total_width = width1 + width2
	self.ui.m_txt1:setPositionX(-total_width/2)
	self.ui.m_txt3:setPositionX(-total_width/2 + width1)
end

function DragonManageViewLua:onClickTeamView()
	local view = Drequire("game.dragonBattle.S10.command.DragonBattleTeamView"):create()
    PopupViewController:addPopupView(view)
end

function DragonManageViewLua:onClickBtnBack()
    PopupViewController:call("removePopupView", self)
end

function DragonManageViewLua:onPlayerRankClick(pSender, event)
	local view = Drequire("game.dragonBattle.S12.DragonBattleS12TeamPlayerRankView"):create()
	if view then 
		PopupViewController:addPopupView(view) 
	end
end

return DragonManageViewLua
