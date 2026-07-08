----------------------------
-- Author: Elex
-- Date: 2018-12-20 Thursday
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
local NewAllRankListCell_ui = class("NewAllRankListCell_ui")

--#ui propertys


--#function
function NewAllRankListCell_ui:create(owner, viewType, paramTable)
	local ret = NewAllRankListCell_ui.new()
	CustomUtility:LoadUi("NewAllRankListCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function NewAllRankListCell_ui:initLang()
end

function NewAllRankListCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function NewAllRankListCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return NewAllRankListCell_ui

