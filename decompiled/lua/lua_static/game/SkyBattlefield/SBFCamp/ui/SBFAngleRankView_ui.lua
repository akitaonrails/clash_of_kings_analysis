----------------------------
-- Author: Elex
-- Date: 2024-11-19 Tuesday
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
local SBFAngleRankView_ui = class("SBFAngleRankView_ui")

--#ui propertys


--#function
function SBFAngleRankView_ui:create(owner, viewType, paramTable)
	local ret = SBFAngleRankView_ui.new()
	CustomUtility:DoRes(6, true)
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("SBFAngleRankView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function SBFAngleRankView_ui:initLang()
end

function SBFAngleRankView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function SBFAngleRankView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return SBFAngleRankView_ui

