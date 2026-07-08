----------------------------
-- Author: Elex
-- Date: 2021-03-22 Monday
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
local PinnacleBattleLog_ui = class("PinnacleBattleLog_ui")

--#ui propertys


--#function
function PinnacleBattleLog_ui:create(owner, viewType, paramTable)
	local ret = PinnacleBattleLog_ui.new()
	CustomUtility:LoadUi("PinnacleBattleLog.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function PinnacleBattleLog_ui:initLang()
	LabelSmoker:setText(self.m_lbTitle, "623936")
end

function PinnacleBattleLog_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function PinnacleBattleLog_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function PinnacleBattleLog_ui:onClickClose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickClose", pSender, event)
end

return PinnacleBattleLog_ui

