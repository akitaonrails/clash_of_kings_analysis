----------------------------
-- Author: Elex
-- Date: 2019-05-28 Tuesday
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
local DragonWarmUpRewardView_ui = class("DragonWarmUpRewardView_ui")

--#ui propertys


--#function
function DragonWarmUpRewardView_ui:create(owner, viewType, paramTable)
	local ret = DragonWarmUpRewardView_ui.new()
	CustomUtility:LoadUi("DragonWarmUpRewardView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function DragonWarmUpRewardView_ui:initLang()
end

function DragonWarmUpRewardView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DragonWarmUpRewardView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return DragonWarmUpRewardView_ui

