----------------------------
-- Author: Elex
-- Date: 2022-11-04 Friday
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
local AtlantisBossRaidBattleDeathTips_ui = class("AtlantisBossRaidBattleDeathTips_ui")

--#ui propertys


--#function
function AtlantisBossRaidBattleDeathTips_ui:create(owner, viewType, paramTable)
	local ret = AtlantisBossRaidBattleDeathTips_ui.new()
	CustomUtility:LoadUi("AtlantisBossRaidBattleDeathTips.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function AtlantisBossRaidBattleDeathTips_ui:initLang()
end

function AtlantisBossRaidBattleDeathTips_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function AtlantisBossRaidBattleDeathTips_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function AtlantisBossRaidBattleDeathTips_ui:onCloseClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseClick", pSender, event)
end

return AtlantisBossRaidBattleDeathTips_ui

