----------------------------
-- Author: Elex
-- Date: 2024-03-18 Monday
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
local PVEDungeonView_ui = class("PVEDungeonView_ui")

--#ui propertys


--#function
function PVEDungeonView_ui:create(owner, viewType, paramTable)
	local ret = PVEDungeonView_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("PVEDungeonView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function PVEDungeonView_ui:initLang()
	ButtonSmoker:setText(self.m_btnBack, "4512035")
end

function PVEDungeonView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function PVEDungeonView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function PVEDungeonView_ui:onClickBlock(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBlock", pSender, event)
end

function PVEDungeonView_ui:onClickBtnBack(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnBack", pSender, event)
end

function PVEDungeonView_ui:onClickBtnClose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnClose", pSender, event)
end

return PVEDungeonView_ui

