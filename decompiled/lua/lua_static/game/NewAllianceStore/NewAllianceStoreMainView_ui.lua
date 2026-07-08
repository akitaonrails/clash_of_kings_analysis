----------------------------
-- Author: Elex
-- Date: 2023-06-26 Monday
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
local NewAllianceStoreMainView_ui = class("NewAllianceStoreMainView_ui")

--#ui propertys


--#function
function NewAllianceStoreMainView_ui:create(owner, viewType, paramTable)
	local ret = NewAllianceStoreMainView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("NewAllianceStoreMainView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function NewAllianceStoreMainView_ui:initLang()
end

function NewAllianceStoreMainView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function NewAllianceStoreMainView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function NewAllianceStoreMainView_ui:onControlRecord(pSender, event)
	ButtonSmoker:forwardFunction(self, "onControlRecord", pSender, event)
end

function NewAllianceStoreMainView_ui:onCloseBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseBtnClick", pSender, event)
end

return NewAllianceStoreMainView_ui

