----------------------------
-- Author: Elex
-- Date: 2023-06-08 Thursday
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
local NewAllianceStoreRecord_ui = class("NewAllianceStoreRecord_ui")

--#ui propertys


--#function
function NewAllianceStoreRecord_ui:create(owner, viewType, paramTable)
	local ret = NewAllianceStoreRecord_ui.new()
	CustomUtility:LoadUi("NewAllianceStoreRecord.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function NewAllianceStoreRecord_ui:initLang()
	LabelSmoker:setText(self.m_pLabelName, "176009")
end

function NewAllianceStoreRecord_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function NewAllianceStoreRecord_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function NewAllianceStoreRecord_ui:onCloseBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseBtnClick", pSender, event)
end

return NewAllianceStoreRecord_ui

