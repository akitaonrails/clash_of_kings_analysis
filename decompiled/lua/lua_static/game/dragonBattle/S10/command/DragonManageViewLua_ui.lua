----------------------------
-- Author: Elex
-- Date: 2024-11-07 Thursday
----------------------------

--#pre
local Drequire = Drequire
local Dprint = Dprint

local CustomUtility = Drequire("Editor.CustomUtility")
local ButtonSmoker = Drequire("Editor.ButtonSmoker")
local TableViewSmoker = Drequire("Editor.TableViewSmoker")
local LabelSmoker = Drequire("Editor.LabelSmoker")
local MarqueeSmoker = Drequire("Editor.MarqueeSmoker")
local NodeSmoker = Drequire("Editor.NodeSmoker")
local ParticleSmoker = Drequire("Editor.ParticleSmoker")
local GroupSmoker = Drequire("Editor.GroupSmoker")

--#class
local DragonManageViewLua_ui = class("DragonManageViewLua_ui")

--#ui propertys


--#function
function DragonManageViewLua_ui:create(owner, viewType, paramTable)
	local ret = DragonManageViewLua_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("DragonManageViewLua.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function DragonManageViewLua_ui:initLang()
	LabelSmoker:setText(self.m_txt1, "5200023")
	LabelSmoker:setText(self.m_txt2, "140046")
	LabelSmoker:setText(self.m_pLabelTeam, "52525375")
	LabelSmoker:setText(self.m_lblTeamView, "52525375")
	LabelSmoker:setText(self.m_lblLord, "140047")
	LabelSmoker:setText(self.m_lblPower, "140038")
	LabelSmoker:setText(self.m_lblTeam, "45000372")
	LabelSmoker:setText(self.m_lblRole, "52525373")
	LabelSmoker:setText(self.m_lblState, "140048")
	LabelSmoker:setText(self.m_labelTitle, "140044")
	MarqueeSmoker:setText(self.m_pLabelPlayerRank, "52665910")
end

function DragonManageViewLua_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DragonManageViewLua_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function DragonManageViewLua_ui:onClickTeamView(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickTeamView", pSender, event)
end

function DragonManageViewLua_ui:onPlayerRankClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onPlayerRankClick", pSender, event)
end

function DragonManageViewLua_ui:onClickBtnBack(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnBack", pSender, event)
end

function DragonManageViewLua_ui:onBtnInfo(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnInfo", pSender, event)
end

return DragonManageViewLua_ui

