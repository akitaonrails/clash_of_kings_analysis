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
local LordUpRankCell2_ui = class("LordUpRankCell2_ui")

--#ui propertys


--#function
function LordUpRankCell2_ui:create(owner, viewType)
	local ret = LordUpRankCell2_ui.new()
	CustomUtility:DoRes(7, true)
	CustomUtility:LoadUi("LordUpgradeRankCell2.ccbi", ret, owner, true, viewType, viewSize, params)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function LordUpRankCell2_ui:initLang()
end

function LordUpRankCell2_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function LordUpRankCell2_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return LordUpRankCell2_ui

