----------------------------
-- Author: Elex
-- Date: 2019-05-29 Wednesday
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
local NationalWarFightServerCell_ui = class("NationalWarFightServerCell_ui")

--#ui propertys


--#function
function NationalWarFightServerCell_ui:create(owner, viewType, paramTable)
	local ret = NationalWarFightServerCell_ui.new()
	CustomUtility:DoRes(7, true)
	CustomUtility:LoadUi("NationalWarFightServerCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function NationalWarFightServerCell_ui:initLang()
end

function NationalWarFightServerCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function NationalWarFightServerCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return NationalWarFightServerCell_ui

