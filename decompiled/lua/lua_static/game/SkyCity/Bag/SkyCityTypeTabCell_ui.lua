----------------------------
-- Author: Elex
-- Date: 2024-03-06 Wednesday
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
local SkyCityTypeTabCell_ui = class("SkyCityTypeTabCell_ui")

--#ui propertys


--#function
function SkyCityTypeTabCell_ui:create(owner, viewType, paramTable)
	local ret = SkyCityTypeTabCell_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("SkyCityTypeTabCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function SkyCityTypeTabCell_ui:initLang()
end

function SkyCityTypeTabCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function SkyCityTypeTabCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function SkyCityTypeTabCell_ui:onClickBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtn", pSender, event)
end

return SkyCityTypeTabCell_ui

