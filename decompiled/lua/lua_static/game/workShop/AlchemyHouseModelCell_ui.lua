----------------------------
-- Author: Elex
-- Date: 2019-08-08 Thursday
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
local AlchemyHouseModelCell_ui = class("AlchemyHouseModelCell_ui")

--#ui propertys


--#function
function AlchemyHouseModelCell_ui:create(owner, viewType, paramTable)
	local ret = AlchemyHouseModelCell_ui.new()
	CustomUtility:DoRes(305, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("AlchemyHouseModelCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function AlchemyHouseModelCell_ui:initLang()
end

function AlchemyHouseModelCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function AlchemyHouseModelCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return AlchemyHouseModelCell_ui

