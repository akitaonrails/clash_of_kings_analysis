----------------------------
-- Author: Elex
-- Date: 2022-08-05 Friday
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
local DungeonFightView_ui = class("DungeonFightView_ui")

--#ui propertys


--#function
function DungeonFightView_ui:create(owner, viewType, paramTable)
	local ret = DungeonFightView_ui.new()
	CustomUtility:DoRes(516, true)
	CustomUtility:DoRes(8, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("DungeonFightView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function DungeonFightView_ui:initLang()
	LabelSmoker:setText(self.m_pLabelTTF16, "682065")
	ButtonSmoker:setText(self.m_btnBack, "682655")
end

function DungeonFightView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DungeonFightView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function DungeonFightView_ui:onClickBack(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBack", pSender, event)
end

return DungeonFightView_ui

