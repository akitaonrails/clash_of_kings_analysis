----------------------------
-- Author: Elex
-- Date: 2017-06-01 10:08:55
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
local ChapterDialogView_ui = class("ChapterDialogView_ui")

--#ui propertys


--#function
function ChapterDialogView_ui:create(owner, viewType)
	local ret = ChapterDialogView_ui.new()
	CustomUtility:DoRes(100, true)
	CustomUtility:LoadUi("ChapterDialogueView.ccbi", ret, owner, false, viewType)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function ChapterDialogView_ui:initLang()
end

function ChapterDialogView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function ChapterDialogView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return ChapterDialogView_ui

