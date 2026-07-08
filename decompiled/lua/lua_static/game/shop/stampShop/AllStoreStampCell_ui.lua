----------------------------
-- Author: Elex
-- Date: 2023-06-14 Wednesday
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
local AllStoreStampCell_ui = class("AllStoreStampCell_ui")

--#ui propertys


--#function
function AllStoreStampCell_ui:create(owner, viewType, paramTable)
	local ret = AllStoreStampCell_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("AllStoreStampCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function AllStoreStampCell_ui:initLang()
end

function AllStoreStampCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function AllStoreStampCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function AllStoreStampCell_ui:onClickBuy(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBuy", pSender, event)
end

return AllStoreStampCell_ui

