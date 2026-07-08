----------------------------
-- Author: Elex
-- Date: 2018-02-26 Monday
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
local KingReturnRechargeCell_ui = class("KingReturnRechargeCell_ui")

--#ui propertys


--#function
function KingReturnRechargeCell_ui:create(owner, viewType)
	local ret = KingReturnRechargeCell_ui.new()
	CustomUtility:LoadUi("KingReturnRechargeCell.ccbi", ret, owner, false, viewType)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function KingReturnRechargeCell_ui:initLang()
end

function KingReturnRechargeCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function KingReturnRechargeCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function KingReturnRechargeCell_ui:onGetButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onGetButtonClick", pSender, event)
end

return KingReturnRechargeCell_ui

