----------------------------
-- Author: Elex
-- Date: 2023-10-24 Tuesday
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
local AgainstInfoLuaView_ui = class("AgainstInfoLuaView_ui")

--#ui propertys


--#function
function AgainstInfoLuaView_ui:create(owner, viewType, paramTable)
	local ret = AgainstInfoLuaView_ui.new()
	CustomUtility:DoRes(7, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("AgainstInfoLuaView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function AgainstInfoLuaView_ui:initLang()
	LabelSmoker:setText(self.m_infoTxt, "140021")
	ButtonSmoker:setText(self.m_btnLeader, "115026")
	ButtonSmoker:setText(self.m_btnMember, "115027")
end

function AgainstInfoLuaView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function AgainstInfoLuaView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function AgainstInfoLuaView_ui:onLeaderClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onLeaderClick", pSender, event)
end

function AgainstInfoLuaView_ui:onMemberClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onMemberClick", pSender, event)
end

function AgainstInfoLuaView_ui:onCloseButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseButtonClick", pSender, event)
end

return AgainstInfoLuaView_ui

