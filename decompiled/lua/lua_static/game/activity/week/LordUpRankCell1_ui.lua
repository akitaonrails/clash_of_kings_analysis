----------------------------
-- Author: Elex
-- Date: 2018-06-07 Thursday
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
local LordUpRankCell1_ui = class("LordUpRankCell1_ui")

--#ui propertys


--#function
function LordUpRankCell1_ui:create(owner, viewType)
	local ret = LordUpRankCell1_ui.new()
	CustomUtility:DoRes(7, true)
	CustomUtility:LoadUi("LordUpgradeRankCell1.ccbi", ret, owner, true, viewType, viewSize, params)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function LordUpRankCell1_ui:initLang()
end

function LordUpRankCell1_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function LordUpRankCell1_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return LordUpRankCell1_ui

