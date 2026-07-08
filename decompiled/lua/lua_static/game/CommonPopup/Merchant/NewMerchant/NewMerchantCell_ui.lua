----------------------------
-- Author: Elex
-- Date: 2017-09-29 17:38:11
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
local NewMerchantCell_ui = class("NewMerchantCell_ui")

--#ui propertys


--#function
function NewMerchantCell_ui:create(owner, viewType)
	local ret = NewMerchantCell_ui.new()
	CustomUtility:DoRes(102, true)
	CustomUtility:DoRes(11, true)
	CustomUtility:DoRes(8, true)
	CustomUtility:LoadUi("NewMerchantCell.ccbi", ret, owner, false, viewType)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function NewMerchantCell_ui:initLang()
end

function NewMerchantCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function NewMerchantCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function NewMerchantCell_ui:onRefreshClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onRefreshClick", pSender, event)
end

return NewMerchantCell_ui

