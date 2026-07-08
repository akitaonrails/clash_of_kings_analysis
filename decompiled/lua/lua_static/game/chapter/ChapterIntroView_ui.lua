----------------------------
-- Author: Elex
-- Date: 2019-05-13 Monday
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
local ChapterIntroView_ui = class("ChapterIntroView_ui")

--#ui propertys


--#function
function ChapterIntroView_ui:create(owner, viewType, paramTable)
	local ret = ChapterIntroView_ui.new()
	CustomUtility:DoRes(11, true)
	CustomUtility:LoadUi("ChapterIntroView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function ChapterIntroView_ui:initLang()
end

function ChapterIntroView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function ChapterIntroView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return ChapterIntroView_ui

