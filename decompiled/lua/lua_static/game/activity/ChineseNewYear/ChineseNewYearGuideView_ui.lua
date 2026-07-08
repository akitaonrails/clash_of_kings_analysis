----------------------------
-- Author: Elex
-- Date: 2019-01-03 Thursday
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
local ChineseNewYearGuideView_ui = class("ChineseNewYearGuideView_ui")

--#ui propertys


--#function
function ChineseNewYearGuideView_ui:create(owner, viewType, paramTable)
	local ret = ChineseNewYearGuideView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("ChineseNewYearGuideView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function ChineseNewYearGuideView_ui:initLang()
end

function ChineseNewYearGuideView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function ChineseNewYearGuideView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return ChineseNewYearGuideView_ui

