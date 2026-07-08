----------------------------
-- Author: Elex
-- Date: 2022-08-02 Tuesday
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
local DungeonMainView_ui = class("DungeonMainView_ui")

--#ui propertys


--#function
function DungeonMainView_ui:create(owner, viewType, paramTable)
	local ret = DungeonMainView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("DungeonMainView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function DungeonMainView_ui:initLang()
	ButtonSmoker:setText(self.m_btnBack, "682655")
end

function DungeonMainView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DungeonMainView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function DungeonMainView_ui:onClickBack(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBack", pSender, event)
end

return DungeonMainView_ui

