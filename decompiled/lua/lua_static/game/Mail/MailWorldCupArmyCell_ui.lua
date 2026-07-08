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
local MailWorldCupArmyCell_ui = class("MailWorldCupArmyCell_ui")

--#ui propertys


--#function
function MailWorldCupArmyCell_ui:create(owner, viewType, paramTable)
	local ret = MailWorldCupArmyCell_ui.new()
	CustomUtility:LoadUi("MailWorldCupArmyCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function MailWorldCupArmyCell_ui:initLang()
end

function MailWorldCupArmyCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function MailWorldCupArmyCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return MailWorldCupArmyCell_ui

