----------------------------
-- Author: Elex
-- Date: 2022-04-13 Wednesday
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
local MailWorldCupArmyDialog_ui = class("MailWorldCupArmyDialog_ui")

--#ui propertys


--#function
function MailWorldCupArmyDialog_ui:create(owner, viewType, paramTable)
	local ret = MailWorldCupArmyDialog_ui.new()
	CustomUtility:LoadUi("MailWorldCupArmyDialog.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function MailWorldCupArmyDialog_ui:initLang()
	LabelSmoker:setText(self.m_labelArmy, "105103")
	LabelSmoker:setText(self.m_labelDetail, "108585")
end

function MailWorldCupArmyDialog_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function MailWorldCupArmyDialog_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return MailWorldCupArmyDialog_ui

