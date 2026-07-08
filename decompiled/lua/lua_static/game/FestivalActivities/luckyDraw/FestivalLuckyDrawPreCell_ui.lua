----------------------------
-- Author: Elex
-- Date: 2019-12-11 Wednesday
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
local FestivalLuckyDrawPreCell_ui = class("FestivalLuckyDrawPreCell_ui")

--#ui propertys


--#function
function FestivalLuckyDrawPreCell_ui:create(owner, viewType, paramTable)
	local ret = FestivalLuckyDrawPreCell_ui.new()
	CustomUtility:LoadUi("FestivalLuckyDrawPreCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FestivalLuckyDrawPreCell_ui:initLang()
end

function FestivalLuckyDrawPreCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FestivalLuckyDrawPreCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return FestivalLuckyDrawPreCell_ui

