----------------------------
-- Author: Elex
-- Date: 2023-11-10 Friday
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
local DragonBattleS11AgainstInfoView_ui = class("DragonBattleS11AgainstInfoView_ui")

--#ui propertys


--#function
function DragonBattleS11AgainstInfoView_ui:create(owner, viewType, paramTable)
	local ret = DragonBattleS11AgainstInfoView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("DragonBattleS11AgainstInfoView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function DragonBattleS11AgainstInfoView_ui:initLang()
	LabelSmoker:setText(self.m_infoTxt, "140021")
	ButtonSmoker:setText(self.m_btnLeader, "115026")
	ButtonSmoker:setText(self.m_btnMember, "115027")
end

function DragonBattleS11AgainstInfoView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DragonBattleS11AgainstInfoView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function DragonBattleS11AgainstInfoView_ui:onLeaderClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onLeaderClick", pSender, event)
end

function DragonBattleS11AgainstInfoView_ui:onMemberClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onMemberClick", pSender, event)
end

function DragonBattleS11AgainstInfoView_ui:onCloseButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseButtonClick", pSender, event)
end

return DragonBattleS11AgainstInfoView_ui

