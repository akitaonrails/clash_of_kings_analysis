----------------------------
-- Author: Elex
-- Date: 2017-06-08 15:23:06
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
local ChapterStoryView_ui = class("ChapterStoryView_ui")

--#ui propertys


--#function
function ChapterStoryView_ui:create(owner, viewType)
	local ret = ChapterStoryView_ui.new()
	CustomUtility:DoRes(513, true)
	CustomUtility:DoRes(515, true)
	CustomUtility:LoadUi("ChapterStoryView.ccbi", ret, owner, false, viewType)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function ChapterStoryView_ui:initLang()
end

function ChapterStoryView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function ChapterStoryView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return ChapterStoryView_ui

