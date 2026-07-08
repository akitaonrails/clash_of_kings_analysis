----------------------------
-- Author: Elex
-- Date: 2019-08-07 Wednesday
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
local QuestMainView_ui = class("QuestMainView_ui")

--#ui propertys


--#function
function QuestMainView_ui:create(owner, viewType, paramTable)
	local ret = QuestMainView_ui.new()
	CustomUtility:LoadUi("QuestMainView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function QuestMainView_ui:initLang()
end

function QuestMainView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function QuestMainView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return QuestMainView_ui

