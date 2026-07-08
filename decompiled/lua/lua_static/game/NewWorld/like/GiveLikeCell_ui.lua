----------------------------
-- Author: Elex
-- Date: 2022-12-26 Monday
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
local GiveLikeCell_ui = class("GiveLikeCell_ui")

--#ui propertys


--#function
function GiveLikeCell_ui:create(owner, viewType, paramTable)
	local ret = GiveLikeCell_ui.new()
	CustomUtility:LoadUi("GiveLikeCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function GiveLikeCell_ui:initLang()
end

function GiveLikeCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function GiveLikeCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return GiveLikeCell_ui

