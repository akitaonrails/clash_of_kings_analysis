----------------------------
-- Author: Elex
-- Date: 2024-03-27 Wednesday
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
local SkyCityBoxRewardIcon_ui = class("SkyCityBoxRewardIcon_ui")

--#ui propertys


--#function
function SkyCityBoxRewardIcon_ui:create(owner, viewType, paramTable)
	local ret = SkyCityBoxRewardIcon_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("SkyCityBoxRewardIcon.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function SkyCityBoxRewardIcon_ui:initLang()
end

function SkyCityBoxRewardIcon_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function SkyCityBoxRewardIcon_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return SkyCityBoxRewardIcon_ui

