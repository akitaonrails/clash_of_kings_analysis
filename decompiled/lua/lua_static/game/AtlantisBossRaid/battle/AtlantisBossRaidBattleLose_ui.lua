----------------------------
-- Author: Elex
-- Date: 2022-10-27 Thursday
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
local AtlantisBossRaidBattleLose_ui = class("AtlantisBossRaidBattleLose_ui")

--#ui propertys


--#function
function AtlantisBossRaidBattleLose_ui:create(owner, viewType, paramTable)
	local ret = AtlantisBossRaidBattleLose_ui.new()
	CustomUtility:LoadUi("AtlantisBossRaidBattleLose.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function AtlantisBossRaidBattleLose_ui:initLang()
end

function AtlantisBossRaidBattleLose_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function AtlantisBossRaidBattleLose_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function AtlantisBossRaidBattleLose_ui:onCloseClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseClick", pSender, event)
end

return AtlantisBossRaidBattleLose_ui

