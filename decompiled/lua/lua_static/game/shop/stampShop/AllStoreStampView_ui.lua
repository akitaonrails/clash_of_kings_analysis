----------------------------
-- Author: Elex
-- Date: 2023-06-01 Thursday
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
local AllStoreStampView_ui = class("AllStoreStampView_ui")

--#ui propertys


--#function
function AllStoreStampView_ui:create(owner, viewType, paramTable)
	local ret = AllStoreStampView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("AllStoreStampView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function AllStoreStampView_ui:initLang()
end

function AllStoreStampView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function AllStoreStampView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function AllStoreStampView_ui:onClickInfo(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickInfo", pSender, event)
end

return AllStoreStampView_ui

