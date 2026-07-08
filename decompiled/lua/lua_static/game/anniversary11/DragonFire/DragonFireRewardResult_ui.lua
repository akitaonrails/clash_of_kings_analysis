----------------------------
-- Author: Elex
-- Date: 2026-05-29 Friday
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
local DragonFireRewardResult_ui = class("DragonFireRewardResult_ui")

--#ui propertys


--#function
function DragonFireRewardResult_ui:create(owner, viewType, paramTable)
	local ret = DragonFireRewardResult_ui.new()
	CustomUtility:LoadUi("DragonFireRewardResult.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function DragonFireRewardResult_ui:initLang()
end

function DragonFireRewardResult_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DragonFireRewardResult_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return DragonFireRewardResult_ui

