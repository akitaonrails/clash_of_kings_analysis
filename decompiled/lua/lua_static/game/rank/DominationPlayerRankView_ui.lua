----------------------------
-- Author: Elex
-- Date: 2020-06-23 Tuesday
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
local DominationPlayerRankView_ui = class("DominationPlayerRankView_ui")

--#ui propertys


--#function
function DominationPlayerRankView_ui:create(owner, viewType, paramTable)
	local ret = DominationPlayerRankView_ui.new()
	CustomUtility:LoadUi("DominationPlayerRankView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function DominationPlayerRankView_ui:initLang()
end

function DominationPlayerRankView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DominationPlayerRankView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return DominationPlayerRankView_ui

